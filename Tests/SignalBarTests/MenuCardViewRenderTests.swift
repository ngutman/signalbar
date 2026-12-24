import AppKit
@testable import SignalBar
import SignalBarCore
import SwiftUI
import XCTest

@MainActor
final class MenuCardViewRenderTests: XCTestCase {
    func test_popoverRendersEveryMetricAndEmptyStateInLightAndDark() throws {
        let cases: [(String, PreviewScenario?, HistoryMetric, HistoryWindow)] = [
            ("preview", .healthy, .ping, .oneMinute),
            ("jitter", .qualityDegraded, .jitter, .fifteenMinutes),
            ("overview", .qualityDegraded, .overview, .fiveMinutes),
            ("reliability", .internetFailure, .reliability, .sixtyMinutes),
            ("watched", .watchedServiceIssue, .reliability, .oneMinute),
            ("empty-live", nil, .ping, .oneMinute),
            ("offline", .offline, .jitter, .fiveMinutes)
        ]
        let defaults = try XCTUnwrap(UserDefaults(suiteName: #function))
        defaults.removePersistentDomain(forName: #function)
        for (name, scenario, metric, window) in cases {
            let store = HealthStore(
                sourceMode: scenario == nil ? .livePath : .preview,
                previewScenario: scenario ?? .healthy,
                userDefaults: defaults)
            store.historyMetric = metric
            store.timelineWindow = window
            for appearance in [NSAppearance.Name.aqua, .darkAqua] {
                try render(store, appearance: appearance, name: name)
            }
        }
    }

    private func render(_ store: HealthStore, appearance: NSAppearance.Name, name: String) throws {
        let width = StatusItemController.menuCardWidth
        let card = MenuOverviewCardView(store: store, width: width) { _ in }
        let host = NSHostingView(rootView: card
            .background(Color(nsColor: .windowBackgroundColor))
            .environment(\.colorScheme, appearance == .darkAqua ? .dark : .light))
        host.appearance = NSAppearance(named: appearance)
        let size = host.fittingSize
        XCTAssertEqual(size.width, width, accuracy: 1, name)
        XCTAssertGreaterThan(size.height, 300, name)
        XCTAssertLessThan(size.height, 650, name)
        host.frame = NSRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()
        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        XCTAssertGreaterThan(bitmap.pixelsWide, 0)

        if ProcessInfo.processInfo.environment["SIGNALBAR_WRITE_RENDER"] == "1" {
            let suffix = appearance == .darkAqua ? "-dark" : ""
            let output = URL(fileURLWithPath: "/tmp/signalbar-menu-card-\(name)\(suffix).png")
            try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(to: output)
            print("wrote render to \(output.path)")
        }
    }
}
