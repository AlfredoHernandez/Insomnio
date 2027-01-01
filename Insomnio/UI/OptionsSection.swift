//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import LaunchAtLogin
import SwiftUI

struct OptionsSection: View {
	@Binding var onlyWhenIdle: Bool
	@Binding var pauseOnBattery: Bool
	let isPreventSleepMode: Bool
	let launchAtLoginManager: any LaunchAtLoginManager
	@State private var launchAtLoginError: String?

	var body: some View {
		VStack(alignment: .leading, spacing: 12) {
			SwitchRow(title: "only_when_idle_label", detail: "only_when_idle_desc", isOn: $onlyWhenIdle)
				.disabled(isPreventSleepMode)

			Divider()

			SwitchRow(title: "pause_on_battery_label", detail: "pause_on_battery_desc", isOn: $pauseOnBattery)

			Divider()

			SwitchRow(title: "launch_at_login_label", isOn: Binding(
				get: { launchAtLoginManager.isEnabled },
				set: { newValue in
					do {
						try newValue
							? launchAtLoginManager.enable()
							: launchAtLoginManager.disable()
					} catch {
						launchAtLoginError = error.localizedDescription
					}
				},
			))
		}
		.card()
		.alert(
			"launch_at_login_error_title",
			isPresented: Binding(
				get: { launchAtLoginError != nil },
				set: {
					if !$0 {
						launchAtLoginError = nil
					}
				},
			),
			presenting: launchAtLoginError,
		) { _ in
			Button("ok") { launchAtLoginError = nil }
		} message: { message in
			Text(message)
		}
	}
}

#if DEBUG
#Preview {
	@Previewable @State var idle = true
	@Previewable @State var battery = false
	OptionsSection(
		onlyWhenIdle: $idle,
		pauseOnBattery: $battery,
		isPreventSleepMode: false,
		launchAtLoginManager: LaunchAtLoginManagerPreviewStub(),
	)
	.padding()
	.frame(width: 420)
}
#endif
