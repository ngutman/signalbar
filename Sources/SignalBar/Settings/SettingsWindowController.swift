import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    private let store: HealthStore
    private let selection: SettingsSelection

    init(store: HealthStore, selection: SettingsSelection = SettingsSelection()) {
        self.store = store
        self.selection = selection

        let hostingController = NSHostingController(rootView: SettingsView(store: store, selection: selection))
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: SettingsView.preferredContentSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false)
        window.title = "SignalBar Settings"
        window.contentViewController = hostingController
        window.contentMinSize = SettingsView.preferredContentSize
        window.center()
        window.isReleasedWhenClosed = false
        window.toolbarStyle = .preference
        window.setFrameAutosaveName("SignalBarSettingsWindow")

        super.init(window: window)
        window.delegate = self
        shouldCascadeWindows = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show(tab: SettingsTab = .general) {
        selection.tab = tab
        store.refreshLaunchAtLoginState()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowDidBecomeKey(_ notification: Notification) {
        store.refreshLaunchAtLoginState()
    }
}
