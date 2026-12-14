import SwiftUI

/// Clean native card/row representing a student discussion post in the Community feed.
struct CommunityPostView: View {
    let post: CommunityPost
    @Environment(CatalogStore.self) private var catalogStore

    private var linkedProcedure: Procedure? {
        guard let id = post.relatedProcedureID else { return nil }
        return catalogStore.item(withID: id)
    }

    private var categoryColor: Color {
        switch post.category {
        case .general: return Theme.brandLavender
        case .documents: return .blue
        case .university: return .purple
        case .transportation: return .green
        case .housing: return .orange
        case .events: return .pink
        case .socialLife: return .teal
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Author & metadata header
            HStack(spacing: 10) {
                Image(systemName: post.authorAvatarSymbol)
                    .font(.title3)
                    .foregroundStyle(categoryColor)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(post.authorName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(post.publishedAt, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(post.category.title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(categoryColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(categoryColor.opacity(0.13))
                    .clipShape(Capsule())
            }

            // Title & excerpt
            Text(post.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            Text(post.bodyText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)

            // Footer: linked procedure + counts
            HStack(spacing: 14) {
                if let linkedProcedure {
                    Label(linkedProcedure.title, systemImage: linkedProcedure.iconName)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(linkedProcedure.category.accentColor)
                        .lineLimit(1)
                }

                Spacer()

                Label("\(post.replies.count)", systemImage: "bubble.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label("\(post.helpfulCount)", systemImage: post.isMarkedHelpfulByUser ? "hand.thumbsup.fill" : "hand.thumbsup")
                    .font(.caption)
                    .foregroundStyle(post.isMarkedHelpfulByUser ? Theme.actionBlue : .secondary)
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}
