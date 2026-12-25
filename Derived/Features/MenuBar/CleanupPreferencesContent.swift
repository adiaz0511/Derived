import SwiftUI

struct CleanupPreferencesContent: View {
    let model: AppModel
    @Bindable private var store: SettingsStore

    init(model: AppModel) {
        self.model = model
        store = model.settingsStore
    }

    var body: some View {
        SettingsSection(
            title: "Manual cleanup",
            description: "Choose what Derived selects after a scan and which runtimes need extra confirmation."
        ) {
            DeviceSupportPreference(
                isEnabled: $store.settings.preselectOldDeviceSupport,
                minimumAgeDays: $store.settings.deviceSupportMinimumAgeDays
            )
            PinnedRuntimeList(model: model)
        }
    }
}
