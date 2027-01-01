//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Insomniac
import SwiftUI

struct MenuBarView: View {
	@Bindable var insomniac: Insomniac
	var activateApp: () -> Void = {}
	var quitApp: () -> Void = {}
	@Environment(\.openWindow) private var openWindow

	private var modeLabel: LocalizedStringKey {
		insomniac.mode == .moveCursor ? "mode_move_cursor" : "mode_prevent_sleep"
	}

	var body: some View {
		VStack(spacing: 14) {
			HStack(spacing: 12) {
				StateOrb(isActive: insomniac.isActive, size: 40)

				VStack(alignment: .leading, spacing: 2) {
					Text(insomniac.isActive ? "status_active" : "status_inactive")
						.font(.system(size: 17, weight: .semibold, design: .rounded))
					Text(modeLabel)
						.font(.caption)
						.foregroundStyle(.abyssSecondary)
				}

				Spacer()
			}

			if insomniac.autoStopIsRunning {
				Text("autostop_remaining \(insomniac.autoStopRemainingTime.formattedCountdown)")
					.font(.caption)
					.foregroundStyle(.abyssSecondary)
					.monospacedDigit()
					.frame(maxWidth: .infinity, alignment: .leading)
			}

			if insomniac.isActive, let source = insomniac.activationSource {
				ActivationSourcePill(source: source)
					.frame(maxWidth: .infinity, alignment: .leading)
			}

			Button {
				insomniac.toggle(from: .menuBar)
			} label: {
				Text(insomniac.isActive ? "button_stop" : "button_start")
					.frame(maxWidth: .infinity)
			}
			.controlSize(.large)
			.keyboardShortcut("s")
			.primaryButton()

			Divider()

			HStack {
				Button("menu_open_insomnio") {
					openWindow(id: "main")
					activateApp()
				}
				.keyboardShortcut(",")

				Spacer()

				Button("quit_button") {
					quitApp()
				}
				.keyboardShortcut("q")
			}
			.buttonStyle(.plain)
			.font(.caption)
			.foregroundStyle(.abyssSecondary)
		}
		.padding(16)
		.frame(width: 260)
		.abyssRoot()
	}
}

#if DEBUG
#Preview {
	MenuBarView(insomniac: Insomniac(
		mouseMover: MouseMoverPreviewStub(),
		sleepPreventer: SleepPreventerPreviewStub(),
		timerScheduler: TimerSchedulerPreviewStub(),
	))
}
#endif
