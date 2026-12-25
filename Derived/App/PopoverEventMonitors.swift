import AppKit

@MainActor
final class PopoverEventMonitors {
    private var globalMonitor: Any?
    private var localMonitor: Any?

    func start(button: NSStatusBarButton, window: NSWindow, dismiss: @escaping () -> Void) {
        stop()
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak button] event in
            // The status item handles the matching mouse-up itself.
            if event.type == .leftMouseDown, let button, let bar = button.window,
               bar.convertToScreen(button.convert(button.bounds, to: nil)).contains(NSEvent.mouseLocation) {
                return
            }
            dismiss()
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: clicks.union(.keyDown)) {
            [weak button, weak window] event in
            guard let window, window.attachedSheet == nil, NSApp.modalWindow == nil else { return event }
            if event.type == .keyDown {
                guard event.keyCode == 53, event.window === window else { return event }
                dismiss()
                return nil
            }
            if event.window === window || event.window?.parent === window { return event }
            if event.type == .leftMouseDown, let button, event.window === button.window,
               button.bounds.contains(button.convert(event.locationInWindow, from: nil)) {
                return event
            }
            dismiss()
            return event
        }
    }

    func stop() {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        globalMonitor = nil
        localMonitor = nil
    }
}
