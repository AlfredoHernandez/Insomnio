//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import CursorPattern
import Foundation
import TimerScheduler

@Observable
public final class Insomniac {
	public nonisolated enum Mode: String, CaseIterable, Codable, Sendable {
		case moveCursor
		case preventSleep
	}

	/// Where the current awake session was turned on from (menu bar, Shortcuts, etc.).
	public enum ActivationSource: String, Sendable, Equatable {
		case menuBar
		case mainWindow
		case globalShortcut
		case shortcutsIntent
		case automation
	}

	private let mouseMover: any MouseMover
	private let sleepPreventer: any SleepPreventer
	private let idleTimeProvider: (any IdleTimeProvider)?
	private let powerSourceProvider: (any PowerSourceProvider)?
	private let autoStopTimer: (any AutoStopTimer)?
	private let timerScheduler: any TimerScheduler
	private let now: () -> Date
	private var timer: TimerCancellable?
	private var powerCheckTimer: TimerCancellable?
	private var wasOnBattery = false
	private var holdsAssertion = false
	private var pendingActivationSource: ActivationSource?
	@ObservationIgnored private var settingsStore: (any InsomniacSettingsStore)?

	public static let idleThreshold: TimeInterval = 5.0

	public private(set) var isActive: Bool = false
	/// Set when `isActive` becomes `true`; cleared on `stop()`.
	public private(set) var activationSource: ActivationSource?
	public var mode: Mode = .moveCursor {
		didSet { saveSettings() }
	}

	public var interval: TimeInterval = 30.0 {
		didSet { saveSettings() }
	}

	public var onlyWhenIdle: Bool = false {
		didSet { saveSettings() }
	}

	public var pauseOnBattery: Bool = false {
		didSet {
			saveSettings()
			guard pauseOnBattery != oldValue, isActive, mode == .preventSleep else { return }
			if !applyPowerPolicy() {
				endSession()
			}
		}
	}

	public var autoStopEnabled: Bool = false {
		didSet { saveSettings() }
	}

	public var autoStopDuration: AutoStopDuration = .oneHour {
		didSet { saveSettings() }
	}

	public var cursorPattern: CursorPattern = .nudge {
		didSet { saveSettings() }
	}

	/// Single subscriber: `AutomationCoordinator` owns it. Not called when macOS refuses the assertion during a session.
	public var onSessionEnded: (() -> Void)?
	/// Counts sleep assertions in `.preventSleep`, and cursor moves in `.moveCursor`.
	public private(set) var activationCount: Int = 0
	public private(set) var lastActivation: Date?
	/// Rolling log of the most recent activation sessions, oldest-first. Capped at ``recentActivationsCapacity``.
	public private(set) var recentActivations: [ActivationEvent] = []

	/// Max number of sessions kept in ``recentActivations``.
	public static let recentActivationsCapacity: Int = 50

	public var autoStopRemainingTime: TimeInterval {
		autoStopTimer?.remainingTime ?? 0
	}

	public var autoStopIsRunning: Bool {
		autoStopTimer?.isRunning ?? false
	}

	public init(
		mouseMover: any MouseMover,
		sleepPreventer: any SleepPreventer,
		idleTimeProvider: (any IdleTimeProvider)? = nil,
		powerSourceProvider: (any PowerSourceProvider)? = nil,
		autoStopTimer: (any AutoStopTimer)? = nil,
		timerScheduler: any TimerScheduler,
		now: @escaping () -> Date = { Date() },
		settingsStore: (any InsomniacSettingsStore)? = nil,
	) {
		self.mouseMover = mouseMover
		self.sleepPreventer = sleepPreventer
		self.idleTimeProvider = idleTimeProvider
		self.powerSourceProvider = powerSourceProvider
		self.autoStopTimer = autoStopTimer
		self.timerScheduler = timerScheduler
		self.now = now
		if let settings = settingsStore?.load() {
			apply(settings)
		}
		// Assigned last, so that applying the loaded settings does not save them again.
		self.settingsStore = settingsStore
	}

	private func apply(_ settings: InsomniacSettings) {
		mode = settings.mode
		interval = settings.interval
		cursorPattern = settings.cursorPattern
		onlyWhenIdle = settings.onlyWhenIdle
		pauseOnBattery = settings.pauseOnBattery
		autoStopEnabled = settings.autoStopEnabled
		autoStopDuration = settings.autoStopDuration
	}

	private func saveSettings() {
		settingsStore?.save(InsomniacSettings(
			mode: mode,
			interval: interval,
			cursorPattern: cursorPattern,
			onlyWhenIdle: onlyWhenIdle,
			pauseOnBattery: pauseOnBattery,
			autoStopEnabled: autoStopEnabled,
			autoStopDuration: autoStopDuration,
		))
	}

