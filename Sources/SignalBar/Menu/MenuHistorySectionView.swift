import SignalBarCore
import SwiftUI

struct MenuHistorySectionView: View {
    let store: HealthStore
    @State private var selection: Date?

    var body: some View {
        let snapshot = store.historySnapshot
        let metric = store.historyMetric
        VStack(alignment: .leading, spacing: 10) {
            selectors
            if metric == .overview {
                MenuOverviewTimelineGraphView(snapshot: snapshot)
                targetRows
            } else if let timeline = snapshot.timeline(for: metric) {
                let breakdown = snapshot.breakdown(for: metric)
                let layout = MetricGraphSeriesLayout(timeline: timeline, breakdown: breakdown, selection: selection)
                summary(timeline, point: layout.point)
                Group {
                    if metric == .reliability {
                        MenuReliabilityHistoryView(timeline: timeline, point: layout.point)
                    } else {
                        MenuMetricGraphView(timeline: timeline, point: layout.point)
                    }
                }
                .historyChart(snapshot: snapshot, timeline: timeline, selection: $selection)
                if let breakdown, !breakdown.series.isEmpty {
                    Divider()
                    contributors(layout.contributions, breakdown: breakdown)
                }
            }
        }
        .onChange(of: store.historyMetric) { selection = nil }
        .onChange(of: store.timelineWindow) { selection = nil }
        .onDisappear { selection = nil }
    }

    private var selectors: some View {
        HStack(spacing: 12) {
            Picker("Metric", selection: Binding(
                get: { store.historyMetric },
                set: { store.setHistoryMetric($0) }))
            {
                ForEach(HistoryMetric.allCases, id: \.self) { metric in
                    Text(metric.displayName).tag(metric)
                }
            }
            Picker("Window", selection: Binding(
                get: { store.timelineWindow },
                set: { store.setTimelineWindow($0) }))
            {
                ForEach(HistoryWindow.allCases, id: \.self) { window in
                    Text(window.displayName).tag(window)
                }
            }
            .frame(width: 174)
        }
        .pickerStyle(.segmented)
        .controlSize(.small)
        .labelsHidden()
    }

    private func summary(_ timeline: MetricTimeline, point: MetricPoint?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(timeline.metric.displayName)
                .font(.headline)
                .foregroundStyle(.primary)
            if let median = timeline.medianValue {
                Text("Median \(formattedMetricValue(median, metric: timeline.metric))")
            }
            Spacer()
            if let point, selection != nil {
                Text(MenuFormatters.historyTime.string(from: point.date))
            } else {
                Text("Latest")
            }
            Text(point?.value.map { formattedMetricValue($0, metric: timeline.metric) } ?? "No data")
                .font(.title3.bold())
                .foregroundStyle(metricColor(for: point?.qualityBand ?? .unavailable))
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    private func contributors(_ contributions: [MetricBucketContribution], breakdown: MetricBreakdown) -> some View {
        VStack(spacing: 3) {
            if breakdown.metric == .reliability {
                MenuReliabilityDetailView(contributions: contributions)
            }
            ForEach(breakdown.series) { series in
                let entry = contributions.first { $0.id == series.id }
                let value = entry?.value.map { formattedMetricValue($0, metric: breakdown.metric) }
                let band = entry?.qualityBand ?? .unavailable
                MenuReadingRow(
                    label: series.label,
                    value: value ?? "—",
                    color: entry?.hadFailure == true ? MenuPalette.bad : metricColor(for: band),
                    detail: entry?.failureText,
                    isWatched: series.isWatched)
            }
        }
    }

    @ViewBuilder private var targetRows: some View {
        let presentation = store.presentation
        let rows = presentation.targetRows + [presentation.watchedTargetRow].compactMap(\.self)
        if !rows.isEmpty {
            Divider()
            VStack(spacing: 3) {
                ForEach(rows) { row in
                    MenuReadingRow(
                        label: row.labelText,
                        value: row.statusText,
                        color: MenuPalette.target(row.tone),
                        detail: row.detailText)
                }
            }
        }
    }
}
