import SwiftUI

/// The main drop-down: every tracked zone with its current time.
struct ZoneListView: View {
    let store: ZoneStore
    let panel: PanelState

    private let maxVisibleRows = 8
    private let rowHeight: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            PanelHeader(title: "Time Zones") {
                Button {
                    panel.route = .settings
                } label: {
                    Image(systemName: "gearshape")
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("Settings")
                .accessibilityLabel("Settings")
            }

            Divider()

            if store.zones.isEmpty {
                emptyState
            } else if store.zones.count > maxVisibleRows {
                ScrollView { rows }
                    .frame(height: rowHeight * CGFloat(maxVisibleRows))
            } else {
                rows
            }
        }
    }

    private var rows: some View {
        TimelineView(.everyMinute) { context in
            VStack(spacing: 0) {
                ForEach(store.zones) { zone in
                    ZoneRow(zone: zone, date: context.date, use24Hour: store.use24Hour)
                        .frame(height: rowHeight)
                    if zone.id != store.zones.last?.id {
                        Divider().padding(.leading, 44)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Time Zones", systemImage: "globe")
        } description: {
            Text("Add the places you want to keep an eye on.")
        } actions: {
            Button("Add Time Zone…") { panel.route = .addZone }
        }
        .padding(.vertical, 12)
    }
}

struct ZoneRow: View {
    let zone: TrackedZone
    let date: Date
    let use24Hour: Bool

    var body: some View {
        let tz = zone.timeZone
        let daytime = ClockFormat.isDaytime(date, in: tz)

        HStack(spacing: 12) {
            Image(systemName: daytime ? "sun.max.fill" : "moon.fill")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(daytime ? Color.orange : Color.indigo)
                .frame(width: 16)
                .accessibilityLabel(daytime ? "Daytime" : "Nighttime")

            VStack(alignment: .leading, spacing: 1) {
                Text(zone.displayTitle)
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(zone.city)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 1) {
                Text(ClockFormat.time(date, in: tz, use24Hour: use24Hour))
                    .font(.title3.weight(.regular).monospacedDigit())
                Text("\(ClockFormat.dayLabel(date, in: tz)), \(ClockFormat.relativeOffset(date, in: tz))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .accessibilityElement(children: .combine)
    }
}
