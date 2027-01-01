//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import SwiftUI

struct Sidebar: View {
	@Binding var selection: SettingsDestination
	let isActive: Bool

	var body: some View {
		List(selection: listSelection) {
			ForEach(SettingsDestination.allCases, id: \.self) { destination in
				Label {
					Text(destination.title)
				} icon: {
					Image(systemName: destination.systemImage)
						.foregroundStyle(selection == destination ? AnyShapeStyle(.white) : AnyShapeStyle(.abyssAccent))
				}
			}
		}
		.listStyle(.sidebar)
		.safeAreaInset(edge: .bottom, alignment: .leading) {
			HStack(spacing: 8) {
				StateOrb(isActive: isActive, size: 24)
				Text(isActive ? "status_active" : "status_inactive")
					.font(.caption.weight(.medium))
					.foregroundStyle(.secondary)
			}
			.padding(.horizontal, 14)
			.padding(.bottom, 10)
			.accessibilityElement(children: .combine)
		}
	}

	/// A click on the selected row would clear the selection: the list allows none, the window needs one.
	private var listSelection: Binding<SettingsDestination?> {
		Binding(
			get: { selection },
			set: { newValue in
				if let newValue {
					selection = newValue
				}
			},
		)
	}
}

#Preview {
	@Previewable @State var selection: SettingsDestination = .dashboard
	Sidebar(selection: $selection, isActive: true)
		.frame(width: 200, height: 400)
}
