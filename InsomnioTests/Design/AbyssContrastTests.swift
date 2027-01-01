//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

@testable import Insomnio
import AppKit
import Testing

struct AbyssContrastTests {
	private nonisolated static let looks: [NSAppearance.Name] = [.aqua, .darkAqua]

	@Test(arguments: looks)
	func `Every text color reads over the window, its lights and its washes`(look: NSAppearance.Name) throws {
		let appearance = try #require(NSAppearance(named: look))
		let deep = rgb(Abyss.deep, in: appearance)
		let windows = [deep] + [Abyss.surfaceLight, Abyss.twilight].map { blend(rgb($0, in: appearance), over: deep) }

		for window in windows {
			let card = blend(rgb(Abyss.card, in: appearance), over: window)

			for (name, color) in Abyss.textColors {
				let text = rgb(color, in: appearance)
				#expect(contrast(text, window) >= 4.5, "\(name) over the window")
				#expect(contrast(text, card) >= 4.5, "\(name) over a card")
			}
			for surface in [window, card] {
				let wash = blend(rgb(Abyss.wash, in: appearance), over: surface)
				#expect(contrast(rgb(Abyss.accent, in: appearance), wash) >= 4.5, "accent over its wash")
			}
		}
	}

	@Test
	func `White reads over the accent fill`() throws {
		let appearance = try #require(NSAppearance(named: .aqua))

		#expect(contrast(rgb(.white, in: appearance), rgb(Abyss.accentFill, in: appearance)) >= 4.5)
	}

	private typealias RGB = (red: Double, green: Double, blue: Double, alpha: Double)

	private func rgb(_ color: NSColor, in appearance: NSAppearance) -> RGB {
		var result: RGB = (0, 0, 0, 0)
		appearance.performAsCurrentDrawingAppearance {
			let solid = color.usingColorSpace(.sRGB)!
			result = (solid.redComponent, solid.greenComponent, solid.blueComponent, solid.alphaComponent)
		}
		return result
	}

	private func blend(_ top: RGB, over bottom: RGB) -> RGB {
		func mix(_ a: Double, _ b: Double) -> Double {
			a * top.alpha + b * (1 - top.alpha)
		}
		return (mix(top.red, bottom.red), mix(top.green, bottom.green), mix(top.blue, bottom.blue), 1)
	}

	private func contrast(_ a: RGB, _ b: RGB) -> Double {
		func luminance(_ color: RGB) -> Double {
			func linear(_ channel: Double) -> Double {
				channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
			}
			return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
		}
		let (high, low) = (max(luminance(a), luminance(b)), min(luminance(a), luminance(b)))
		return (high + 0.05) / (low + 0.05)
	}
}
