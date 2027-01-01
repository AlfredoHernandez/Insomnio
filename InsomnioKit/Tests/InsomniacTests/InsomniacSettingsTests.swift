//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AutoStop
import CursorPattern
import Foundation
import Insomniac
import InsomniacTesting
import Testing
import TimerSchedulerTesting

struct InsomniacSettingsTests {
	@Test
	func `Init uses the saved settings`() {
		let store = InsomniacSettingsStoreSpy()
		store.stubbedSettings = InsomniacSettings(
			mode: .preventSleep,
			interval: 120,
			cursorPattern: .circle,
			onlyWhenIdle: true,
			pauseOnBattery: true,
			autoStopEnabled: true,
			autoStopDuration: .fourHours,
		)

		let sut = makeSUT(store: store)

		#expect(sut.mode == .preventSleep)
		#expect(sut.interval == 120)
		#expect(sut.cursorPattern == .circle)
		#expect(sut.onlyWhenIdle == true)
		#expect(sut.pauseOnBattery == true)
		#expect(sut.autoStopEnabled == true)
		#expect(sut.autoStopDuration == .fourHours)
	}

	@Test
	func `Init does not save`() {
		let store = InsomniacSettingsStoreSpy()
		store.stubbedSettings = InsomniacSettings(mode: .preventSleep)

		_ = makeSUT(store: store)

		#expect(store.savedSettings.isEmpty)
	}

	@Test(arguments: [
		Change(name: "mode", apply: { $0.mode = .preventSleep }, expected: InsomniacSettings(mode: .preventSleep)),
		Change(name: "interval", apply: { $0.interval = 300 }, expected: InsomniacSettings(interval: 300)),
		Change(name: "cursorPattern", apply: { $0.cursorPattern = .zigzag }, expected: InsomniacSettings(cursorPattern: .zigzag)),
		Change(name: "onlyWhenIdle", apply: { $0.onlyWhenIdle = true }, expected: InsomniacSettings(onlyWhenIdle: true)),
		Change(name: "pauseOnBattery", apply: { $0.pauseOnBattery = true }, expected: InsomniacSettings(pauseOnBattery: true)),
		Change(name: "autoStopEnabled", apply: { $0.autoStopEnabled = true }, expected: InsomniacSettings(autoStopEnabled: true)),
		Change(name: "autoStopDuration", apply: { $0.autoStopDuration = .twoHours }, expected: InsomniacSettings(autoStopDuration: .twoHours)),
	])
	func `Changing a setting saves all of them`(change: Change) {
		let store = InsomniacSettingsStoreSpy()
		let sut = makeSUT(store: store)

		change.apply(sut)

		#expect(store.savedSettings == [change.expected])
	}

	@Test
	func `UserDefaults store returns what it saved`() {
		let (sut, cleanup) = makeStore()
		defer { cleanup() }
		let settings = InsomniacSettings(mode: .preventSleep, interval: 45, cursorPattern: .random, autoStopDuration: .thirtyMinutes)

		sut.save(settings)

		#expect(sut.load() == settings)
	}

	@Test
	func `UserDefaults store returns nothing before the first save`() {
		let (sut, cleanup) = makeStore()
		defer { cleanup() }

		#expect(sut.load() == nil)
	}

	@Test
	func `UserDefaults store returns nothing for unreadable data`() throws {
		let suiteName = "test.settings.\(UUID().uuidString)"
		let defaults = try #require(UserDefaults(suiteName: suiteName))
		defer { defaults.removePersistentDomain(forName: suiteName) }
		defaults.set(Data("not settings".utf8), forKey: "settings")

		#expect(UserDefaultsInsomniacSettingsStore(key: "settings", defaults: defaults).load() == nil)
	}

	@Test
	func `Settings saved by a version with fewer fields keep their values`() throws {
		let suiteName = "test.settings.\(UUID().uuidString)"
		let defaults = try #require(UserDefaults(suiteName: suiteName))
		defer { defaults.removePersistentDomain(forName: suiteName) }
		defaults.set(Data(#"{"mode":"preventSleep","interval":90}"#.utf8), forKey: "settings")

		let loaded = UserDefaultsInsomniacSettingsStore(key: "settings", defaults: defaults).load()

		#expect(loaded == InsomniacSettings(mode: .preventSleep, interval: 90))
	}

	/// Saved on disk: a renamed case would lose the setting of people who update.
	@Test
	func `Saved names of the choices do not change`() {
		#expect(Insomniac.Mode.allCases.map(\.rawValue) == ["moveCursor", "preventSleep"])
		#expect(CursorPattern.allCases.map(\.rawValue) == ["nudge", "circle", "zigzag", "random"])
		#expect(AutoStopDuration.presets.map(\.rawValue) == ["thirtyMinutes", "oneHour", "twoHours", "fourHours"])
	}

	struct Change: CustomTestStringConvertible {
		let name: String
		let apply: @MainActor (Insomniac) -> Void
		let expected: InsomniacSettings

		var testDescription: String {
			name
		}
	}

	private func makeSUT(store: InsomniacSettingsStoreSpy) -> Insomniac {
		Insomniac(
			mouseMover: MouseMoverSpy(),
			sleepPreventer: SleepPreventerSpy(),
			timerScheduler: TimerSchedulerSpy(),
			settingsStore: store,
		)
	}

	private func makeStore() -> (sut: UserDefaultsInsomniacSettingsStore, cleanup: () -> Void) {
		let suiteName = "test.settings.\(UUID().uuidString)"
		let defaults = UserDefaults(suiteName: suiteName)!
		let sut = UserDefaultsInsomniacSettingsStore(key: "settings", defaults: defaults)
		return (sut, { defaults.removePersistentDomain(forName: suiteName) })
	}
}
