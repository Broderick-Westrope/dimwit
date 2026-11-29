import CoreGraphics
import Foundation

let overlayLevel = Int(CGWindowLevelForKey(.overlayWindow))

func overlays() -> String {
    let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
    let lines = windows.compactMap { info -> String? in
        guard info[kCGWindowOwnerName as String] as? String == "dimwit",
              info[kCGWindowLayer as String] as? Int == overlayLevel,
              let boundsDict = info[kCGWindowBounds as String] as? NSDictionary,
              let bounds = CGRect(dictionaryRepresentation: boundsDict),
              let alpha = info[kCGWindowAlpha as String] as? Double
        else { return nil }
        return "\(Int(bounds.width))x\(Int(bounds.height)) dim=\(String(format: "%.2f", alpha))"
    }
    return lines.isEmpty ? "no overlays (is dimwit running?)" : lines.joined(separator: ", ")
}

func displayUnderMouse(_ point: CGPoint) -> CGDirectDisplayID {
    var display: CGDirectDisplayID = 0
    var count: UInt32 = 0
    CGGetDisplaysWithPoint(point, 1, &display, &count)
    return display
}

var displays = [CGDirectDisplayID](repeating: 0, count: 8)
var displayCount: UInt32 = 0
CGGetActiveDisplayList(8, &displays, &displayCount)

let original = CGEvent(source: nil)?.location ?? .zero
let home = displayUnderMouse(original)
print("now:", overlays())

for display in displays.prefix(Int(displayCount)) where display != home {
    let bounds = CGDisplayBounds(display)
    CGWarpMouseCursorPosition(CGPoint(x: bounds.midX, y: bounds.midY))
    usleep(800_000)
    print("mouse on \(Int(bounds.width))x\(Int(bounds.height)):", overlays())
}

CGWarpMouseCursorPosition(original)
usleep(800_000)
print("mouse back:", overlays())
