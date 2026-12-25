import SwiftUI

struct CleanupCandidateRow: View {
    let item: CleanupItem
    let isSelected: Bool
    let isPinned: Bool
    let onSelectionChange: (Bool) -> Void
    let onPinChange: (String, Bool) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(displayName)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .truncationMode(.middle)
                metadata
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if item.isActive || item.runtime?.isNewestForPlatform == true || item.runtime?.isPrerelease == true {
                    CleanupRowStatusLabels(item: item)
                }
            }
            .help(item.path)
            Spacer(minLength: 0)
            if let runtime = item.runtime {
                let title = isPinned ? "Unpin runtime" : "Pin runtime"
                Button(title, systemImage: isPinned ? "pin.fill" : "pin") {
                    onPinChange(runtime.id, !isPinned)
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .foregroundStyle(isPinned ? .blue : .secondary)
                .help(title)
                .accessibilityLabel("\(title) \(item.name)")
            }
            VStack(alignment: .trailing, spacing: 2) {
                Text(item.byteCount == 0 ? "0 KB" : ByteCountFormat.string(item.byteCount))
                    .monospacedDigit()
                if item.sizeClassification == .apfsCloneLogical {
                    Text("Logical size").font(.caption).foregroundStyle(.secondary)
                }
            }
            .fixedSize()
            Toggle("Select \(item.name)", isOn: Binding(get: { isSelected }, set: onSelectionChange))
                .toggleStyle(.checkbox)
                .disabled(item.isActive && !isSelected)
                .labelsHidden()
        }
        .padding(.vertical, 10)
        .frame(minHeight: 54)
    }

    private var displayName: String {
        guard item.category == .derivedData,
              let suffix = item.name.firstMatch(of: /-[a-z]{28}$/) else { return item.name }
        return String(item.name[..<suffix.range.lowerBound])
    }

    @ViewBuilder private var metadata: some View {
        if let build = item.runtime?.buildVersion {
            Text("Build \(build)")
        } else if let date = item.modifiedAt {
            HStack(spacing: 5) {
                Text("Modified \(date.formatted(date: .abbreviated, time: .omitted))")
                if displayName != item.name {
                    Text("· \(item.name.suffix(6))").monospaced()
                }
            }
            .lineLimit(1)
        } else {
            PathBreadcrumb(path: item.path)
        }
    }
}
