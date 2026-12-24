import AppKit
import SwiftUI

@MainActor
struct SettingsAboutPane: View {
    private var versionString: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String

        switch (version, build) {
        case let (.some(version), .some(build)):
            return "Version \(version) (\(build))"
        case let (.some(version), .none):
            return "Version \(version)"
        default:
            return "Development build"
        }
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 16) {
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .frame(width: 76, height: 76)
                        .clipShape(.rect(cornerRadius: 18))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SignalBar").font(.title3.bold())
                        Text(versionString).foregroundStyle(.secondary)
                        Text("Network health for Link, DNS, Internet, and Quality.")
                            .font(.callout)
                    }
                }
            }
            Section("Resources") {
                SettingsLinkRow(
                    icon: "chevron.left.slash.chevron.right",
                    title: "GitHub",
                    url: "https://github.com/ngutman/signalbar")
                SettingsLinkRow(
                    icon: "book",
                    title: "Getting started",
                    url: "https://github.com/ngutman/signalbar/blob/main/docs/getting-started.md")
                SettingsLinkRow(
                    icon: "lock.shield",
                    title: "Privacy",
                    url: "https://github.com/ngutman/signalbar/blob/main/docs/privacy.md")
                SettingsLinkRow(
                    icon: "shippingbox",
                    title: "Releases",
                    url: "https://github.com/ngutman/signalbar/releases")
            }
        }
        .formStyle(.grouped)
    }
}
