import AppKit

func menuBarIcon(dimming: Bool) -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
        NSColor.black.set()
        drawScreen(halfDimmed: dimming)
        drawHat()
        return true
    }
    image.isTemplate = true
    image.accessibilityDescription = dimming ? "dimwit: dimming on" : "dimwit: dimming off"
    return image
}

private func drawScreen(halfDimmed: Bool) {
    let screen = NSBezierPath(roundedRect: NSRect(x: 1.2, y: 1.6, width: 15.6, height: 10), xRadius: 1.8, yRadius: 1.8)
    screen.lineWidth = 1.5
    screen.stroke()

    guard halfDimmed else { return }
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(rect: NSRect(x: 9, y: 0, width: 9, height: 18)).addClip()
    screen.fill()
    NSGraphicsContext.restoreGraphicsState()
}

private func drawHat() {
    let base = NSPoint(x: 12.6, y: 11.6)

    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }

    let tilt = NSAffineTransform()
    tilt.translateX(by: base.x, yBy: base.y)
    tilt.rotate(byDegrees: -20)
    tilt.translateX(by: -base.x, yBy: -base.y)
    tilt.concat()

    let cone = NSBezierPath()
    cone.move(to: NSPoint(x: base.x, y: base.y + 5.4))
    cone.line(to: NSPoint(x: base.x + 2.3, y: base.y + 0.4))
    cone.line(to: NSPoint(x: base.x - 2.3, y: base.y + 0.4))
    cone.close()
    cone.lineJoinStyle = .round

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current?.compositingOperation = .clear
    cone.lineWidth = 2.6
    cone.fill()
    cone.stroke()
    NSGraphicsContext.restoreGraphicsState()

    cone.lineWidth = 0.8
    cone.fill()
    cone.stroke()
}
