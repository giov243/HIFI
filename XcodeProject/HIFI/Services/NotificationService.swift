import Foundation
import UserNotifications
import Observation

enum ReminderInterval: Int, CaseIterable, Codable, Identifiable {
    case sevenDays = 7
    case threeDays = 3
    case oneDay = 1
    case onDeadline = 0

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .sevenDays: return "7 days before"
        case .threeDays: return "3 days before"
        case .oneDay: return "1 day before"
        case .onDeadline: return "On the deadline"
        }
    }

    var bodyPrefix: String {
        switch self {
        case .sevenDays: return "Due in 7 days"
        case .threeDays: return "Due in 3 days"
        case .oneDay: return "Due tomorrow"
        case .onDeadline: return "Due today"
        }
    }
}

/// Centralized local notification scheduler using UserNotifications.
/// Uses deterministic identifiers per deadline + interval to avoid duplicates,
/// and cancels obsolete notifications whenever deadlines change or complete.
@Observable
final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()

    var authorizationStatus: UNAuthorizationStatus = .notDetermined
    var onNotificationTarget: ((_ procedureID: String?, _ documentID: String?) -> Void)?

    private let center = UNUserNotificationCenter.current()

    override private init() {
        super.init()
        center.delegate = self
    }

    func refreshAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        await MainActor.run {
            self.authorizationStatus = settings.authorizationStatus
        }
    }

    @discardableResult
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            return granted
        } catch {
            await refreshAuthorizationStatus()
            return false
        }
    }

    /// Pure helper for building deterministic notification identifiers (testable without UNUserNotificationCenter).
    static func notificationIdentifier(deadlineID: String, interval: ReminderInterval) -> String {
        "naples-deadline-\(deadlineID)-offset-\(interval.rawValue)"
    }

    /// Pure helper computing future fire dates for the selected reminder intervals (at 09:00 local time).
    static func scheduledFireDates(
        for dueDate: Date,
        intervals: [ReminderInterval],
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [(interval: ReminderInterval, fireDate: Date)] {
        var results: [(ReminderInterval, Date)] = []

        for interval in intervals {
            guard let targetDay = calendar.date(byAdding: .day, value: -interval.rawValue, to: dueDate) else {
                continue
            }
            var components = calendar.dateComponents([.year, .month, .day], from: targetDay)
            components.hour = 9
            components.minute = 0
            components.second = 0

            guard let fireDate = calendar.date(from: components), fireDate > referenceDate else {
                continue
            }
            results.append((interval, fireDate))
        }

        return results
    }

    /// Schedules or cancels notifications for a single Deadline cleanly without creating duplicates.
    func syncNotifications(
        for deadline: Deadline,
        intervals: [ReminderInterval] = ReminderInterval.allCases
    ) async {
        cancelNotifications(forDeadlineID: deadline.id)

        guard !deadline.isCompleted, deadline.notificationEnabled else {
            return
        }

        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        let upcoming = Self.scheduledFireDates(for: deadline.dueDate, intervals: intervals)
        let calendar = Calendar.current

        for (interval, fireDate) in upcoming {
            let content = UNMutableNotificationContent()
            content.title = deadline.title
            content.body = "\(interval.bodyPrefix) — open \(AppIdentity.workingTitle) to review your next step."
            content.sound = .default

            var userInfo: [AnyHashable: Any] = ["deadlineID": deadline.id]
            if let procID = deadline.associatedProcedureID {
                userInfo["procedureID"] = procID
            }
            if let docID = deadline.associatedDocumentID {
                userInfo["documentID"] = docID
            }
            content.userInfo = userInfo

            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let id = Self.notificationIdentifier(deadlineID: deadline.id, interval: interval)
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

            try? await center.add(request)
        }
    }

    func cancelNotifications(forDeadlineID deadlineID: String) {
        let identifiers = ReminderInterval.allCases.map {
            Self.notificationIdentifier(deadlineID: deadlineID, interval: $0)
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func syncAllDeadlines(_ deadlines: [Deadline]) async {
        for deadline in deadlines {
            await syncNotifications(for: deadline)
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        let procedureID = userInfo["procedureID"] as? String
        let documentID = userInfo["documentID"] as? String

        await MainActor.run {
            self.onNotificationTarget?(procedureID, documentID)
        }
    }
}
