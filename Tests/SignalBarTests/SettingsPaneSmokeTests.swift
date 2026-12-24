import AppKit
@testable import SignalBar
import SignalBarCore
import SwiftUI
import XCTest

@MainActor
final class SettingsPaneSmokeTests: XCTestCase {
    func test_buildsSettingsPanesWithDefaultState() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)

        let store = HealthStore(userDefaults: defaults)
        let selection = SettingsSelection()

        _ = SettingsGeneralPane(store: store).body
        _ = SettingsDisplayPane(store: store).body
        _ = SettingsTargetsPane(store: store).body
        _ = SettingsAboutPane().body
        _ = SettingsView(store: store, selection: selection).body
    }

    func test_buildsSettingsPanesWithConfiguredWatchedTargetAndPausedState() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)

        let store = HealthStore(userDefaults: defaults)
        store.pause()
        store.setRefreshCadenceProfile(.custom)
        store.setCustomRefreshCadenceIntervalSeconds(29)
        store.setDisplayMode(.semanticBars)
        store.setColorMode(.mutedAccent)
        store.setWatchedTarget(
            ProbeTarget(
                kind: .watched,
                name: "GitHub",
                url: URL(string: "https://github.com")!,
                method: .auto,
                interval: 15,
                timeout: 3.0))

        _ = SettingsGeneralPane(store: store).body
        _ = SettingsDisplayPane(store: store).body
        _ = SettingsTargetsPane(store: store).body
    }

    func test_settingsWindowControllerUsesExpandedPreferredSize() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)

        let store = HealthStore(userDefaults: defaults)
        let controller = SettingsWindowController(store: store)

        XCTAssertEqual(SettingsView.preferredContentSize.width, 640)
        XCTAssertEqual(SettingsView.preferredContentSize.height, 560)
        XCTAssertEqual(controller.window?.contentMinSize.width, 640)
        XCTAssertEqual(controller.window?.contentMinSize.height, 560)
    }

    func test_groupedPanesFitResizableWindow() throws {
        let store = try HealthStore(userDefaults: XCTUnwrap(UserDefaults(suiteName: #function)))
        store.refreshCadenceProfile = .custom
        let selection = SettingsSelection()
        let controller = SettingsWindowController(store: store, selection: selection)
        let window = try XCTUnwrap(controller.window)
        let content = try XCTUnwrap(window.contentView)
        for tab in SettingsTab.allCases {
            selection.tab = tab
            for size in [SettingsView.preferredContentSize, CGSize(width: 800, height: 680)] {
                window.setContentSize(size)
                content.layoutSubtreeIfNeeded()
                XCTAssertEqual(content.bounds.size.width, size.width, accuracy: 1)
                XCTAssertEqual(content.bounds.size.height, size.height, accuracy: 1)
            }
        }
    }

    func test_buildsGeneralPaneWithLaunchAtLoginApprovalAndErrorStates() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)

        let store = HealthStore(userDefaults: defaults)
        store.launchAtLoginState = .requiresApproval
        store.launchAtLoginErrorMessage = "Approval is still required in System Settings."
        _ = SettingsGeneralPane(store: store).body

        store.launchAtLoginState = .unavailable(
            "Launch at login is only available from the packaged SignalBar.app bundle.")
        store.launchAtLoginErrorMessage = nil
        _ = SettingsGeneralPane(store: store).body
    }
}
