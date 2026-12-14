import Foundation
import SwiftData

enum CommunityCategory: String, CaseIterable, Codable, Identifiable {
    case general
    case documents
    case university
    case transportation
    case housing
    case events
    case socialLife

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return "General"
        case .documents: return "Documents"
        case .university: return "University"
        case .transportation: return "Transportation"
        case .housing: return "Housing"
        case .events: return "Events"
        case .socialLife: return "Social life"
        }
    }

    /// 3-letter lowercase slug used in readable post IDs (e.g. "001-doc", "002-uni").
    var idPrefix: String {
        switch self {
        case .general: return "gen"
        case .documents: return "doc"
        case .university: return "uni"
        case .transportation: return "tra"
        case .housing: return "hou"
        case .events: return "eve"
        case .socialLife: return "soc"
        }
    }
}

/// Generates compact, human-readable sequential IDs for posts (`001-doc`) and replies (`001-doc-r01`).
enum CommunityIDGenerator {
    static func nextPostID(
        for category: CommunityCategory,
        existingIDs: [String],
        minimumNumber: Int = 1
    ) -> String {
        let maxExisting = existingIDs.compactMap { parsePostNumber(from: $0) }.max() ?? 0
        let nextNumber = max(minimumNumber, maxExisting + 1)
        return String(format: "%03d-%@", nextNumber, category.idPrefix)
    }

    static func nextReplyID(
        forPostID postID: String,
        existingReplyIDs: [String],
        minimumNumber: Int = 1
    ) -> String {
        let prefix = "\(postID)-r"
        let maxExisting = existingReplyIDs.compactMap { id -> Int? in
            guard id.hasPrefix(prefix) else { return nil }
            return Int(id.dropFirst(prefix.count))
        }.max() ?? 0
        let nextNumber = max(minimumNumber, maxExisting + 1)
        return String(format: "%@-r%02d", postID, nextNumber)
    }

    private static func parsePostNumber(from id: String) -> Int? {
        guard let dashIndex = id.firstIndex(of: "-") else { return nil }
        let numberPart = id[..<dashIndex]
        guard !numberPart.isEmpty, numberPart.allSatisfy(\.isNumber) else { return nil }
        return Int(numberPart)
    }
}

@Model
final class CommunityPost {
    @Attribute(.unique) var id: String
    var authorName: String
    var authorAvatarSymbol: String
    var publishedAt: Date
    var categoryRaw: String
    var title: String
    var bodyText: String
    var helpfulCount: Int
    var isMarkedHelpfulByUser: Bool
    var relatedProcedureID: String?
    var isLocalDemonstration: Bool
    @Relationship(deleteRule: .cascade, inverse: \CommunityReply.post)
    var replies: [CommunityReply]

    init(
        id: String = UUID().uuidString,
        authorName: String,
        authorAvatarSymbol: String = "person.crop.circle.fill",
        publishedAt: Date = .now,
        category: CommunityCategory = .general,
        title: String,
        bodyText: String,
        helpfulCount: Int = 0,
        isMarkedHelpfulByUser: Bool = false,
        relatedProcedureID: String? = nil,
        isLocalDemonstration: Bool = true,
        replies: [CommunityReply] = []
    ) {
        self.id = id
        self.authorName = authorName
        self.authorAvatarSymbol = authorAvatarSymbol
        self.publishedAt = publishedAt
        self.categoryRaw = category.rawValue
        self.title = title
        self.bodyText = bodyText
        self.helpfulCount = helpfulCount
        self.isMarkedHelpfulByUser = isMarkedHelpfulByUser
        self.relatedProcedureID = relatedProcedureID
        self.isLocalDemonstration = isLocalDemonstration
        self.replies = replies
    }

    var category: CommunityCategory {
        get { CommunityCategory(rawValue: categoryRaw) ?? .general }
        set { categoryRaw = newValue.rawValue }
    }
}
