import SignalBarCore
import SwiftUI

struct MenuOverviewCardView: View {
    let store: HealthStore
    let width: CGFloat
    let onAction: (MenuAction) -> Void

    var body: some View {
        let presentation = store.presentation
        let toolbar = store.toolbarState
        VStack(spacing: 14) {
            header(presentation, toolbar: toolbar)
            HStack(spacing: 8) {
                ForEach(presentation.layerRows) { row in
                    MenuLayerTile(row: row)
                }
            }
            MenuHistorySectionView(store: store)
                .padding(12)
                .background(.background.opacity(0.6), in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(.primary.opacity(0.08)))
            HStack(spacing: 16) {
                Text(updatedText)
                Spacer()
                Button("Settings…") { onAction(.settings) }
                    .keyboardShortcut(",", modifiers: .command)
                Button("Quit") { onAction(.quit) }
                    .keyboardShortcut("q", modifiers: .command)
            }
            .buttonStyle(.plain)
            .font(.callout)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
        }
        .padding(16)
        .frame(width: width)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func header(_ presentation: StatusPresentation, toolbar: ToolbarVisualState) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle()
                    .fill(indicatorColor(presentation, toolbar: toolbar))
                    .frame(width: 10, height: 10)
                    .accessibilityHidden(true)
                Text(presentation.titleText)
                    .font(.title2.bold())
                Spacer(minLength: 0)
                actions
            }
            Text(presentation.summaryText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                MenuChip(text: presentation.contextText, color: .secondary)
                if store.isPaused {
                    MenuChip(text: "Paused", color: .orange)
                } else if toolbar.isDimmed {
                    MenuChip(text: "Stale", color: .orange)
                }
                if toolbar.overlay == .watchedTargetBadge {
                    MenuChip(text: "Watched", color: .accentColor)
                }
            }
        }
        .padding(.horizontal, 4)
    }

    private var actions: some View {
        GlassEffectContainer(spacing: 5) {
            HStack(spacing: 6) {
                ForEach([MenuAction.refresh, .togglePause, .copySummary, .settings], id: \.self) { action in
                    let title = action.title(isPaused: store.isPaused)
                    Button { onAction(action) } label: {
                        Image(systemName: action.symbol(isPaused: store.isPaused))
                            .frame(width: 18, height: 18)
                    }
                    .foregroundStyle(Color(nsColor: .labelColor))
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .focusEffectDisabled()
                    .help(title)
                    .accessibilityLabel(title)
                }
            }
        }
    }

    private func indicatorColor(_ presentation: StatusPresentation, toolbar: ToolbarVisualState) -> Color {
        if store.isPaused || toolbar.isDimmed {
            return .secondary
        }
        let statuses = presentation.layerRows.map(\.status)
        if statuses.contains(.failed) {
            return MenuPalette.bad
        }
        if statuses.contains(.degraded) {
            return MenuPalette.degraded
        }
        if toolbar.overlay == .watchedTargetBadge {
            return .accentColor
        }
        return statuses.allSatisfy { $0 == .healthy } ? MenuPalette.good : .secondary
    }

    private var updatedText: String {
        if store.sourceMode == .livePath, store.snapshot == nil {
            return "Waiting for first update"
        }
        if abs(store.currentDate.timeIntervalSince(store.updatedAt)) < 5 {
            return "Updated just now"
        }
        return "Updated \(MenuFormatters.relative.localizedString(for: store.updatedAt, relativeTo: store.currentDate))"
    }
}
