import Foundation
import SwiftData

/// Synchronizes Community posts, replies, helpful votes, and moderation reports
/// between Supabase PostgreSQL (when configured) and local SwiftData cache.
enum CommunitySyncService {
    @MainActor
    static func refreshCommunity(
        existingPosts: [CommunityPost],
        context: ModelContext,
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) async -> String? {
        guard BackendConfig.isConfigured else {
            CommunitySeedData.seedIfNeeded(existingPosts: existingPosts, context: context)
            return nil
        }

        do {
            let remotePosts = try await client.fetchCommunityPosts()
            mergeRemotePosts(remotePosts, existingPosts: existingPosts, context: context)
            return nil
        } catch {
            // Keep cached posts visible offline and surface non-blocking error text
            if existingPosts.isEmpty {
                CommunitySeedData.seedIfNeeded(existingPosts: existingPosts, context: context)
            }
            return error.localizedDescription
        }
    }

    /// Pure SwiftData upsert merging remote PostgREST DTOs into local SwiftData cache
    /// without losing the user's local `isMarkedHelpfulByUser` state.
    @MainActor
    static func mergeRemotePosts(
        _ remotePosts: [CommunityPostDTO],
        existingPosts: [CommunityPost],
        context: ModelContext
    ) {
        // Remove purely local demo placeholders once real remote rows exist
        if !remotePosts.isEmpty {
            for local in existingPosts where local.id.hasPrefix("demo-post-") {
                context.delete(local)
            }
        }

        let existingByID = Dictionary(
            uniqueKeysWithValues: existingPosts
                .filter { !$0.id.hasPrefix("demo-post-") }
                .map { ($0.id, $0) }
        )

        for dto in remotePosts {
            let post: CommunityPost
            if let existing = existingByID[dto.id] {
                existing.authorName = dto.authorName
                existing.authorAvatarSymbol = dto.authorAvatarSymbol ?? existing.authorAvatarSymbol
                existing.category = CommunityCategory(rawValue: dto.category) ?? .general
                existing.title = dto.title
                existing.bodyText = dto.bodyText
                existing.helpfulCount = dto.helpfulCount ?? existing.helpfulCount
                existing.relatedProcedureID = dto.relatedProcedureId
                existing.isLocalDemonstration = false
                if let created = dto.createdAt {
                    existing.publishedAt = created
                }
                post = existing
            } else {
                post = CommunityPost(
                    id: dto.id,
                    authorName: dto.authorName,
                    authorAvatarSymbol: dto.authorAvatarSymbol ?? "person.crop.circle.fill",
                    publishedAt: dto.createdAt ?? .now,
                    category: CommunityCategory(rawValue: dto.category) ?? .general,
                    title: dto.title,
                    bodyText: dto.bodyText,
                    helpfulCount: dto.helpfulCount ?? 0,
                    relatedProcedureID: dto.relatedProcedureId,
                    isLocalDemonstration: false
                )
                context.insert(post)
            }

            let existingReplyIDs = Set(post.replies.map(\.id))
            for replyDTO in dto.communityReplies ?? [] where !existingReplyIDs.contains(replyDTO.id) {
                let reply = CommunityReply(
                    id: replyDTO.id,
                    authorName: replyDTO.authorName,
                    authorAvatarSymbol: replyDTO.authorAvatarSymbol ?? "person.crop.circle",
                    publishedAt: replyDTO.createdAt ?? .now,
                    bodyText: replyDTO.bodyText,
                    post: post
                )
                context.insert(reply)
            }
        }

        try? context.save()
    }

    @MainActor
    static func publishPost(
        _ post: CommunityPost,
        existingLocalIDs: [String] = [],
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) async -> String? {
        guard BackendConfig.isConfigured else { return nil }

        let authorName = post.authorName
        let avatar = post.authorAvatarSymbol
        let category = post.category
        let title = post.title
        let bodyText = post.bodyText
        let relatedProcedureID = post.relatedProcedureID

        // Combine local + remote IDs so sequential numbering stays collision-free across devices
        let remoteIDs = (try? await client.fetchCommunityPostIDs()) ?? []
        var knownIDs = existingLocalIDs + remoteIDs
        var candidateID = CommunityIDGenerator.nextPostID(for: category, existingIDs: knownIDs)

        for _ in 0..<5 {
            do {
                try await client.createCommunityPost(
                    id: candidateID,
                    authorName: authorName,
                    authorAvatarSymbol: avatar,
                    category: category,
                    title: title,
                    bodyText: bodyText,
                    relatedProcedureID: relatedProcedureID
                )
                post.id = candidateID
                post.isLocalDemonstration = false
                return nil
            } catch SupabaseClientError.httpError(let statusCode, _) where statusCode == 409 {
                knownIDs.append(candidateID)
                candidateID = CommunityIDGenerator.nextPostID(for: category, existingIDs: knownIDs)
            } catch {
                return error.localizedDescription
            }
        }
        return "Could not allocate a unique post ID after multiple attempts."
    }

    @MainActor
    static func publishReply(
        _ reply: CommunityReply,
        postID: String,
        existingLocalReplyIDs: [String] = [],
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) async -> String? {
        guard BackendConfig.isConfigured else { return nil }

        let authorName = reply.authorName
        let avatar = reply.authorAvatarSymbol
        let bodyText = reply.bodyText

        let remoteReplyIDs = (try? await client.fetchCommunityReplyIDs(forPostID: postID)) ?? []
        var knownIDs = existingLocalReplyIDs + remoteReplyIDs
        var candidateID = CommunityIDGenerator.nextReplyID(forPostID: postID, existingReplyIDs: knownIDs)

        for _ in 0..<5 {
            do {
                try await client.createCommunityReply(
                    id: candidateID,
                    postID: postID,
                    authorName: authorName,
                    authorAvatarSymbol: avatar,
                    bodyText: bodyText
                )
                reply.id = candidateID
                return nil
            } catch SupabaseClientError.httpError(let statusCode, _) where statusCode == 409 {
                knownIDs.append(candidateID)
                candidateID = CommunityIDGenerator.nextReplyID(forPostID: postID, existingReplyIDs: knownIDs)
            } catch {
                return error.localizedDescription
            }
        }
        return "Could not allocate a unique reply ID after multiple attempts."
    }

    static func syncHelpfulVote(
        postID: String,
        delta: Int,
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) async -> Int? {
        guard BackendConfig.isConfigured else { return nil }
        return try? await client.adjustHelpfulCount(postID: postID, delta: delta)
    }

    static func reportPost(
        postID: String,
        reason: String,
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) async -> String {
        guard BackendConfig.isConfigured else {
            return "Post hidden locally. Connect Supabase to send moderation reports to your review queue."
        }
        do {
            try await client.submitReport(postID: postID, replyID: nil, reason: reason, note: nil)
            return "Thank you. This post has been reported for moderation and hidden from your feed."
        } catch {
            return "Post hidden locally. Could not reach moderation queue: \(error.localizedDescription)"
        }
    }
}
