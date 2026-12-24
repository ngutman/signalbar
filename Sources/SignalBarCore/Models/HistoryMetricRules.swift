import Foundation

public enum HistoryMetricRules {
    public struct ThresholdBand: Sendable, Equatable {
        public let range: Range<Double>
        public let quality: MetricQualityBand
    }

    public static func thresholdBands(for metric: HistoryMetric) -> [ThresholdBand] {
        switch metric {
        case .ping:
            [
                .init(range: 0 ..< 60, quality: .good),
                .init(range: 60 ..< 120, quality: .okay),
                .init(range: 120 ..< 250, quality: .degraded),
                .init(range: 250 ..< .infinity, quality: .bad)
            ]
        case .jitter:
            [
                .init(range: 0 ..< 15, quality: .good),
                .init(range: 15 ..< 30, quality: .okay),
                .init(range: 30 ..< 60, quality: .degraded),
                .init(range: 60 ..< .infinity, quality: .bad)
            ]
        case .reliability:
            [
                .init(range: 0 ..< 80, quality: .bad),
                .init(range: 80 ..< 95, quality: .degraded),
                .init(range: 95 ..< 99, quality: .okay),
                .init(range: 99 ..< .infinity, quality: .good)
            ]
        case .overview:
            []
        }
    }

    public static func qualityBand(for metric: HistoryMetric, value: Double?) -> MetricQualityBand {
        guard let value else { return .unavailable }
        return thresholdBands(for: metric).first { $0.range.contains(value) }?.quality ?? .unavailable
    }

    public static func upperBound(for metric: HistoryMetric, maxValue: Double) -> Double {
        switch metric {
        case .ping:
            roundUp(max(300, maxValue * 1.15), step: 50)
        case .jitter:
            roundUp(max(80, maxValue * 1.15), step: 10)
        case .reliability:
            100
        case .overview:
            1
        }
    }

    private static func roundUp(_ value: Double, step: Double) -> Double {
        guard step > 0 else { return value }
        return ceil(value / step) * step
    }
}
