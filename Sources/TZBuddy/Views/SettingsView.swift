import SwiftUI

/// Settings, shown inside the same drop-down panel.
struct SettingsView: View {
    @Bindable var store: ZoneStore
    @Bindable var panel: PanelState

    /// Tall enough to show everything for a few zones; scrolls beyond that.
    private var formHeight: CGFloat {
        min(330 + CGFloat(store.zones.count) * 52, 600)
    }

    var body: some View {
        VStack(spacing: 0) {
            PanelHeader(title: "Settings", back: { panel.route = .zones })
            Divider()

            Form {
                Section {
                    ForEach($store.zones) { $zone in
                        ZoneEditRow(zone: $zone, store: store)
                    }
                    .onMove { store.zones.move(fromOffsets: $0, toOffset: $1) }

                    Button {
                        panel.route = .addZone
                    } label: {
                        Label("Add Time Zone…", systemImage: "plus")
                    }
                    .buttonStyle(.borderless)
                } header: {
                    Text("Time Zones")
                } footer: {
                    Text("Click a name to rename it. Drag to reorder.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Toggle("24-Hour Time", isOn: $store.use24Hour)
                    Toggle("Open on Hover", isOn: $store.openOnHover)
                    Toggle("Launch at Login", isOn: Binding(
                        get: { panel.launchAtLogin },
                        set: { panel.setLaunchAtLogin($0) }
                    ))
                    if let loginError = panel.loginError {
                        Text(loginError)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("General")
                } footer: {
                    if !store.openOnHover {
                        Text("Click the menu bar icon to open TZ Buddy.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button("Quit TZ Buddy") { NSApp.terminate(nil) }
                        .keyboardShortcut("q")
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .frame(height: formHeight)
        }
    }

}

private struct ZoneEditRow: View {
    @Binding var zone: TrackedZone
    let store: ZoneStore

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                TextField("Title", text: $zone.title, prompt: Text(zone.city))
                    .textFieldStyle(.plain)
                    .labelsHidden()
                Text("\(zone.city) · \(ClockFormat.gmtOffset(zone.timeZone))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                store.remove(zone)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .red)
            }
            .buttonStyle(.borderless)
            .help("Remove \(zone.displayTitle)")
            .accessibilityLabel("Remove \(zone.displayTitle)")
        }
        .contextMenu {
            Button("Move Up") { store.move(zone, by: -1) }
                .disabled(store.zones.first?.id == zone.id)
            Button("Move Down") { store.move(zone, by: 1) }
                .disabled(store.zones.last?.id == zone.id)
            Divider()
            Button("Remove", role: .destructive) { store.remove(zone) }
        }
    }
}
