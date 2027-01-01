//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRules
import Insomniac
import Schedule
import SwiftUI

struct DashboardSettingsView: View {
	@Bindable var insomniac: Insomniac
	let scheduleEvaluator: any ScheduleEvaluator
	let appRulesEvaluator: any AppRulesEvaluator
	@Binding var selection: SettingsDestination

	private var modeLabel: LocalizedStringKey {
		insomniac.mode == .moveCursor ? "mode_move_cursor" : "mode_prevent_sleep"
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 14) {
				HeroCard(insomniac: insomniac)

				NextUpCard(
					insomniac: insomniac,
					scheduleRulesCount: scheduleEvaluator.rules.count,
					onManageSchedule: { selection = .automation },
				)

				monitor

				TimelineView(.periodic(from: .now, by: 60)) { context in
					RecentActivityCard(
						events: insomniac.recentActivations,
						isActive: insomniac.isActive,
						now: context.date,
					)
				}
			}
			.page()
		}
	}

	private var monitor: some View {
		HStack(spacing: 14) {
			MetricTile(title: "settings_dashboard_mode", value: Text(modeLabel))
			ruleTile(title: "schedule_title", count: scheduleEvaluator.rules.count, action: "hero_add_schedule")
			ruleTile(title: "apprules_title", count: appRulesEvaluator.rules.count, action: "hero_add_rule")
		}
		.fixedSize(horizontal: false, vertical: true)
	}

	@ViewBuilder
	private func ruleTile(title: LocalizedStringKey, count: Int, action: LocalizedStringKey) -> some View {
		if count > 0 {
			MetricTile(title: title, value: Text(verbatim: "\(count)"))
		} else {
			Button {
				selection = .automation
			} label: {
				MetricTile(title: title, value: Text("\(Image(systemName: "plus")) \(Text(action))").foregroundStyle(.abyssAccent))
					.contentShape(.rect)
			}
			.buttonStyle(.plain)
		}
	}
}

private struct MetricTile: View {
	let title: LocalizedStringKey
	let value: Text

	var body: some View {
		VStack(alignment: .leading, spacing: 6) {
			Text(title)
				.font(.caption.weight(.medium))
				.foregroundStyle(.abyssSecondary)

			value
				.font(.system(.title3, design: .rounded, weight: .semibold))
				.monospacedDigit()
				.lineLimit(2)
				.minimumScaleFactor(0.8)
		}
		.frame(maxHeight: .infinity, alignment: .top)
		.card(padding: 14)
	}
}

#if DEBUG
#Preview {
	@Previewable @State var selection: SettingsDestination = .dashboard
	DashboardSettingsView(
		insomniac: Insomniac(
			mouseMover: MouseMoverPreviewStub(),
			sleepPreventer: SleepPreventerPreviewStub(),
			timerScheduler: TimerSchedulerPreviewStub(),
		),
		scheduleEvaluator: ScheduleEvaluatorPreviewStub(),
		appRulesEvaluator: AppRulesEvaluatorPreviewStub(),
		selection: $selection,
	)
	.frame(width: 760, height: 640)
}
#endif
