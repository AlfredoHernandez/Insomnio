//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol LaunchAtLoginManager {
	var isEnabled: Bool { get }
	func enable() throws
	func disable() throws
}
