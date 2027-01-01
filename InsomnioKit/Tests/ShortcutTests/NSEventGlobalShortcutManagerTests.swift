//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppKit
import Shortcut
import ShortcutTesting
import Testing
import TestSupport

struct NSEventGlobalShortcutManagerTests {
	@Test
	func `Unregister is idempotent when nothing was registered`() {
		let (sut, monitor) = makeSUT()

		sut.unregisterShortcut()

		#expect(monitor.receivedMessages.isEmpty)
	}

	@Test
	func `Register installs one global and one local monitor`() {
		let (sut, monitor) = makeSUT()

		sut.registerShortcut {}

		#expect(monitor.receivedMessages == [.addGlobal, .addLocal])
	}

	@Test
	func `Register unregisters previous monitors before installing new ones`() throws {
		let (sut, monitor) = makeSUT()
		sut.registerShortcut {}
		let firstGlobal = try #require(monitor.globalToken)
		let firstLocal = try #require(monitor.localToken)

		sut.registerShortcut {}

		#expect(monitor.receivedMessages.contains(.remove(ObjectIdentifier(firstGlobal))))
		#expect(monitor.receivedMessages.contains(.remove(ObjectIdentifier(firstLocal))))
	}

	@Test
	func `Unregister removes both installed monitors`() throws {
		let (sut, monitor) = makeSUT()
		sut.registerShortcut {}
		let globalToken = try #require(monitor.globalToken)
		let localToken = try #require(monitor.localToken)

		sut.unregisterShortcut()

		#expect(monitor.receivedMessages.contains(.remove(ObjectIdentifier(globalToken))))
		#expect(monitor.receivedMessages.contains(.remove(ObjectIdentifier(localToken))))
	}

	@Test
	func `Double unregister after register only removes once`() {
		let (sut, monitor) = makeSUT()
		sut.registerShortcut {}
		sut.unregisterShortcut()
		let removeCountAfterFirst = monitor.receivedMessages.count(where: { if case .remove = $0 { true } else { false } })

		sut.unregisterShortcut()

		let removeCountAfterSecond = monitor.receivedMessages.count(where: { if case .remove = $0 { true } else { false } })
		#expect(removeCountAfterFirst == removeCountAfterSecond)
	}

	@Test
	func `Control Option Command I runs the action once`() throws {
		let (sut, monitor) = makeSUT()
		var runs = 0
		sut.registerShortcut { runs += 1 }

		try press(monitor, flags: [.control, .option, .command])

		#expect(runs == 1)
	}

	@Test
	func `Key repeat while the shortcut is held does not run the action`() throws {
		let (sut, monitor) = makeSUT()
		var runs = 0
		sut.registerShortcut { runs += 1 }

		try press(monitor, flags: [.control, .option, .command], isRepeat: true)

		#expect(runs == 0)
	}

	@Test
	func `Extra modifier does not run the action`() throws {
		let (sut, monitor) = makeSUT()
		var runs = 0
		sut.registerShortcut { runs += 1 }

		try press(monitor, flags: [.control, .option, .command, .shift])

		#expect(runs == 0)
	}

	@Test
	func `Fn held with the shortcut does not run the action`() throws {
		let (sut, monitor) = makeSUT()
		var runs = 0
		sut.registerShortcut { runs += 1 }

		try press(monitor, flags: [.control, .option, .command, .function])

		#expect(runs == 0)
	}

	@Test
	func `Caps Lock does not block the shortcut`() throws {
		let (sut, monitor) = makeSUT()
		var runs = 0
		sut.registerShortcut { runs += 1 }

		try press(monitor, flags: [.control, .option, .command, .capsLock])

		#expect(runs == 1)
	}

	// MARK: - Memory Leak Tracking

	@Test
	func `makeSUT does not leak sut after unregister`() {
		// The spy is intentionally not leak-tracked: `deinit` hops through
		// `DispatchQueue.main.async` which strongly captures the injected
		// `KeyEventMonitor` until the block fires on the next runloop tick,
		// producing a false-positive leak if we assert synchronously.
		assertNoLeaks {
			let sut = NSEventGlobalShortcutManager(monitor: KeyEventMonitorSpy())
			sut.registerShortcut {}
			sut.unregisterShortcut()
			return [sut]
		}
	}

	// MARK: - Helpers

	private func press(_ monitor: KeyEventMonitorSpy, flags: NSEvent.ModifierFlags, isRepeat: Bool = false) throws {
		let handler = try #require(monitor.globalHandler)
		let event = try #require(NSEvent.keyEvent(
			with: .keyDown,
			location: .zero,
			modifierFlags: flags,
			timestamp: 0,
			windowNumber: 0,
			context: nil,
			characters: "i",
			charactersIgnoringModifiers: "i",
			isARepeat: isRepeat,
			keyCode: 34,
		))
		handler(event)
	}

	private func makeSUT() -> (NSEventGlobalShortcutManager, KeyEventMonitorSpy) {
		let monitor = KeyEventMonitorSpy()
		let sut = NSEventGlobalShortcutManager(monitor: monitor)
		return (sut, monitor)
	}
}
