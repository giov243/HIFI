import XCTest
import SwiftData
@testable import HIFI

@MainActor
final class CommunityAndWidgetTests: XCTestCase {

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

    func testCommunitySeedingCoversAllSevenCategoriesAndIsIdempotent() throws {
        let container = try makeContainer()
        let context = container.mainContext

        CommunitySeedData.seedIfNeeded(existingPosts: [], context: context)
        let firstFetch = try context.fetch(FetchDescriptor<CommunityPost>())
        XCTAssertGreaterThanOrEqual(firstFetch.count, 7)

        for category in CommunityCategory.allCases {
            XCTAssertTrue(
                firstFetch.contains { $0.category == category },
                "Expected seeded demonstration post for category \(category.title)"
            )
        }

        // Calling seedIfNeeded again with existing posts must not duplicate posts
        CommunitySeedData.seedIfNeeded(existingPosts: firstFetch, context: context)
        let secondFetch = try context.fetch(FetchDescriptor<CommunityPost>())
        XCTAssertEqual(firstFetch.count, secondFetch.count)
    }

    func testCreatingLocalPostAndAddingReplyPersistsRelationship() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let post = CommunityPost(
            authorName: "Elena",
            category: .documents,
            title: "Question about Codice Fiscale appointment",
            bodyText: "Can I walk in without booking online?",
            relatedProcedureID: "tax-code",
            isLocalDemonstration: true
        )
        context.insert(post)

        let reply = CommunityReply(
            authorName: "Marco",
            bodyText: "Booking online is recommended, or ask your university welcome desk.",
            post: post
        )
        context.insert(reply)
        try context.save()

        let fetchedPosts = try context.fetch(FetchDescriptor<CommunityPost>())
        let savedPost = try XCTUnwrap(fetchedPosts.first)
        XCTAssertEqual(savedPost.replies.count, 1)
        XCTAssertEqual(savedPost.replies.first?.authorName, "Marco")
        XCTAssertEqual(savedPost.relatedProcedureID, "tax-code")
    }

    func testWidgetSnapshotRedactsPersonalDocumentOnLockScreenAndPicksNextStep() {
        let taxCode = UserProgress(
            procedureID: "tax-code",
            completedStepIDs: ["tax-code-1", "tax-code-2"],
            isInJourney: true
        )
        let accommodation = UserProgress(
            procedureID: "accommodation",
            completedStepIDs: [],
            isInJourney: true
        )

        let docDeadline = Deadline(
            id: "doc-expiry-passport",
            title: "Passport #AB12345 renewal",
            associatedDocumentID: "doc-passport",
            dueDate: Calendar.current.date(byAdding: .day, value: 4, to: .now)!,
            priority: .high
        )

        let snapshot = WidgetSyncService.buildSnapshot(
            progressRecords: [taxCode, accommodation],
            deadlines: [docDeadline]
        )

        XCTAssertEqual(snapshot.completedSteps, 2)
        XCTAssertEqual(snapshot.totalSteps, 7) // 4 steps in tax-code + 3 in accommodation
        XCTAssertEqual(snapshot.overallPercentage, 29)
        // Home Screen can show deadline title; Lock Screen MUST redact personal document name!
        XCTAssertEqual(snapshot.nextDeadlineTitle, "Passport #AB12345 renewal")
        XCTAssertEqual(snapshot.nextDeadlineLockScreenSafeTitle, "Document renewal reminder")
        XCTAssertFalse(snapshot.nextDeadlineLockScreenSafeTitle?.contains("AB12345") ?? false)
        // Next recommended action should pick step 3 of the in-progress Tax code procedure
        XCTAssertEqual(snapshot.nextRecommendedAction, "Tax code: Submit the application")
    }

    func testCommunityIDGeneratorCreatesReadableSequentialPostAndReplyIDs() {
        let first = CommunityIDGenerator.nextPostID(
            for: .documents,
            existingIDs: ["seed-post-tax-code", "E621E1F8-C36C-495A-93FC-0C247A3E6E5F"]
        )
        XCTAssertEqual(first, "001-doc")

        let second = CommunityIDGenerator.nextPostID(
            for: .university,
            existingIDs: ["seed-post-tax-code", "001-doc"]
        )
        XCTAssertEqual(second, "002-uni")

        let tenth = CommunityIDGenerator.nextPostID(
            for: .transportation,
            existingIDs: ["001-doc", "009-hou"]
        )
        XCTAssertEqual(tenth, "010-tra")

        let reply1 = CommunityIDGenerator.nextReplyID(forPostID: "001-doc", existingReplyIDs: [])
        XCTAssertEqual(reply1, "001-doc-r01")

        let reply2 = CommunityIDGenerator.nextReplyID(forPostID: "001-doc", existingReplyIDs: ["001-doc-r01"])
        XCTAssertEqual(reply2, "001-doc-r02")
    }
}
