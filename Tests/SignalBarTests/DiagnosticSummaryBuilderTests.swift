@testable import SignalBar
import XCTest

final class DiagnosticSummaryBuilderTests: XCTestCase {
    func test_summaryIncludesContextAndEachLayerInOrder() {
        XCTAssertEqual(DiagnosticSummaryBuilder.summary(for: PreviewScenario.healthy.presentation), """
        SignalBar — Healthy
        Internet path looks normal
        Wi-Fi · IPv4/IPv6

        Link — Healthy · Wi-Fi
        DNS — Healthy · 22 ms
        Internet — Healthy · 99% success
        Quality — Healthy · 14 ms jitter
        """)
    }

    func test_summarySeparatesWatchedIssueFromHealthyCoreAndOmitsURLs() {
        let summary = DiagnosticSummaryBuilder.summary(for: PreviewScenario.watchedServiceIssue.presentation)
        XCTAssertTrue(summary.contains("Internet — Healthy"))
        XCTAssertTrue(summary.hasSuffix("Targets\nWatched · GitHub — Timeout · 0% success"))
        XCTAssertFalse(summary.contains("https://"))
    }

    func test_noDuplicateStatusOrPunctuationWhileStarting() {
        let summary = DiagnosticSummaryBuilder.summary(for: MenuPresentationBuilder.presentation(for: nil))
        XCTAssertTrue(summary.hasSuffix("Quality — Pending"))
        XCTAssertFalse(summary.contains(".."))
    }

    func test_summaryReflectsPausedAndStaleStatus() {
        let paused = DiagnosticSummaryBuilder.summary(
            for: PreviewScenario.healthy.presentation,
            isPaused: true,
            isStale: true)
        XCTAssertTrue(paused.hasPrefix("SignalBar — Healthy (Paused)"))

        let stale = DiagnosticSummaryBuilder.summary(
            for: PreviewScenario.healthy.presentation,
            isPaused: false,
            isStale: true)
        XCTAssertTrue(stale.hasPrefix("SignalBar — Healthy (Stale)"))
    }
}
