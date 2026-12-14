import Foundation
import SwiftData

@Model
final class CommunityReply {
    @Attribute(.unique) var id: String
    var authorName: String
    var authorAvatarSymbol: String
    var publishedAt: Date
    var bodyText: String
    var post: CommunityPost?

    init(
        id: String = UUID().uuidString,
        authorName: String,
        authorAvatarSymbol: String = "person.crop.circle",
        publishedAt: Date = .now,
        bodyText: String,
        post: CommunityPost? = nil
    ) {
        self.id = id
        self.authorName = authorName
        self.authorAvatarSymbol = authorAvatarSymbol
        self.publishedAt = publishedAt
        self.bodyText = bodyText
        self.post = post
    }
}
