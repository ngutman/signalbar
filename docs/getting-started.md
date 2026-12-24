# SignalBar getting started

## Current state

SignalBar requires **macOS 26 or later**. Building from source requires Swift 6.2 or later and the macOS 26 SDK or newer.

The current build includes:
- a runnable macOS menu bar app
- live path monitoring via `NWPathMonitor`
- live DNS probing against default control targets
- live HTTPS probing for internet reachability
- derived quality signals from latency, jitter, and reliability
- rolling in-memory timeline history
- watched target support
- refresh cadence presets plus a custom manual interval from `Settings… -> General`
- launch at login from `Settings… -> General`
- a dedicated settings window for display, targets, and app-level preferences
- source-based packaging, signing, and local release verification scripts

## Build from source

From the repository root:

```bash
swift build
swift test
./scripts/lint.sh
```

## Run the menu bar app

```bash
./run-menubar.sh
```

Stop it with:

```bash
./stop-menubar.sh
```

## Build a local signed release

```bash
./scripts/release_local.sh
```

This writes artifacts under `dist/` and verifies the packaged bundle locally.

## Toolbar display modes

SignalBar currently supports two toolbar icon styles.

### Segmented lines
The default mode uses four equal-height segments:
1. **Link**
2. **DNS**
3. **Internet**
4. **Quality**

Examples:
- healthy: all four segments filled
- DNS issue: link healthy, DNS failed, later segments unavailable
- internet issue: link and DNS healthy, internet failed, quality unavailable
- quality issue: first three healthy, quality degraded
- watched service issue: core segments healthy with a small badge

In live mode, segment fill reflects the **average quality of the past minute** rather than only the latest instant.

### Semantic bars
This alternative mode uses ascending heights for the same four layers.

## Toolbar color styles

### Monochrome
- default
- system-style appearance
- lowest visual noise

### Muted accents
- healthy layers stay neutral
- degraded layers use restrained orange
- failed layers use restrained red
- watched-service badge uses blue

## What to expect

When the app launches:
- a menu bar icon appears
- the app uses live path monitoring by default
- clicking the icon toggles a Liquid Glass popover with the diagnosis and four layer tiles
- persistent preferences live under `Settings…`
- launch at login is available from `Settings… -> General`
- refresh cadence is available from `Settings… -> General -> Monitoring`, including a `Custom` manual interval
- the chosen refresh cadence, custom interval, display mode, color style, watched target, and paused state are persisted between launches
- launch-at-login state is managed by macOS Login Items rather than a separate SignalBar preference

## Quick actions

Use the four header buttons to refresh, pause or resume automatic probing, copy a diagnostic summary, or open Settings. The footer shows the age of the last update, Settings and Quit. Clicking outside dismisses the popover. Right-click or Control-click the icon for the same actions and Quit.

The copied text includes your diagnosis, interface and IP capabilities, layer readings and target names. Review the names before sharing. A watched service appears separately from the public controls.

**Paused** keeps the last reading visible. Manual refresh still works. **Stale** means a connected path has gone at least two probe intervals plus five seconds without an update, with a minimum threshold of 30 seconds. A custom interval of 300 seconds gives a 605-second threshold.

## History views

Select a metric and time range above the chart. The header shows the window median and latest reading. Hover over a numeric chart to inspect a time bucket and its contributors. Move away to return to the latest reading.

- **Ping** measures successful HTTPS request duration in milliseconds.
- **Jitter** shows how much the timings vary. Red diamonds on either line chart mark control probe failures.
- **Reliability** shows success percentages from 0% to 100%. The breakdown counts controls separately from the watched service.
- **Overview** shows the four layers over time with current target readings below.

### How to read Overview
`Overview` is a per-layer status timeline, not a numeric bar chart.

- each row is one layer: **Link**, **DNS**, **Internet**, or **Quality**
- the X-axis is time across the selected window
- green means healthy
- orange means degraded
- red means failed
- gray means pending or unavailable

This answers: **which layer changed first, and for how long?**

Available timeline ranges:
- **1m** (default)
- **5m**
- **15m**
- **60m**

## Watched target

SignalBar supports a basic watched-target flow from `Settings… -> Targets`.

You can:
- add a watched target URL
- edit the watched target
- remove the watched target

When the core internet path looks healthy but the watched target fails, SignalBar surfaces a **service-specific issue** and shows the watched-target badge in the toolbar.

## Settings window

The grouped Settings window has four panes.
- **General** — launch at login, refresh cadence including `Custom`, and pause probing
- **Display** — toolbar icon and color style
- **Targets** — watched-target configuration
- **About** — app links and build/version information

## More docs

- [README](../README.md)
- [Development](development.md)
- [Architecture](architecture.md)
- [Privacy](privacy.md)
- [Status](status.md)
- [Releasing](releasing.md)
