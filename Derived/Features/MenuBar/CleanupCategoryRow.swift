import SwiftUI

struct CleanupCategoryRow: View {
    let category: CleanupCategory
    let items: [CleanupItem]
    let model: AppModel
    var quick = false
    var reviewing = false
    let open: () -> Void

    private var color: Color {
        switch category {
        case .logs: .green
        case .simulatorRuntimes, .previewData: .purple
        case .deviceSupport, .archives: .orange
        case .xctestDevices, .unavailableSimulators, .redundantSimulators: .indigo
        default: .blue
        }
    }

    private var size: String {
        if items.allSatisfy({ $0.sizeClassification == .apfsCloneLogical }) {
            return items.count == 1 ? "1 clone" : "\(items.count) clones"
        }
        let bytes = items.reduce(Int64(0)) { $0 + $1.verifiedReclaimableBytes }
        return bytes == 0 ? "0 KB" : ByteCountFormat.string(bytes)
    }

    var body: some View {
        let selected = items.count { model.selectedItemIDs.contains($0.id) }
        HStack(spacing: 9) {
            Button(action: open) {
                HStack(spacing: 9) {
                    Image(systemName: category.symbolName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(color.gradient, in: .rect(cornerRadius: 7))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(category.title).fontWeight(.medium)
                        if reviewing {
                            Text(items.count == 1 ? "1 item" : "\(items.count) items")
                                .font(.caption).foregroundStyle(.secondary)
                        } else if selected > 0 && (!quick || selected < items.count) {
                            Text("\(selected) of \(items.count) selected")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: 2)
                    Text(size).monospacedDigit().fixedSize()
                    if !quick {
                        Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
                    }
                }
                .frame(minHeight: 43)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(category.summary)
            if quick {
                Toggle("Select all \(category.title)", isOn: Binding(
                    get: { selected == items.count },
                    set: { model.setSelected($0, category: category) }
                ))
                .toggleStyle(.checkbox).labelsHidden()
            }
        }
        .padding(.horizontal, 12)
    }
}
