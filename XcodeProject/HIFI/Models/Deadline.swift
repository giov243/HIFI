import Foundation
import SwiftData

enum DeadlinePriority: String, CaseIterable, Codable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var label: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Standard"
        case .high: return "Urgent"
        }
    }
}

@Model
final class Deadline {
    @Attribute(.unique) var id: String
    var title: String
    var associatedProcedureID: String?
    var associatedDocumentID: String?
    var dueDate: Date
    var priorityRaw: String
    var isCompleted: Bool
    var notificationEnabled: Bool
    var symbolName: String
    var isUserCreated: Bool

    init(
        id: String = UUID().uuidString,
        title: String,
        associatedProcedureID: String? = nil,
        associatedDocumentID: String? = nil,
        dueDate: Date,
        priority: DeadlinePriority = .medium,
        isCompleted: Bool = false,
        notificationEnabled: Bool = true,
        symbolName: String = "calendar.badge.clock",
        isUserCreated: Bool = false
    ) {
        self.id = id
        self.title = title
        self.associatedProcedureID = associatedProcedureID
        self.associatedDocumentID = associatedDocumentID
        self.dueDate = dueDate
        self.priorityRaw = priority.rawValue
        self.isCompleted = isCompleted
        self.notificationEnabled = notificationEnabled
        self.symbolName = symbolName
        self.isUserCreated = isUserCreated
    }

    var priority: DeadlinePriority {
        get { DeadlinePriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var isOverdue: Bool {
        !isCompleted && Calendar.current.startOfDay(for: dueDate) < Calendar.current.startOfDay(for: .now)
    }

    var isUrgent: Bool {
        guard !isCompleted else { return false }
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: .now),
            to: Calendar.current.startOfDay(for: dueDate)
        ).day ?? Int.max
        return days <= 3 || priority == .high
    }
}
