# Changelog

All notable changes to this project will be documented in this file.

The format is inspired by [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project follows semantic versioning once public release tags begin.

## [Unreleased]

## [0.3.0] - 2026-12-24

### Added
- native macOS 26 Liquid Glass popover with four semantic layer tiles (`Link`, `DNS`, `Internet`, `Quality`), circular glass quick actions, and a right-click / Control-click context menu
- interactive Swift Charts for `Ping`, `Jitter`, `Reliability`, and `Overview` with synchronized hover scrubbing and per-target contributor readings
- native macOS 26 grouped `Form` panes and `Tab` navigation in `Settings…`
- multi-line diagnostic summary export including `Paused` / `Stale` status
- cancellable `dnssd` (`DNSServiceGetAddrInfo`) DNS probing with literal-IP short-circuiting and dual-stack handling
- recency-aware outage recovery for `DNS`, `Internet`, and `Quality`

### Changed
- bumped minimum supported platform to **macOS 26+** (Swift 6.2)
- replaced legacy `NSImage.lockFocus()` rendering with `NSImage(size:flipped:drawingHandler:)` and wired status item accessibility labels
- replaced `@unchecked Sendable` + `NSLock` synchronization in probe runners with `Synchronization.Mutex`
- updated README, documentation, and Light/Dark screenshots

### Fixed
- scaled `SnapshotFreshnessPolicy` dynamically with the active refresh cadence so slow custom intervals no longer trigger false `Stale` states
- fixed `scripts/package_app.sh` binary resolution under Swift 6.4 using `swift build --show-bin-path`
- prevented `.transient` popover click-to-close from immediately reopening and routed popover keyboard shortcuts to SignalBar
- prevented `1m` X-axis tick labels from clipping on 12-hour locales

### Tested
- `./scripts/lint.sh` (SwiftFormat `0.58.7` + SwiftLint)
- `swift build` & `swift test` (109 passed)
- 12-scenario network fault & performance verification in a macOS 26 Tart VM
- local notarized GitHub release packaging, stapling, Gatekeeper verification, and publishing

## [0.2.1] - 2026-03-30

### Fixed
- prevent stalled DNS/HTTP probe sweeps from leaving the app stale while the engine hot-spins on overdue work

### Tested
- `./scripts/lint.sh`
- `swift test`
- local notarized GitHub release packaging and publishing

## [0.2.0] - 2026-03-29

### Added
- dedicated `Settings…` window with General, Display, Targets, and About panes
- launch-at-login support from the General settings pane
- refresh cadence presets plus a custom manual interval setting
- larger default settings window sizing so the current panes fit more comfortably

### Changed
- moved release-flow details out of the main README into `docs/releasing.md`
- refreshed the README screenshot and documentation copy
- aligned CI/local validation guidance with the actual GitHub Actions workflow

### Fixed
- fixed CI lint failures in the custom cadence implementation

### Tested
- `./scripts/lint.sh`
- shell syntax validation for the CI-checked scripts
- `swift build`
- `swift test`
- GitHub Actions CI on `main`

## [0.1.0] - 2026-03-29

### Added
- initial public-source prototype of the SignalBar macOS menu bar app
- live path, DNS, internet, and quality diagnosis model
- watched target support and service-specific issue distinction
- rolling in-memory history graphs and preview scenarios
- source-based packaging, signing, screenshot, notarization, and local release scripts
- a custom app icon asset set and packaged app icon generation
- local GitHub release publishing scripts for notarized builds
- public documentation for development, architecture, privacy, status, and release flow
- GitHub Actions CI, issue templates, PR template, and repo metadata scaffolding

### Changed
- refactored the app into smaller builders, stores, menu views, and snapshot helpers
- changed the default toolbar icon to segmented lines
- removed user-facing preview/debug controls from the app UI
- fixed the history metric menu resizing bug so the menu shrinks and grows with content
- added real pause/resume behavior and stale-state dimming
- extracted probe scheduling policy from `HealthEngine`

### Tested
- `swift build`
- `swift test`
- SwiftFormat / SwiftLint validation
- menu bar smoke launch via `run-menubar.sh`
- local signed release packaging and verification
- notarized public release packaging, stapling, Gatekeeper verification, and GitHub release publishing
