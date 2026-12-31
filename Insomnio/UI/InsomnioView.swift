//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. All rights reserved.
//

import AccessibilityPermission
import AppRules
import AutoUpdate
import Insomniac
import LaunchAtLogin
import Schedule
import SwiftUI

struct InsomnioView: View {
	@Bindable var insomniac: Insomniac
	let scheduleEvaluator: any ScheduleEvaluator
	let appRulesEvaluator: any AppRulesEvaluator
	let launchAtLoginManager: any LaunchAtLoginManager
	let accessibilityPermissionChecker: any AccessibilityPermissionChecker
	let updateController: any UpdateController
	let availableApps: () -> [AppInfo]
	@State private var selection: SettingsDestination = .dashboard

	var body: some View {
		NavigationSplitView {
			List(SettingsDestination.allCases, id: \.self, selection: $selection) { destination in
				Label(destination.title, systemImage: destination.systemImage)
					.padding(.vertical, 4)
			}
			.scrollContentBackground(.hidden)
			.navigationSplitViewColumnWidth(min: 170, ideal: 190, max: 220)
			.toolbar(removing: .sidebarToggle)
		} detail: {
			VStack(alignment: .leading, spacing: 0) {
				AccessibilityPermissionBanner(checker: accessibilityPermissionChecker)
				content
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
			.navigationTitle(selection.title)
			.background { WindowBackdrop() }
		}
		.tint(.abyssAccent)
		.frame(minWidth: 760, minHeight: 560)
	}

	@ViewBuilder
	private var content: some View {
		switch selection {
		case .dashboard:
			DashboardSettingsView(
				insomniac: insomniac,
				scheduleEvaluator: scheduleEvaluator,
				appRulesEvaluator: appRulesEvaluator,
				selection: $selection,
			)

		case .keepAwake:
			KeepAwakeSettingsView(insomniac: insomniac)

		case .automation:
			AutomationSettingsView(
				insomniac: insomniac,
				scheduleEvaluator: scheduleEvaluator,
				appRulesEvaluator: appRulesEvaluator,
				availableApps: availableApps,
			)

		case .general:
			GeneralSettingsView(
				insomniac: insomniac,
				launchAtLoginManager: launchAtLoginManager,
				updateController: updateController,
			)
		}
	}
}

#if DEBUG
#Preview {
	InsomnioView(
		insomniac: Insomniac(mouseMover: MouseMoverPreviewStub(), sleepPreventer: SleepPreventerPreviewStub(), timerScheduler: TimerSchedulerPreviewStub()),
		scheduleEvaluator: ScheduleEvaluatorPreviewStub(),
		appRulesEvaluator: AppRulesEvaluatorPreviewStub(),
		launchAtLoginManager: LaunchAtLoginManagerPreviewStub(),
		accessibilityPermissionChecker: AccessibilityPermissionCheckerPreviewStub(),
		updateController: UpdateControllerPreviewStub(),
		availableApps: { [] },
	)
}
#endif
