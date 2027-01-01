//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

struct AutomationPolicy {
	enum Action: Equatable {
		case none
		case start
		case stop
	}

	private var isPausedUntilRulesEnd = false

	mutating func sessionEndedByUserOrAutoStop() {
		isPausedUntilRulesEnd = true
	}

	mutating func decide(rulesWantSession: Bool, isActive: Bool, startedByAutomation: Bool) -> Action {
		guard rulesWantSession else {
			isPausedUntilRulesEnd = false
			return isActive && startedByAutomation ? .stop : .none
		}
		return isActive || isPausedUntilRulesEnd ? .none : .start
	}
}
