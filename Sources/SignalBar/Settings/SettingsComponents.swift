import SwiftUI

struct SettingsLinkRow: View {
    let icon: String
    let title: String
    let url: String

    var body: some View {
        if let destination = URL(string: url) {
            Link(destination: destination) {
                Label(title, systemImage: icon)
                    .foregroundStyle(.tint)
            }
        }
    }
}
