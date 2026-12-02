#if DEBUG
import AppKit

/// Debug-only visual self-test. Run a debug build with
/// `TZBUDDY_SNAPSHOT_DIR=/some/dir .build/debug/TZBuddy` and the app opens its
/// own panel, walks every screen in light and dark mode, writes PNGs, and quits.
extension StatusController {
    func runSnapshotSelfTest(to directory: URL) {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        debugPassive = true

        let steps: [(String, NSAppearance.Name, () -> Void)] = [
            ("zones-light", .aqua, { self.debugShow(route: .zones) }),
            ("settings-light", .aqua, { self.debugShow(route: .settings) }),
            ("picker-light", .aqua, { self.debugShow(route: .addZone, query: "new") }),
            ("zones-dark", .darkAqua, { self.debugShow(route: .zones) }),
            ("settings-dark", .darkAqua, { self.debugShow(route: .settings) }),
        ]

        func run(_ index: Int) {
            guard index < steps.count else {
                print("snapshots written to \(directory.path)")
                runHoverOutTest()
                return
            }
            let (name, appearance, action) = steps[index]
            debugPopover.appearance = NSAppearance(named: appearance)
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.debugCapture(to: directory.appendingPathComponent("\(name).png"))
                run(index + 1)
            }
        }
        run(0)
    }

    /// Opens the panel as if by hover, then checks it closes on its own
    /// when the pointer is not over the icon or panel.
    private func runHoverOutTest() {
        debugClose()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.debugShowUnpinned()
            let near = self.debugPointerNearPanel
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                let shown = self.debugPopover.isShown
                let verdict = near ? "SKIPPED (pointer is over the panel)" : (shown ? "FAIL (still open)" : "PASS (closed itself)")
                print("hover-out test: pointer near panel=\(near), still shown=\(shown) → \(verdict)")
                NSApp.terminate(nil)
            }
        }
    }

    func debugCapture(to url: URL) {
        guard let window = debugPanelWindow, let view = window.contentView?.superview ?? window.contentView else {
            print("no panel window for \(url.lastPathComponent)")
            return
        }
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
        print("\(url.lastPathComponent): panel \(window.frame.size), button \(debugButtonFrame ?? .zero)")
    }
}
#endif
