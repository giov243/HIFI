import SwiftUI
import SwiftData

/// Single continuous onboarding experience consisting of two vertically connected,
/// full-screen sections using native SwiftUI vertical paging.
struct OnboardingView: View {
    private enum SectionID: Int, Hashable {
        case welcome = 0
        case personalization = 1
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(CatalogStore.self) private var catalogStore

    @Query private var existingProfiles: [StudentProfile]
    @Query private var existingProgress: [UserProgress]
    @Query private var existingDeadlines: [Deadline]

    @State private var activeSection: SectionID? = .welcome
    @State private var firstName: String = ""
    @State private var passportOrigin: PassportOrigin = .euEEASwitzerland
    @State private var university: NaplesUniversity = .federicoII
    @State private var preferredLanguage: PreferredLanguage = .english
    @State private var studentType: StudentType = .exchange
    @State private var showValidationError: Bool = false
    @State private var completionHapticTrigger: Int = 0

    let onCompleted: () -> Void

    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                OnboardingWelcomeSection {
                    scrollTo(.personalization)
                }
                .containerRelativeFrame([.horizontal, .vertical])
                .id(SectionID.welcome)

                OnboardingPersonalizationSection(
                    firstName: $firstName,
                    passportOrigin: $passportOrigin,
                    university: $university,
                    preferredLanguage: $preferredLanguage,
                    studentType: $studentType,
                    showValidationError: $showValidationError,
                    onBackToWelcome: {
                        scrollTo(.welcome)
                    },
                    onComplete: completeOnboarding
                )
                .containerRelativeFrame([.horizontal, .vertical])
                .id(SectionID.personalization)
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $activeSection)
        .scrollIndicators(.hidden)
        .background(Theme.brandNavy)
        .ignoresSafeArea()
        .sensoryFeedback(.success, trigger: completionHapticTrigger)
        .onAppear {
            if let existing = existingProfiles.first {
                firstName = existing.firstName
                passportOrigin = existing.passportOrigin
                university = existing.university
                preferredLanguage = existing.preferredLanguage
                studentType = existing.studentType
            }
        }
    }

    private func scrollTo(_ section: SectionID) {
        if reduceMotion {
            activeSection = section
        } else {
            withAnimation(.spring(duration: 0.55, bounce: 0.08)) {
                activeSection = section
            }
        }
    }

    private func completeOnboarding() {
        let trimmedName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            showValidationError = true
            return
        }

        let profile: StudentProfile
        if let existing = existingProfiles.first {
            profile = existing
            profile.firstName = trimmedName
            profile.passportOrigin = passportOrigin
            profile.university = university
            profile.preferredLanguage = preferredLanguage
            profile.studentType = studentType
            profile.hasCompletedOnboarding = true
            profile.updatedAt = .now
        } else {
            profile = StudentProfile(
                firstName: trimmedName,
                passportOrigin: passportOrigin,
                university: university,
                preferredLanguage: preferredLanguage,
                studentType: studentType,
                hasCompletedOnboarding: true
            )
            modelContext.insert(profile)
        }

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            catalog: catalogStore.procedures,
            existingProgress: existingProgress,
            existingDeadlines: existingDeadlines,
            context: modelContext
        )

        completionHapticTrigger += 1
        onCompleted()
    }
}

#Preview {
    OnboardingView(onCompleted: {})
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
