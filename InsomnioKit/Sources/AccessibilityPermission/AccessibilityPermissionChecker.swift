//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol AccessibilityPermissionChecker {
	var isGranted: Bool { get }
	func promptForPermission()
}
