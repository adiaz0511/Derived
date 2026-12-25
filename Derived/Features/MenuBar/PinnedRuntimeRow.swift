import SwiftUI

struct PinnedRuntimeRow: View {
    let runtime: RuntimeInformation
    let isPinned: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        HStack {
            Image(systemName: runtime.platform.symbolName).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(runtime.name)
                if let build = runtime.buildVersion {
                    Text("Build \(build)").font(.caption).foregroundStyle(.secondary)
                }
            }

            Spacer()

            Toggle("Pin \(runtime.name)", isOn: selectionBinding)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .accessibilityLabel("Pin \(runtime.name) \(runtime.buildVersion ?? "")")
        }
        .padding(.vertical, 5)
    }

    private var selectionBinding: Binding<Bool> {
        Binding(get: { isPinned }, set: onChange)
    }
}
