//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import SwiftUI

struct AutoStopSection: View {
	@Binding var autoStopEnabled: Bool
	@Binding var autoStopDuration: AutoStopDuration
	let isRunning: Bool
	let remainingTime: TimeInterval

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			SwitchRow(title: "autostop_title", detail: "autostop_desc", isOn: $autoStopEnabled)

			if autoStopEnabled {
				Picker("autostop_duration_label", selection: $autoStopDuration) {
					Text("autostop_30min").tag(AutoStopDuration.thirtyMinutes)
					Text("autostop_1hour").tag(AutoStopDuration.oneHour)
					Text("autostop_2hours").tag(AutoStopDuration.twoHours)
					Text("autostop_4hours").tag(AutoStopDuration.fourHours)
				}
				.pickerStyle(.segmented)
				.labelsHidden()

				if isRunning {
					Text("autostop_remaining \(remainingTime.formattedCountdown)")
						.font(.callout)
						.foregroundStyle(.abyssSecondary)
						.monospacedDigit()
				}
			}
		}
		.card()
	}
}

#if DEBUG
#Preview {
	@Previewable @State var enabled = true
	@Previewable @State var duration = AutoStopDuration.oneHour
	AutoStopSection(
		autoStopEnabled: $enabled,
		autoStopDuration: $duration,
		isRunning: true,
		remainingTime: 3542,
	)
	.padding()
	.frame(width: 420)
}
#endif
