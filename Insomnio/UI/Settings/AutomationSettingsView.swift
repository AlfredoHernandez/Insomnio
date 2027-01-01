//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRules
import Insomniac
import Schedule
import SwiftUI

struct AutomationSettingsView: View {
	@Bindable var insomniac: Insomniac
	let scheduleEvaluator: any ScheduleEvaluator
	let appRulesEvaluator: any AppRulesEvaluator
	let availableApps: () -> [AppInfo]

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 14) {
				AutoStopSection(
					autoStopEnabled: $insomniac.autoStopEnabled,
					autoStopDuration: $insomniac.autoStopDuration,
					isRunning: insomniac.autoStopIsRunning,
					remainingTime: insomniac.autoStopRemainingTime,
				)

				ScheduleSection(scheduleEvaluator: scheduleEvaluator)

				AppRulesSection(appRulesEvaluator: appRulesEvaluator, availableApps: availableApps)
			}
			.page()
		}
	}
}

#if DEBUG
#Preview {
	AutomationSettingsView(
		insomniac: Insomniac(
			mouseMover: MouseMoverPreviewStub(),
			sleepPreventer: SleepPreventerPreviewStub(),
			timerScheduler: TimerSchedulerPreviewStub(),
		),
		scheduleEvaluator: ScheduleEvaluatorPreviewStub(),
		appRulesEvaluator: AppRulesEvaluatorPreviewStub(),
		availableApps: { [] },
	)
	.frame(width: 700, height: 520)
}
#endif
