import Foundation

/// Every time zone the system knows about, shaped for search and display.
enum TimeZoneCatalog {
    struct Entry: Identifiable, Hashable, Sendable {
        let id: String          // e.g. "America/Argentina/Buenos_Aires"
        let city: String        // "Buenos Aires"
        let zoneName: String    // "Argentina Time"
        let searchText: String
    }

    static let all: [Entry] = TimeZone.knownTimeZoneIdentifiers
        .filter { $0.contains("/") || $0 == "UTC" }
        .map { id in
            let city = city(for: id)
            let zoneName = TimeZone(identifier: id)?.localizedName(for: .generic, locale: .current) ?? ""
            return Entry(
                id: id,
                city: city,
                zoneName: zoneName,
                searchText: "\(city) \(id) \(zoneName)".lowercased()
            )
        }
        .sorted { $0.city.localizedStandardCompare($1.city) == .orderedAscending }

    static func city(for identifier: String) -> String {
        let last = identifier.split(separator: "/").last.map(String.init) ?? identifier
        return last.replacingOccurrences(of: "_", with: " ")
    }

    static func search(_ query: String) -> [Entry] {
        let terms = query.lowercased().split(separator: " ")
        guard !terms.isEmpty else { return all }
        let matches = all.filter { entry in terms.allSatisfy { entry.searchText.contains($0) } }
        // Cities that start with the query first ("new" → New York before Auckland).
        let prefix = query.lowercased().trimmingCharacters(in: .whitespaces)
        let (starts, rest) = matches.reduce(into: ([Entry](), [Entry]())) { result, entry in
            if entry.city.lowercased().hasPrefix(prefix) { result.0.append(entry) } else { result.1.append(entry) }
        }
        return starts + rest
    }
}
