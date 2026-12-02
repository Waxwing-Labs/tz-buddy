import Foundation
import Observation

/// One time zone the user is tracking. `title` is whatever the user calls it
/// ("Mom", "Berlin office"); the city is derived from the zone identifier.
struct TrackedZone: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var identifier: String

    var timeZone: TimeZone { TimeZone(identifier: identifier) ?? .current }
    var city: String { TimeZoneCatalog.city(for: identifier) }
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? city : trimmed
    }
}

/// The app's whole persisted state, stored in UserDefaults.
@MainActor
@Observable
final class ZoneStore {
    private enum Keys {
        static let zones = "zones"
        static let use24Hour = "use24Hour"
        static let openOnHover = "openOnHover"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var zones: [TrackedZone] { didSet { saveZones() } }
    var use24Hour: Bool { didSet { defaults.set(use24Hour, forKey: Keys.use24Hour) } }
    var openOnHover: Bool { didSet { defaults.set(openOnHover, forKey: Keys.openOnHover) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let data = defaults.data(forKey: Keys.zones),
           let saved = try? JSONDecoder().decode([TrackedZone].self, from: data) {
            zones = saved
        } else {
            zones = Self.starterZones()
        }

        use24Hour = defaults.object(forKey: Keys.use24Hour) as? Bool ?? Self.localePrefers24Hour()
        openOnHover = defaults.object(forKey: Keys.openOnHover) as? Bool ?? true
    }

    func add(_ identifier: String) {
        zones.append(TrackedZone(title: TimeZoneCatalog.city(for: identifier), identifier: identifier))
    }

    func remove(_ zone: TrackedZone) {
        zones.removeAll { $0.id == zone.id }
    }

    func move(_ zone: TrackedZone, by delta: Int) {
        guard let index = zones.firstIndex(of: zone) else { return }
        let target = index + delta
        guard zones.indices.contains(target) else { return }
        zones.swapAt(index, target)
    }

    private func saveZones() {
        if let data = try? JSONEncoder().encode(zones) {
            defaults.set(data, forKey: Keys.zones)
        }
    }

    private static func starterZones() -> [TrackedZone] {
        let local = TimeZone.current.identifier
        var zones = [TrackedZone(title: "Home", identifier: local)]
        for (title, id) in [("London", "Europe/London"), ("Tokyo", "Asia/Tokyo")] where id != local {
            zones.append(TrackedZone(title: title, identifier: id))
        }
        return zones
    }

    private static func localePrefers24Hour() -> Bool {
        let format = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? ""
        return !format.contains("a")
    }
}
