import XCTest
import SwiftData
@testable import HIFI

@MainActor
final class SwiftDataPersistenceTests: XCTestCase {

    func testOnboardingProfileAndProgressPersistToDiskStore() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("HIFITests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let storeURL = tempDir.appendingPathComponent("test.store")
        let schema = Schema([
            StudentProfile.self,
            UserProgress.self,
            Deadline.self,
            Document.self,
            CommunityPost.self,
            CommunityReply.self
        ])

        // Session 1: Complete onboarding and check off a step
        do {
            let config = ModelConfiguration(schema: schema, url: storeURL)
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = container.mainContext

            let profile = StudentProfile(
                firstName: "Elena",
                passportOrigin: .euEEASwitzerland,
                university: .lorientale,
                preferredLanguage: .italian,
                hasCompletedOnboarding: true
            )
            context.insert(profile)

            let progress = UserProgress(
                procedureID: "tax-code",
                completedStepIDs: ["tax-code-1", "tax-code-2"],
                isInJourney: true
            )
            context.insert(progress)
            try context.save()
        }

        // Session 2: Simulate app relaunch with a fresh ModelContainer reading the same store
        do {
            let config = ModelConfiguration(schema: schema, url: storeURL)
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = container.mainContext

            let profiles = try context.fetch(FetchDescriptor<StudentProfile>())
            let loadedProfile = try XCTUnwrap(profiles.first)
            XCTAssertEqual(loadedProfile.firstName, "Elena")
            XCTAssertEqual(loadedProfile.university, .lorientale)
            XCTAssertTrue(loadedProfile.hasCompletedOnboarding)

            let progressRecords = try context.fetch(FetchDescriptor<UserProgress>())
            let loadedTaxCode = try XCTUnwrap(progressRecords.first { $0.procedureID == "tax-code" })
            XCTAssertEqual(loadedTaxCode.completedStepIDs, ["tax-code-1", "tax-code-2"])
            XCTAssertTrue(loadedTaxCode.isInJourney)
        }
    }
}
