import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusController: StatusController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = StatusController(store: ZoneStore())
        statusController = controller
        #if DEBUG
        if let dir = ProcessInfo.processInfo.environment["TZBUDDY_SNAPSHOT_DIR"] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                controller.runSnapshotSelfTest(to: URL(fileURLWithPath: dir))
            }
        }
        #endif
    }
}
