//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Foundation
import Testing

public func assertNoLeaks(
	sourceLocation: SourceLocation = #_sourceLocation,
	_ body: () -> [AnyObject],
) {
	var weakRefs: [() -> AnyObject?] = []
	autoreleasepool {
		let instances = body()
		weakRefs = instances.map { instance in
			{ [weak instance] in instance }
		}
	}
	for ref in weakRefs {
		#expect(ref() == nil, "Instance should have been deallocated. Potential memory leak!", sourceLocation: sourceLocation)
	}
}
