//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

public protocol SleepPreventer {
	@discardableResult
	func createAssertion() -> Bool
	func releaseAssertion()
}
