import AppKit
import Observation

@MainActor
final class StatusItemController: NSObject {
    static let menuCardWidth: CGFloat = 520

    let store: HealthStore
    private let statusBar: NSStatusBar
    let openSettingsHandler: () -> Void
    lazy var statusItem: NSStatusItem = {
        let item = self.statusBar.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.imageScaling = .scaleNone
        item.button?.imagePosition = .imageOnly
        return item
    }()

    lazy var popover = makePopover()

    init(
        store: HealthStore,
        statusBar: NSStatusBar = .system,
        openSettingsHandler: @escaping () -> Void = {})
    {
        self.store = store
        self.statusBar = statusBar
        self.openSettingsHandler = openSettingsHandler
        super.init()
        statusItem.button?.target = self
        statusItem.button?.action = #selector(handleClick(_:))
        statusItem.button?.sendAction(on: [.leftMouseDown, .rightMouseDown])
        observeStore()
        updateStatusItem()
    }

    private func observeStore() {
        withObservationTracking {
            _ = self.store.toolbarState
            _ = self.store.displayMode
            _ = self.store.colorMode
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                observeStore()
                updateStatusItem()
            }
        }
    }

    private func updateStatusItem() {
        let toolbarState = store.toolbarState
        statusItem.button?.image = IconRenderer.makeIcon(
            state: toolbarState,
            displayMode: store.displayMode,
            colorMode: store.colorMode)
        statusItem.button?.toolTip = toolbarState.tooltip
        statusItem.button?.setAccessibilityLabel(toolbarState.accessibilityLabel)
    }
}
