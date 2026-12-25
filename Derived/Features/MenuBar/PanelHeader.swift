import SwiftUI

struct PanelHeader: View {
    let model: AppModel
    let settings: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 42, height: 42)
            VStack(alignment: .leading, spacing: 2) {
                Text("Derived").font(.title3.weight(.semibold))
                Group {
                    if model.isScanning {
                        Text("Scanning…")
                    } else if let date = model.report?.scannedAt {
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            Text(ScanTimestampText.string(scannedAt: date, now: context.date))
                        }
                    }
                }
                .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            PanelIconButton(title: "Rescan", symbol: "arrow.clockwise") {
                Task { await model.scan() }
            }
            .disabled(model.isScanning || model.isCleaning)
            PanelIconButton(title: "Settings", symbol: "gearshape", action: settings)
        }
        .padding(.horizontal, 14)
        .frame(height: 66)
    }
}

private struct PanelIconButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            let icon = Image(systemName: symbol)
                .font(.title3.weight(.medium))
                .frame(width: 32, height: 32)
                .contentShape(.circle)
            if #available(macOS 26, *) {
                icon.glassEffect(.regular.interactive(), in: .circle)
            } else {
                icon.background(.quaternary, in: .circle)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .help(title)
    }
}

struct PanelBackButton: View {
    let title: String
    var backTitle = "Derived"
    let back: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            PanelIconButton(title: "Back to \(backTitle)", symbol: "chevron.left", action: back)
            Text(title).font(.title3.weight(.semibold))
            Spacer()
        }
        .padding(.horizontal, 18)
        .frame(height: 56)
    }
}
