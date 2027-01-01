//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import CursorPattern
import Foundation

public nonisolated struct InsomniacSettings: Codable, Equatable, Sendable {
	public var mode: Insomniac.Mode
	public var interval: TimeInterval
	public var cursorPattern: CursorPattern
	public var onlyWhenIdle: Bool
	public var pauseOnBattery: Bool
	public var autoStopEnabled: Bool
	public var autoStopDuration: AutoStopDuration

	public init(
		mode: Insomniac.Mode = .moveCursor,
		interval: TimeInterval = 30,
		cursorPattern: CursorPattern = .nudge,
		onlyWhenIdle: Bool = false,
		pauseOnBattery: Bool = false,
		autoStopEnabled: Bool = false,
		autoStopDuration: AutoStopDuration = .oneHour,
	) {
		self.mode = mode
		self.interval = interval
		self.cursorPattern = cursorPattern
		self.onlyWhenIdle = onlyWhenIdle
		self.pauseOnBattery = pauseOnBattery
		self.autoStopEnabled = autoStopEnabled
		self.autoStopDuration = autoStopDuration
	}
}

public protocol InsomniacSettingsStore {
	func load() -> InsomniacSettings?
	func save(_ settings: InsomniacSettings)
}
