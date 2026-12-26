import Foundation

/// Check-in data shared between the Challenge 27 app and its widget (through an App Group).
enum Shared {
    static let group = "group.com.rabbitjunk.pushupchallenge"
    static let key = "pushups-done"
    static var defaults: UserDefaults { UserDefaults(suiteName: group) ?? .standard }

    static func dayKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    static func done() -> Set<String> {
        Set(defaults.stringArray(forKey: key) ?? [])
    }

    static func save(_ days: Set<String>) {
        defaults.set(Array(days).sorted(), forKey: key)
    }
}
