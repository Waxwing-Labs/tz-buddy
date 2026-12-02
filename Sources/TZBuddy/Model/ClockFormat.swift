import Foundation

/// Formatting helpers for times, offsets, and day labels.
enum ClockFormat {
    static func time(_ date: Date, in zone: TimeZone, use24Hour: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = zone
        formatter.setLocalizedDateFormatFromTemplate(use24Hour ? "HHmm" : "hmma")
        return formatter.string(from: date)
    }

    /// "Today", "Tomorrow", or "Yesterday" relative to the user's own day.
    static func dayLabel(_ date: Date, in zone: TimeZone) -> String {
        switch dayDifference(date, in: zone) {
        case 1...: "Tomorrow"
        case ..<0: "Yesterday"
        default: "Today"
        }
    }

    /// Offset from the user's current zone: "+9h", "−3h 30m", or "Same time".
    static func relativeOffset(_ date: Date, in zone: TimeZone) -> String {
        let diff = zone.secondsFromGMT(for: date) - TimeZone.current.secondsFromGMT(for: date)
        guard diff != 0 else { return "Same time" }
        return (diff > 0 ? "+" : "−") + duration(abs(diff))
    }

    /// Absolute offset: "GMT+9", "GMT−3:30", "GMT".
    static func gmtOffset(_ zone: TimeZone, at date: Date = .now) -> String {
        let seconds = zone.secondsFromGMT(for: date)
        guard seconds != 0 else { return "GMT" }
        let hours = abs(seconds) / 3600
        let minutes = (abs(seconds) % 3600) / 60
        let sign = seconds > 0 ? "+" : "−"
        return minutes == 0 ? "GMT\(sign)\(hours)" : "GMT\(sign)\(hours):\(String(format: "%02d", minutes))"
    }

    /// Daylight hours get a sun, night hours a moon.
    static func isDaytime(_ date: Date, in zone: TimeZone) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let hour = calendar.component(.hour, from: date)
        return (7..<19).contains(hour)
    }

    private static func duration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        switch (hours, minutes) {
        case (0, let m): return "\(m)m"
        case (let h, 0): return "\(h)h"
        case (let h, let m): return "\(h)h \(m)m"
        }
    }

    private static func dayDifference(_ date: Date, in zone: TimeZone) -> Int {
        func dayNumber(in tz: TimeZone) -> Int {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = tz
            let parts = calendar.dateComponents([.year, .month, .day], from: date)
            var utc = Calendar(identifier: .gregorian)
            utc.timeZone = TimeZone(identifier: "UTC")!
            let day = utc.date(from: parts) ?? date
            return Int(day.timeIntervalSince1970 / 86_400)
        }
        return dayNumber(in: zone) - dayNumber(in: .current)
    }
}
