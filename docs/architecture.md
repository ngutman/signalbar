# SignalBar architecture

SignalBar targets macOS 26 or later and uses two Swift modules.

- `SignalBarCore` — domain models, path monitoring, probing, aggregation, history, and diagnosis
- `SignalBar` — app lifecycle, store layer, status item integration, toolbar icon rendering, menu UI, and settings UI

This keeps probing and diagnosis testable while letting the app layer stay focused on state mapping and presentation.

## Module layout

```text
Sources/
  SignalBarCore/
    Engine/
    History/
    Models/
    Path/
    Probing/
    Snapshot/
  SignalBar/
    App/
    Icon/
    Menu/
    Settings/
    StatusItem/
    Store/
Tests/
  SignalBarCoreTests/
  SignalBarTests/
```

## Runtime flow

```text
NWPathMonitor
   ↓
PathMonitorService
   ↓
HealthEngine (actor)
   ├─ DNSProbeRunner
   ├─ HTTPProbeRunner
   ├─ ProbeScheduler
   └─ ProbeHistoryStore
   ↓
HealthSnapshot
   ↓
HealthStore (@MainActor, @Observable)
   ├─ ToolbarVisualStateBuilder
   └─ MenuPresentationBuilder
   ↓
StatusItemController / SettingsWindowController / SwiftUI popover + grouped settings forms / IconRenderer
```

## Design rules

### 1. Four semantic bars are fixed
The toolbar bars always mean:
1. Link
2. DNS
3. Internet
4. Quality

### 2. Core internet health and watched-service health are separate
A watched target failure should not make the core internet bars look broken when the control targets still look healthy.

### 3. UI should not talk directly to probing primitives
SwiftUI views and status item code should consume derived state such as:
- `HealthSnapshot`
- `ToolbarVisualState`
- `StatusPresentation`

### 4. Diagnosis rules should stay testable
Layer evaluation, diagnosis precedence, metric thresholds, and history aggregation are kept in pure or nearly-pure helpers under `SignalBarCore` where practical.

## Key app-layer pieces

### `HealthStore`
The main observable store that:
- starts the engine
- consumes `AsyncStream<HealthSnapshot>`
- persists lightweight settings via `SettingsStore`
- applies `SnapshotFreshnessPolicy` to connected live snapshots using `max(30, 2 * controlInterval + 5)` seconds. The scheduler and freshness policy share `ProbeCadenceConfiguration.controlInterval`
- exposes actions like refresh, pause, and resume

### `StatusItemController`
The status button exposes the toolbar accessibility label. A primary click toggles a transient `NSPopover` with a SwiftUI hosting controller that follows the content’s preferred size. Opening it can request an asynchronous refresh when live data is missing, stale or unhealthy. Secondary clicks and Control-clicks build a compact `NSMenu`. Both surfaces dispatch the same actions.

### History and diagnostics
The Liquid Glass popover presents four fixed layer tiles and a shared history toolbar. Swift Charts renders area and line marks for latency and jitter, success bars for reliability and horizontal intervals for Overview. A single selected time drives the highlighted sample, header and contributor details. `HistoryMetricRules` owns the thresholds and vertical scale. `DiagnosticSummaryBuilder` formats the current presentation for the clipboard.

### `SettingsWindowController`
Owns the dedicated AppKit-backed settings window that hosts grouped SwiftUI forms for General, Display, Targets and About.

### `LaunchAtLoginController`
Wraps `SMAppService.mainApp` so the store and settings UI can manage launch-at-login state without talking to Service Management directly from SwiftUI views.

### `ToolbarVisualStateBuilder`
Maps domain snapshots and one-minute history into the compact toolbar icon contract.

### `MenuPresentationBuilder`
Maps a domain snapshot into user-facing menu copy and row state.

## Key core-layer pieces

### `HealthEngine`
An actor that coordinates:
- path updates
- DNS sweeps
- HTTP sweeps
- history recording
- snapshot emission

### Probes and history
DNS probes use cancellable `dnssd` (`DNSServiceGetAddrInfo`) resolution serialized on a dedicated dispatch queue with a mutex-protected continuation and literal-IP short-circuiting. Each HTTP request uses its own delegate with mutex-protected task metrics. Layer status evaluation includes recency-aware recovery so clean sweeps recover from outages without waiting for the entire rolling buffer to evict old failures. `ProbeHistoryStore` derives headline measurements and failure marks from controls. It retains a separate watched flag for contributor rows, including when a watched label matches a control.

### `ProbeScheduler`
Tracks which probe targets are due for DNS and HTTP work.

### Snapshot builders / helpers
SignalBar currently composes snapshots from smaller helpers such as:
- `PathDNSHealthSnapshotBuilder`
- `PathOnlyHealthSnapshotBuilder`
- `LayerStatusEvaluator`
- `LayerSnapshotFactory`
- `DiagnosisResolver`
- `SnapshotStatistics`
- `TargetHealthFactory`

## Testing strategy

The repository emphasizes deterministic tests around:
- diagnosis precedence
- layer aggregation
- stale state behavior
- history calculations
- store persistence
- toolbar/menu mapping
- menu rendering size expectations

See `Tests/SignalBarCoreTests` and `Tests/SignalBarTests` for current coverage.
