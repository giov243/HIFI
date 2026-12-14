import Foundation

/// Lightweight, privacy-aware snapshot shared between the main app and the WidgetKit extension
/// via an App Group container (with graceful fallback to UserDefaults.standard when unsigned).
struct WidgetSnapshot: Codable, Equatable {
    let overallPercentage: Int
    let completedSteps: Int
    let totalSteps: Int
    let nextDeadlineTitle: String?
    /// Privacy-redacted title used on Lock Screen widgets so sensitive personal document names are never exposed.
    let nextDeadlineLockScreenSafeTitle: String?
    let nextDeadlineDueDate: Date?
    let nextRecommendedAction: String?
    let updatedAt: Date

    var progressFraction: Double {
        guard totalSteps > 0 else { return 0 }
        return min(1.0, max(0.0, Double(completedSteps) / Double(totalSteps)))
    }

    static let placeholder = WidgetSnapshot(
        overallPercentage: 54,
        completedSteps: 7,
        totalSteps: 13,
        nextDeadlineTitle: "Tax code application",
        nextDeadlineLockScreenSafeTitle: "Upcoming student deadline",
        nextDeadlineDueDate: Calendar.current.date(byAdding: .day, value: 3, to: .now),
        nextRecommendedAction: "Tax code: Receive and store your tax code",
        updatedAt: .now
    )

    static func relativeDueString(for dueDate: Date, referenceDate: Date = .now) -> String {
        let calendar = Calendar.current
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: referenceDate),
            to: calendar.startOfDay(for: dueDate)
        ).day ?? 0

        switch days {
        case ..<0: return "Overdue"
        case 0: return "Today"
        case 1: return "Tomorrow"
        default: return "In \(days)d"
        }
    }
}

enum WidgetSnapshotStore {
    static let appGroupID = "group.giovannifierro.HIFI"
    private static let storageKey = "hifi_widget_snapshot_v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func save(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
    }

    static func load() -> WidgetSnapshot {
        guard let data = defaults.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) else {
            return .placeholder
        }
        return snapshot
    }
}
