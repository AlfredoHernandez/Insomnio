//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol GlobalShortcutManager {
	func registerShortcut(action: @escaping () -> Void)
	func unregisterShortcut()
}
