import SignalBarCore
import SwiftUI

@MainActor
struct SettingsGeneralPane: View {
    let store: HealthStore

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { store.launchAtLoginState.isEnabled },
            set: { store.setLaunchAtLoginEnabled($0) })
    }

    private var pauseBinding: Binding<Bool> {
        Binding(
            get: { store.isPaused },
            set: { isPaused in
                if isPaused {
                    store.pause()
                } else {
                    store.resume()
                }
            })
    }

    private var refreshCadenceBinding: Binding<RefreshCadenceProfile> {
        Binding(
            get: { store.refreshCadenceProfile },
            set: { store.setRefreshCadenceProfile($0) })
    }

    private var customRefreshCadenceIntervalBinding: Binding<Int> {
        Binding(
            get: { store.customRefreshCadenceIntervalSeconds },
            set: { store.setCustomRefreshCadenceIntervalSeconds($0) })
    }

    var body: some View {
        Form {
            Section("Startup") {
                Toggle("Launch at login", isOn: launchAtLoginBinding)
                    .disabled(!store.launchAtLoginState.isAvailable)
                Text(store.launchAtLoginState.statusMessage)
                    .font(.callout)
                    .foregroundStyle(store.launchAtLoginState.requiresApproval ? Color.orange : Color.secondary)
                if let error = store.launchAtLoginErrorMessage, !error.isEmpty {
                    Text(error).foregroundStyle(.red)
                }
                if store.launchAtLoginState.requiresApproval {
                    Button("Open Login Items Settings…") {
                        store.openLaunchAtLoginSystemSettings()
                    }
                }
            }
            Section("Monitoring") {
                Picker("Refresh cadence", selection: refreshCadenceBinding) {
                    ForEach(RefreshCadenceProfile.allCases, id: \.self) { profile in
                        Text(profile.displayName).tag(profile)
                    }
                }
                if store.refreshCadenceProfile == .custom {
                    LabeledContent("Custom interval") {
                        TextField("Seconds", value: customRefreshCadenceIntervalBinding, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 72)
                        Text("seconds")
                        Stepper("Custom interval", value: customRefreshCadenceIntervalBinding,
                                in: RefreshCadenceProfile.customIntervalRange)
                            .labelsHidden()
                    }
                    let range = RefreshCadenceProfile.customIntervalRange
                    Text(
                        "Choose \(range.lowerBound)–\(range.upperBound) seconds per control and watched target. Probes are staggered.")
                        .foregroundStyle(.secondary)
                } else {
                    Text(store.refreshCadenceProfile.detailText(
                        customIntervalSeconds: store.customRefreshCadenceIntervalSeconds))
                        .foregroundStyle(.secondary)
                }
                Toggle(isOn: pauseBinding) {
                    Text("Pause probing")
                    Text("Manual refresh remains available while automatic probes are paused.")
                }
            }
        }
        .formStyle(.grouped)
    }
}
