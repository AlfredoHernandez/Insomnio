//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import AutoStopTesting
import CoreGraphics
import CursorPattern
import Foundation
@_spi(Testing) import Insomniac
import InsomniacTesting
import Testing
import TestSupport
import TimerSchedulerTesting

struct InsomniacTests {
	@Test
	func `Init does not message mouse mover upon creation`() {
		let (_, mover, _) = makeSUT()

		#expect(mover.receivedMessages == [])
	}

	@Test
	func `Init does not message sleep preventer upon creation`() {
		let (_, _, sleepPreventer) = makeSUT()

		#expect(sleepPreventer.receivedMessages == [])
	}

	@Test
	func `Init is not active`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.isActive == false)
	}

	@Test
	func `Init default interval is 30 seconds`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.interval == 30.0)
	}

	@Test
	func `Init default mode is moveCursor`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.mode == .moveCursor)
	}

	@Test
	func `Init activation count is zero`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.activationCount == 0)
	}

	@Test
	func `Init last activation is nil`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.lastActivation == nil)
	}

	// MARK: - Activation source

	@Test
	func `Init activation source is nil`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.activationSource == nil)
	}

	@Test
	func `Start assigns menu bar activation source by default`() {
		let (sut, _, _) = makeSUT()

		sut.start()

		#expect(sut.activationSource == .menuBar)
	}

	@Test
	func `Register activation source then start records that source`() {
		let (sut, _, _) = makeSUT()

		sut.registerActivationSource(.automation)
		sut.start()

		#expect(sut.activationSource == .automation)
	}

	@Test
	func `Toggle from source records activation source when turning on`() {
		let (sut, _, _) = makeSUT()

		sut.toggle(from: .globalShortcut)

		#expect(sut.activationSource == .globalShortcut)
	}

	@Test
	func `Stop clears activation source`() {
		let (sut, _, _) = makeSUT()
		sut.toggle(from: .mainWindow)

		sut.stop()

		#expect(sut.activationSource == nil)
	}

	// MARK: - Recent activations ring buffer

	@Test
	func `Init recent activations is empty`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.recentActivations.isEmpty)
	}

	@Test
	func `Start records an activation event with start date and source`() {
		let startDate = Date(timeIntervalSince1970: 1000)
		let (sut, _, _) = makeSUT(now: { startDate })

		sut.toggle(from: .mainWindow)

		#expect(sut.recentActivations.count == 1)
		#expect(sut.recentActivations.last?.startDate == startDate)
		#expect(sut.recentActivations.last?.source == .mainWindow)
		#expect(sut.recentActivations.last?.endDate == nil)
	}

	@Test
	func `Stop closes the last activation event with end date`() {
		var currentDate = Date(timeIntervalSince1970: 1000)
		let (sut, _, _) = makeSUT(now: { currentDate })

		sut.toggle(from: .menuBar)
		currentDate = Date(timeIntervalSince1970: 1300)
		sut.stop()

		#expect(sut.recentActivations.count == 1)
		#expect(sut.recentActivations.last?.endDate == Date(timeIntervalSince1970: 1300))
		#expect(sut.recentActivations.last?.duration == 300)
	}

	@Test
	func `Ring buffer caps recent activations to most recent 50 events`() {
		var secondsFromEpoch: TimeInterval = 0
		let (sut, _, _) = makeSUT(now: { Date(timeIntervalSince1970: secondsFromEpoch) })

		for _ in 0 ..< 60 {
			secondsFromEpoch += 1
			sut.start()
			secondsFromEpoch += 1
			sut.stop()
		}

		#expect(sut.recentActivations.count == 50)
		#expect(sut.recentActivations.first?.startDate == Date(timeIntervalSince1970: 21))
	}

	@Test
	func `Start sets isActive to true`() {
		let (sut, _, _) = makeSUT()

		sut.start()

		#expect(sut.isActive == true)
	}

	@Test
	func `Start creates assertion in preventSleep mode`() {
		let (sut, _, sleepPreventer) = makeSUT()
		sut.mode = .preventSleep

		sut.start()

		#expect(sleepPreventer.receivedMessages == [.createAssertion])
	}

	@Test
	func `Start increments activation count in preventSleep mode`() {
		let (sut, _, _) = makeSUT()
		sut.mode = .preventSleep

		sut.start()

		#expect(sut.activationCount == 1)
	}

	@Test
	func `Start sets last activation in preventSleep mode`() {
		let (sut, _, _) = makeSUT()
		sut.mode = .preventSleep

		sut.start()

		#expect(sut.lastActivation != nil)
	}

	@Test
	func `Start uses injected clock for lastActivation in preventSleep mode`() {
		let fixed = Date(timeIntervalSince1970: 1_700_000_000)
		let (sut, _, _) = makeSUT(now: { fixed })
		sut.mode = .preventSleep

		sut.start()

		#expect(sut.lastActivation == fixed)
	}

	@Test
	func `keepAwake uses injected clock for lastActivation`() {
		let fixed = Date(timeIntervalSince1970: 1_700_000_001)
		let (sut, _, _) = makeSUT(now: { fixed })

		sut.keepAwake()

		#expect(sut.lastActivation == fixed)
	}

	@Test
	func `Start does not start twice`() {
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, _) = makeSUT(timerScheduler: timerScheduler)

		sut.start()
		sut.start()

		#expect(sut.isActive == true)
		let scheduleCount = timerScheduler.receivedMessages.count(where: { if case .schedule = $0 { true } else { false } })
		#expect(scheduleCount == 1)
	}

	@Test
	func `Stop sets isActive to false`() {
		let (sut, _, _) = makeSUT()

		sut.start()
		sut.stop()

		#expect(sut.isActive == false)
	}

	@Test
	func `Stop in moveCursor mode does not message sleep preventer`() {
		let (sut, _, sleepPreventer) = makeSUT()

		sut.start()
		sut.stop()

		#expect(sleepPreventer.receivedMessages == [])
	}

	@Test
	func `Stop releases assertion in preventSleep mode`() {
		let (sut, _, sleepPreventer) = makeSUT()
		sut.mode = .preventSleep

		sut.start()
		sut.stop()

		#expect(sleepPreventer.receivedMessages == [.createAssertion, .releaseAssertion])
	}

	@Test
	func `Stop reports the ended session once`() {
		let (sut, _, _) = makeSUT()
		var endedSessions = 0
		sut.onSessionEnded = { endedSessions += 1 }
		sut.start()

		sut.stop()
		sut.stop()

		#expect(endedSessions == 1)
	}

	@Test
	func `Failed sleep assertion leaves the session inactive`() {
		let (sut, _, sleepPreventer) = makeSUT()
		sleepPreventer.stubbedCreateResult = false
		sut.mode = .preventSleep

		sut.start()

		#expect(sut.isActive == false)
		#expect(sut.recentActivations.isEmpty)
		#expect(sut.activationSource == nil)
	}

	@Test
	func `Pause on battery turned on during a session on battery releases the assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = true
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.mode = .preventSleep
		sut.start()

		sut.pauseOnBattery = true

		#expect(sleepPreventer.receivedMessages == [.createAssertion, .releaseAssertion])
	}

	@Test
	func `Pause on battery turned on during a session watches the power source`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider, timerScheduler: timerScheduler)
		sut.mode = .preventSleep
		sut.start()
		sut.pauseOnBattery = true

		powerSourceProvider.stubbedIsOnBattery = true
		timerScheduler.fire(at: 0)

		#expect(sleepPreventer.receivedMessages == [.createAssertion, .releaseAssertion])
	}

	@Test
	func `Pause on battery turned off during a paused session creates the assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = true
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider, timerScheduler: timerScheduler)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		sut.start()

		sut.pauseOnBattery = false

		#expect(sleepPreventer.receivedMessages == [.createAssertion])
		#expect(timerScheduler.receivedMessages.last == .invalidate)
	}

	@Test
	func `Assertion refused when pause on battery is turned off ends the session`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = true
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		sut.start()
		sleepPreventer.stubbedCreateResult = false

		sut.pauseOnBattery = false

		#expect(sut.isActive == false)
	}

	@Test
	func `Assertion refused when power returns ends the session`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = true
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider, timerScheduler: timerScheduler)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		sut.start()
		sleepPreventer.stubbedCreateResult = false

		powerSourceProvider.stubbedIsOnBattery = false
		timerScheduler.fire(at: 0)

		#expect(sut.isActive == false)
	}

	@Test
	func `Session ended by a refused assertion is not reported as ended by the person`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = true
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider, timerScheduler: timerScheduler)
		var reportedEnds = 0
		sut.onSessionEnded = { reportedEnds += 1 }
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		sut.start()
		sleepPreventer.stubbedCreateResult = false

		powerSourceProvider.stubbedIsOnBattery = false
		timerScheduler.fire(at: 0)

		#expect(sut.isActive == false)
		#expect(reportedEnds == 0)
	}

	@Test
	func `Pause on battery changed while plugged in does not count a new assertion`() {
		let (sut, _, _) = makeSUT(powerSourceProvider: PowerSourceProviderSpy())
		sut.mode = .preventSleep
		sut.start()

		sut.pauseOnBattery = true
		sut.pauseOnBattery = false

		#expect(sut.activationCount == 1)
	}

	@Test
	func `Start with a duration stops after it and keeps the auto-stop settings`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)

		sut.start(stoppingAfter: .twoHours)

		#expect(autoStopTimer.receivedMessages == [.start(AutoStopDuration.twoHours.seconds)])
		#expect(sut.autoStopEnabled == false)
		#expect(sut.autoStopDuration == .oneHour)
	}

	@Test
	func `Toggle starts when inactive`() {
		let (sut, _, _) = makeSUT()

		sut.toggle()

		#expect(sut.isActive == true)
	}

	@Test
	func `Toggle stops when active`() {
		let (sut, _, _) = makeSUT()

		sut.start()
		sut.toggle()

		#expect(sut.isActive == false)
	}

	@Test
	func `keepAwake moves cursor right then back to original`() {
		let (sut, mover, _) = makeSUT()
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.keepAwake()

		#expect(mover.receivedMessages == [
			.currentLocation,
			.moveTo(CGPoint(x: 70, y: 75)),
			.moveTo(CGPoint(x: 50, y: 75)),
		])
	}

	@Test
	func `keepAwake increments activation count`() {
		let (sut, _, _) = makeSUT()

		sut.keepAwake()
		sut.keepAwake()

		#expect(sut.activationCount == 2)
	}

	@Test
	func `keepAwake sets last activation`() {
		let (sut, _, _) = makeSUT()

		sut.keepAwake()

		#expect(sut.lastActivation != nil)
	}

	// MARK: - Idle Feature Tests

	@Test
	func `Init onlyWhenIdle defaults to false`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.onlyWhenIdle == false)
	}

	@Test
	func `keepAwake when onlyWhenIdle and user active does not move cursor`() {
		let idleTimeProvider = IdleTimeProviderSpy()
		let (sut, mover, _) = makeSUT(idleTimeProvider: idleTimeProvider)
		sut.onlyWhenIdle = true
		idleTimeProvider.stubbedIdleTime = 2.0

		sut.keepAwake()

		#expect(mover.receivedMessages == [])
	}

	@Test
	func `keepAwake when onlyWhenIdle and user idle moves cursor`() {
		let idleTimeProvider = IdleTimeProviderSpy()
		let (sut, mover, _) = makeSUT(idleTimeProvider: idleTimeProvider)
		sut.onlyWhenIdle = true
		idleTimeProvider.stubbedIdleTime = 10.0
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.keepAwake()

		#expect(mover.receivedMessages == [
			.currentLocation,
			.moveTo(CGPoint(x: 70, y: 75)),
			.moveTo(CGPoint(x: 50, y: 75)),
		])
	}

	@Test
	func `keepAwake when onlyWhenIdle disabled always moves`() {
		let idleTimeProvider = IdleTimeProviderSpy()
		let (sut, mover, _) = makeSUT(idleTimeProvider: idleTimeProvider)
		sut.onlyWhenIdle = false
		idleTimeProvider.stubbedIdleTime = 0
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.keepAwake()

		#expect(mover.receivedMessages == [
			.currentLocation,
			.moveTo(CGPoint(x: 70, y: 75)),
			.moveTo(CGPoint(x: 50, y: 75)),
		])
	}

	@Test
	func `keepAwake when onlyWhenIdle and user active does not increment count`() {
		let idleTimeProvider = IdleTimeProviderSpy()
		let (sut, _, _) = makeSUT(idleTimeProvider: idleTimeProvider)
		sut.onlyWhenIdle = true
		idleTimeProvider.stubbedIdleTime = 2.0

		sut.keepAwake()

		#expect(sut.activationCount == 0)
	}

	// MARK: - Battery Feature Tests

	@Test
	func `Init pauseOnBattery defaults to false`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.pauseOnBattery == false)
	}

	@Test
	func `keepAwake when pauseOnBattery and on battery does not move cursor`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let (sut, mover, _) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = true

		sut.keepAwake()

		#expect(mover.receivedMessages == [])
	}

	@Test
	func `keepAwake when pauseOnBattery and on AC moves cursor`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let (sut, mover, _) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = false
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.keepAwake()

		#expect(mover.receivedMessages == [
			.currentLocation,
			.moveTo(CGPoint(x: 70, y: 75)),
			.moveTo(CGPoint(x: 50, y: 75)),
		])
	}

	@Test
	func `keepAwake when pauseOnBattery disabled always moves`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let (sut, mover, _) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.pauseOnBattery = false
		powerSourceProvider.stubbedIsOnBattery = true
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.keepAwake()

		#expect(mover.receivedMessages == [
			.currentLocation,
			.moveTo(CGPoint(x: 70, y: 75)),
			.moveTo(CGPoint(x: 50, y: 75)),
		])
	}

	@Test
	func `Start preventSleep with pauseOnBattery and on battery does not create assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = true

		sut.start()

		#expect(!sleepPreventer.receivedMessages.contains(.createAssertion))
	}

	@Test
	func `Start preventSleep with pauseOnBattery and on AC creates assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let (sut, _, sleepPreventer) = makeSUT(powerSourceProvider: powerSourceProvider)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = false

		sut.start()

		#expect(sleepPreventer.receivedMessages == [.createAssertion])
	}

	@Test
	func `Start on battery then first power check tick on battery does not release assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(
			powerSourceProvider: powerSourceProvider,
			timerScheduler: timerScheduler,
		)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = true

		sut.start()
		timerScheduler.fire(at: 0)

		#expect(sleepPreventer.receivedMessages == [])
	}

	@Test
	func `Power check tick after plugging in creates assertion and increments count`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(
			powerSourceProvider: powerSourceProvider,
			timerScheduler: timerScheduler,
		)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = true
		sut.start()

		powerSourceProvider.stubbedIsOnBattery = false
		timerScheduler.fire(at: 0)

		#expect(sleepPreventer.receivedMessages == [.createAssertion])
		#expect(sut.activationCount == 1)
		#expect(sut.lastActivation != nil)
	}

	@Test
	func `Power check tick after unplugging releases assertion`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, sleepPreventer) = makeSUT(
			powerSourceProvider: powerSourceProvider,
			timerScheduler: timerScheduler,
		)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = false
		sut.start()

		powerSourceProvider.stubbedIsOnBattery = true
		timerScheduler.fire(at: 0)

		#expect(sleepPreventer.receivedMessages == [.createAssertion, .releaseAssertion])
	}

	@Test
	func `Power check tick uses injected clock for lastActivation when plugging in`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		let timerScheduler = TimerSchedulerSpy()
		let pluggedInDate = Date(timeIntervalSince1970: 1_700_000_500)
		var currentDate = Date(timeIntervalSince1970: 1_700_000_000)
		let (sut, _, _) = makeSUT(
			powerSourceProvider: powerSourceProvider,
			timerScheduler: timerScheduler,
			now: { currentDate },
		)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true
		powerSourceProvider.stubbedIsOnBattery = true
		sut.start()

		currentDate = pluggedInDate
		powerSourceProvider.stubbedIsOnBattery = false
		timerScheduler.fire(at: 0)

		#expect(sut.lastActivation == pluggedInDate)
	}

	// MARK: - Cursor Pattern Tests

	@Test
	func `Init default cursor pattern is nudge`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.cursorPattern == .nudge)
	}

	@Test
	func `keepAwake with circle pattern moves cursor through circle points then back`() {
		let (sut, mover, _) = makeSUT()
		mover.stubbedLocation = CGPoint(x: 100, y: 100)
		sut.cursorPattern = .circle

		sut.keepAwake()

		let messages = mover.receivedMessages
		#expect(messages.first == .currentLocation)
		#expect(messages.last == .moveTo(CGPoint(x: 100, y: 100)))
		#expect(messages.count == 10)
	}

	@Test
	func `keepAwake with zigzag pattern moves cursor through zigzag points then back`() {
		let (sut, mover, _) = makeSUT()
		mover.stubbedLocation = CGPoint(x: 50, y: 50)
		sut.cursorPattern = .zigzag

		sut.keepAwake()

		let messages = mover.receivedMessages
		#expect(messages.first == .currentLocation)
		#expect(messages.last == .moveTo(CGPoint(x: 50, y: 50)))
		#expect(messages.count == 6)
	}

	// MARK: - Auto-Stop Tests

	@Test
	func `Init autoStopEnabled defaults to false`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.autoStopEnabled == false)
	}

	@Test
	func `Init autoStopDuration defaults to one hour`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.autoStopDuration == .oneHour)
	}

	@Test
	func `Start with autoStop enabled starts auto-stop timer`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = true
		sut.autoStopDuration = .twoHours

		sut.start()

		#expect(autoStopTimer.receivedMessages == [.start(7200)])
	}

	@Test
	func `Start with autoStop disabled does not start auto-stop timer`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = false

		sut.start()

		#expect(autoStopTimer.receivedMessages == [])
	}

	@Test
	func `Stop cancels auto-stop timer`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = true

		sut.start()
		sut.stop()

		#expect(autoStopTimer.receivedMessages == [.start(3600), .cancel])
	}

	@Test
	func `Auto-stop timer expiration stops insomniac`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = true

		sut.start()
		#expect(sut.isActive == true)

		autoStopTimer.simulateExpiration()

		#expect(sut.isActive == false)
	}

	@Test
	func `autoStopRemainingTime delegates to timer`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = true

		sut.start()

		#expect(sut.autoStopRemainingTime == autoStopTimer.remainingTime)
	}

	@Test
	func `autoStopIsRunning delegates to timer`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, _, _) = makeSUT(autoStopTimer: autoStopTimer)
		sut.autoStopEnabled = true

		sut.start()

		#expect(sut.autoStopIsRunning == autoStopTimer.isRunning)
	}

	@Test
	func `autoStopRemainingTime returns zero when no timer`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.autoStopRemainingTime == 0)
	}

	@Test
	func `autoStopIsRunning returns false when no timer`() {
		let (sut, _, _) = makeSUT()

		#expect(sut.autoStopIsRunning == false)
	}

	// MARK: - Timer Scheduler Tests

	@Test
	func `Start in moveCursor mode schedules timer with configured interval`() {
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, _) = makeSUT(timerScheduler: timerScheduler)
		sut.interval = 45

		sut.start()

		#expect(timerScheduler.receivedMessages == [.schedule(interval: 45)])
	}

	@Test
	func `Start in moveCursor mode timer fire calls keepAwake`() {
		let timerScheduler = TimerSchedulerSpy()
		let (sut, mover, _) = makeSUT(timerScheduler: timerScheduler)
		mover.stubbedLocation = CGPoint(x: 50, y: 75)

		sut.start()
		timerScheduler.fire(at: 0)

		#expect(mover.receivedMessages.contains(.currentLocation))
	}

	@Test
	func `Stop invalidates scheduled timer`() {
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, _) = makeSUT(timerScheduler: timerScheduler)

		sut.start()
		sut.stop()

		#expect(timerScheduler.receivedMessages.contains(.invalidate))
	}

	@Test
	func `Start in preventSleep with pauseOnBattery schedules power check timer`() {
		let powerSourceProvider = PowerSourceProviderSpy()
		powerSourceProvider.stubbedIsOnBattery = false
		let timerScheduler = TimerSchedulerSpy()
		let (sut, _, _) = makeSUT(powerSourceProvider: powerSourceProvider, timerScheduler: timerScheduler)
		sut.mode = .preventSleep
		sut.pauseOnBattery = true

		sut.start()

		#expect(timerScheduler.receivedMessages == [.schedule(interval: 30)])
	}

	// MARK: - Memory Leak Tracking

	@Test
	func `makeSUT does not leak after start and stop`() {
		assertNoLeaks {
			let (sut, mover, sleepPreventer) = makeSUT()
			sut.start()
			sut.stop()
			return [sut, mover, sleepPreventer]
		}
	}

	// MARK: - Helpers

	private func makeSUT(
		idleTimeProvider: IdleTimeProviderSpy? = nil,
		powerSourceProvider: PowerSourceProviderSpy? = nil,
		autoStopTimer: AutoStopTimerSpy? = nil,
		timerScheduler: TimerSchedulerSpy? = nil,
		now: @escaping () -> Date = { Date() },
	) -> (sut: Insomniac, mover: MouseMoverSpy, sleepPreventer: SleepPreventerSpy) {
		let mover = MouseMoverSpy()
		let sleepPreventer = SleepPreventerSpy()
		let sut = Insomniac(
			mouseMover: mover,
			sleepPreventer: sleepPreventer,
			idleTimeProvider: idleTimeProvider,
			powerSourceProvider: powerSourceProvider,
			autoStopTimer: autoStopTimer,
			timerScheduler: timerScheduler ?? TimerSchedulerSpy(),
			now: now,
		)
		return (sut, mover, sleepPreventer)
	}
}
