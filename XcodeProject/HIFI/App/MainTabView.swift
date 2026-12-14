import SwiftUI

/// Main five-tab navigation:
/// 1. Home (house), 2. Guides (book), 3. Map (map), 4. Wallet (wallet.bifold), 5. Community (person.2).
struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        TabView(selection: $state.selectedTab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }

            Tab("Guides", systemImage: "book", value: AppTab.guides) {
                GuidesView()
            }

            Tab("Map", systemImage: "map", value: AppTab.map) {
                MapTabView()
            }

            Tab("Wallet", systemImage: "wallet.bifold", value: AppTab.wallet) {
                WalletTabView()
            }

            Tab("Community", systemImage: "person.2", value: AppTab.community) {
                CommunityTabView()
            }
        }
        .tint(Theme.actionBlue)
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
