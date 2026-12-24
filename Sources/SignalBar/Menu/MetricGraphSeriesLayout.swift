import Foundation
import SignalBarCore

struct MetricGraphSeriesLayout {
    let point: MetricPoint?
    let contributions: [MetricBucketContribution]

    init(timeline: MetricTimeline, breakdown: MetricBreakdown?, selection: Date?) {
        let selected: MetricPoint? = if let selection {
            timeline.points.min {
                abs($0.date.timeIntervalSince(selection)) < abs($1.date.timeIntervalSince(selection))
            }
        } else {
            timeline.points.last { $0.value != nil || $0.hadFailure } ?? timeline.points.last
        }
        point = selected
        contributions = breakdown?.bucketDetails.first { $0.date == selected?.date }?.contributions ?? []
    }
}
