//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

@testable import Insomnio
import AccessibilityPermission
import SwiftUI
import Testing

struct AccessibilityPermissionBannerTests {
	@Test
	func `Banner hides when permission is granted at init`() {
		let spy = AccessibilityPermissionCheckerSpy(isGranted: true)

		let sut = AccessibilityPermissionBanner(checker: spy)

		#expect(sut.isShowingBannerForTesting == false)
	}

	@Test
	func `Banner shows when permission is denied at init`() {
		let spy = AccessibilityPermissionCheckerSpy(isGranted: false)

		let sut = AccessibilityPermissionBanner(checker: spy)

		#expect(sut.isShowingBannerForTesting == true)
	}

	@Test
	func `Prompt button invokes checker promptForPermission`() {
		let spy = AccessibilityPermissionCheckerSpy(isGranted: false)
		let sut = AccessibilityPermissionBanner(checker: spy)

		sut.invokePromptForTesting()

		#expect(spy.promptCount == 1)
	}

	@Test
	func `Hidden banner appears when the permission is gone and the app becomes active`() async {
		let spy = AccessibilityPermissionCheckerSpy(isGranted: true)
		let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 200), styleMask: [.borderless], backing: .buffered, defer: false)
		window.isReleasedWhenClosed = false
		// The banner sits next to other content, as in the app: alone in a window it listens even inside a `Group`.
		let view = NSHostingView(rootView: VStack {
			AccessibilityPermissionBanner(checker: spy)
			Text(verbatim: "content")
		})
		window.contentView = view
		window.orderFront(nil)
		defer { window.close() }
		let readsAtInit = spy.readCount
		await yield(until: { spy.readCount > readsAtInit })
		#expect(spy.readCount > readsAtInit)
		let hiddenHeight = view.fittingSize.height
		spy.stubbedIsGranted = false

		await yield(until: { view.fittingSize.height > hiddenHeight }) {
			NotificationCenter.default.post(name: NSApplication.didBecomeActiveNotification, object: nil)
		}

		#expect(view.fittingSize.height > hiddenHeight)
	}

	private func yield(until isDone: () -> Bool, each step: () -> Void = {}) async {
		for _ in 0 ..< 2000 where !isDone() {
			step()
			await Task.yield()
		}
	}
}
