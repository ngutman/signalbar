import Charts
import SignalBarCore
import SwiftUI

struct MenuMetricGraphView: View {
    let timeline: MetricTimeline
    let point: MetricPoint?

    private var upperBound: Double {
        HistoryMetricRules.upperBound(for: timeline.metric, maxValue: timeline.points.compactMap(\.value).max() ?? 0)
    }

    private var lineStyle: LinearGradient {
        let bound = upperBound
        let stops = HistoryMetricRules.thresholdBands(for: timeline.metric).flatMap { band in
            let color = metricColor(for: band.quality)
            return [band.range.lowerBound, min(band.range.upperBound, bound)].map { value in
                Gradient.Stop(color: color, location: value / bound)
            }
        }
        return LinearGradient(stops: stops, startPoint: .bottom, endPoint: .top)
    }

    var body: some View {
        let style = lineStyle
        Chart {
            ForEach(timeline.points) { sample in
                if let value = sample.value {
                    AreaMark(x: .value("Time", sample.date), y: .value(timeline.metric.displayName, value))
                        .foregroundStyle(.linearGradient(
                            colors: [.accentColor.opacity(0.18), .accentColor.opacity(0.02)],
                            startPoint: .top, endPoint: .bottom))
                        .accessibilityHidden(true)
                    LineMark(x: .value("Time", sample.date), y: .value(timeline.metric.displayName, value))
                        .foregroundStyle(style)
                        .alignsMarkStylesWithPlotArea()
                        .lineStyle(StrokeStyle(lineWidth: 2, lineJoin: .round))
                        .accessibilityLabel(Text(sample.date, style: .time))
                        .accessibilityValue(formattedMetricValue(value, metric: timeline.metric))
                }
                if sample.hadFailure {
                    PointMark(x: .value("Time", sample.date), y: .value("Failure", 0.0))
                        .symbol(.diamond)
                        .symbolSize(26)
                        .foregroundStyle(MenuPalette.bad)
                        .accessibilityLabel("Probe failure")
                }
            }
            if let point {
                RuleMark(x: .value("Time", point.date))
                    .foregroundStyle(.secondary.opacity(0.4))
                    .accessibilityHidden(true)
                if let value = point.value {
                    PointMark(x: .value("Time", point.date), y: .value(timeline.metric.displayName, value))
                        .foregroundStyle(metricColor(for: point.qualityBand))
                        .symbolSize(52)
                        .accessibilityHidden(true)
                }
            }
        }
    }
}

extension View {
    func historyChart(snapshot: HistorySnapshot, timeline: MetricTimeline, selection: Binding<Date?>) -> some View {
        let values = timeline.points.compactMap(\.value)
        let bound = HistoryMetricRules.upperBound(for: timeline.metric, maxValue: values.max() ?? 0)
        let inset: CGFloat = timeline.metric == .reliability ? 18 : 5
        return chartXScale(domain: snapshot.startDate ... snapshot.endDate, range: .plotDimension(padding: inset))
            .chartYScale(domain: 0 ... bound)
            .chartYAxis {
                AxisMarks(position: .trailing, values: [0, bound / 2, bound]) { tick in
                    AxisGridLine()
                    if let value = tick.as(Double.self) {
                        AxisValueLabel {
                            Text(formattedMetricValue(value, metric: timeline.metric))
                                .monospacedDigit()
                        }
                    }
                }
            }
            .historyTimeAxis(window: snapshot.window)
            .chartXSelection(value: selection)
            .onHover { hovering in
                if !hovering {
                    selection.wrappedValue = nil
                }
            }
            .frame(height: 132)
            .overlay {
                if values.isEmpty || (values.count == 1 && timeline.metric != .reliability) {
                    Text(values.isEmpty ? "No samples yet" : "Waiting for more samples")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .allowsHitTesting(false)
                }
            }
            .accessibilityLabel("\(timeline.metric.displayName) history, \(snapshot.window.displayName)")
    }

    func historyTimeAxis(window: HistoryWindow) -> some View {
        chartXAxis {
            AxisMarks(values: .automatic(desiredCount: window == .oneMinute ? 3 : 4)) { tick in
                if let date = tick.as(Date.self) {
                    AxisValueLabel(collisionResolution: .greedy) {
                        Text(
                            date,
                            format: window == .oneMinute
                                ? .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).second(.twoDigits)
                                : .dateTime.hour().minute())
                            .monospacedDigit()
                            .fixedSize()
                    }
                }
            }
        }
    }
}
