//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppKit
import SwiftUI

/// The colors of the app. A screen takes them by what they mean and makes none of its own.
nonisolated enum Abyss {
	static let deep = NSColor(light: 0xF4F8FF, dark: 0x10172D)
	static let card = NSColor(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.72, darkAlpha: 0.06)
	static let cardEdge = NSColor(light: 0x0A3A5A, dark: 0x9FE8FF, lightAlpha: 0.10, darkAlpha: 0.10)
	static let surfaceLight = NSColor(light: 0xCDF3E9, dark: 0x15505C, lightAlpha: 0.75, darkAlpha: 0.6)
	static let twilight = NSColor(light: 0xD5E4FF, dark: 0x10294A, lightAlpha: 0.8, darkAlpha: 0.8)
	/// Turquoise in dark. In light it is a deep green, because turquoise cannot be read on white.
	static let accent = NSColor(light: 0x096C5B, dark: 0x4DE1C1)
	/// Has white text on it, so it is the same in light and dark. The `AccentColor` asset has the same value: the sidebar's selection takes it.
	static let accentFill = NSColor(light: 0x096C5B, dark: 0x096C5B)
	static let wash = NSColor(light: 0x1FB597, dark: 0x4DE1C1, lightAlpha: 0.14, darkAlpha: 0.14)
	static let textSecondary = NSColor(light: 0x4A5568, dark: 0xA9B4CC)
	static let warning = NSColor(light: 0x9E4D00, dark: 0xFFB454)
	static let danger = NSColor(light: 0xAF1F29, dark: 0xFF9490)

	static let textColors: [(name: String, color: NSColor)] = [
		("accent", accent), ("secondary", textSecondary), ("warning", warning), ("danger", danger),
	]
}

nonisolated extension NSColor {
	/// - Parameters:
	///   - light: Red, green and blue, such as `0xF4F8FF`.
	///   - dark: The same, for the dark look.
	convenience init(light: Int, dark: Int, lightAlpha: CGFloat = 1, darkAlpha: CGFloat = 1) {
		self.init(name: nil) { look in
			let isDark = look.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
			let hex = isDark ? dark : light
			func channel(_ shift: Int) -> CGFloat {
				CGFloat((hex >> shift) & 0xFF) / 255
			}
			return NSColor(srgbRed: channel(16), green: channel(8), blue: channel(0), alpha: isDark ? darkAlpha : lightAlpha)
		}
	}
}

nonisolated extension ShapeStyle where Self == Color {
	static var abyssAccent: Color {
		Color(nsColor: Abyss.accent)
	}

	static var abyssFill: Color {
		Color(nsColor: Abyss.accentFill)
	}

	static var abyssSecondary: Color {
		Color(nsColor: Abyss.textSecondary)
	}

	static var abyssWarning: Color {
		Color(nsColor: Abyss.warning)
	}

	static var abyssDanger: Color {
		Color(nsColor: Abyss.danger)
	}
}
