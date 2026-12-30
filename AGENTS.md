# Insomnio

A macOS menu bar app that keeps the Mac awake.

## Project commands

- Platform: macos
- Build: `xcodebuild build -project Insomnio.xcodeproj -scheme Insomnio -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO`
- Fast tests: `swift test --package-path InsomnioKit`
- Slow tests: `xcodebuild test -project Insomnio.xcodeproj -scheme Insomnio -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO`
- Skip tests for: `README.md`
- Format: `../../scripts/swift-format.sh <file.swift>...`
- Tickets: plane, project INS
- CI: github-actions
