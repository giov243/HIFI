import XCTest
import SwiftData
@testable import HIFI

@MainActor
final class JourneyPersonalizerTests: XCTestCase {

    private func makeInMemoryContainer() throws -> ModelContainer {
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

    func testNonEUProfileIncludesResidencePermitAndHealthcare() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let profile = StudentProfile(
            firstName: "Amina",
            passportOrigin: .outsideEUEEASwitzerland,
            university: .federicoII,
            studentType: .exchange,
            hasCompletedOnboarding: true
        )
        context.insert(profile)

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            existingProgress: [],
            existingDeadlines: [],
            context: context
        )

        let records = try context.fetch(FetchDescriptor<UserProgress>())
        let activeIDs = Set(records.filter(\.isInJourney).map(\.procedureID))

        XCTAssertTrue(activeIDs.contains("tax-code"))
        XCTAssertTrue(activeIDs.contains("university-enrollment"))
        XCTAssertTrue(activeIDs.contains("transport-pass"))
        XCTAssertTrue(activeIDs.contains("accommodation"))
        XCTAssertTrue(activeIDs.contains("residence-permit"))
        XCTAssertTrue(activeIDs.contains("healthcare-registration"))
        XCTAssertFalse(activeIDs.contains("scholarship-application"))
    }

    func testProfileUpdateRecalculatesJourneyWhilePreservingCompletedSteps() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let profile = StudentProfile(
            firstName: "Lukas",
            passportOrigin: .euEEASwitzerland,
            university: .parthenope,
            studentType: .exchange,
            hasCompletedOnboarding: true
        )
        context.insert(profile)

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            existingProgress: [],
            existingDeadlines: [],
            context: context
        )

        var records = try context.fetch(FetchDescriptor<UserProgress>())
        var deadlines = try context.fetch(FetchDescriptor<Deadline>())

        // Complete a step in tax-code
        let taxCodeRecord = try XCTUnwrap(records.first { $0.procedureID == "tax-code" })
        taxCodeRecord.toggleStep("tax-code-1", totalSteps: 4)
        try context.save()

        // Switch profile to Non-EU & Degree-seeking
        profile.passportOrigin = .outsideEUEEASwitzerland
        profile.studentType = .degreeSeeking

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            existingProgress: records,
            existingDeadlines: deadlines,
            context: context
        )

        records = try context.fetch(FetchDescriptor<UserProgress>())
        deadlines = try context.fetch(FetchDescriptor<Deadline>())
        let byID = Dictionary(uniqueKeysWithValues: records.map { ($0.procedureID, $0) })

        XCTAssertEqual(byID["tax-code"]?.completedStepIDs, ["tax-code-1"])
        XCTAssertEqual(byID["residence-permit"]?.isInJourney, true)
        XCTAssertEqual(byID["scholarship-application"]?.isInJourney, true)
        XCTAssertTrue(deadlines.contains { $0.associatedProcedureID == "residence-permit" })
    }

    func testCompletingProcedureMarksAssociatedDeadlineCompleted() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let profile = StudentProfile(firstName: "Maya", passportOrigin: .euEEASwitzerland, hasCompletedOnboarding: true)
        context.insert(profile)

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            existingProgress: [],
            existingDeadlines: [],
            context: context
        )

        let records = try context.fetch(FetchDescriptor<UserProgress>())
        let deadlines = try context.fetch(FetchDescriptor<Deadline>())
        let transportProc = try XCTUnwrap(GuideCatalog.item(withID: "transport-pass"))
        let transportRecord = try XCTUnwrap(records.first { $0.procedureID == "transport-pass" })

        for step in transportProc.steps {
            transportRecord.toggleStep(step.id, totalSteps: transportProc.steps.count)
        }

        JourneyPersonalizer.syncDeadlines(
            for: transportProc,
            record: transportRecord,
            allDeadlines: deadlines,
            context: context
        )

        let updatedDeadlines = try context.fetch(FetchDescriptor<Deadline>())
        let transportDeadline = try XCTUnwrap(updatedDeadlines.first { $0.associatedProcedureID == "transport-pass" })
        XCTAssertTrue(transportDeadline.isCompleted)
    }
}
