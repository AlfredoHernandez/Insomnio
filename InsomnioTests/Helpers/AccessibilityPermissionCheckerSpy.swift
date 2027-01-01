//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

@testable import Insomnio
import AccessibilityPermission

final class AccessibilityPermissionCheckerSpy: AccessibilityPermissionChecker {
	var isGranted: Bool
	private(set) var promptCount = 0

	init(isGranted: Bool = false) {
		self.isGranted = isGranted
	}

	func promptForPermission() {
		promptCount += 1
	}
}
