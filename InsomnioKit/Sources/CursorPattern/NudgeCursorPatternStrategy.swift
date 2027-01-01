//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import CoreGraphics

public nonisolated struct NudgeCursorPatternStrategy: CursorPatternStrategy {
	public let offset: CGFloat

	public init(offset: CGFloat = 20) {
		self.offset = offset
	}

	public func points(from origin: CGPoint) -> [CGPoint] {
		[CGPoint(x: origin.x + offset, y: origin.y)]
	}
}
