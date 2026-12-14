import SwiftUI

enum GuideCategory: String, CaseIterable, Codable, Identifiable {
    case legalDocuments = "legal_documents"
    case university = "university"
    case transportation = "transportation"
    case everydayLife = "everyday_life"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .legalDocuments: return "Legal documents"
        case .university: return "University"
        case .transportation: return "Transportation"
        case .everydayLife: return "Everyday life"
        }
    }

    var iconName: String {
        switch self {
        case .legalDocuments: return "doc.text"
        case .university: return "graduationcap"
        case .transportation: return "tram.fill"
        case .everydayLife: return "house.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .legalDocuments: return .blue
        case .university: return .purple
        case .transportation: return .green
        case .everydayLife: return .orange
        }
    }
}
