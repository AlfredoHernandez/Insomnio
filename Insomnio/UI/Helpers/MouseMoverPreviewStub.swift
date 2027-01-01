//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

#if DEBUG
import CoreGraphics
import Insomniac

final class MouseMoverPreviewStub: MouseMover {
	func moveMouseTo(_: CGPoint) -> Bool {
		true
	}

	func currentMouseLocation() -> CGPoint {
		.zero
	}
}
#endif
