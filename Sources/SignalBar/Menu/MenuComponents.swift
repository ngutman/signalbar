import SignalBarCore
import SwiftUI

struct MenuChip: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption.weight(.medium))
            .lineLimit(1)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.12), in: .capsule)
    }
}

struct MenuLayerTile: View {
    let row: LayerRowViewState

    private var metric: String {
        guard row.metricText != row.status.displayName else { return "—" }
        let parts = row.metricText.components(separatedBy: " · ")
        if row.layer == .quality, let jitter = parts.first(where: { $0.contains("jitter") }) {
            return jitter
        }
        return parts.first ?? row.metricText
    }

    var body: some View {
        let color = MenuPalette.layer(row.status)
        VStack(alignment: .leading, spacing: 4) {
            Capsule()
                .fill(color)
                .frame(height: 3)
                .padding(.bottom, 3)
            Text(row.layer.displayName.uppercased())
                .font(.caption.weight(.semibold))
                .tracking(0.7)
                .foregroundStyle(.secondary)
            Text(metric)
                .font(.system(size: 15, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: 19)
            Text(row.status.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.045))
                .glassEffect(.regular, in: .rect(cornerRadius: 14))
        }
        .help("\(row.metricText)\n\(row.detailText)")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.layer.displayName)
        .accessibilityValue("\(row.status.displayName), \(row.metricText). \(row.detailText)")
    }
}

struct MenuReadingRow: View {
    let label: String
    let value: String
    let color: Color
    var detail: String?
    var isWatched = false

    var body: some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .truncationMode(.middle)
            if isWatched {
                MenuChip(text: "Watched", color: .accentColor)
            }
            Spacer(minLength: 6)
            if let detail {
                Text(detail)
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .fontWeight(.semibold)
                .monospacedDigit()
                .layoutPriority(1)
        }
        .font(.callout)
        .lineLimit(1)
        .frame(height: 20)
        .accessibilityElement(children: .combine)
    }
}
