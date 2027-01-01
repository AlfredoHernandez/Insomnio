//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol RunningAppProvider {
	func runningAppBundleIdentifiers() -> Set<String>
}
