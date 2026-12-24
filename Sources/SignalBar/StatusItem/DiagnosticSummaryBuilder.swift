import Foundation

enum DiagnosticSummaryBuilder {
    static func summary(
        for presentation: StatusPresentation,
        isPaused: Bool = false,
        isStale: Bool = false) -> String
    {
        let stateSuffix = if isPaused {
            " (Paused)"
        } else if isStale {
            " (Stale)"
        } else {
            ""
        }
        var lines = [
            "SignalBar — \(presentation.titleText)\(stateSuffix)",
            presentation.summaryText,
            presentation.contextText
        ]
        if !presentation.layerRows.isEmpty {
            lines.append("")
            for row in presentation.layerRows {
                let status = row.status.displayName
                let metric = row.metricText == status ? "" : " · \(row.metricText)"
                lines.append("\(row.layer.displayName) — \(status)\(metric)")
            }
        }
        let targets = presentation.targetRows + [presentation.watchedTargetRow].compactMap(\.self)
        if !targets.isEmpty {
            lines.append("\nTargets")
            for target in targets {
                let detail = target.detailText.map { " · \($0)" } ?? ""
                lines.append("\(target.labelText) — \(target.statusText)\(detail)")
            }
        }
        return lines.joined(separator: "\n")
    }
}
