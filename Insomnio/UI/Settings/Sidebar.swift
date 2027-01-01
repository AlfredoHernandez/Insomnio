//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import SwiftUI

/// Draws its own selection: the one of macOS puts white text on the turquoise, which cannot be read.
struct Sidebar: View {
	@Binding var selection: SettingsDestination
	let isActive: Bool

	var body: some View {
		VStack(alignment: .leading, spacing: 4) {
			ForEach(SettingsDestination.allCases, id: \.self) { destination in
				row(destination)
			}

			Spacer()

			HStack(spacing: 8) {
				StateOrb(isActive: isActive, size: 24)
				Text(isActive ? "status_active" : "status_inactive")
					.font(.caption.weight(.medium))
					.foregroundStyle(.abyssSecondary)
			}
			.padding(.horizontal, 8)
			.accessibilityElement(children: .combine)
		}
		.padding(10)
		.background { WindowBackdrop() }
	}

	private func row(_ destination: SettingsDestination) -> some View {
		let isSelected = selection == destination
		return Button {
			selection = destination
		} label: {
			Label(destination.title, systemImage: destination.systemImage)
				.foregroundStyle(isSelected ? AnyShapeStyle(.abyssAccent) : AnyShapeStyle(.primary))
				.frame(maxWidth: .infinity, alignment: .leading)
				.padding(.horizontal, 10)
				.padding(.vertical, 7)
				.background(isSelected ? Color(nsColor: Abyss.wash) : .clear, in: .rect(cornerRadius: Corner.small, style: .continuous))
				.contentShape(.rect)
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(isSelected ? .isSelected : [])
	}
}
