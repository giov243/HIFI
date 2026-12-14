import SwiftUI
import SwiftData

/// Full post detail screen with clear separation between peer student advice
/// and official guide checklists, plus a working local reply composer.
struct CommunityPostDetailView: View {
    let post: CommunityPost

    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [StudentProfile]

    @AppStorage("hiddenCommunityPostIDs") private var hiddenPostIDsRaw: String = ""
    @AppStorage("blockedCommunityAuthors") private var blockedAuthorsRaw: String = ""

    @State private var replyText: String = ""
    @State private var isSendingReply: Bool = false
    @State private var replySyncError: String?
    @State private var helpfulHapticTrigger: Int = 0
    @State private var showingReportDialog = false
    @State private var moderationAlertMessage: String?
    @FocusState private var isReplyFocused: Bool

    private var linkedProcedure: Procedure? {
        guard let id = post.relatedProcedureID else { return nil }
        return catalogStore.item(withID: id)
    }

    private var sortedReplies: [CommunityReply] {
        post.replies.sorted { $0.publishedAt < $1.publishedAt }
    }

    private var currentStudentName: String {
        profiles.first?.displayName ?? "Student"
    }

    var body: some View {
        List {
            // MARK: Original Post
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: post.authorAvatarSymbol)
                            .font(.title2)
                            .foregroundStyle(Theme.brandLavender)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(post.authorName)
                                .font(.subheadline.weight(.semibold))
                            Text(DateFormatters.shortDate.string(from: post.publishedAt))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(post.category.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.brandLavender)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Theme.brandLavender.opacity(0.14))
                            .clipShape(Capsule())
                    }

                    Text(post.title)
                        .font(.title3.weight(.bold))

                    Text(post.bodyText)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 12) {
                        Button {
                            toggleHelpful()
                        } label: {
                            Label(
                                post.isMarkedHelpfulByUser ? "Helpful (\(post.helpfulCount))" : "Mark Helpful (\(post.helpfulCount))",
                                systemImage: post.isMarkedHelpfulByUser ? "hand.thumbsup.fill" : "hand.thumbsup"
                            )
                            .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.bordered)
                        .tint(post.isMarkedHelpfulByUser ? Theme.actionBlue : .secondary)

                        Spacer()

                        Text("Peer advice")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 4)
                }
                .padding(.vertical, 4)
            }

            // MARK: Official Procedure Link (Clearly distinguished from peer advice)
            if let linkedProcedure {
                Section("Related Official Guide") {
                    Button {
                        appState.openProcedure(linkedProcedure.id, on: .guides)
                    } label: {
                        HStack(spacing: 12) {
                            CategoryIconView(
                                symbolName: linkedProcedure.iconName,
                                color: linkedProcedure.category.accentColor,
                                size: 38,
                                cornerRadius: 10
                            )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(linkedProcedure.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text("Open structured checklist & official links")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }

            // MARK: Replies
            Section("Replies (\(sortedReplies.count))") {
                if let replySyncError {
                    Text("Could not sync reply: \(replySyncError)")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                if sortedReplies.isEmpty {
                    Text("No replies yet. Share your experience or answer below.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(sortedReplies) { reply in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Image(systemName: reply.authorAvatarSymbol)
                                    .foregroundStyle(.secondary)
                                Text(reply.authorName)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(reply.publishedAt, style: .relative)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }

                            Text(reply.bodyText)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Discussion")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) {
                        showingReportDialog = true
                    } label: {
                        Label("Report Post", systemImage: "flag")
                    }

                    Button(role: .destructive) {
                        hideAuthor(post.authorName)
                    } label: {
                        Label("Hide Posts from \(post.authorName)", systemImage: "eye.slash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("Moderation options")
            }
        }
        .confirmationDialog("Report this post?", isPresented: $showingReportDialog, titleVisibility: .visible) {
            Button("Spam or off-topic", role: .destructive) { submitReport(reason: "Spam or off-topic") }
            Button("Misleading administrative info", role: .destructive) { submitReport(reason: "Misleading administrative info") }
            Button("Inappropriate or abusive", role: .destructive) { submitReport(reason: "Inappropriate or abusive") }
            Button("Cancel", role: .cancel) {}
        }
        .alert(
            "Moderation",
            isPresented: Binding(
                get: { moderationAlertMessage != nil },
                set: { if !$0 { moderationAlertMessage = nil; dismiss() } }
            )
        ) {
            Button("OK") {
                moderationAlertMessage = nil
                dismiss()
            }
        } message: {
            Text(moderationAlertMessage ?? "")
        }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: helpfulHapticTrigger)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                TextField("Write a helpful reply...", text: $replyText, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($isReplyFocused)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Theme.appSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
                    )

                if isSendingReply {
                    ProgressView()
                        .frame(width: 32, height: 32)
                } else {
                    Button {
                        submitReply()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(canSendReply ? Theme.actionBlue : Color.secondary.opacity(0.4))
                    }
                    .disabled(!canSendReply)
                    .accessibilityLabel("Send reply")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    private var canSendReply: Bool {
        !isSendingReply && !replyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func toggleHelpful() {
        post.isMarkedHelpfulByUser.toggle()
        let delta = post.isMarkedHelpfulByUser ? 1 : -1
        post.helpfulCount = max(0, post.helpfulCount + delta)
        try? modelContext.save()
        helpfulHapticTrigger += 1

        let postID = post.id
        Task {
            if let authoritativeCount = await CommunitySyncService.syncHelpfulVote(postID: postID, delta: delta) {
                await MainActor.run {
                    post.helpfulCount = authoritativeCount
                    try? modelContext.save()
                }
            }
        }
    }

    private func submitReply() {
        let trimmed = replyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSendingReply else { return }

        let existingReplyIDs = post.replies.map(\.id)
        let localReplyID = CommunityIDGenerator.nextReplyID(forPostID: post.id, existingReplyIDs: existingReplyIDs)
        let postID = post.id
        let author = currentStudentName

        isSendingReply = true
        replySyncError = nil

        Task {
            let reply = CommunityReply(
                id: localReplyID,
                authorName: author,
                authorAvatarSymbol: "person.crop.circle.fill",
                publishedAt: .now,
                bodyText: trimmed,
                post: nil
            )

            if BackendConfig.isConfigured {
                if let err = await CommunitySyncService.publishReply(
                    reply,
                    postID: postID,
                    existingLocalReplyIDs: existingReplyIDs
                ) {
                    await MainActor.run {
                        replySyncError = err
                        isSendingReply = false
                    }
                    return
                }
            }

            await MainActor.run {
                reply.post = post
                modelContext.insert(reply)
                try? modelContext.save()
                replyText = ""
                isReplyFocused = false
                isSendingReply = false
                helpfulHapticTrigger += 1
            }
        }
    }

    private func submitReport(reason: String) {
        var hidden = Set(hiddenPostIDsRaw.split(separator: ",").map(String.init))
        hidden.insert(post.id)
        hiddenPostIDsRaw = hidden.sorted().joined(separator: ",")

        let postID = post.id
        Task {
            let message = await CommunitySyncService.reportPost(postID: postID, reason: reason)
            await MainActor.run {
                moderationAlertMessage = message
            }
        }
    }

    private func hideAuthor(_ author: String) {
        var blocked = Set(blockedAuthorsRaw.split(separator: "|").map(String.init))
        blocked.insert(author)
        blockedAuthorsRaw = blocked.sorted().joined(separator: "|")
        moderationAlertMessage = "Posts from \(author) are now hidden from your feed."
    }
}
