import SwiftUI

struct DeviceSupportPreference: View {
    @Binding var isEnabled: Bool
    @Binding var minimumAgeDays: Int

    var body: some View {
        HStack {
            Label("Preselect old Device Support", systemImage: "cable.connector")
            Spacer()
            Toggle("Preselect old Device Support", isOn: $isEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .accessibilityHint("Select older iOS and watchOS support files after each scan.")
        }
        .frame(minHeight: 35)
        if isEnabled {
            MinimumAgeRuleRow(title: "Unmodified for", days: $minimumAgeDays, range: 1...730)
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.leading, 25)
                .padding(.bottom, 6)
        }
    }
}
