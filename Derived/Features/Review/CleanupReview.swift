import SwiftUI

struct CleanupReview: View {
    let model: AppModel
    let open: (CleanupCategory) -> Void

    var body: some View {
        let items = model.selectedItems
        let groups = Dictionary(grouping: items, by: \.category)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Selected for cleanup").font(.headline)
                Spacer()
                Button("Clear selection") { model.selectedItemIDs.removeAll() }
                    .controlSize(.small).disabled(items.isEmpty)
            }
            VStack(spacing: 0) {
                ForEach(CleanupCategory.allCases) { category in
                    if let selected = groups[category] {
                        CleanupCategoryRow(category: category, items: selected, model: model,
                                           reviewing: true) { open(category) }
                        Divider()
                    }
                }
            }
            .background(.background.opacity(0.6), in: .rect(cornerRadius: 14))
            if items.contains(where: { $0.sizeClassification == .apfsCloneLogical }) {
                Text("The estimate excludes shared APFS clone sizes.").foregroundStyle(.secondary)
            }
            if items.contains(where: requiresWarning) {
                Label("Includes high-risk items or protected runtimes. Check the selection before continuing.",
                      systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            }
            Text("Deletion is permanent. Files won’t go to the Trash.").foregroundStyle(.secondary)
        }
        .font(.callout)
    }

    private func requiresWarning(_ item: CleanupItem) -> Bool {
        if item.safety == .highRisk { return true }
        guard let runtime = item.runtime else { return false }
        return runtime.isNewestForPlatform || model.settingsStore.settings.pinnedRuntimeIDs.contains(runtime.id)
    }
}
