//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

@testable import Insomnio
import Automation

final class AutomationCoordinatingSpy: AutomationCoordinating {
	enum ReceivedMessage: Equatable {
		case startMonitoring
		case stopMonitoring
	}

	private(set) var receivedMessages = [ReceivedMessage]()

	func startMonitoring() {
		receivedMessages.append(.startMonitoring)
	}

	func stopMonitoring() {
		receivedMessages.append(.stopMonitoring)
	}
}
