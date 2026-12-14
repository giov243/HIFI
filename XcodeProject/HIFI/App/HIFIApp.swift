import SwiftUI
import SwiftData

@main
struct HIFIApp: App {
    @State private var appState = AppState()
    @State private var catalogStore = CatalogStore()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            StudentProfile.self,
            UserProgress.self,
            Deadline.self,
            Document.self,
            CommunityPost.self,
            CommunityReply.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environment(appState)
                .environment(catalogStore)
                .task {
                    await catalogStore.syncIfNeeded()
                }
                .onAppear {
                    NotificationService.shared.onNotificationTarget = { procedureID, documentID in
                        if let procedureID {
                            appState.openProcedure(procedureID, on: .home)
                        } else if documentID != nil {
                            appState.selectedTab = .wallet
                        }
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}

/// Switches smoothly between the vertical-swipe Onboarding experience and the main 5-tab application
/// based on the persisted StudentProfile state.
private struct RootContainerView: View {
    @Query private var profiles: [StudentProfile]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isTransitioningToMain = false

    private var hasCompletedOnboarding: Bool {
        profiles.first?.hasCompletedOnboarding == true
    }

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
                    .transition(reduceMotion ? .opacity : .asymmetric(insertion: .opacity.combined(with: .move(edge: .bottom)), removal: .opacity))
            } else {
                OnboardingView {
                    if reduceMotion {
                        isTransitioningToMain.toggle()
                    } else {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isTransitioningToMain.toggle()
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: hasCompletedOnboarding)
    }
}
