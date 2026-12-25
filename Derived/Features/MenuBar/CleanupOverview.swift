import SwiftUI

struct CleanupOverview: View {
    let model: AppModel
    let open: (CleanupCategory) -> Void

    private var quick: [CleanupCategory] {
        [.derivedData, .previewData, .logs, .caches].filter { category in
            guard let items = model.itemsByCategory[category], !items.isEmpty else { return false }
            return items.allSatisfy { $0.isRecommended && !$0.isActive && $0.safety == .recommended }
        }
    }

    var body: some View {
        let quickCategories = quick
        let remaining = CleanupCategory.allCases.filter { !quickCategories.contains($0) }
        let manual = remaining.filter { !(model.itemsByCategory[$0] ?? []).isEmpty }
        let empty = remaining.filter { (model.itemsByCategory[$0] ?? []).isEmpty }
        if model.report != nil {
            if !quickCategories.isEmpty {
                categorySection("Quick cleanup", categories: quickCategories, isQuick: true)
            }
            if !manual.isEmpty {
                categorySection("Manual cleanup", categories: manual, isQuick: false)
            }
            if quickCategories.isEmpty && manual.isEmpty {
                ContentUnavailableView("Nothing to clean", systemImage: "checkmark.circle")
            }
            if !empty.isEmpty {
                DisclosureGroup(empty.count == 1 ? "1 empty category" : "\(empty.count) empty categories") {
                    ForEach(empty) { category in
                        HStack {
                            Text(category.title)
                            Spacer()
                            Text("0 KB")
                        }
                        .padding(.vertical, 3)
                    }
                }
                .font(.caption).foregroundStyle(.secondary).padding(.horizontal, 6)
            }
        }
    }

    private func categorySection(_ title: String, categories: [CleanupCategory], isQuick: Bool) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                if isQuick {
                    let bytes = categories.flatMap { model.itemsByCategory[$0] ?? [] }
                        .reduce(Int64(0)) { $0 + $1.verifiedReclaimableBytes }
                    Text(ByteCountFormat.string(bytes))
                }
            }
            .font(.caption.weight(.medium)).foregroundStyle(.secondary).padding(.horizontal, 5)
            VStack(spacing: 0) {
                ForEach(categories) { category in
                    if category != categories.first { Divider().padding(.leading, 47) }
                    CleanupCategoryRow(category: category, items: model.itemsByCategory[category] ?? [],
                                       model: model, quick: isQuick) { open(category) }
                }
            }
            .background(.background.opacity(0.6), in: .rect(cornerRadius: 14))
        }
    }
}
