//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. All rights reserved.
//

import SwiftUI

/// The light that says whether the Mac is kept awake. It does not repeat any animation, to save CPU.
struct StateOrb: View {
	let isActive: Bool
	var size: CGFloat = 64
	@Environment(\.accessibilityReduceMotion) private var reduceMotion

	var body: some View {
		ZStack {
			Circle()
				.fill(RadialGradient(colors: [.abyssAccent.opacity(isActive ? 0.55 : 0), .clear], center: .center, startRadius: size * 0.2, endRadius: size * 0.85))
				.frame(width: size * 1.7, height: size * 1.7)

			Circle()
				.fill(isActive ? AnyShapeStyle(.abyssFill.gradient) : AnyShapeStyle(Color(nsColor: Abyss.card)))
				.overlay {
					Circle().strokeBorder(isActive ? Color.abyssAccent : Color(nsColor: Abyss.cardEdge), lineWidth: 1.5)
				}
				.frame(width: size, height: size)

			Image(systemName: isActive ? "eye.fill" : "moon.zzz.fill")
				.font(.system(size: size * 0.36, weight: .semibold))
				.foregroundStyle(isActive ? AnyShapeStyle(.white) : AnyShapeStyle(.abyssSecondary))
				.contentTransition(.symbolEffect(.replace))
		}
		.frame(width: size * 1.2, height: size * 1.2)
		.animation(reduceMotion ? nil : .smooth(duration: 0.35), value: isActive)
		.accessibilityHidden(true)
	}
}

#Preview {
	HStack(spacing: 40) {
		StateOrb(isActive: false)
		StateOrb(isActive: true)
	}
	.padding(60)
	.abyssRoot()
}
