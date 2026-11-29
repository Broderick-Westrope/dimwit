import AppKit

func menuBarIcon(dimming: Bool) -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
        NSColor.black.set()
        drawHat(filled: dimming)
        if dimming { drawRays() }
        return true
    }
    image.isTemplate = true
    image.accessibilityDescription = dimming ? "dimwit: dimming on" : "dimwit: dimming off"
    return image
}

private func drawHat(filled: Bool) {
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }

    let tilt = NSAffineTransform()
    tilt.translateX(by: 9, yBy: 5.6)
    tilt.rotate(byDegrees: -14)
    tilt.translateX(by: -9, yBy: -5.6)
    tilt.concat()

    let cone = NSBezierPath()
    cone.move(to: NSPoint(x: 9, y: 13.6))
    cone.line(to: NSPoint(x: 11.9, y: 6.4))
    cone.line(to: NSPoint(x: 6.1, y: 6.4))
    cone.close()
    cone.lineWidth = 1.2
    cone.lineJoinStyle = .round
    if filled { cone.fill() }
    cone.stroke()

    NSBezierPath(roundedRect: NSRect(x: 4.9, y: 4.6, width: 8.2, height: 1.6), xRadius: 0.8, yRadius: 0.8).fill()

    guard filled else { return }
    NSGraphicsContext.current?.compositingOperation = .clear
    let band = NSBezierPath()
    band.move(to: NSPoint(x: 6.9, y: 8.3))
    band.line(to: NSPoint(x: 11.1, y: 8.3))
    band.lineWidth = 0.9
    band.stroke()
}

private func drawRays() {
    let center = NSPoint(x: 9, y: 8.6)
    for index in 0..<8 {
        let angle = CGFloat(index) * .pi / 4 + .pi / 2
        let ray = NSBezierPath()
        ray.move(to: NSPoint(x: center.x + cos(angle) * 6.6, y: center.y + sin(angle) * 6.6))
        ray.line(to: NSPoint(x: center.x + cos(angle) * 8.4, y: center.y + sin(angle) * 8.4))
        ray.lineWidth = 1.2
        ray.lineCapStyle = .round
        ray.stroke()
    }
}
