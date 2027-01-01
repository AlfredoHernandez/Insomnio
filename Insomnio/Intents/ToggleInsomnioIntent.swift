//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppIntents

struct ToggleInsomnioIntent: AppIntent {
	static let title: LocalizedStringResource = "Toggle Insomnio"
	static let description = IntentDescription("Toggles whether your Mac is being kept awake.")
	static let openAppWhenRun = false

	@MainActor
	func perform() async throws -> some IntentResult {
		guard let performer = IntentDependencies.performer else {
			throw InsomnioIntentError.performerUnavailable
		}
		performer.toggle()
		return .result()
	}
}
