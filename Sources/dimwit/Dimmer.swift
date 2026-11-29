import AppKit

@MainActor
final class Dimmer: NSObject {
    private let defaults = UserDefaults.standard
    private var overlays: [CGDirectDisplayID: NSWindow] = [:]
    private var activeDisplay: CGDirectDisplayID?
    private var lastFocus: (window: CGWindowID, display: CGDirectDisplayID)?
    private var lastMouseDisplay: CGDirectDisplayID?
    private var lit: Set<CGDirectDisplayID> = []
    private var timer: Timer?

    var enabled: Bool {
        get { defaults.bool(forKey: "enabled") }
        set { defaults.set(newValue, forKey: "enabled"); refreshTimer(); apply() }
    }

    var level: Double {
        get { defaults.double(forKey: "level") }
        set { defaults.set(newValue, forKey: "level"); apply() }
    }

    var followMouse: Bool {
        get { defaults.bool(forKey: "followMouse") }
        set {
            defaults.set(newValue, forKey: "followMouse")
            lastMouseDisplay = nil
            if !newValue { activeDisplay = lastFocus?.display ?? activeDisplay }
            tick()
        }
    }

    var mouseSharesLight: Bool {
        get { defaults.bool(forKey: "mouseSharesLight") }
        set { defaults.set(newValue, forKey: "mouseSharesLight"); tick() }
    }

    override init() {
        defaults.register(defaults: ["enabled": true, "level": 0.85, "followMouse": true, "mouseSharesLight": true])
        super.init()
    }

    func start() {
        rebuildOverlays()
        NotificationCenter.default.addObserver(
            self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(tick),
            name: NSWorkspace.didActivateApplicationNotification, object: nil)
        refreshTimer()
        tick()
    }

    @objc private func screensChanged() {
        rebuildOverlays()
        tick()
    }

    private func refreshTimer() {
        timer?.invalidate()
        timer = nil
        guard enabled else { return }
        let poll = Timer(timeInterval: 0.25, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        poll.tolerance = 0.1
        RunLoop.main.add(poll, forMode: .common)
        timer = poll
    }

    @objc private func tick() {
        guard enabled, overlays.count > 1 else { return }

        if let focus = focusedWindow(),
           focus.window != lastFocus?.window || focus.display != lastFocus?.display {
            lastFocus = focus
            activeDisplay = focus.display
        }

        let mouse = followMouse ? mouseDisplay() : nil
        if let mouse, mouse != lastMouseDisplay {
            lastMouseDisplay = mouse
            activeDisplay = mouse
        }

        var next: Set<CGDirectDisplayID> = []
        if let activeDisplay { next.insert(activeDisplay) }
        if mouseSharesLight, let mouse {
            next.insert(mouse)
            if let focusDisplay = lastFocus?.display { next.insert(focusDisplay) }
        }

        guard next != lit else { return }
        lit = next
        apply()
    }

    private func apply() {
        let dimming = enabled && overlays.count > 1 && !lit.isEmpty
        for (display, window) in overlays {
            let target = dimming && !lit.contains(display) ? level : 0
            guard abs(window.alphaValue - target) > 0.001 else { continue }
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.18
                window.animator().alphaValue = target
            }
        }
    }

    private func focusedWindow() -> (window: CGWindowID, display: CGDirectDisplayID)? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              app.processIdentifier != getpid(),
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]
        else { return nil }

        for info in windows {
            guard info[kCGWindowOwnerPID as String] as? pid_t == app.processIdentifier,
                  info[kCGWindowLayer as String] as? Int == 0,
                  (info[kCGWindowAlpha as String] as? Double ?? 1) > 0,
                  let number = info[kCGWindowNumber as String] as? CGWindowID,
                  let boundsDict = info[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsDict),
                  bounds.width > 40, bounds.height > 40,
                  let display = display(containing: bounds)
            else { continue }
            return (number, display)
        }
        return nil
    }

    private func display(containing rect: CGRect) -> CGDirectDisplayID? {
        var best: (display: CGDirectDisplayID, area: CGFloat)?
        for display in overlays.keys {
            let overlap = CGDisplayBounds(display).intersection(rect)
            guard !overlap.isNull else { continue }
            let area = overlap.width * overlap.height
            if area > (best?.area ?? 0) { best = (display, area) }
        }
        return best?.display
    }

    private func mouseDisplay() -> CGDirectDisplayID? {
        guard let point = CGEvent(source: nil)?.location else { return nil }
        var display: CGDirectDisplayID = 0
        var count: UInt32 = 0
        guard CGGetDisplaysWithPoint(point, 1, &display, &count) == .success, count > 0 else { return nil }
        return display
    }

    private func rebuildOverlays() {
        for window in overlays.values { window.close() }
        overlays = [:]
        for screen in NSScreen.screens {
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { continue }
            overlays[number.uint32Value] = makeOverlay(frame: screen.frame)
        }
        if let active = activeDisplay, overlays[active] == nil { activeDisplay = nil }
        lastFocus = nil
        lastMouseDisplay = nil
        lit = []
        apply()
    }

    private func makeOverlay(frame: NSRect) -> NSWindow {
        let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.setFrame(frame, display: false)
        window.backgroundColor = .black
        window.isOpaque = false
        window.hasShadow = false
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.isReleasedWhenClosed = false
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.overlayWindow)))
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        window.orderFrontRegardless()
        return window
    }
}
