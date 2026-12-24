import SwiftUI

struct SettingsView: View {
    static let preferredContentSize = CGSize(width: 640, height: 560)

    let store: HealthStore
    @Bindable var selection: SettingsSelection

    var body: some View {
        TabView(selection: $selection.tab) {
            ForEach(SettingsTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    switch tab {
                    case .general: SettingsGeneralPane(store: store)
                    case .display: SettingsDisplayPane(store: store)
                    case .targets: SettingsTargetsPane(store: store)
                    case .about: SettingsAboutPane()
                    }
                }
            }
        }
        .frame(minWidth: Self.preferredContentSize.width, minHeight: Self.preferredContentSize.height)
    }
}