	/// Toggles awake state. When turning on, `source` is stored for UI (e.g. menu bar pill).
	public func toggle(from source: ActivationSource = .menuBar) {
		if isActive {
			stop()
		} else {
			pendingActivationSource = source
			start()
		}
	}

	/// Call immediately before `start()` when activation is not routed through `toggle(from:)`
	/// (for example automation turning the model on).
	public func registerActivationSource(_ source: ActivationSource) {
		pendingActivationSource = source
	}

	/// - Parameter sessionDuration: Ends this session after that time, whatever the auto-stop settings say.
	public func start(stoppingAfter sessionDuration: AutoStopDuration? = nil) {
		guard !isActive else { return }
		let source = pendingActivationSource ?? .menuBar
		pendingActivationSource = nil
		switch mode {
		case .moveCursor:
			scheduleTimer()

		case .preventSleep:
			guard applyPowerPolicy() else { return }
		}
		activationSource = source
		isActive = true
		recordActivationStart()
		if let duration = sessionDuration ?? (autoStopEnabled ? autoStopDuration : nil) {
			autoStopTimer?.start(duration: duration) { [weak self] in
				self?.stop()
			}
		}
	}

	public func stop() {
		let wasActive = isActive
		endSession()
		if wasActive {
			onSessionEnded?()
		}
	}

	private func endSession() {
		let wasActive = isActive
		isActive = false
		activationSource = nil
		pendingActivationSource = nil
		timer?.invalidate()
		timer = nil
		powerCheckTimer?.invalidate()
		powerCheckTimer = nil
		wasOnBattery = false
		releaseAssertion()
		autoStopTimer?.cancel()
		if wasActive {
			recordActivationEnd()
		}
	}

	/// - Important: exposed via SPI for testing; not part of the public API.
	/// Called by the internal cursor-move timer.
	@_spi(Testing)
	public func keepAwake() {
		guard mode == .moveCursor else { return }
		if pauseOnBattery, let powerSourceProvider, powerSourceProvider.isOnBatteryPower() {
			return
		}
		if onlyWhenIdle, let idleTimeProvider {
			let idleTime = idleTimeProvider.secondsSinceLastUserInput()
			guard idleTime >= Self.idleThreshold else { return }
		}
		let currentPosition = mouseMover.currentMouseLocation()
		let waypoints = cursorPattern.strategy.points(from: currentPosition)
		for point in waypoints {
			_ = mouseMover.moveMouseTo(point)
		}
		_ = mouseMover.moveMouseTo(currentPosition)
		activationCount += 1
		lastActivation = now()
	}

	// MARK: - Private

	private func recordActivationStart() {
		let source = activationSource ?? .menuBar
		let event = ActivationEvent(startDate: now(), source: source)
		recentActivations.append(event)
		if recentActivations.count > Self.recentActivationsCapacity {
			recentActivations.removeFirst(recentActivations.count - Self.recentActivationsCapacity)
		}
	}

	private func recordActivationEnd() {
		guard let last = recentActivations.last, last.endDate == nil else { return }
		let closed = ActivationEvent(
			id: last.id,
			startDate: last.startDate,
			endDate: now(),
			source: last.source,
		)
		recentActivations[recentActivations.count - 1] = closed
	}

	/// - Returns: `false` when macOS refused the assertion.
	private func applyPowerPolicy() -> Bool {
		powerCheckTimer?.invalidate()
		powerCheckTimer = nil
		wasOnBattery = pauseOnBattery && powerSourceProvider?.isOnBatteryPower() == true
		if wasOnBattery {
			releaseAssertion()
		} else {
			guard createAssertion() else { return false }
		}
		if pauseOnBattery {
			schedulePowerCheckTimer()
		}
		return true
	}

	private func createAssertion() -> Bool {
		guard !holdsAssertion else { return true }
		holdsAssertion = sleepPreventer.createAssertion()
		if holdsAssertion {
			activationCount += 1
			lastActivation = now()
		}
		return holdsAssertion
	}

	private func releaseAssertion() {
		sleepPreventer.releaseAssertion()
		holdsAssertion = false
	}

	private func scheduleTimer() {
		timer?.invalidate()
		timer = timerScheduler.schedule(interval: interval, repeats: true) { [weak self] in
			self?.keepAwake()
		}
	}

	private func schedulePowerCheckTimer() {
		powerCheckTimer?.invalidate()
		powerCheckTimer = timerScheduler.schedule(interval: 30, repeats: true) { [weak self] in
			self?.checkPowerSource()
		}
	}

	private func checkPowerSource() {
		guard let powerSourceProvider else { return }
		let onBattery = powerSourceProvider.isOnBatteryPower()
		if onBattery, !wasOnBattery {
			releaseAssertion()
		} else if !onBattery, wasOnBattery {
			guard createAssertion() else {
				endSession()
				return
			}
		}
		wasOnBattery = onBattery
	}
}
