import AppKit
@testable import SignalBar
import SwiftUI
import XCTest

@MainActor
final class StatusItemControllerTests: XCTestCase {
    func test_primaryActionTogglesTransientPopoverAndExposesToolbarLabel() throws {
        let store = makeStore()
        let controller = StatusItemController(store: store)
        defer {
            controller.popover.close()
            NSStatusBar.system.removeStatusItem(controller.statusItem)
        }

        let button = try XCTUnwrap(controller.statusItem.button)
        XCTAssertNil(controller.statusItem.menu)
        XCTAssertTrue(button.target === controller)
        XCTAssertEqual(button.action, #selector(StatusItemController.handleClick(_:)))
        XCTAssertEqual(button.accessibilityLabel(), store.toolbarState.accessibilityLabel)
        XCTAssertEqual(controller.popover.behavior, .transient)
        XCTAssertTrue(controller.popover.contentViewController is NSHostingController<MenuOverviewCardView>)
        controller.popover.animates = false
        // A new status item can have a visible window but an empty positioning rect.
        waitUntil { !button.visibleRect.isEmpty }
        controller.handleClick(button)
        XCTAssertTrue(controller.popover.isShown)
        XCTAssertEqual(controller.popover.contentSize.width, StatusItemController.menuCardWidth, accuracy: 1)
        XCTAssertGreaterThan(controller.popover.contentSize.height, 300)
        let initialSize = controller.popover.contentSize
        store.setHistoryMetric(.overview)
        waitUntil { controller.popover.contentSize.height < initialSize.height }
        controller.handleClick(button)
        XCTAssertFalse(controller.popover.isShown)
    }

    func test_popoverRefreshesMissingLiveDataOnlyWhenProbingIsEnabled() throws {
        let store = makeStore()
        store.sourceMode = .livePath
        store.currentDate = .distantPast
        store.isPaused = true
        let controller = StatusItemController(store: store)
        defer {
            controller.popover.close()
            NSStatusBar.system.removeStatusItem(controller.statusItem)
        }
        controller.popover.animates = false
        let button = try XCTUnwrap(controller.statusItem.button)
        waitUntil { !button.visibleRect.isEmpty }
        controller.handleClick(button)
        XCTAssertEqual(store.currentDate, .distantPast)
        controller.handleClick(button)
        store.isPaused = false
        controller.handleClick(button)
        XCTAssertGreaterThan(store.currentDate, .distantPast)
    }

    func test_deferredIconDrawingCoversAllStatesAndStyles() throws {
        for scenario in PreviewScenario.allCases {
            for mode in MenuBarDisplayMode.allCases {
                for color in MenuBarColorMode.allCases {
                    let icon = IconRenderer.makeIcon(state: scenario.toolbarState, displayMode: mode, colorMode: color)
                    XCTAssertEqual(icon.size, NSSize(width: 18, height: 18))
                    XCTAssertEqual(icon.isTemplate, color == .monochrome)
                    let image = try XCTUnwrap(icon.cgImage(forProposedRect: nil, context: nil, hints: nil))
                    XCTAssertGreaterThanOrEqual(image.width, 18)
                }
            }
        }
    }

    func test_rightClickAndControlClickRouteToContextMenu() {
        XCTAssertTrue(StatusItemController.requestsContextMenu(type: .rightMouseDown, modifiers: []))
        XCTAssertTrue(StatusItemController.requestsContextMenu(type: .leftMouseDown, modifiers: [.control]))
        XCTAssertFalse(StatusItemController.requestsContextMenu(type: .leftMouseDown, modifiers: []))
        XCTAssertFalse(StatusItemController.requestsContextMenu(type: nil, modifiers: []))
    }

    func test_contextMenuUsesCurrentPauseStateAndRoutesActions() {
        let store = makeStore()
        var didOpenSettings = false
        let controller = StatusItemController(store: store) { didOpenSettings = true }
        defer { NSStatusBar.system.removeStatusItem(controller.statusItem) }

        let menu = controller.makeContextMenu()
        let items = menu.items.filter { !$0.isSeparatorItem }
        XCTAssertEqual(
            items.map(\.title),
            ["Refresh now", "Pause probing", "Copy diagnostic summary", "Settings…", "Quit"])
        XCTAssertTrue(items.allSatisfy { $0.view == nil && $0.target === controller && $0.isEnabled })
        menu.performActionForItem(at: menu.indexOfItem(withTitle: "Pause probing"))
        XCTAssertTrue(store.isPaused)
        XCTAssertNotNil(controller.makeContextMenu().item(withTitle: "Resume probing"))
        menu.performActionForItem(at: menu.indexOfItem(withTitle: "Settings…"))
        XCTAssertTrue(didOpenSettings)
    }

    private func waitUntil(_ condition: () -> Bool, line: UInt = #line) {
        let deadline = Date().addingTimeInterval(2)
        while !condition(), Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
        XCTAssertTrue(condition(), line: line)
    }

    private func makeStore(name: String = #function) -> HealthStore {
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return HealthStore(sourceMode: .preview, previewScenario: .watchedServiceIssue, userDefaults: defaults)
    }
}
