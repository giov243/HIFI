import Foundation
import SwiftData

enum DocumentCategory: String, CaseIterable, Codable, Identifiable {
    case personal = "personal"
    case university = "university"
    case transportation = "transportation"
    case certificatesAndReceipts = "certificates_and_receipts"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .personal: return "Personal documents"
        case .university: return "University documents"
        case .transportation: return "Transportation subscriptions"
        case .certificatesAndReceipts: return "Other certificates & receipts"
        }
    }

    var iconName: String {
        switch self {
        case .personal: return "person.text.rectangle"
        case .university: return "graduationcap"
        case .transportation: return "tram.fill"
        case .certificatesAndReceipts: return "doc.richtext"
        }
    }
}

enum DocumentStatus: String, CaseIterable, Codable, Identifiable {
    case active
    case pending
    case expiringSoon
    case expired

    var id: String { rawValue }

    var label: String {
        switch self {
        case .active: return "Active"
        case .pending: return "Pending"
        case .expiringSoon: return "Expiring soon"
        case .expired: return "Expired"
        }
    }
}

@Model
final class Document {
    @Attribute(.unique) var id: String
    var title: String
    var categoryRaw: String
    var issueDate: Date?
    var expirationDate: Date?
    var statusRaw: String
    var notes: String
    var attachmentRelativePath: String?
    var renewalReminderEnabled: Bool
    var linkedProcedureID: String?
    var isDemonstrationData: Bool
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        category: DocumentCategory,
        issueDate: Date? = nil,
        expirationDate: Date? = nil,
        status: DocumentStatus = .active,
        notes: String = "",
        attachmentRelativePath: String? = nil,
        renewalReminderEnabled: Bool = false,
        linkedProcedureID: String? = nil,
        isDemonstrationData: Bool = true
    ) {
        self.id = id
        self.title = title
        self.categoryRaw = category.rawValue
        self.issueDate = issueDate
        self.expirationDate = expirationDate
        self.statusRaw = status.rawValue
        self.notes = notes
        self.attachmentRelativePath = attachmentRelativePath
        self.renewalReminderEnabled = renewalReminderEnabled
        self.linkedProcedureID = linkedProcedureID
        self.isDemonstrationData = isDemonstrationData
        self.createdAt = .now
    }

    var category: DocumentCategory {
        get { DocumentCategory(rawValue: categoryRaw) ?? .personal }
        set { categoryRaw = newValue.rawValue }
    }

    var status: DocumentStatus {
        get { DocumentStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }
}
