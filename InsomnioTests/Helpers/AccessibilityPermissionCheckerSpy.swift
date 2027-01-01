//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

@testable import Insomnio
import AccessibilityPermission

final class AccessibilityPermissionCheckerSpy: AccessibilityPermissionChecker {
	var stubbedIsGranted: Bool
	private(set) var readCount = 0
	private(set) var promptCount = 0

	var isGranted: Bool {
		readCount += 1
		return stubbedIsGranted
	}

	init(isGranted: Bool = false) {
		stubbedIsGranted = isGranted
	}

	func promptForPermission() {
		promptCount += 1
	}
}
