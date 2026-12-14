import SwiftUI
import Observation

enum AppTab: String, Hashable, CaseIterable {
    case home
    case guides
    case map
    case wallet
    case community
}

/// Single shared observable application state coordinating cross-tab navigation and transient UI flows.
@Observable
final class AppState {
    var selectedTab: AppTab = .home

    // Per-tab NavigationStack paths
    var homePath = NavigationPath()
    var guidesPath = NavigationPath()

    // Cross-section navigation state
    var pendingMapPlaceID: String?
    var pendingMapCategory: PlaceCategory?
    var pendingCommunityProcedureID: String?
    var pendingWalletDocumentTitle: String?
    var pendingWalletDocumentCategory: DocumentCategory?
    var pendingWalletLinkedProcedureID: String?

    /// Navigates to a procedure on the currently appropriate stack (or Switches to Home/Guides cleanly).
    func openProcedure(_ procedureID: String, on tab: AppTab? = nil) {
        let targetTab = tab ?? selectedTab
        selectedTab = targetTab

        switch targetTab {
        case .home:
            homePath = NavigationPath()
            homePath.append(procedureID)
        case .guides:
            guidesPath = NavigationPath()
            guidesPath.append(procedureID)
        default:
            selectedTab = .guides
            guidesPath = NavigationPath()
            guidesPath.append(procedureID)
        }
    }

    func openMap(for placeID: String, category: PlaceCategory) {
        pendingMapPlaceID = placeID
        pendingMapCategory = category
        selectedTab = .map
    }

    func openCommunity(for procedureID: String) {
        pendingCommunityProcedureID = procedureID
        selectedTab = .community
    }

    func openWalletToAddDocument(title: String, category: DocumentCategory, linkedProcedureID: String) {
        pendingWalletDocumentTitle = title
        pendingWalletDocumentCategory = category
        pendingWalletLinkedProcedureID = linkedProcedureID
        selectedTab = .wallet
    }
}
