import SwiftUI

struct PanelSettings: View {
    let model: AppModel
    let agentToolsUpdateController: AgentToolsUpdateController
    let showUpdate: () -> Void
    @State private var login = LaunchAtLoginController()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Open at login", systemImage: "power")
                Spacer()
                Toggle("Open at login", isOn: Binding(get: { login.isEnabled }, set: login.setEnabled))
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .disabled(login.isChanging)
            }
            .frame(minHeight: 30)

            AutomaticCleanupContent(model: model)
            CleanupPreferencesContent(model: model)
            if agentToolsUpdateController.availableUpdate != nil {
                Button("Update Agent Tools…", action: showUpdate)
            }
        }
        .padding(.horizontal, 5)
        .alert("Couldn’t change login setting", isPresented: $login.isShowingError) {
            Button("OK", role: .cancel) {}
        } message: { Text(login.errorMessage) }
    }
}
