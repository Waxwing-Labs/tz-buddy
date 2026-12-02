import Observation

/// Which screen the drop-down panel shows, whether it is "pinned" open,
/// and the small bits of per-screen UI state.
///
/// UI state lives here rather than in SwiftUI `@State` so the app builds with
/// only the Command Line Tools, which don't ship the SwiftUI macro plugin.
@MainActor
@Observable
final class PanelState {
    enum Route { case zones, settings, addZone }

    var route: Route = .zones {
        didSet {
            guard route != oldValue else { return }
            if route == .addZone { searchQuery = "" }
            if route == .settings { launchAtLogin = LoginItem.isEnabled; loginError = nil }
            if route != .zones { onNeedsFocus?() }
        }
    }

    /// Pinned panels (opened by click, or showing settings) ignore hover-out.
    var pinned = false

    // Add Time Zone screen
    var searchQuery = ""

    // Settings screen
    var launchAtLogin = LoginItem.isEnabled
    var loginError: String?

    /// Called when the panel needs keyboard focus (settings has text fields).
    @ObservationIgnored var onNeedsFocus: (() -> Void)?

    var keepsOpenWithoutHover: Bool { pinned || route != .zones }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try LoginItem.setEnabled(enabled)
            loginError = nil
        } catch {
            loginError = "Couldn’t update login item: \(error.localizedDescription)"
        }
        launchAtLogin = LoginItem.isEnabled
    }
}
