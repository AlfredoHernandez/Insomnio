//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. All rights reserved.
//

import SwiftUI

enum Corner {
	static let small: CGFloat = 8
	static let medium: CGFloat = 14
	static let large: CGFloat = 22
}

/// The light of the surface over deep water, behind a whole window.
struct WindowBackdrop: View {
	var body: some View {
		ZStack {
			Color(nsColor: Abyss.deep)
			RadialGradient(colors: [Color(nsColor: Abyss.surfaceLight).opacity(0.75), .clear], center: .topLeading, startRadius: 0, endRadius: 900)
			RadialGradient(colors: [Color(nsColor: Abyss.twilight).opacity(0.8), .clear], center: .bottomTrailing, startRadius: 0, endRadius: 620)
		}
		.ignoresSafeArea()
	}
}

extension View {
	/// A flat group inside the content. Glass is only for buttons and what floats.
	func card(padding: CGFloat = 16, corner: CGFloat = Corner.medium) -> some View {
		frame(maxWidth: .infinity, alignment: .leading)
			.padding(padding)
			.background(Color(nsColor: Abyss.card), in: .rect(cornerRadius: corner, style: .continuous))
			.overlay {
				RoundedRectangle(cornerRadius: corner, style: .continuous)
					.strokeBorder(Color(nsColor: Abyss.cardEdge), lineWidth: 1)
			}
	}

	/// Keeps the content of a screen at a width that is easy to read in a large window.
	func page() -> some View {
		frame(maxWidth: 720)
			.padding(20)
			.frame(maxWidth: .infinity)
	}

	/// The colors of the app for a window, a popover or a sheet.
	func abyssRoot() -> some View {
		tint(.abyssAccent)
			.background { WindowBackdrop() }
	}

	func primaryButton() -> some View {
		buttonStyle(.glassProminent)
			.buttonBorderShape(.capsule)
			.tint(.abyssFill)
	}

	func secondaryButton() -> some View {
		buttonStyle(.glass)
			.buttonBorderShape(.capsule)
			.tint(Color?.none)
	}

	func roundButton() -> some View {
		buttonStyle(.glass)
			.buttonBorderShape(.circle)
			.tint(Color?.none)
	}
}

/// The small title over a group, in capitals.
struct SectionTitle: View {
	let title: LocalizedStringKey
	var systemImage: String?

	init(_ title: LocalizedStringKey, systemImage: String? = nil) {
		self.title = title
		self.systemImage = systemImage
	}

	var body: some View {
		HStack(spacing: 6) {
			if let systemImage {
				Image(systemName: systemImage)
					.foregroundStyle(.abyssAccent)
					.accessibilityHidden(true)
			}
			Text(title)
				.textCase(.uppercase)
				.kerning(0.8)
				.foregroundStyle(.abyssSecondary)
		}
		.font(.system(size: 11, weight: .semibold))
		.accessibilityAddTraits(.isHeader)
	}
}

/// A setting with its explanation at the left and its switch at the right.
struct SwitchRow: View {
	let title: LocalizedStringKey
	var detail: LocalizedStringKey?
	@Binding var isOn: Bool

	var body: some View {
		Toggle(isOn: $isOn) {
			VStack(alignment: .leading, spacing: 2) {
				Text(title)
				if let detail {
					Text(detail)
						.font(.callout)
						.foregroundStyle(.abyssSecondary)
						.fixedSize(horizontal: false, vertical: true)
				}
			}
			.frame(maxWidth: .infinity, alignment: .leading)
		}
		.toggleStyle(.switch)
	}
}
