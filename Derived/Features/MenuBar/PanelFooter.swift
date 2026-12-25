import SwiftUI

struct PanelFooter: View {
    let model: AppModel
    let reviewing: Bool
    let action: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(ByteCountFormat.string(model.selectedBytes)) selected")
                    .fontWeight(.semibold).monospacedDigit()
                Text(model.selectedItemIDs.count == 1 ? "1 item" : "\(model.selectedItemIDs.count) items")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button(reviewing ? "Continue…" : "Review…", action: action)
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .controlSize(.large)
                .disabled(model.selectedItemIDs.isEmpty || model.isScanning || model.isCleaning || model.isRunningAutomation)
        }
        .padding(.horizontal, 18)
        .frame(height: 64)
        .background(.bar)
    }
}
