//
//  Copyright © 2026 Jesús Alfredo Hernández Alarcón. All rights reserved.
//

import Insomniac
import SwiftUI

/// Who turned the app on.
struct ActivationSourcePill: View {
	let source: Insomniac.ActivationSource

	var body: some View {
		Label {
			Text(source.titleKey)
		} icon: {
			Image(systemName: source.systemSymbolName)
		}
		.font(.caption.weight(.medium))
		.labelStyle(.titleAndIcon)
		.foregroundStyle(.abyssAccent)
		.padding(.horizontal, 10)
		.padding(.vertical, 5)
		.accessibilityLabel(Text(source.titleKey))
		.background(Color.abyssAccent.opacity(0.14), in: .capsule)
	}
}

// MARK: - Presentation

extension Insomniac.ActivationSource {
	var titleKey: LocalizedStringKey {
		switch self {
		case .menuBar: "activation_source_pill_menu_bar"
		case .mainWindow: "activation_source_pill_main_window"
		case .globalShortcut: "activation_source_pill_keyboard_shortcut"
		case .shortcutsIntent: "activation_source_pill_shortcuts"
		case .automation: "activation_source_pill_automation"
		}
	}

	var systemSymbolName: String {
		switch self {
		case .menuBar: "menubar.rectangle"
		case .mainWindow: "macwindow"
		case .globalShortcut: "keyboard"
		case .shortcutsIntent: "command.square.fill"
		case .automation: "gearshape.2.fill"
		}
	}
}
