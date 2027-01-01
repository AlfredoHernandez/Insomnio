//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Insomniac

public final class InsomniacSettingsStoreSpy: InsomniacSettingsStore {
	public var stubbedSettings: InsomniacSettings?
	public private(set) var savedSettings = [InsomniacSettings]()

	public init() {}

	public func load() -> InsomniacSettings? {
		stubbedSettings
	}

	public func save(_ settings: InsomniacSettings) {
		savedSettings.append(settings)
	}
}
