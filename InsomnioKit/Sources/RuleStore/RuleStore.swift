//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol RuleStore<Rule> {
	associatedtype Rule: Codable
	func loadRules() -> [Rule]
	func saveRules(_ rules: [Rule])
}
