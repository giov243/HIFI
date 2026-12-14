import Foundation

enum GuideContentKind: String, Codable, CaseIterable {
    case procedure
    case resource
    case opportunity

    var badgeLabel: String {
        switch self {
        case .procedure: return "Procedure"
        case .resource: return "Resource"
        case .opportunity: return "Opportunity"
        }
    }
}

enum ProcedureApplicability: String, Codable {
    case allStudents
    case nonEUOnly
    case euOnly
    case degreeSeekingOnly
    case optional

    var descriptionText: String {
        switch self {
        case .allStudents: return "Recommended for all international students"
        case .nonEUOnly: return "Required for non-EU/EEA/Switzerland students"
        case .euOnly: return "For EU, EEA, or Switzerland citizens"
        case .degreeSeekingOnly: return "Primarily for degree-seeking students"
        case .optional: return "Optional depending on your needs"
        }
    }
}

struct OfficialSource: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let url: URL
    let note: String?
}

struct ResourceSection: Identifiable, Hashable, Codable {
    let id: String
    let heading: String
    let body: String
    let bulletPoints: [String]
}

struct Procedure: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String?
    let category: GuideCategory
    let iconName: String
    let contentKind: GuideContentKind
    let shortDescription: String
    let applicability: ProcedureApplicability
    let estimatedCompletionTime: String?
    let defaultDueOffsetDays: Int?
    let steps: [ProcedureStep]
    let infoSections: [ResourceSection]
    let officialSources: [OfficialSource]
    let relevantPlaceIDs: [String]
    let relatedProcedureIDs: [String]
    let prerequisiteProcedureIDs: [String]
    let producesDocumentTitle: String?
    let producesDocumentCategory: DocumentCategory?
    let isDemonstrationContent: Bool

    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        category: GuideCategory,
        iconName: String? = nil,
        contentKind: GuideContentKind = .procedure,
        shortDescription: String,
        applicability: ProcedureApplicability = .allStudents,
        estimatedCompletionTime: String? = nil,
        defaultDueOffsetDays: Int? = nil,
        steps: [ProcedureStep] = [],
        infoSections: [ResourceSection] = [],
        officialSources: [OfficialSource] = [],
        relevantPlaceIDs: [String] = [],
        relatedProcedureIDs: [String] = [],
        prerequisiteProcedureIDs: [String] = [],
        producesDocumentTitle: String? = nil,
        producesDocumentCategory: DocumentCategory? = nil,
        isDemonstrationContent: Bool = true
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.category = category
        self.iconName = iconName ?? category.iconName
        self.contentKind = contentKind
        self.shortDescription = shortDescription
        self.applicability = applicability
        self.estimatedCompletionTime = estimatedCompletionTime
        self.defaultDueOffsetDays = defaultDueOffsetDays
        self.steps = steps
        self.infoSections = infoSections
        self.officialSources = officialSources
        self.relevantPlaceIDs = relevantPlaceIDs
        self.relatedProcedureIDs = relatedProcedureIDs
        self.prerequisiteProcedureIDs = prerequisiteProcedureIDs
        self.producesDocumentTitle = producesDocumentTitle
        self.producesDocumentCategory = producesDocumentCategory
        self.isDemonstrationContent = isDemonstrationContent
    }

    var isActionableProcedure: Bool {
        contentKind == .procedure && !steps.isEmpty
    }
}
