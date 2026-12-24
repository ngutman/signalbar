import Foundation

enum LayerStatusEvaluator {
    static func dnsLayerStatus(
        successRate: Double,
        medianLatencyMs: Double?,
        latestSweepSuccessRate: Double? = nil,
        recentTwoSweepSuccessRate: Double? = nil) -> LayerStatus
    {
        guard successRate > 0 else { return .failed }
        let baseStatus: LayerStatus = if successRate < 0.75 {
            .failed
        } else if let medianLatencyMs, medianLatencyMs >= 150 {
            .degraded
        } else if successRate < 0.95 {
            .degraded
        } else {
            .healthy
        }
        return applyingRecoveryOverride(
            baseStatus: baseStatus,
            medianLatencyMs: medianLatencyMs,
            degradedLatencyThreshold: 150,
            latestSweepSuccessRate: latestSweepSuccessRate,
            recentTwoSweepSuccessRate: recentTwoSweepSuccessRate)
    }

    static func internetLayerStatus(
        successRate: Double,
        medianLatencyMs: Double?,
        latestSweepSuccessRate: Double? = nil,
        recentTwoSweepSuccessRate: Double? = nil) -> LayerStatus
    {
        guard successRate > 0 else { return .failed }
        let baseStatus: LayerStatus = if successRate < 0.80 {
            .failed
        } else if let medianLatencyMs, medianLatencyMs >= 300 {
            .degraded
        } else if successRate < 0.95 {
            .degraded
        } else {
            .healthy
        }
        return applyingRecoveryOverride(
            baseStatus: baseStatus,
            medianLatencyMs: medianLatencyMs,
            degradedLatencyThreshold: 300,
            latestSweepSuccessRate: latestSweepSuccessRate,
            recentTwoSweepSuccessRate: recentTwoSweepSuccessRate)
    }

    private static func applyingRecoveryOverride(
        baseStatus: LayerStatus,
        medianLatencyMs: Double?,
        degradedLatencyThreshold: Double,
        latestSweepSuccessRate: Double?,
        recentTwoSweepSuccessRate: Double?) -> LayerStatus
    {
        guard baseStatus == .failed || baseStatus == .degraded else { return baseStatus }
        if let recentTwoSweepSuccessRate, recentTwoSweepSuccessRate >= 0.995 {
            if let medianLatencyMs, medianLatencyMs >= degradedLatencyThreshold {
                return .degraded
            }
            return .healthy
        }
        if baseStatus == .failed, let latestSweepSuccessRate, latestSweepSuccessRate >= 0.995 {
            return .degraded
        }
        return baseStatus
    }

    static func qualityLayerStatus(
        successRate: Double,
        medianLatencyMs: Double?,
        jitterMs: Double?,
        hasHTTPSamples: Bool) -> LayerStatus
    {
        guard hasHTTPSamples else { return .pending }
        if successRate <= 0 { return .unavailable }
        if let medianLatencyMs, medianLatencyMs >= 500 { return .failed }
        if let jitterMs, jitterMs >= 120 { return .failed }
        if let medianLatencyMs, medianLatencyMs >= 200 { return .degraded }
        if let jitterMs, jitterMs >= 60 { return .degraded }
        if successRate < 0.95 { return .degraded }
        return .healthy
    }
}
