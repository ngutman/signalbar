import Foundation
@testable import SignalBar
import SignalBarCore
import XCTest

final class MetricGraphSeriesLayoutTests: XCTestCase {
    func test_hoverSnapsHeaderAndContributorsToSameBucketAcrossMetrics() throws {
        let snapshot = PreviewScenario.watchedServiceIssue.historySnapshot(window: .oneMinute, updatedAt: .now)
        for metric in [HistoryMetric.ping, .jitter, .reliability] {
            let timeline = try XCTUnwrap(snapshot.timeline(for: metric))
            let breakdown = try XCTUnwrap(snapshot.breakdown(for: metric))
            let layout = MetricGraphSeriesLayout(
                timeline: timeline,
                breakdown: breakdown,
                selection: timeline.points[1].date.addingTimeInterval(1))
            XCTAssertEqual(layout.point, timeline.points[1])
            XCTAssertEqual(layout.contributions, breakdown.bucketDetails[1].contributions)
            XCTAssertEqual(layout.contributions.filter(\.isWatched).map(\.label), ["GitHub"])
        }
    }

    func test_latestFailureDoesNotFallBackToEarlierSuccessfulReading() throws {
        let snapshot = PreviewScenario.internetFailure.historySnapshot(window: .oneMinute, updatedAt: .now)
        let timeline = try XCTUnwrap(snapshot.pingTimeline)
        let layout = MetricGraphSeriesLayout(
            timeline: timeline,
            breakdown: snapshot.breakdown(for: .ping),
            selection: nil)
        XCTAssertEqual(layout.point, timeline.points.last)
        XCTAssertNil(layout.point?.value)
        XCTAssertTrue(layout.contributions.contains(where: \.hadFailure))
    }

    func test_emptyHistoryHasNoReadingOrContributors() throws {
        let snapshot = HistorySnapshot.placeholder(window: .fiveMinutes)
        let layout = try MetricGraphSeriesLayout(
            timeline: XCTUnwrap(snapshot.jitterTimeline), breakdown: snapshot.breakdown(for: .jitter), selection: .now)
        XCTAssertNil(layout.point?.value)
        XCTAssertTrue(layout.contributions.isEmpty)
    }
}
