//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

#if DEBUG
import AutoUpdate

final class UpdateControllerPreviewStub: UpdateController {
	var automaticallyChecksForUpdates: Bool = true
	var canCheckForUpdates: Bool = true
	func checkForUpdates() {}
}
#endif
