//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AccessibilityPermission
import SwiftUI

struct AccessibilityPermissionBanner: View {
	let checker: any AccessibilityPermissionChecker
	@State private var isGranted: Bool

	init(checker: any AccessibilityPermissionChecker) {
		self.checker = checker
		_isGranted = State(initialValue: checker.isGranted)
	}

	var body: some View {
		// Not a `Group`: it hands `task` to its content, and there is none while the permission is granted.
		VStack(spacing: 0) {
			if !isGranted {
				HStack(spacing: 10) {
					Image(systemName: "exclamationmark.triangle.fill")
						.foregroundStyle(.abyssWarning)

					VStack(alignment: .leading, spacing: 2) {
						Text("accessibility_banner_title")
							.font(.headline)
						Text("accessibility_banner_message")
							.font(.callout)
							.foregroundStyle(.abyssSecondary)
					}

					Spacer(minLength: 8)

					Button {
						checker.promptForPermission()
					} label: {
						Text("accessibility_banner_button")
					}
					.secondaryButton()
				}
				.card(padding: 12)
				.frame(maxWidth: 720)
				.padding([.horizontal, .top], 20)
				.frame(maxWidth: .infinity)
				.accessibilityIdentifier("accessibility_permission_banner")
			}
		}
		.onAppear { isGranted = checker.isGranted }
		.task {
			// The permission changes in System Settings, so the person comes back to this app afterwards.
			for await _ in NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification) {
				isGranted = checker.isGranted
			}
		}
	}
}

#if DEBUG
extension AccessibilityPermissionBanner {
	var isShowingBannerForTesting: Bool {
		!isGranted
	}

	func invokePromptForTesting() {
		checker.promptForPermission()
	}
}
#endif
