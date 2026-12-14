import Foundation

enum DateFormatters {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    /// Human-readable relative phrasing for deadlines (e.g., "Tomorrow", "Due in 3 days", "Overdue by 2 days").
    static func deadlineRelativeText(for dueDate: Date, referenceDate: Date = .now) -> String {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: referenceDate)
        let startOfDue = calendar.startOfDay(for: dueDate)
        let dayDiff = calendar.dateComponents([.day], from: startOfToday, to: startOfDue).day ?? 0

        switch dayDiff {
        case ..<(-1):
            return "Overdue by \(-dayDiff) days"
        case -1:
            return "Overdue since yesterday"
        case 0:
            return "Due today"
        case 1:
            return "Tomorrow"
        case 2...14:
            return "Due in \(dayDiff) days"
        default:
            return shortDate.string(from: dueDate)
        }
    }
}
