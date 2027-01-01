//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import CursorPattern
import SwiftUI

extension CursorPattern {
	var label: LocalizedStringKey {
		switch self {
		case .nudge: "pattern_nudge"

		case .circle: "pattern_circle"

		case .zigzag: "pattern_zigzag"

		case .random: "pattern_random"
		}
	}

	var description: LocalizedStringKey {
		switch self {
		case .nudge: "pattern_nudge_desc"

		case .circle: "pattern_circle_desc"

		case .zigzag: "pattern_zigzag_desc"

		case .random: "pattern_random_desc"
		}
	}

	var icon: String {
		switch self {
		case .nudge: "arrow.right.and.line.vertical.and.arrow.left"

		case .circle: "arrow.trianglehead.2.clockwise"

		case .zigzag: "point.bottomleft.forward.to.point.topright.scurvepath"

		case .random: "dice"
		}
	}
}

struct CursorPatternSection: View {
	@Binding var cursorPattern: CursorPattern
	let isDisabled: Bool

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			SectionTitle("pattern_title", systemImage: "cursorarrow.motionlines")

			Text(cursorPattern.description)
				.font(.callout)
				.foregroundStyle(.abyssSecondary)

			LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
				ForEach(CursorPattern.allCases, id: \.self) { pattern in
					choice(pattern)
				}
			}
		}
		.disabled(isDisabled)
		.card()
	}

	private func choice(_ pattern: CursorPattern) -> some View {
		let isSelected = cursorPattern == pattern
		return Button {
			cursorPattern = pattern
		} label: {
			VStack(spacing: 6) {
				Image(systemName: pattern.icon)
					.font(.title2)
				Text(pattern.label)
					.font(.caption)
			}
			.foregroundStyle(isSelected ? AnyShapeStyle(.abyssAccent) : AnyShapeStyle(.abyssSecondary))
			.frame(maxWidth: .infinity)
			.padding(.vertical, 10)
			.background(isSelected ? Color(nsColor: Abyss.wash) : .clear, in: .rect(cornerRadius: Corner.small, style: .continuous))
			.overlay {
				RoundedRectangle(cornerRadius: Corner.small, style: .continuous)
					.strokeBorder(isSelected ? Color.abyssAccent : Color(nsColor: Abyss.cardEdge), lineWidth: 1)
			}
			.contentShape(.rect)
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(isSelected ? .isSelected : [])
	}
}
