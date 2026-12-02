import SwiftUI

/// Searchable list of every system time zone.
struct ZonePickerView: View {
    let store: ZoneStore
    @Bindable var panel: PanelState
    @FocusState private var searchFocused: Bool

    private var results: [TimeZoneCatalog.Entry] { TimeZoneCatalog.search(panel.searchQuery) }

    var body: some View {
        VStack(spacing: 0) {
            PanelHeader(title: "Add Time Zone", back: { panel.route = .settings })
            Divider()

            TextField("Search cities or regions", text: $panel.searchQuery)
                .textFieldStyle(.roundedBorder)
                .focused($searchFocused)
                .onSubmit { if let first = results.first { add(first) } }
                .padding(12)

            let results = results
            if results.isEmpty {
                ContentUnavailableView.search(text: panel.searchQuery)
                    .frame(height: 360)
            } else {
                List(results) { entry in
                    Button { add(entry) } label: { row(entry) }
                        .buttonStyle(.plain)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .frame(height: 360)
            }
        }
        .onAppear { searchFocused = true }
    }

    private func row(_ entry: TimeZoneCatalog.Entry) -> some View {
        let alreadyAdded = store.zones.contains { $0.identifier == entry.id }
        return HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.city)
                Text(entry.zoneName.isEmpty ? entry.id : entry.zoneName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if alreadyAdded {
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Already added")
            }
            Text(ClockFormat.gmtOffset(TimeZone(identifier: entry.id) ?? .gmt))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    private func add(_ entry: TimeZoneCatalog.Entry) {
        store.add(entry.id)
        panel.route = .settings
    }
}
