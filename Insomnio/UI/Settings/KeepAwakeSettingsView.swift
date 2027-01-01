//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Insomniac
import SwiftUI

struct KeepAwakeSettingsView: View {
	@Bindable var insomniac: Insomniac

	@Environment(\.accessibilityReduceMotion) private var reduceMotion

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 14) {
				if insomniac.isActive {
					Label("keep_awake_locked_hint", systemImage: "lock.fill")
						.font(.callout)
						.foregroundStyle(.abyssSecondary)
				}

				ModeSection(mode: $insomniac.mode, isDisabled: insomniac.isActive)

				if insomniac.mode == .moveCursor {
					IntervalSection(interval: $insomniac.interval, isDisabled: insomniac.isActive)

					CursorPatternSection(
						cursorPattern: $insomniac.cursorPattern,
						isDisabled: insomniac.isActive,
					)
				}
			}
			.page()
		}
		.animation(reduceMotion ? nil : .default, value: insomniac.mode)
	}
}

#if DEBUG
#Preview {
	KeepAwakeSettingsView(
		insomniac: Insomniac(
			mouseMover: MouseMoverPreviewStub(),
			sleepPreventer: SleepPreventerPreviewStub(),
			timerScheduler: TimerSchedulerPreviewStub(),
		),
	)
	.frame(width: 700, height: 520)
}
#endif
