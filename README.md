# Insomnio

A macOS menu-bar utility that keeps your Mac awake by simulating user activity or creating a power assertion.

## Screenshots

Insomnio follows the appearance of macOS, dark or light.

| Dark | Light |
|:---:|:---:|
| <img src="docs/screenshots/dashboard-dark.webp" width="410" alt="Dashboard in dark mode, active, with the last 24 hours"> | <img src="docs/screenshots/dashboard-light.webp" width="410" alt="Dashboard in light mode, active, with the last 24 hours"> |

| Keep Awake | Automation |
|:---:|:---:|
| <img src="docs/screenshots/keep-awake.webp" width="410" alt="Keep Awake settings: mode, interval and cursor pattern"> | <img src="docs/screenshots/automation.webp" width="410" alt="Automation settings: auto-stop timer, schedule and per-app rules"> |

<p align="center">
  <img src="docs/screenshots/menu-bar.webp" width="259" alt="Menu bar panel while Insomnio is active">
</p>

## Features

- **Move Cursor** -- periodically moves the mouse in a configurable pattern (nudge, circle, zigzag, random) and returns it to its original position.
- **Prevent Sleep** -- creates an IOKit power assertion to keep macOS awake without touching the cursor.
- **Only when idle** -- in Move Cursor mode, skips the movement while you are actively using your Mac.
- **Pause on battery** -- automatically pauses when not plugged in to save battery.
- **Auto-stop timer** -- stops after a chosen duration (30 min, 1h, 2h, 4h).
- **Schedule rules** -- activate on specific days and time ranges, including overnight spans.
- **Per-app rules** -- activate when specific applications are running.
- **Global shortcut** -- toggle with `Control + Option + Command + I`.
- **Launch at login** -- start automatically via `SMAppService`.
- **Menu bar popover** -- quick access from the status bar with a live icon indicator.

## Requirements

| Requirement | Version |
|---|---|
| macOS | 26.0+ |
| Swift | 6.2 |
| Xcode | 26+ |

## Architecture

The app target holds the UI and connects the parts. The logic lives in the `InsomnioKit` Swift package, with one module for each feature:

```
Insomnio/                   -- App target
  UI/                       -- SwiftUI views and view modifiers
  Intents/                  -- App Intents for Shortcuts
  AppDependencies.swift     -- Composition Root
  AppCoordinator.swift      -- App startup and navigation
InsomnioKit/
  Sources/<Module>/         -- Protocols, models and platform implementations
  Sources/<Module>Testing/  -- Test doubles for a module
  Tests/<Module>Tests/      -- Module tests
InsomnioTests/              -- App target tests
```

Dependencies are injected as protocols. Concrete implementations are created in the Composition Root (`AppDependencies.create()`).

### Feature modules

| Module | Purpose |
|---|---|
| **Insomniac** | Core keep-awake engine with mode, interval, and cursor pattern |
| **AutoStop** | Timer that automatically stops Insomniac after a duration |
| **Automation** | Coordinator that evaluates schedule and app rules to toggle Insomniac |
| **Schedule** | Time-based rules with weekday and hour/minute ranges |
| **AppRules** | Rules that activate based on running applications |
| **RuleStore** | Generic persistence for any `Codable` rule type |
| **CursorPattern** | Strategy pattern with four cursor movement implementations |
| **Shortcut** | Global keyboard shortcut registration |
| **LaunchAtLogin** | Launch-at-login via SMAppService |
| **AccessibilityPermission** | Checks and requests the Accessibility permission |
| **AutoUpdate** | App updates with Sparkle |
| **TimerScheduler** | Timer abstraction, so tests control time |

## Testing

Tests use **Swift Testing** (`@Test`) with spy and stub doubles. The rule store tests use temporary `UserDefaults` suites.

```bash
swift test --package-path InsomnioKit
```

```bash
xcodebuild test -project Insomnio.xcodeproj -scheme Insomnio -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO
```

The first command runs the package tests. The second one runs the app tests.

Memory leak tracking is included via an `assertNoLeaks` helper that uses `autoreleasepool` and weak references.

## Building

```bash
git clone https://github.com/AlfredoHernandez/Insomnio.git
cd Insomnio
open Insomnio.xcodeproj
```

The project is set to the author's Apple team. To run it, open **Signing & Capabilities** of the **Insomnio** target and choose your own team, or **Sign to Run Locally**. Then select the **Insomnio** scheme and run (Cmd+R).

## License

Insomnio is available under the [MIT license](LICENSE).
