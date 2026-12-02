import AppKit
import SwiftUI

/// Owns the menu bar item and its drop-down panel.
///
/// Behaviour:
/// - Hover over the icon → the panel drops down after a short delay.
/// - Move the pointer away → it closes again (unless pinned).
/// - Click the icon → pins the panel open (click again to close).
/// - Click anywhere else, or press Esc → closes.
@MainActor
final class StatusController: NSResponder, NSPopoverDelegate {
    private let store: ZoneStore
    private let panel = PanelState()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()

    private var hoverOpenTimer: Timer?
    private var proximityTimer: Timer?
    private var pointerLeftAt: Date?
    private var outsideClickMonitor: Any?
    private var keyMonitor: Any?

    #if DEBUG
    /// Self-test mode: never activate the app or watch global input.
    var debugPassive = false
    #endif

    private let hoverOpenDelay: TimeInterval = 0.15
    private let hoverCloseGrace: TimeInterval = 0.35

    init(store: ZoneStore) {
        self.store = store
        super.init()
        configureButton()
        configurePopover()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    // MARK: - Setup

    private func configureButton() {
        guard let button = statusItem.button else { return }
        let image = NSImage(systemSymbolName: "globe", accessibilityDescription: "TZ Buddy")
        image?.isTemplate = true
        button.image = image
        button.toolTip = nil
        button.target = self
        button.action = #selector(statusItemClicked)

        let tracking = NSTrackingArea(
            rect: .zero,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        button.addTrackingArea(tracking)
    }

    private func configurePopover() {
        popover.behavior = .applicationDefined
        popover.animates = true
        popover.delegate = self

        let host = NSHostingController(rootView: RootView(store: store, panel: panel))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host

        panel.onNeedsFocus = { [weak self] in self?.focusPanel() }
    }

    // MARK: - Hover

    override func mouseEntered(with event: NSEvent) {
        guard store.openOnHover, !popover.isShown else { return }
        hoverOpenTimer?.invalidate()
        hoverOpenTimer = Timer.scheduledTimer(withTimeInterval: hoverOpenDelay, repeats: false) { _ in
            MainActor.assumeIsolated { [weak self] in
                guard let self, !self.popover.isShown, self.pointerIsOverButton() else { return }
                self.show(pinned: false)
            }
        }
    }

    override func mouseExited(with event: NSEvent) {
        hoverOpenTimer?.invalidate()
        hoverOpenTimer = nil
    }

    // MARK: - Click

    @objc private func statusItemClicked() {
        hoverOpenTimer?.invalidate()
        if popover.isShown {
            if panel.keepsOpenWithoutHover {
                close()
            } else {
                // Opened by hover; a click means "keep it open".
                panel.pinned = true
                focusPanel()
            }
        } else {
            show(pinned: true)
        }
    }

    // MARK: - Show / close

    private func show(pinned: Bool) {
        guard let button = statusItem.button else { return }
        panel.pinned = pinned
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        button.highlight(true)
        if pinned { focusPanel() }
        startMonitoring()
    }

    private func close() {
        guard popover.isShown else { return }
        popover.performClose(nil)
    }

    func popoverDidClose(_ notification: Notification) {
        stopMonitoring()
        statusItem.button?.highlight(false)
        panel.pinned = false
        panel.route = .zones
    }

    private func focusPanel() {
        #if DEBUG
        if debugPassive { return }
        #endif
        NSApp.activate()
        popover.contentViewController?.view.window?.makeKey()
    }

    // MARK: - Monitoring while open

    private func startMonitoring() {
        stopMonitoring()

        proximityTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            MainActor.assumeIsolated { [weak self] in self?.checkPointerProximity() }
        }
        #if DEBUG
        if debugPassive { return }
        #endif

        // Clicks in other apps close the panel.
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { _ in
            MainActor.assumeIsolated { [weak self] in self?.close() }
        }

        // Esc steps back from "Add Time Zone", otherwise closes.
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard event.keyCode == 53 else { return event }
            MainActor.assumeIsolated { [weak self] in
                guard let self else { return }
                if self.panel.route == .addZone {
                    self.panel.route = .settings
                } else {
                    self.close()
                }
            }
            return nil
        }
    }

    private func stopMonitoring() {
        proximityTimer?.invalidate()
        proximityTimer = nil
        pointerLeftAt = nil
        if let outsideClickMonitor { NSEvent.removeMonitor(outsideClickMonitor) }
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        outsideClickMonitor = nil
        keyMonitor = nil
    }

    private func checkPointerProximity() {
        guard popover.isShown, !panel.keepsOpenWithoutHover else {
            pointerLeftAt = nil
            return
        }
        if pointerIsNearPanel() {
            pointerLeftAt = nil
        } else if let leftAt = pointerLeftAt {
            if Date.now.timeIntervalSince(leftAt) > hoverCloseGrace { close() }
        } else {
            pointerLeftAt = .now
        }
    }

    #if DEBUG
    var debugPanelWindow: NSWindow? { popover.contentViewController?.view.window }
    var debugPopover: NSPopover { popover }
    var debugButtonFrame: NSRect? { buttonFrame }
    var debugPointerNearPanel: Bool { pointerIsNearPanel() }
    func debugShowUnpinned() { show(pinned: false) }
    func debugClose() { close() }
    func debugShow(route: PanelState.Route, query: String = "") {
        if !popover.isShown { show(pinned: true) }
        panel.route = route
        panel.searchQuery = query
    }
    #endif

    // MARK: - Geometry

    private var buttonFrame: NSRect? {
        guard let button = statusItem.button, let window = button.window else { return nil }
        return window.convertToScreen(button.convert(button.bounds, to: nil))
    }

    private func pointerIsOverButton() -> Bool {
        guard let frame = buttonFrame else { return false }
        return frame.contains(NSEvent.mouseLocation)
    }

    /// True while the pointer is on the icon, on the panel, or crossing the gap between them.
    private func pointerIsNearPanel() -> Bool {
        let point = NSEvent.mouseLocation
        guard let buttonFrame else { return false }
        if buttonFrame.insetBy(dx: -2, dy: -2).contains(point) { return true }

        guard let panelFrame = popover.contentViewController?.view.window?.frame else { return false }
        if panelFrame.insetBy(dx: -8, dy: -8).contains(point) { return true }

        let bridge = NSRect(
            x: buttonFrame.minX - 8,
            y: panelFrame.maxY,
            width: buttonFrame.width + 16,
            height: max(0, buttonFrame.minY - panelFrame.maxY)
        )
        return bridge.contains(point)
    }
}
