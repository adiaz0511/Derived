import SwiftUI

struct StorageSummaryCard: View {
    let snapshot: DiskStorageSnapshot?
    var selectedBytes: Int64 = 0
    var estimate: Binding<Bool>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let snapshot {
            let projected = estimate?.wrappedValue == true
            let value = projected ? snapshot.afterRemoving(selectedBytes) : snapshot
            VStack(spacing: 6) {
                HStack {
                    Text("Mac storage").fontWeight(.semibold)
                    Spacer()
                    if let estimate {
                        Picker("Storage estimate", selection: estimate) {
                            Text("Now").tag(false)
                            Text("After cleanup").tag(true)
                        }
                        .pickerStyle(.segmented).labelsHidden().controlSize(.small).fixedSize()
                    } else {
                        Text("\(value.usedFraction.formatted(.percent.precision(.fractionLength(1)))) full")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                GeometryReader { geometry in
                    Capsule()
                        .fill(.quaternary)
                        .overlay(alignment: .leading) {
                            Capsule().fill(.blue)
                                .frame(width: geometry.size.width * value.usedFraction)
                                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: value.usedFraction)
                        }
                }
                .frame(height: 7)
                .accessibilityElement()
                .accessibilityLabel("Mac storage used")
                .accessibilityValue(value.usedFraction.formatted(.percent.precision(.fractionLength(1))))
                HStack {
                    Text("\(ByteCountFormat.string(value.usedBytes)) of \(ByteCountFormat.string(value.totalBytes)) used")
                    Spacer()
                    Text("\(projected ? "≈ " : "")\(ByteCountFormat.string(value.availableBytes)) free")
                }
                .monospacedDigit().font(.caption).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 5)
        } else {
            Text("Storage capacity unavailable").font(.caption).foregroundStyle(.secondary)
        }
    }
}
