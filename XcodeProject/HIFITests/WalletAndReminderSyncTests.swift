import XCTest
import SwiftData
@testable import HIFI

@MainActor
final class WalletAndReminderSyncTests: XCTestCase {

    private func makeContainer() throws -> ModelContainer {
        let schema = Schema([
            StudentProfile.self,
            UserProgress.self,
            Deadline.self,
            Document.self,
            CommunityPost.self,
            CommunityReply.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    func testDocumentExpirationGeneratesAndUpdatesDeadline() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let expiry1 = Calendar.current.date(byAdding: .day, value: 20, to: .now)!
        let doc = Document(
            id: "doc-test-1",
            title: "Residence Permit",
            category: .personal,
            expirationDate: expiry1,
            renewalReminderEnabled: true,
            linkedProcedureID: "residence-permit"
        )
        context.insert(doc)

        let created = DocumentReminderSync.syncReminder(
            for: doc,
            existingDeadlines: [],
            context: context
        )
        XCTAssertNotNil(created)
        XCTAssertEqual(created?.associatedDocumentID, "doc-test-1")
        XCTAssertEqual(created?.title, "Residence Permit renewal")

        // Update expiration date and verify the existing deadline updates rather than duplicating
        let expiry2 = Calendar.current.date(byAdding: .day, value: 5, to: .now)!
        doc.expirationDate = expiry2
        let fetched = try context.fetch(FetchDescriptor<Deadline>())
        let updated = DocumentReminderSync.syncReminder(
            for: doc,
            existingDeadlines: fetched,
            context: context
        )
        let afterUpdate = try context.fetch(FetchDescriptor<Deadline>())
        XCTAssertEqual(afterUpdate.count, 1)
        XCTAssertEqual(updated?.priority, .high)

        // Removing the document removes its associated renewal deadline
        DocumentReminderSync.removeReminder(
            for: doc,
            existingDeadlines: afterUpdate,
            context: context
        )
        let afterDelete = try context.fetch(FetchDescriptor<Deadline>())
        XCTAssertTrue(afterDelete.isEmpty)
    }

    func testRecommendedDocumentStatusReflectsExpirationWindow() {
        let now = Date()
        let past = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        let soon = Calendar.current.date(byAdding: .day, value: 12, to: now)!
        let later = Calendar.current.date(byAdding: .day, value: 90, to: now)!

        XCTAssertEqual(
            DocumentReminderSync.recommendedStatus(currentStatus: .active, expirationDate: past, referenceDate: now),
            .expired
        )
        XCTAssertEqual(
            DocumentReminderSync.recommendedStatus(currentStatus: .active, expirationDate: soon, referenceDate: now),
            .expiringSoon
        )
        XCTAssertEqual(
            DocumentReminderSync.recommendedStatus(currentStatus: .active, expirationDate: later, referenceDate: now),
            .active
        )
        XCTAssertEqual(
            DocumentReminderSync.recommendedStatus(currentStatus: .pending, expirationDate: past, referenceDate: now),
            .pending
        )
    }

    func testNotificationSchedulingSkipsPastIntervalsAndUsesDeterministicIDs() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let reference = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 12, minute: 0))!
        let dueDate = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 12, minute: 0))!

        // 4 days away -> 7 days before is in the past and must be skipped; 3 days, 1 day, and on-deadline remain!
        let scheduled = NotificationService.scheduledFireDates(
            for: dueDate,
            intervals: ReminderInterval.allCases,
            referenceDate: reference,
            calendar: calendar
        )

        XCTAssertEqual(scheduled.map(\.interval), [.threeDays, .oneDay, .onDeadline])
        XCTAssertEqual(
            NotificationService.notificationIdentifier(deadlineID: "abc", interval: .threeDays),
            "naples-deadline-abc-offset-3"
        )
    }
}
