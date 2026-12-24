import SwiftUI

struct SettingsDisplayPane: View {
    let store: HealthStore

    var body: some View {
        Form {
            Section("Menu bar") {
                Picker("Icon style", selection: Binding(
                    get: { store.displayMode },
                    set: { store.setDisplayMode($0) }))
                {
                    ForEach(MenuBarDisplayMode.allCases, id: \.self) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .help(store.displayMode.detailText)
                Picker("Color style", selection: Binding(
                    get: { store.colorMode },
                    set: { store.setColorMode($0) }))
                {
                    ForEach(MenuBarColorMode.allCases, id: \.self) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .help(store.colorMode.detailText)
            }
            Section("History") {
                Text("Choose a metric and time range in the popover. SignalBar remembers both between launches.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
