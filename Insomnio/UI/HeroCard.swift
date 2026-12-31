//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. All rights reserved.
//

import Insomniac
import SwiftUI

/// What the app is doing now, and the button that changes it.
struct HeroCard: View {
	@Bindable var insomniac: Insomniac

	var body: some View {
		VStack(spacing: 10) {
			StateOrb(isActive: insomniac.isActive, size: 60)

			VStack(spacing: 4) {
				Text(insomniac.isActive ? "hero_status_active" : "hero_status_idle")
					.font(.system(size: 26, weight: .semibold, design: .rounded))

				Text(insomniac.isActive ? "hero_subtitle_active" : "hero_subtitle_idle")
					.font(.callout)
					.foregroundStyle(.abyssSecondary)
			}

			if insomniac.isActive, let source = insomniac.activationSource {
				ActivationSourcePill(source: source)
			}

			if insomniac.autoStopIsRunning {
				Label("hero_autostop_remaining \(insomniac.autoStopRemainingTime.formattedCountdown)", systemImage: "timer")
					.font(.system(size: 14, weight: .medium, design: .rounded))
					.monospacedDigit()
			}

			Button {
				insomniac.toggle(from: .mainWindow)
			} label: {
				Text(insomniac.isActive ? "button_stop" : "button_start")
					.frame(minWidth: 140)
			}
			.controlSize(.large)
			.primaryButton()

			if insomniac.activationCount > 0 {
				footerStats
			}
		}
		.multilineTextAlignment(.center)
		.frame(maxWidth: .infinity)
		.card(padding: 18, corner: Corner.large)
	}

	private var footerStats: some View {
		HStack(spacing: 6) {
			Text("feedback_count \(insomniac.activationCount)")

			if let lastActivation = insomniac.lastActivation {
				Text(verbatim: "·")
				Text("feedback_last \(lastActivation.formatted(date: .omitted, time: .standard))")
			}
		}
		.monospacedDigit()
		.font(.caption)
		.foregroundStyle(.abyssSecondary)
	}
}

#if DEBUG
#Preview("Active") {
	let insomniac = Insomniac(
		mouseMover: MouseMoverPreviewStub(),
		sleepPreventer: SleepPreventerPreviewStub(),
		timerScheduler: TimerSchedulerPreviewStub(),
	)
	insomniac.toggle(from: .mainWindow)
	return HeroCard(insomniac: insomniac)
		.padding()
		.frame(width: 640)
}

#Preview("Idle") {
	HeroCard(insomniac: Insomniac(
		mouseMover: MouseMoverPreviewStub(),
		sleepPreventer: SleepPreventerPreviewStub(),
		timerScheduler: TimerSchedulerPreviewStub(),
	))
	.padding()
	.frame(width: 640)
}
#endif
