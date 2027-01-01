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

	/// A field that the saved data lacks keeps its default, so a version with more fields can read older data.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let defaults = InsomniacSettings()
		mode = try container.decodeIfPresent(Insomniac.Mode.self, forKey: .mode) ?? defaults.mode
		interval = try container.decodeIfPresent(TimeInterval.self, forKey: .interval) ?? defaults.interval
		cursorPattern = try container.decodeIfPresent(CursorPattern.self, forKey: .cursorPattern) ?? defaults.cursorPattern
		onlyWhenIdle = try container.decodeIfPresent(Bool.self, forKey: .onlyWhenIdle) ?? defaults.onlyWhenIdle
		pauseOnBattery = try container.decodeIfPresent(Bool.self, forKey: .pauseOnBattery) ?? defaults.pauseOnBattery
		autoStopEnabled = try container.decodeIfPresent(Bool.self, forKey: .autoStopEnabled) ?? defaults.autoStopEnabled
		autoStopDuration = try container.decodeIfPresent(AutoStopDuration.self, forKey: .autoStopDuration) ?? defaults.autoStopDuration
	}
}

public protocol InsomniacSettingsStore {
	func load() -> InsomniacSettings?
	func save(_ settings: InsomniacSettings)
}
