import AppKit
import Observation

@MainActor
final class StatusItemController {
    private let model: AppModel
    private let statusItem: NSStatusItem
    private let popoverController: MenuBarPopoverController

    init(
        model: AppModel,
        softwareUpdateController: SoftwareUpdateController,
        agentToolsUpdateController: AgentToolsUpdateController
    ) {
        self.model = model
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        popoverController = MenuBarPopoverController(
            model: model,
            softwareUpdateController: softwareUpdateController,
            agentToolsUpdateController: agentToolsUpdateController
        )

        configureStatusButton()
        observeReclaimableBytes()
    }

    #if DEBUG
    func showPanelForTesting() {
        togglePanel()
    }
    #endif

    private func configureStatusButton() {
        guard let button = statusItem.button else { return }
        button.image = DerivedStatusIcon.make()
        button.imagePosition = .imageOnly
        button.target = self
        button.action = #selector(togglePanel)
        button.sendAction(on: [.leftMouseUp])
        updateStatusButton(reclaimableBytes: 0)
    }

    @objc private func togglePanel() {
        guard let button = statusItem.button else { return }
        popoverController.toggle(from: button)
    }

    private func observeReclaimableBytes() {
        withObservationTracking {
            updateStatusButton(reclaimableBytes: model.report?.recommendedBytes ?? 0)
        } onChange: { [self] in
            Task { @MainActor in
                observeReclaimableBytes()
            }
        }
    }

    private func updateStatusButton(reclaimableBytes: Int64) {
        guard let button = statusItem.button else { return }
        let formattedBytes = ByteCountFormat.string(reclaimableBytes)
        button.setAccessibilityLabel("Derived, \(formattedBytes) reclaimable")
    }
}
