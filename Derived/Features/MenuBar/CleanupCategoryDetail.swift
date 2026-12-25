import SwiftUI

struct CleanupCategoryDetail: View {
    let category: CleanupCategory
    let model: AppModel

    var body: some View {
        let items = model.itemsByCategory[category] ?? []
        let eligible = items.filter { !$0.isActive }
        let allSelected = eligible.allSatisfy { model.selectedItemIDs.contains($0.id) }
        let selected = items.count { model.selectedItemIDs.contains($0.id) }

        VStack(alignment: .leading, spacing: 12) {
            Text(category.summary)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Text("\(selected) of \(items.count) selected")
                    .font(.callout.weight(.medium))
                    .monospacedDigit()
                Spacer()
                Button(allSelected && !eligible.isEmpty ? "Deselect all" : "Select all") {
                    for item in eligible { model.setSelected(!allSelected, item: item) }
                }
                .controlSize(.small)
                .disabled(eligible.isEmpty)
            }
        }
        .padding(.horizontal, 5)

        LazyVStack(spacing: 0) {
            ForEach(items) { item in
                CleanupCandidateRow(
                    item: item,
                    isSelected: model.selectedItemIDs.contains(item.id),
                    isPinned: item.runtime.map { model.settingsStore.settings.pinnedRuntimeIDs.contains($0.id) } ?? false,
                    onSelectionChange: { model.setSelected($0, item: item) },
                    onPinChange: { model.settingsStore.setPinned($1, runtimeID: $0) }
                )
                .overlay(alignment: .top) { Divider() }
            }
        }
        .padding(.horizontal, 5)
    }
}
