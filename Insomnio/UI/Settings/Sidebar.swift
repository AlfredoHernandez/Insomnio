//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import SwiftUI

struct Sidebar: View {
	@Binding var selection: SettingsDestination
	let isActive: Bool

	var body: some View {
		List(selection: $selection) {
			ForEach(SettingsDestination.allCases, id: \.self) { destination in
				Label {
					Text(destination.title)
				} icon: {
					SidebarIcon(systemImage: destination.systemImage)
				}
			}
		}
		.listStyle(.sidebar)
		.safeAreaInset(edge: .bottom, alignment: .leading) {
			HStack(spacing: 8) {
				StateOrb(isActive: isActive, size: 24)
				Text(isActive ? "status_active" : "status_inactive")
					.font(.caption.weight(.medium))
					.foregroundStyle(.abyssSecondary)
			}
			.padding(.horizontal, 14)
			.padding(.bottom, 10)
			.accessibilityElement(children: .combine)
		}
	}
}

/// The selected row is filled with the accent color only while the list has focus; without it the fill is gray.
private struct SidebarIcon: View {
	@Environment(\.backgroundProminence) private var prominence
	let systemImage: String

	var body: some View {
		Image(systemName: systemImage)
			.foregroundStyle(prominence == .increased ? AnyShapeStyle(.white) : AnyShapeStyle(.abyssAccent))
	}
}

#Preview {
	@Previewable @State var selection: SettingsDestination = .dashboard
	Sidebar(selection: $selection, isActive: true)
		.frame(width: 200, height: 400)
}
