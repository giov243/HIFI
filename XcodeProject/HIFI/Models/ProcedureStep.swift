import Foundation

struct ProcedureStep: Identifiable, Hashable, Codable {
    let id: String
    let order: Int
    let title: String
    let description: String
    let instructions: [String]
    let requiredDocuments: [String]
    let estimatedDuration: String?
    let cost: String?
    let officialWebsiteURL: URL?
    let officialWebsiteLabel: String?
    let placeID: String?
    let locationHint: String?
    let deadlineHint: String?
    let dependencyStepIDs: [String]

    init(
        id: String,
        order: Int,
        title: String,
        description: String,
        instructions: [String] = [],
        requiredDocuments: [String] = [],
        estimatedDuration: String? = nil,
        cost: String? = nil,
        officialWebsiteURL: URL? = nil,
        officialWebsiteLabel: String? = nil,
        placeID: String? = nil,
        locationHint: String? = nil,
        deadlineHint: String? = nil,
        dependencyStepIDs: [String] = []
    ) {
        self.id = id
        self.order = order
        self.title = title
        self.description = description
        self.instructions = instructions
        self.requiredDocuments = requiredDocuments
        self.estimatedDuration = estimatedDuration
        self.cost = cost
        self.officialWebsiteURL = officialWebsiteURL
        self.officialWebsiteLabel = officialWebsiteLabel
        self.placeID = placeID
        self.locationHint = locationHint
        self.deadlineHint = deadlineHint
        self.dependencyStepIDs = dependencyStepIDs
    }
}
