//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. Licensed under the MIT license.
//

import AppRules
import SwiftUI

struct AppRulesSection: View {
	let appRulesEvaluator: any AppRulesEvaluator
	let availableApps: () -> [AppInfo]
	@State private var showingAppPicker = false

	var body: some View {
		VStack(alignment: .leading, spacing: 8) {
			HStack {
				SectionTitle("apprules_title", systemImage: "app.badge")
				Spacer()
				Button { showingAppPicker = true } label: {
					Image(systemName: "plus")
				}
				.roundButton()
			}

			Text("apprules_desc")
				.font(Font.callout)
				.foregroundStyle(.abyssSecondary)

			if appRulesEvaluator.rules.isEmpty {
				Text("apprules_empty")
					.font(Font.callout)
					.foregroundStyle(.abyssSecondary)
					.padding(.vertical, 4)
			} else {
				ForEach(appRulesEvaluator.rules) { rule in
					AppRuleRow(
						rule: rule,
						onToggle: { appRulesEvaluator.updateRule($0) },
						onDelete: { appRulesEvaluator.removeRule(id: $0) },
					)
				}
			}
		}
		.card()
		.sheet(isPresented: $showingAppPicker) {
			AppPickerView(
				availableApps: availableApps,
				onSelect: { bundleID, name in
					appRulesEvaluator.addRule(AppRule(bundleIdentifier: bundleID, displayName: name))
					showingAppPicker = false
				},
				onCancel: { showingAppPicker = false },
			)
		}
	}
}

// MARK: - AppRuleRow

private struct AppRuleRow: View {
	let rule: AppRule
	let onToggle: (AppRule) -> Void
	let onDelete: (UUID) -> Void

	var body: some View {
		HStack(spacing: 8) {
			VStack(alignment: .leading, spacing: 2) {
				Text(rule.displayName)
					.font(.system(size: 11, weight: .medium))
				Text(rule.bundleIdentifier)
					.font(.system(size: 10))
					.foregroundStyle(.abyssSecondary)
			}

			Spacer()

			Toggle("", isOn: Binding(
				get: { rule.isEnabled },
				set: { newValue in
					var updated = rule
					updated.isEnabled = newValue
					onToggle(updated)
				},
			))
			.toggleStyle(.switch)
			.controlSize(.mini)
			.labelsHidden()

			Button {
				onDelete(rule.id)
			} label: {
				Image(systemName: "minus.circle.fill")
					.foregroundStyle(.abyssDanger)
			}
			.buttonStyle(.plain)
		}
		.padding(.vertical, 2)
	}
}
