import SignalBarCore
import SwiftUI

@MainActor
struct SettingsTargetsPane: View {
    let store: HealthStore
    @State private var formState: WatchedTargetFormState

    init(store: HealthStore) {
        self.store = store
        _formState = State(initialValue: WatchedTargetFormState(target: store.watchedTarget))
    }

    var body: some View {
        Form {
            Section("Watched target") {
                TextField("Label", text: nameBinding, prompt: Text("Optional name"))
                TextField("URL", text: urlBinding, prompt: Text("https://example.com/health"))
                if let errorMessage = formState.errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
                HStack {
                    Button("Remove", role: .destructive) { removeWatchedTarget() }
                        .disabled(store.watchedTarget == nil)
                    Spacer()
                    Button("Reset") { formState.load(from: store.watchedTarget) }
                    Button(store.watchedTarget == nil ? "Save target" : "Update target") {
                        saveWatchedTarget()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            Section("Monitoring") {
                if let target = store.watchedTarget {
                    LabeledContent("Current target", value: target.name)
                    Text(target.url.absoluteString).textSelection(.enabled)
                }
                Text(
                    "SignalBar monitors one optional service separately. Its failures leave the four core layers unchanged.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onChange(of: store.watchedTarget) { _, watchedTarget in
            formState.load(from: watchedTarget)
        }
    }

    private var nameBinding: Binding<String> {
        Binding(
            get: { formState.name },
            set: { newValue in
                formState.name = newValue
                formState.clearError()
            })
    }

    private var urlBinding: Binding<String> {
        Binding(
            get: { formState.urlText },
            set: { newValue in
                formState.urlText = newValue
                formState.clearError()
            })
    }

    private func saveWatchedTarget() {
        do {
            let target = try formState.makeTarget(existingTarget: store.watchedTarget)
            store.setWatchedTarget(target)
            formState.load(from: target)
        } catch let error as WatchedTargetFormState.ValidationError {
            formState.errorMessage = error.localizedDescription
        } catch {
            formState.errorMessage = "SignalBar could not save that watched target."
        }
    }

    private func removeWatchedTarget() {
        store.setWatchedTarget(nil)
        formState.load(from: nil)
    }
}
