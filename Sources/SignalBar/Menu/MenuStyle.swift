import AppKit
import Foundation
import SignalBarCore
import SwiftUI

@MainActor
enum MenuFormatters {
    static let historyTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        formatter.dateStyle = .none
        return formatter
    }()

    static let relative: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter
    }()
}

enum MenuPalette {
    static let good = Color(nsColor: .systemGreen)
    static let okay = Color(nsColor: .systemYellow)
    static let degraded = Color(nsColor: .systemOrange)
    static let bad = Color(nsColor: .systemRed)
    static let unavailable = Color.secondary

    static func layer(_ status: LayerStatus) -> Color {
        switch status {
        case .healthy: good
        case .degraded: degraded
        case .failed: bad
        case .pending: unavailable.opacity(0.4)
        case .unavailable: unavailable
        }
    }

    static func target(_ tone: TargetRowTone) -> Color {
        switch tone {
        case .healthy: good
        case .degraded: degraded
        case .failed: bad
        case .pending: unavailable
        }
    }
}

func formattedMetricValue(_ value: Double, metric: HistoryMetric) -> String {
    switch metric {
    case .ping, .jitter:
        "\(Int(value.rounded())) ms"
    case .reliability:
        "\(Int(value.rounded()))%"
    case .overview:
        ""
    }
}

func metricColor(for band: MetricQualityBand) -> Color {
    switch band {
    case .good:
        MenuPalette.good
    case .okay:
        MenuPalette.okay
    case .degraded:
        MenuPalette.degraded
    case .bad:
        MenuPalette.bad
    case .unavailable:
        MenuPalette.unavailable
    }
}
