//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import Schedule
import SwiftUI

struct ScheduleSection: View {
	let scheduleEvaluator: any ScheduleEvaluator
	@State private var isAddingRule = false

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				SectionTitle("schedule_title", systemImage: "calendar")
				Spacer()
				Button { isAddingRule = true } label: {
					Image(systemName: "plus")
				}
				.roundButton()
			}

			Text("schedule_desc")
				.font(Font.callout)
				.foregroundStyle(.abyssSecondary)

			if scheduleEvaluator.rules.isEmpty {
				Text("schedule_empty")
					.font(Font.callout)
					.foregroundStyle(.abyssSecondary)
					.padding(.vertical, 4)
			} else {
				ForEach(scheduleEvaluator.rules) { rule in
					ScheduleRuleRow(
						rule: rule,
						onUpdate: { scheduleEvaluator.updateRule($0) },
						onDelete: { scheduleEvaluator.removeRule(id: $0) },
					)
				}
			}
		}
		.card()
		.sheet(isPresented: $isAddingRule) {
			ScheduleRuleEditor(
				rule: ScheduleRule(),
				onSave: { rule in
					scheduleEvaluator.addRule(rule)
					isAddingRule = false
				},
				onCancel: { isAddingRule = false },
			)
		}
	}
}

// MARK: - ScheduleRuleRow

private struct ScheduleRuleRow: View {
	let rule: ScheduleRule
	let onUpdate: (ScheduleRule) -> Void
	let onDelete: (UUID) -> Void

	var body: some View {
		HStack(spacing: 8) {
			VStack(alignment: .leading, spacing: 2) {
				Text(timeRangeText)
					.monospacedDigit()
				Text(weekdayText)
					.font(.callout)
					.foregroundStyle(.abyssSecondary)
			}

			Spacer()

			Toggle("", isOn: Binding(
				get: { rule.isEnabled },
				set: { newValue in
					var updated = rule
					updated.isEnabled = newValue
					onUpdate(updated)
				},
			))
			.toggleStyle(.switch)
			.controlSize(.small)
			.labelsHidden()
			.accessibilityLabel(Text(verbatim: "\(timeRangeText), \(weekdayText)"))

			Button(role: .destructive) {
				onDelete(rule.id)
			} label: {
				Label("rule_delete", systemImage: "trash")
			}
			.labelStyle(.iconOnly)
			.buttonStyle(.borderless)
			.foregroundStyle(.abyssDanger)
		}
		.padding(.vertical, 2)
	}

	private var weekdayText: String {
		rule.weekdays.sorted().map(\.shortLabel).joined(separator: ", ")
	}

	private var timeRangeText: String {
		let start = dateFrom(hour: rule.startHour, minute: rule.startMinute)
		let end = dateFrom(hour: rule.endHour, minute: rule.endMinute)
		let format = Date.FormatStyle(date: .omitted, time: .shortened)
		return "\(start.formatted(format)) – \(end.formatted(format))"
	}
}

private func dateFrom(hour: Int, minute: Int) -> Date {
	var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
	components.hour = hour
	components.minute = minute
	return Calendar.current.date(from: components) ?? Date()
}

// MARK: - ScheduleRuleEditor

private struct ScheduleRuleEditor: View {
	@State var rule: ScheduleRule
	let onSave: (ScheduleRule) -> Void
	let onCancel: () -> Void

	@State private var startTime = Date()
	@State private var endTime = Date()

	private var editedRule: ScheduleRule {
		var edited = rule
		edited.startHour = Calendar.current.component(.hour, from: startTime)
		edited.startMinute = Calendar.current.component(.minute, from: startTime)
		edited.endHour = Calendar.current.component(.hour, from: endTime)
		edited.endMinute = Calendar.current.component(.minute, from: endTime)
		return edited
	}

	var body: some View {
		VStack(spacing: 16) {
			Text("schedule_add_title")
				.font(.headline)

			VStack(alignment: .leading, spacing: 8) {
				Text("schedule_days")
					.font(.subheadline)

				HStack(spacing: 4) {
					ForEach(Weekday.allCases, id: \.rawValue) { day in
						WeekdayButton(
							day: day,
							isSelected: rule.weekdays.contains(day),
							onToggle: {
								if rule.weekdays.contains(day) {
									rule.weekdays.remove(day)
								} else {
									rule.weekdays.insert(day)
								}
							},
						)
					}
				}
			}

			HStack {
				VStack(alignment: .leading) {
					Text("schedule_start_time")
						.font(.subheadline)
					DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
						.labelsHidden()
				}
				Spacer()
				VStack(alignment: .leading) {
					Text("schedule_end_time")
						.font(.subheadline)
					DatePicker("", selection: $endTime, displayedComponents: .hourAndMinute)
						.labelsHidden()
				}
			}

			if !editedRule.coversTime {
				Label("schedule_same_time_hint", systemImage: "exclamationmark.triangle.fill")
					.font(.callout)
					.foregroundStyle(.abyssWarning)
					.frame(maxWidth: .infinity, alignment: .leading)
			}

			HStack {
				Button("schedule_cancel", action: onCancel)
					.secondaryButton()
					.keyboardShortcut(.cancelAction)

				Spacer()

				Button("schedule_save") {
					onSave(editedRule)
				}
				.primaryButton()
				.keyboardShortcut(.defaultAction)
				.disabled(rule.weekdays.isEmpty || !editedRule.coversTime)
			}
		}
		.padding(20)
		.frame(width: 380)
		.abyssRoot()
		.onAppear {
			startTime = dateFrom(hour: rule.startHour, minute: rule.startMinute)
			endTime = dateFrom(hour: rule.endHour, minute: rule.endMinute)
		}
	}
}

// MARK: - WeekdayButton

private struct WeekdayButton: View {
	let day: Weekday
	let isSelected: Bool
	let onToggle: () -> Void

	var body: some View {
		Button(action: onToggle) {
			Text(day.shortLabel)
				.font(.caption.weight(.medium))
				.lineLimit(1)
				.minimumScaleFactor(0.8)
				.frame(maxWidth: .infinity, minHeight: 28)
				.background(isSelected ? Color.abyssFill : Color.clear, in: .capsule)
				.foregroundStyle(isSelected ? .white : .primary)
				.overlay(Capsule().stroke(.secondary.opacity(0.3), lineWidth: 1))
				.contentShape(.capsule)
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(isSelected ? .isSelected : [])
	}
}
