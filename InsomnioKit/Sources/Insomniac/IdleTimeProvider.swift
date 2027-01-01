//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Foundation

public protocol IdleTimeProvider {
	func secondsSinceLastUserInput() -> TimeInterval
}
