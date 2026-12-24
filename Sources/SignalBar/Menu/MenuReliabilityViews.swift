import Charts
import SignalBarCore
import SwiftUI

struct MenuReliabilityHistoryView: View {
    let timeline: MetricTimeline
    let point: MetricPoint?

    var body: some View {
        Chart {
            ForEach(timeline.points) { sample in
                if let value = sample.value {
                    BarMark(
                        x: .value("Time", sample.date),
                        y: .value("Success", value),
                        width: .fixed(min(32, 300 / CGFloat(max(1, timeline.points.count)))))
                        .foregroundStyle(metricColor(for: HistoryMetricRules.qualityBand(
                            for: .reliability,
                            value: value)))
                        .opacity(sample.id == point?.id ? 1 : 0.7)
                        .cornerRadius(3)
                        .accessibilityLabel(Text(sample.date, style: .time))
                        .accessibilityValue(HistoryModeDisplayLogic.reliabilityValueText(value))
                    if value == 0 {
                        PointMark(x: .value("Time", sample.date), y: .value("Success", value))
                            .foregroundStyle(MenuPalette.bad)
                            .accessibilityHidden(true)
                    }
                }
            }
            if let point {
                RuleMark(x: .value("Time", point.date))
                    .foregroundStyle(.primary.opacity(0.45))
                    .accessibilityHidden(true)
            }
        }
    }
}

struct MenuReliabilityDetailView: View {
    let contributions: [MetricBucketContribution]

    var body: some View {
        let controls = contributions.filter { !$0.isWatched }
        let summary = HistoryModeDisplayLogic.reliabilityContributionSummary(for: controls)
        HStack {
            Text("Control targets")
            Spacer()
            if summary.totalCount == 0 {
                Text("No data")
            } else {
                Text([
                    "\(summary.healthyCount) healthy",
                    "\(summary.degradedCount) degraded",
                    "\(summary.failingCount) failing",
                    "\(summary.unavailableCount) pending"
                ].joined(separator: " · "))
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .combine)
    }
}
