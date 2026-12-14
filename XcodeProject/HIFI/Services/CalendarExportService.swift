import Foundation
import EventKit

/// Exports administrative deadlines or appointments to the user's native iOS Calendar via EventKit.
/// Requests write-only calendar permission strictly on demand when the user taps "Add to Calendar".
enum CalendarExportService {
    struct ExportResult {
        let succeeded: Bool
        let message: String
    }

    static func addDeadlineToCalendar(title: String, dueDate: Date, notes: String? = nil) async -> ExportResult {
        let store = EKEventStore()

        do {
            let granted = try await store.requestWriteOnlyAccessToEvents()
            guard granted else {
                return ExportResult(
                    succeeded: false,
                    message: "Calendar access was not granted. You can enable it anytime in iOS Settings."
                )
            }

            let event = EKEvent(eventStore: store)
            event.title = title
            event.isAllDay = true
            event.startDate = Calendar.current.startOfDay(for: dueDate)
            event.endDate = Calendar.current.startOfDay(for: dueDate)
            event.notes = notes ?? "Added from \(AppIdentity.workingTitle)"
            event.calendar = store.defaultCalendarForNewEvents

            // Add a 1-day-prior alert in Calendar
            event.addAlarm(EKAlarm(relativeOffset: -86400))

            try store.save(event, span: .thisEvent)
            return ExportResult(
                succeeded: true,
                message: "\"\(title)\" was added to your Calendar."
            )
        } catch {
            return ExportResult(
                succeeded: false,
                message: "Could not save calendar event: \(error.localizedDescription)"
            )
        }
    }
}
