import SwiftUI

struct AutomaticCleanupRuleRow: View {
    let category: CleanupAutomationCategory
    let rule: CleanupAutomationRule
    let onSetEnabled: (Bool) -> Void
    let onSetFrequency: (CleanupFrequency) -> Void
    @State private var isShowingEnableConfirmation = false

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 10) {
                Label(category.title, systemImage: category.symbolName)
                Spacer()
                Picker("\(category.title) frequency", selection: frequencyBinding) {
                    ForEach(CleanupFrequency.allCases) { frequency in
                        Text(frequency.title).tag(frequency)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .controlSize(.small)
                .frame(width: 90)
                Toggle("Automatically delete all \(category.title)", isOn: enabledBinding)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
            }
            .frame(minHeight: 35)

            if rule.isEnabled {
                VStack(alignment: .leading, spacing: 3) {
                    Text(lastRunDescription)
                    if let nextRunDate = rule.nextRunDate() {
                        Text("Next cleanup \(nextRunDate.formatted(date: .abbreviated, time: .shortened))")
                    }
                }
                .font(.caption)
                .padding(.bottom, 6)
                .foregroundStyle(.secondary)
            }
        }
        .alert(
            "Enable Automatic \(category.title) Cleanup?",
            isPresented: $isShowingEnableConfirmation
        ) {
            Button("Enable Automation", role: .destructive) {
                onSetEnabled(true)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Derived will permanently delete all \(category.title) every \(rule.frequency.intervalDescription) when it is due. It runs only while this app is open and development tools are closed.")
        }
    }

    private var enabledBinding: Binding<Bool> {
        Binding(
            get: { rule.isEnabled },
            set: { requestedValue in
                if requestedValue {
                    isShowingEnableConfirmation = true
                } else {
                    onSetEnabled(false)
                }
            }
        )
    }

    private var frequencyBinding: Binding<CleanupFrequency> {
        Binding(get: { rule.frequency }, set: onSetFrequency)
    }

    private var lastRunDescription: String {
        guard let lastRunAt = rule.lastRunAt else {
            return "No cleanups yet"
        }
        return "Last cleanup \(lastRunAt.formatted(date: .abbreviated, time: .shortened))"
    }
}
