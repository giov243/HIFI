import Foundation
import SwiftData

/// Provides preview containers and optional sample progress seeding for presentations/demos.
enum SeedDataService {
    @MainActor
    static func applyDemonstrationProgress(
        for profile: StudentProfile,
        progressRecords: [UserProgress],
        deadlines: [Deadline],
        context: ModelContext
    ) {
        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            existingProgress: progressRecords,
            existingDeadlines: deadlines,
            context: context
        )

        let descriptor = FetchDescriptor<UserProgress>()
        let latestRecords = (try? context.fetch(descriptor)) ?? progressRecords
        let byID = Dictionary(uniqueKeysWithValues: latestRecords.map { ($0.procedureID, $0) })

        // Sample progress distribution: 3/4 Tax code, 1/3 Enrollment, 3/3 Transport pass, 0/3 Accommodation (54%)
        byID["tax-code"]?.completedStepIDs = ["tax-code-1", "tax-code-2", "tax-code-3"]
        byID["university-enrollment"]?.completedStepIDs = ["uni-enroll-1"]
        byID["transport-pass"]?.completedStepIDs = ["trans-1", "trans-2", "trans-3"]
        byID["accommodation"]?.completedStepIDs = []

        if let transport = GuideCatalog.item(withID: "transport-pass"),
           let transportRecord = byID["transport-pass"] {
            let latestDeadlines = (try? context.fetch(FetchDescriptor<Deadline>())) ?? deadlines
            JourneyPersonalizer.syncDeadlines(
                for: transport,
                record: transportRecord,
                allDeadlines: latestDeadlines,
                context: context
            )
        }

        try? context.save()
    }

    @MainActor
    static func makePreviewContainer() -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(
            for: StudentProfile.self,
            UserProgress.self,
            Deadline.self,
            Document.self,
            CommunityPost.self,
            CommunityReply.self,
            configurations: config
        )

        let profile = StudentProfile(
            firstName: "Sofia",
            passportOrigin: .euEEASwitzerland,
            university: .federicoII,
            preferredLanguage: .english,
            studentType: .exchange,
            hasCompletedOnboarding: true
        )
        container.mainContext.insert(profile)
        applyDemonstrationProgress(
            for: profile,
            progressRecords: [],
            deadlines: [],
            context: container.mainContext
        )
        return container
    }
}
