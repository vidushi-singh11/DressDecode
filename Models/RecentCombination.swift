import SwiftUI

// MARK: - Recent Combination Model

struct RecentCombination: Identifiable, Codable {
    let id: UUID
    let feature: FeatureSource
    let title: String
    let colorInfo: String
    let context: String
    let icon: String
    let timestamp: Date
    let details: [DetailItem]

    enum FeatureSource: String, Codable {
        case moodSetting = "Mood & Setting"
        case skinTone = "Skin Tone"
        case outfitBuilder = "Outfit Builder"
        case jewelry = "Jewelry Match"
        case quickDecode = "Quick Decode"
    }

    struct DetailItem: Codable, Identifiable {
        var id: String { label }
        let label: String
        let value: String
        let icon: String
    }

    init(feature: FeatureSource, title: String, colorInfo: String, context: String, icon: String, details: [DetailItem] = []) {
        self.id = UUID()
        self.feature = feature
        self.title = title
        self.colorInfo = colorInfo
        self.context = context
        self.icon = icon
        self.timestamp = Date()
        self.details = details
    }

    /// Formatted date string
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }

    /// Relative time string (e.g. "2 hours ago")
    var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

// MARK: - Persistence Store

@MainActor @Observable
final class RecentCombinationsStore {
    static let shared = RecentCombinationsStore()

    private(set) var combinations: [RecentCombination] = []
    private let storageKey = "dressdecode_recent_combinations"

    /// Last 10 combinations for the home screen
    var recentTen: [RecentCombination] {
        Array(combinations.prefix(10))
    }

    /// All combinations grouped by date
    var groupedByDate: [(String, [RecentCombination])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: combinations) { combo in
            if calendar.isDateInToday(combo.timestamp) {
                return "Today"
            } else if calendar.isDateInYesterday(combo.timestamp) {
                return "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM d, yyyy"
                return formatter.string(from: combo.timestamp)
            }
        }
        // Sort groups: Today first, then Yesterday, then by date descending
        return grouped.sorted { a, b in
            if a.key == "Today" { return true }
            if b.key == "Today" { return false }
            if a.key == "Yesterday" { return true }
            if b.key == "Yesterday" { return false }
            guard let dateA = a.value.first?.timestamp,
                  let dateB = b.value.first?.timestamp else { return false }
            return dateA > dateB
        }
    }

    private init() {
        load()
    }

    func add(_ combo: RecentCombination) {
        combinations.insert(combo, at: 0)
        save()
    }

    func clear() {
        combinations.removeAll()
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(combinations) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([RecentCombination].self, from: data) else {
            return
        }
        // Sort by timestamp descending (newest first)
        combinations = decoded.sorted { $0.timestamp > $1.timestamp }
    }
}
