//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRulesTesting
import AutoStop
import AutoStopTesting
@_spi(Testing) import Automation
import Insomniac
import InsomniacTesting
import ScheduleTesting
import Testing
import TestSupport
import TimerSchedulerTesting

struct AutomationCoordinatorTests {
	@Test
	func `Evaluate with no automation does not start`() {
		let (sut, _, _, insomniac, _) = makeSUT()

		sut.evaluate()

		#expect(insomniac.isActive == false)
	}

	@Test
	func `Evaluate with schedule active starts insomniac`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true

		sut.evaluate()

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Evaluate with app rule active starts insomniac`() {
		let (sut, _, appRules, insomniac, _) = makeSUT()
		appRules.stubbedShouldBeActive = true

		sut.evaluate()

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Evaluate with automation becoming inactive stops insomniac`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		#expect(insomniac.isActive == true)

		schedule.stubbedShouldBeActive = false
		sut.evaluate()

		#expect(insomniac.isActive == false)
	}

	@Test
	func `Evaluate does not undo a manual stop during an active rule`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		#expect(insomniac.isActive == true)

		insomniac.stop()

		sut.evaluate()
		#expect(insomniac.isActive == false)
	}

	@Test
	func `Auto-stop during an active rule does not start a new session`() {
		let autoStopTimer = AutoStopTimerSpy()
		let (sut, schedule, _, insomniac, _) = makeSUT(autoStopTimer: autoStopTimer)
		insomniac.autoStopEnabled = true
		schedule.stubbedShouldBeActive = true
		sut.evaluate()

		autoStopTimer.simulateExpiration()
		sut.evaluate()

		#expect(insomniac.isActive == false)
	}

	@Test
	func `Stop before a rule begins does not skip that rule`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		sut.evaluate()
		insomniac.toggle(from: .menuBar)
		insomniac.toggle(from: .menuBar)

		schedule.stubbedShouldBeActive = true
		sut.evaluate()

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Rule ending does not stop a session started by hand`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		insomniac.toggle(from: .mainWindow)
		schedule.stubbedShouldBeActive = true
		sut.evaluate()

		schedule.stubbedShouldBeActive = false
		sut.evaluate()

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .mainWindow)
	}

	@Test
	func `Session started by hand during a paused rule outlives the rule`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		insomniac.toggle(from: .menuBar)
		insomniac.toggle(from: .menuBar)

		schedule.stubbedShouldBeActive = false
		sut.evaluate()

		#expect(insomniac.isActive == true)
	}

	@Test
	func `Toggle off by the user is not undone during an active rule`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		#expect(insomniac.isActive == true)

		insomniac.toggle(from: .menuBar)
		#expect(insomniac.isActive == false)

		sut.evaluate()
		#expect(insomniac.isActive == false)
	}

	@Test
	func `Automation starts again at the next rule after a manual stop`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		insomniac.stop()

		schedule.stubbedShouldBeActive = false
		sut.evaluate()

		schedule.stubbedShouldBeActive = true
		sut.evaluate()
		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Evaluate with both active starts insomniac once`() {
		let (sut, schedule, appRules, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true
		appRules.stubbedShouldBeActive = true

		sut.evaluate()

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Evaluate does not restart already active insomniac`() {
		let (sut, schedule, _, insomniac, _) = makeSUT()
		schedule.stubbedShouldBeActive = true

		sut.evaluate()
		let firstActivation = insomniac.activationCount

		sut.evaluate()

		#expect(insomniac.activationCount == firstActivation)
	}

	// MARK: - Timer Scheduler Tests

	@Test
	func `Start monitoring schedules timer every 60 seconds`() {
		let (sut, _, _, _, timerScheduler) = makeSUT()

		sut.startMonitoring()

		#expect(timerScheduler.receivedMessages == [.schedule(interval: 60)])
	}

	@Test
	func `Start monitoring timer fire calls evaluate`() {
		let (sut, schedule, _, insomniac, timerScheduler) = makeSUT()

		sut.startMonitoring()
		#expect(insomniac.isActive == false)

		schedule.stubbedShouldBeActive = true
		timerScheduler.fire(at: 0)

		#expect(insomniac.isActive == true)
		#expect(insomniac.activationSource == .automation)
	}

	@Test
	func `Stop monitoring invalidates timer`() {
		let (sut, _, _, _, timerScheduler) = makeSUT()

		sut.startMonitoring()
		sut.stopMonitoring()

		#expect(timerScheduler.receivedMessages.contains(.invalidate))
	}

	// MARK: - Memory Leak Tracking

	@Test
	func `makeSUT does not leak after evaluate cycle`() {
		assertNoLeaks {
			let (sut, schedule, appRules, insomniac, timerScheduler) = makeSUT()
			schedule.stubbedShouldBeActive = true
			sut.evaluate()
			sut.startMonitoring()
			sut.stopMonitoring()
			return [sut, schedule, appRules, insomniac, timerScheduler]
		}
	}

	// MARK: - Helpers

	private func makeSUT(autoStopTimer: AutoStopTimerSpy? = nil) -> (
		sut: AutomationCoordinator,
		schedule: ScheduleEvaluatorSpy,
		appRules: AppRulesEvaluatorSpy,
		insomniac: Insomniac,
		timerScheduler: TimerSchedulerSpy,
	) {
		let schedule = ScheduleEvaluatorSpy()
		let appRules = AppRulesEvaluatorSpy()
		let insomniac = Insomniac(
			mouseMover: MouseMoverSpy(),
			sleepPreventer: SleepPreventerSpy(),
			autoStopTimer: autoStopTimer,
			timerScheduler: TimerSchedulerSpy(),
		)
		let timerScheduler = TimerSchedulerSpy()
		let sut = AutomationCoordinator(
			scheduleEvaluator: schedule,
			appRulesEvaluator: appRules,
			insomniac: insomniac,
			timerScheduler: timerScheduler,
		)
		return (sut, schedule, appRules, insomniac, timerScheduler)
	}
}
