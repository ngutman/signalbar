import AppKit

enum MenuAction: Int, CaseIterable {
    case refresh, togglePause, copySummary, settings, quit

    func title(isPaused: Bool) -> String {
        switch self {
        case .refresh: "Refresh now"
        case .togglePause: isPaused ? "Resume probing" : "Pause probing"
        case .copySummary: "Copy diagnostic summary"
        case .settings: "Settings…"
        case .quit: "Quit"
        }
    }

    func symbol(isPaused: Bool) -> String {
        switch self {
        case .refresh: "arrow.clockwise"
        case .togglePause: isPaused ? "play.fill" : "pause.fill"
        case .copySummary: "doc.on.doc"
        case .settings: "gearshape"
        case .quit: "power"
        }
    }
}

@MainActor
extension StatusItemController {
    func performAction(_ action: MenuAction) {
        switch action {
        case .refresh:
            store.refreshNow()
        case .togglePause:
            if store.isPaused {
                store.resume()
            } else {
                store.pause()
            }
        case .copySummary:
            let summary = DiagnosticSummaryBuilder.summary(
                for: store.presentation,
                isPaused: store.isPaused,
                isStale: store.isLiveDataStale)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(summary, forType: .string)
        case .settings:
            popover.close()
            openSettingsHandler()
        case .quit:
            NSApp.terminate(nil)
        }
    }
}
