//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import Insomniac

/// Concrete `InsomnioIntentPerformer` that routes App Intent actions to the
/// shared `Insomniac` model.
///
/// Intents count as manual input, so automation does not undo them while a rule is active.
@MainActor
final class AutomationCoordinatorIntentPerformer: InsomnioIntentPerformer {
	private let insomniac: Insomniac

	init(insomniac: Insomniac) {
		self.insomniac = insomniac
	}

	func start() {
		guard !insomniac.isActive else { return }
		insomniac.toggle(from: .shortcutsIntent)
	}

	func stop() {
		guard insomniac.isActive else { return }
		insomniac.toggle(from: .shortcutsIntent)
	}

	func toggle() {
		insomniac.toggle(from: .shortcutsIntent)
	}

	func startForDuration(_ duration: AutoStopDuration) {
		// Stop first when already active so the in-flight auto-stop timer is
		// cancelled; otherwise the new `autoStopDuration` is applied to the
		// model but the original countdown keeps running and Insomnio shuts
		// off at the old time.
		stop()
		insomniac.autoStopEnabled = true
		insomniac.autoStopDuration = duration
		start()
	}
}
