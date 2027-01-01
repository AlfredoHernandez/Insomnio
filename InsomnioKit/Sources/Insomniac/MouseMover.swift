//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import CoreGraphics

public protocol MouseMover {
	@discardableResult
	func moveMouseTo(_ point: CGPoint) -> Bool
	func currentMouseLocation() -> CGPoint
}
