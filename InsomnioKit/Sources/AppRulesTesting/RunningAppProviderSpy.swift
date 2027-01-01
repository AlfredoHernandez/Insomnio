//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRules

public final class RunningAppProviderSpy: RunningAppProvider {
	public var stubbedRunningApps: Set<String> = []

	public init() {}

	public func runningAppBundleIdentifiers() -> Set<String> {
		stubbedRunningApps
	}
}
