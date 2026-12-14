import SwiftUI
import SwiftData

/// Student-centered local demonstration Community supporting questions, peer experiences,
/// category filtering, search, replies, and direct integration from Guides ("Ask the community").
struct CommunityTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \CommunityPost.publishedAt, order: .reverse) private var posts: [CommunityPost]

    @AppStorage("hiddenCommunityPostIDs") private var hiddenPostIDsRaw: String = ""
    @AppStorage("blockedCommunityAuthors") private var blockedAuthorsRaw: String = ""

    @State private var selectedCategory: CommunityCategory? = nil
    @State private var activeProcedureFilterID: String? = nil
    @State private var searchText: String = ""
    @State private var showingNewPostSheet: Bool = false
    @State private var syncErrorMessage: String?

    private var hiddenPostIDs: Set<String> {
        Set(hiddenPostIDsRaw.split(separator: ",").map(String.init))
    }

    private var blockedAuthors: Set<String> {
        Set(blockedAuthorsRaw.split(separator: "|").map(String.init))
    }

    private var filteredPosts: [CommunityPost] {
        posts.filter { post in
            if hiddenPostIDs.contains(post.id) || blockedAuthors.contains(post.authorName) {
                return false
            }
            if let activeProcedureFilterID, post.relatedProcedureID != activeProcedureFilterID {
                return false
            }
            if let selectedCategory, post.category != selectedCategory {
                return false
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return post.title.localizedCaseInsensitiveContains(query)
                || post.bodyText.localizedCaseInsensitiveContains(query)
                || post.authorName.localizedCaseInsensitiveContains(query)
                || post.category.title.localizedCaseInsensitiveContains(query)
        }
    }

    private var activeProcedureFilterTitle: String? {
        guard let id = activeProcedureFilterID else { return nil }
        return catalogStore.item(withID: id)?.title
    }

    var body: some View {
        NavigationStack {
            List {
                if let syncErrorMessage {
                    Section {
                        Text("Sync note: \(syncErrorMessage)")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }

                // Category filter chips
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            categoryChip(title: "All", isSelected: selectedCategory == nil) {
                                withAnimation(.snappy(duration: 0.25)) {
                                    selectedCategory = nil
                                }
                            }

                            ForEach(CommunityCategory.allCases) { category in
                                categoryChip(
                                    title: category.title,
                                    isSelected: selectedCategory == category
                                ) {
                                    withAnimation(.snappy(duration: 0.25)) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                    .listRowBackground(Color.clear)
                }

                // Active procedure filter chip (from Guides -> "Ask the community")
                if let procTitle = activeProcedureFilterTitle {
                    Section {
                        HStack {
                            Label("Filtered by guide: \(procTitle)", systemImage: "book.closed")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Theme.brandLavender)
                            Spacer()
                            Button("Clear") {
                                withAnimation(.snappy(duration: 0.25)) {
                                    activeProcedureFilterID = nil
                                }
                            }
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.actionBlue)
                        }
                    }
                }

                // Discussion feed
                Section {
                    if filteredPosts.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right")
                                .font(.title2)
                                .foregroundStyle(.secondary)

                            Text("No Discussions Yet")
                                .font(.subheadline.weight(.semibold))

                            Text(
                                activeProcedureFilterTitle != nil
                                ? "Be the first to start a discussion about \(activeProcedureFilterTitle!)."
                                : "Try clearing your filters or start a new conversation."
                            )
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                            Button("Start a Discussion") {
                                showingNewPostSheet = true
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.actionBlue)
                            .controlSize(.small)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        ForEach(filteredPosts) { post in
                            NavigationLink {
                                CommunityPostDetailView(post: post)
                            } label: {
                                CommunityPostView(post: post)
                            }
                        }
                    }
                } header: {
                    Text(selectedCategory?.title ?? "Student Discussions")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Community")
            .searchable(text: $searchText, prompt: "Search questions, tips, events")
            .refreshable {
                syncErrorMessage = await CommunitySyncService.refreshCommunity(
                    existingPosts: posts,
                    context: modelContext
                )
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewPostSheet = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .fontWeight(.medium)
                    }
                    .accessibilityLabel("Create new community post")
                }
            }
            .sheet(isPresented: $showingNewPostSheet) {
                NewCommunityPostView(prefilledProcedureID: activeProcedureFilterID)
            }
            .task {
                syncErrorMessage = await CommunitySyncService.refreshCommunity(
                    existingPosts: posts,
                    context: modelContext
                )
            }
            .onAppear {
                consumePendingCommunityHandoff()
            }
            .onChange(of: appState.pendingCommunityProcedureID) { _, _ in
                consumePendingCommunityHandoff()
            }
        }
    }

    @ViewBuilder
    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isSelected ? Theme.actionBlue : Theme.appSurface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func consumePendingCommunityHandoff() {
        guard let procedureID = appState.pendingCommunityProcedureID else { return }
        activeProcedureFilterID = procedureID
        selectedCategory = nil
        searchText = ""
        appState.pendingCommunityProcedureID = nil
    }
}

#Preview {
    CommunityTabView()
        .environment(AppState())
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
