//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Foundation

public nonisolated enum AutoStopDuration: String, Codable, Hashable, Sendable {
	case thirtyMinutes
	case oneHour
	case twoHours
	case fourHours

	public var seconds: TimeInterval {
		switch self {
		case .thirtyMinutes: 1800

		case .oneHour: 3600

		case .twoHours: 7200

		case .fourHours: 14400
		}
	}

	public static var presets: [AutoStopDuration] {
		[.thirtyMinutes, .oneHour, .twoHours, .fourHours]
	}
}

public protocol AutoStopTimer: AnyObject {
	var isRunning: Bool { get }
	var remainingTime: TimeInterval { get }
	func start(duration: AutoStopDuration, onExpired: @escaping () -> Void)
	func cancel()
}
