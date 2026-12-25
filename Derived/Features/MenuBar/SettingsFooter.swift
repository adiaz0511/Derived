import SwiftUI

struct SettingsFooter: View {
    let softwareUpdateController: SoftwareUpdateController

    var body: some View {
        HStack(spacing: 8) {
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                Text("Derived \(version)").font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 2)
            Button("Check for Updates…") { softwareUpdateController.checkForUpdates() }
            Button("Quit Derived") { NSApplication.shared.terminate(nil) }
        }
        .controlSize(.small)
        .padding(.horizontal, 18)
        .frame(height: 52)
        .background(.bar)
    }
}
