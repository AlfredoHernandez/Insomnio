//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Foundation
import OSLog

public final class UserDefaultsInsomniacSettingsStore: InsomniacSettingsStore {
	private let defaults: UserDefaults
	private let key: String
	private let logger = Logger(subsystem: "io.alfredohdz.Insomnio", category: "UserDefaultsInsomniacSettingsStore")

	public init(key: String, defaults: UserDefaults = .standard) {
		self.defaults = defaults
		self.key = key
	}

	public func load() -> InsomniacSettings? {
		guard let data = defaults.data(forKey: key) else { return nil }
		do {
			return try JSONDecoder().decode(InsomniacSettings.self, from: data)
		} catch {
			logger.error("Failed to decode settings: \(error.localizedDescription, privacy: .public)")
			return nil
		}
	}

	public func save(_ settings: InsomniacSettings) {
		do {
			try defaults.set(JSONEncoder().encode(settings), forKey: key)
		} catch {
			logger.error("Failed to encode settings: \(error.localizedDescription, privacy: .public)")
		}
	}
}
