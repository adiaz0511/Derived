import SwiftUI

struct PinnedRuntimeList: View {
    let model: AppModel
    @State private var expanded = false

    var body: some View {
        let runtimes = model.report?.items.compactMap(\.runtime) ?? []
        let pinned = model.settingsStore.settings.pinnedRuntimeIDs
        let count = runtimes.count { pinned.contains($0.id) }
        DisclosureGroup(isExpanded: $expanded) {
            Text("Pinned runtimes require extra confirmation to delete. Automatic cleanup always skips simulator runtimes.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(runtimes) { runtime in
                PinnedRuntimeRow(
                    runtime: runtime,
                    isPinned: pinned.contains(runtime.id),
                    onChange: { model.settingsStore.setPinned($0, runtimeID: runtime.id) }
                )
            }
        } label: {
            HStack {
                Text("Simulator runtimes")
                Spacer()
                Text(runtimes.isEmpty ? "None installed" : "\(count) pinned")
                    .foregroundStyle(.secondary)
            }
            .frame(minHeight: 35)
            .contentShape(.rect)
        }
        .disabled(runtimes.isEmpty)
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .panelStressPreferencesDisclosure)) {
            expanded = $0.userInfo?["isExpanded"] as? Bool == true
        }
        #endif
    }
}
