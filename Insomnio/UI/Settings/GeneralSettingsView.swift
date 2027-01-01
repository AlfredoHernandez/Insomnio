//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoUpdate
import Insomniac
import LaunchAtLogin
import SwiftUI

struct GeneralSettingsView: View {
	@Bindable var insomniac: Insomniac
	let launchAtLoginManager: any LaunchAtLoginManager
	let updateController: any UpdateController

	@State private var automaticallyChecksForUpdates: Bool

	init(
		insomniac: Insomniac,
		launchAtLoginManager: any LaunchAtLoginManager,
		updateController: any UpdateController,
	) {
		self.insomniac = insomniac
		self.launchAtLoginManager = launchAtLoginManager
		self.updateController = updateController
		_automaticallyChecksForUpdates = State(initialValue: updateController.automaticallyChecksForUpdates)
	}

	private var appVersion: String {
		Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 14) {
				OptionsSection(
					onlyWhenIdle: $insomniac.onlyWhenIdle,
					pauseOnBattery: $insomniac.pauseOnBattery,
					isPreventSleepMode: insomniac.mode == .preventSleep,
					launchAtLoginManager: launchAtLoginManager,
				)

				updatesSection

				HStack {
					Text("version_label \(appVersion)")

					Spacer()

					Text("shortcut_hint")
				}
				.font(.caption)
				.foregroundStyle(.abyssSecondary)
			}
			.page()
		}
	}

	private var updatesSection: some View {
		VStack(alignment: .leading, spacing: 12) {
			SectionTitle("settings_updates_title", systemImage: "arrow.down.circle")

			SwitchRow(title: "settings_updates_automatic", isOn: $automaticallyChecksForUpdates)
				.onChange(of: automaticallyChecksForUpdates) { _, newValue in
					updateController.automaticallyChecksForUpdates = newValue
				}

			Button("settings_updates_check_now") {
				updateController.checkForUpdates()
			}
			.secondaryButton()
			.disabled(!updateController.canCheckForUpdates)
		}
		.card()
	}
}

#if DEBUG
#Preview {
	GeneralSettingsView(
		insomniac: Insomniac(
			mouseMover: MouseMoverPreviewStub(),
			sleepPreventer: SleepPreventerPreviewStub(),
			timerScheduler: TimerSchedulerPreviewStub(),
		),
		launchAtLoginManager: LaunchAtLoginManagerPreviewStub(),
		updateController: UpdateControllerPreviewStub(),
	)
	.frame(width: 700, height: 520)
}
#endif
