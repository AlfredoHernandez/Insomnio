//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRules
import Foundation
import Insomniac
import OSLog
import Schedule
import TimerScheduler

public final class AutomationCoordinator: AutomationCoordinating {
	private let scheduleEvaluator: any ScheduleRuleEvaluating
	private let appRulesEvaluator: any AppRulesEvaluating
	private let insomniac: Insomniac
	private let timerScheduler: any TimerScheduler
	private var timer: TimerCancellable?
	private var policy = AutomationPolicy()
	private var isStoppingSession = false
	private let logger = Logger(subsystem: "io.alfredohdz.Insomnio", category: "AutomationCoordinator")

	public init(
		scheduleEvaluator: any ScheduleRuleEvaluating,
		appRulesEvaluator: any AppRulesEvaluating,
		insomniac: Insomniac,
		timerScheduler: any TimerScheduler,
	) {
		self.scheduleEvaluator = scheduleEvaluator
		self.appRulesEvaluator = appRulesEvaluator
		self.insomniac = insomniac
		self.timerScheduler = timerScheduler
		insomniac.onSessionEnded = { [weak self] in self?.sessionEnded() }
	}

	public func startMonitoring() {
		timer?.invalidate()
		timer = timerScheduler.schedule(interval: 60, repeats: true) { [weak self] in
			self?.evaluate()
		}
		evaluate()
	}

	public func stopMonitoring() {
		timer?.invalidate()
		timer = nil
	}

	private func sessionEnded() {
		guard !isStoppingSession, rulesWantSession() else { return }
		policy.sessionEndedByUserOrAutoStop()
	}

	private func rulesWantSession() -> Bool {
		scheduleEvaluator.shouldBeActive() || appRulesEvaluator.shouldBeActive()
	}

	/// - Important: exposed via SPI for testing; not part of the public API.
	/// Called by the internal monitoring timer on each tick.
	@_spi(Testing)
	public func evaluate() {
		let action = policy.decide(
			rulesWantSession: rulesWantSession(),
			isActive: insomniac.isActive,
			startedByAutomation: insomniac.activationSource == .automation,
		)
		switch action {
		case .none:
			break

		case .start:
			logger.info("Automation activating Insomniac")
			insomniac.registerActivationSource(.automation)
			insomniac.start()

		case .stop:
			logger.info("Automation deactivating Insomniac")
			isStoppingSession = true
			insomniac.stop()
			isStoppingSession = false
		}
	}
}
