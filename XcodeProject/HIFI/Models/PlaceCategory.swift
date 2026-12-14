import SwiftUI

enum PlaceCategory: String, CaseIterable, Codable, Identifiable {
    case all
    case restaurantsAndCafes
    case publicOffices
    case entertainment
    case transportation
    case universities
    case healthcare
    case supermarketsAndEssentials
    case accommodation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .restaurantsAndCafes: return "Restaurants & cafés"
        case .publicOffices: return "Public offices"
        case .entertainment: return "Entertainment"
        case .transportation: return "Transportation"
        case .universities: return "Universities"
        case .healthcare: return "Healthcare"
        case .supermarketsAndEssentials: return "Supermarkets & essentials"
        case .accommodation: return "Accommodation"
        }
    }

    var iconName: String {
        switch self {
        case .all: return "mappin.and.ellipse"
        case .restaurantsAndCafes: return "fork.knife"
        case .publicOffices: return "building.columns"
        case .entertainment: return "music.note"
        case .transportation: return "tram.fill"
        case .universities: return "graduationcap.fill"
        case .healthcare: return "cross.case.fill"
        case .supermarketsAndEssentials: return "cart.fill"
        case .accommodation: return "house.fill"
        }
    }

    var color: Color {
        switch self {
        case .all: return Theme.brandNavy
        case .restaurantsAndCafes: return .orange
        case .publicOffices: return .blue
        case .entertainment: return .pink
        case .transportation: return .green
        case .universities: return .purple
        case .healthcare: return .red
        case .supermarketsAndEssentials: return .teal
        case .accommodation: return .indigo
        }
    }
}
