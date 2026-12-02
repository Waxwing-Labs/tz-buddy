import ServiceManagement

/// Thin wrapper over SMAppService for the "Launch at Login" toggle.
enum LoginItem {
    @MainActor static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    @MainActor static func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
