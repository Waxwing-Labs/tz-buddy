import AppKit

// A menu bar extra: no Dock icon, no app menu (LSUIElement is also set in Info.plist).
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
