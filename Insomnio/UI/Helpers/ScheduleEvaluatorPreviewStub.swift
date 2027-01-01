//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

#if DEBUG
import Foundation
import Schedule

final class ScheduleEvaluatorPreviewStub: @MainActor ScheduleEvaluator {
	var rules: [ScheduleRule] = []
	var stubbedShouldBeActive = false

	func shouldBeActive() -> Bool {
		stubbedShouldBeActive
	}

	func addRule(_ rule: ScheduleRule) {
		rules.append(rule)
	}

	func removeRule(id: UUID) {
		rules.removeAll { $0.id == id }
	}

	func updateRule(_: ScheduleRule) {}
}
#endif
