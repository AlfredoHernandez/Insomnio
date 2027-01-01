//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import CoreGraphics

public protocol CursorPatternStrategy: Sendable {
	nonisolated func points(from origin: CGPoint) -> [CGPoint]
}

public nonisolated enum CursorPattern: String, CaseIterable, Codable, Hashable, Sendable {
	case nudge
	case circle
	case zigzag
	case random

	private static let nudgeStrategy: any CursorPatternStrategy = NudgeCursorPatternStrategy()
	private static let circleStrategy: any CursorPatternStrategy = CircleCursorPatternStrategy()
	private static let zigzagStrategy: any CursorPatternStrategy = ZigzagCursorPatternStrategy()
	private static let randomStrategy: any CursorPatternStrategy = RandomCursorPatternStrategy()

	public var strategy: any CursorPatternStrategy {
		switch self {
		case .nudge: Self.nudgeStrategy

		case .circle: Self.circleStrategy

		case .zigzag: Self.zigzagStrategy

		case .random: Self.randomStrategy
		}
	}
}
