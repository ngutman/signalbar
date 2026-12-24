import Charts
import SignalBarCore
import SwiftUI

struct MenuOverviewTimelineGraphView: View {
    let snapshot: HistorySnapshot

    var body: some View {
        Chart {
            ForEach(snapshot.layerTimelines) { timeline in
                ForEach(timeline.segments) { segment in
                    BarMark(
                        xStart: .value("Start", segment.startDate),
                        xEnd: .value("End", segment.endDate),
                        y: .value("Layer", timeline.layer.displayName),
                        height: .ratio(0.65))
                        .foregroundStyle(MenuPalette.layer(segment.status))
                        .accessibilityLabel("\(timeline.layer.displayName), \(segment.status.displayName)")
                        .accessibilityValue(Text(segment.startDate ... segment.endDate))
                }
            }
        }
        .chartXScale(domain: snapshot.startDate ... snapshot.endDate)
        .chartYScale(domain: HealthLayer.allCases.map(\.displayName))
        .chartYAxis {
            AxisMarks(preset: .aligned, position: .leading) { _ in
                AxisValueLabel(centered: true)
            }
        }
        .historyTimeAxis(window: snapshot.window)
        .frame(height: 156)
        .accessibilityLabel("Network layers over \(snapshot.window.displayName)")
    }
}
