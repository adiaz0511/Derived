import AppKit
import SwiftUI

@MainActor
final class MenuBarPopoverController: NSObject, NSPopoverDelegate {
    private let popover = NSPopover()
    private let makePanel: () -> MenuBarPanel
    private let monitors = PopoverEventMonitors()

    init(
        model: AppModel,
        softwareUpdateController: SoftwareUpdateController,
        agentToolsUpdateController: AgentToolsUpdateController
    ) {
        makePanel = {
            MenuBarPanel(
                model: model,
                softwareUpdateController: softwareUpdateController,
                agentToolsUpdateController: agentToolsUpdateController
            )
        }
        super.init()
        popover.delegate = self
        popover.animates = false
        popover.behavior = .applicationDefined
    }

    func toggle(from button: NSStatusBarButton) {
        if popover.isShown {
            dismiss()
            return
        }

        // Navigation and scroll position belong to one presentation. The model keeps the scan and selections.
        let host = NSHostingController(rootView: makePanel())
        let size = NSSize(width: DesignMetrics.panelWidth, height: DesignMetrics.panelHeight)
        host.sizingOptions = []
        host.preferredContentSize = size
        host.view.setFrameSize(size)
        popover.contentViewController = host
        popover.contentSize = size
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        guard popover.isShown, let window = host.view.window else { return }
        window.makeKey()
        monitors.start(button: button, window: window) { [weak self] in
            self?.dismiss()
        }
    }

    private func dismiss() {
        guard popover.contentViewController?.view.window?.attachedSheet == nil, NSApp.modalWindow == nil else { return }
        popover.performClose(nil)
    }

    func popoverDidClose(_ notification: Notification) {
        monitors.stop()
        popover.contentViewController = nil
    }
}
