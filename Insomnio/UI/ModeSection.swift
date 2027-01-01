//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Insomniac
import SwiftUI

struct ModeSection: View {
	@Binding var mode: Insomniac.Mode
	let isDisabled: Bool

	private var modeDescription: LocalizedStringKey {
		switch mode {
		case .moveCursor:
			"mode_move_cursor_desc"

		case .preventSleep:
			"mode_prevent_sleep_desc"
		}
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			Picker(selection: $mode) {
				Text("mode_move_cursor").tag(Insomniac.Mode.moveCursor)
				Text("mode_prevent_sleep").tag(Insomniac.Mode.preventSleep)
			} label: {
				EmptyView()
			}
			.pickerStyle(.segmented)
			.disabled(isDisabled)

			Text(modeDescription)
				.font(.callout)
				.foregroundStyle(.abyssSecondary)
				.fixedSize(horizontal: false, vertical: true)
		}
		.card()
	}
}

#Preview {
	@Previewable @State var mode: Insomniac.Mode = .moveCursor
	ModeSection(mode: $mode, isDisabled: false)
		.padding()
		.frame(width: 420)
}
