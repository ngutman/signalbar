import AppKit
import SwiftUI

@MainActor
extension StatusItemController {
    func makePopover() -> NSPopover {
        let card = MenuOverviewCardView(store: store, width: Self.menuCardWidth) { [weak self] action in
            self?.performAction(action)
        }
        let host = NSHostingController(rootView: card)
        host.sizingOptions = [.preferredContentSize, .intrinsicContentSize]
        let popover = NSPopover()
        popover.behavior = .transient
        popover.contentViewController = host
        popover.contentSize = host.preferredContentSize
        return popover
    }

    static func requestsContextMenu(type: NSEvent.EventType?, modifiers: NSEvent.ModifierFlags) -> Bool {
        type == .rightMouseDown || (type == .leftMouseDown && modifiers.contains(.control))
    }

    @objc func handleClick(_ button: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if Self.requestsContextMenu(type: event?.type, modifiers: event?.modifierFlags ?? []) {
            popover.close()
            makeContextMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.maxY), in: button)
        } else {
            togglePopover(relativeTo: button)
        }
    }

    func togglePopover(relativeTo button: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        if store.shouldRefreshOnMenuOpen {
            store.refreshNow()
        }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        NSApp.activate()
    }

    func makeContextMenu() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        for action in MenuAction.allCases {
            if action == .settings || action == .quit {
                menu.addItem(.separator())
            }
            let item = menu.addItem(
                withTitle: action.title(isPaused: store.isPaused),
                action: #selector(handleMenuItem(_:)),
                keyEquivalent: action == .settings ? "," : "")
            item.target = self
            item.tag = action.rawValue
        }
        return menu
    }

    @objc private func handleMenuItem(_ item: NSMenuItem) {
        guard let action = MenuAction(rawValue: item.tag) else { return }
        performAction(action)
    }
}
