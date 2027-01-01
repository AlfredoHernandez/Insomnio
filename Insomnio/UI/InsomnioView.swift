//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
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
			Sidebar(selection: $selection, isActive: insomniac.isActive)
				.navigationSplitViewColumnWidth(min: 170, ideal: 190, max: 220)
		} detail: {
			VStack(alignment: .leading, spacing: 0) {
				AccessibilityPermissionBanner(checker: accessibilityPermissionChecker)
				content
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
			.navigationTitle(selection.title)
			.background { WindowBackdrop() }
			.toolbar {
				if selection != .dashboard {
					ToolbarItem(placement: .primaryAction) {
						toggleButton
					}
				}
			}
		}
		.tint(.abyssAccent)
		.frame(minWidth: 760, minHeight: 560)
	}

	private var toggleButton: some View {
		Button {
			insomniac.toggle(from: .mainWindow)
		} label: {
			Label(
				insomniac.isActive ? "button_stop" : "button_start",
				systemImage: insomniac.isActive ? "stop.fill" : "play.fill",
			)
		}
		.labelStyle(.titleAndIcon)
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
