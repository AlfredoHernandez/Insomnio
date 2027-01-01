//
//  Copyright © 2027 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Schedule
import Testing

struct ScheduleRuleTests {
	@Test
	func `Rule whose start equals its end covers no time`() {
		let rule = ScheduleRule(weekdays: [.monday], startHour: 9, startMinute: 30, endHour: 9, endMinute: 30)

		#expect(rule.coversTime == false)
	}

	@Test(arguments: [(9, 0, 18, 0), (22, 0, 6, 0), (9, 0, 9, 1)])
	func `Rule whose start differs from its end covers time`(startHour: Int, startMinute: Int, endHour: Int, endMinute: Int) {
		let rule = ScheduleRule(weekdays: [.monday], startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute)

		#expect(rule.coversTime == true)
	}

	@Test
	func `Each weekday has its own short label`() {
		let labels = Weekday.allCases.map(\.shortLabel)

		#expect(Set(labels).count == 7)
	}
}
