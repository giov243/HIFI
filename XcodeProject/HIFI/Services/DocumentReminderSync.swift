import Foundation
import SwiftData

/// Keeps document expiration dates synchronized with Deadlines and local UserNotifications.
enum DocumentReminderSync {
    static func deadlineID(forDocumentID documentID: String) -> String {
        "doc-expiry-\(documentID)"
    }

    /// Computes appropriate DocumentStatus when an expiration date is set.
    static func recommendedStatus(
        currentStatus: DocumentStatus,
        expirationDate: Date?,
        referenceDate: Date = .now
    ) -> DocumentStatus {
        guard currentStatus != .pending, let expirationDate else {
            return currentStatus
        }
        let calendar = Calendar.current
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: referenceDate),
            to: calendar.startOfDay(for: expirationDate)
        ).day ?? Int.max

        if days < 0 {
            return .expired
        } else if days <= 30 {
            return .expiringSoon
        } else {
            return .active
        }
    }

    /// Creates, updates, or removes the renewal Deadline tied to a Wallet Document.
    @MainActor
    static func syncReminder(
        for document: Document,
        existingDeadlines: [Deadline],
        context: ModelContext
    ) -> Deadline? {
        let targetID = deadlineID(forDocumentID: document.id)
        let existing = existingDeadlines.first { $0.id == targetID || $0.associatedDocumentID == document.id }

        guard let expirationDate = document.expirationDate, document.renewalReminderEnabled else {
            if let existing {
                NotificationService.shared.cancelNotifications(forDeadlineID: existing.id)
                context.delete(existing)
                try? context.save()
            }
            return nil
        }

        let symbol = document.category.iconName
        let title = "\(document.title) renewal"

        if let existing {
            existing.title = title
            existing.dueDate = expirationDate
            existing.symbolName = symbol
            existing.notificationEnabled = true
            existing.isCompleted = false
            existing.priority = Calendar.current.dateComponents([.day], from: .now, to: expirationDate).day ?? 99 <= 7 ? .high : .medium
            try? context.save()
            return existing
        } else {
            let newDeadline = Deadline(
                id: targetID,
                title: title,
                associatedProcedureID: document.linkedProcedureID,
                associatedDocumentID: document.id,
                dueDate: expirationDate,
                priority: Calendar.current.dateComponents([.day], from: .now, to: expirationDate).day ?? 99 <= 7 ? .high : .medium,
                isCompleted: false,
                notificationEnabled: true,
                symbolName: symbol,
                isUserCreated: false
            )
            context.insert(newDeadline)
            try? context.save()
            return newDeadline
        }
    }

    @MainActor
    static func removeReminder(
        for document: Document,
        existingDeadlines: [Deadline],
        context: ModelContext
    ) {
        let targetID = deadlineID(forDocumentID: document.id)
        for deadline in existingDeadlines where deadline.id == targetID || deadline.associatedDocumentID == document.id {
            NotificationService.shared.cancelNotifications(forDeadlineID: deadline.id)
            context.delete(deadline)
        }
        try? context.save()
    }
}
