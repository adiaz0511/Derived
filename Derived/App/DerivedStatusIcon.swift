import AppKit

enum DerivedStatusIcon {
    static func make() -> NSImage {
        let hammer = NSImage(systemSymbolName: "hammer.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 10, weight: .bold))
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.set()
            let drive = NSBezierPath(roundedRect: NSRect(x: 1, y: 2.75, width: 16, height: 4.5),
                                     xRadius: 2, yRadius: 2)
            drive.lineWidth = 1.5
            drive.stroke()
            let sides = NSBezierPath()
            sides.lineWidth = 1.5
            sides.lineCapStyle = .round
            for x: CGFloat in [1.25, 16.75] {
                let direction: CGFloat = x < 9 ? 1 : -1
                sides.move(to: NSPoint(x: x, y: 6))
                sides.line(to: NSPoint(x: x + 2 * direction, y: 11))
            }
            sides.stroke()
            NSBezierPath(ovalIn: NSRect(x: 13, y: 4, width: 2, height: 2)).fill()
            if let hammer {
                let width = 9.5 * hammer.size.width / hammer.size.height
                hammer.draw(in: NSRect(x: 9 - width / 2, y: 8.5, width: width, height: 9.5))
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Derived"
        return image
    }
}
