//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import SwiftUI

@main
struct InsomnioApp: App {
	@NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

	var body: some Scene {
		Window("Insomnio", id: "main") {
			appDelegate.coordinator.makeMainView()
		}
		.defaultSize(width: 800, height: 640)
		.windowResizability(.contentMinSize)
	}
}
