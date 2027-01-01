//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

#if DEBUG
import Insomniac

final class SleepPreventerPreviewStub: SleepPreventer {
	func createAssertion() -> Bool {
		true
	}

	func releaseAssertion() {}
}
#endif
