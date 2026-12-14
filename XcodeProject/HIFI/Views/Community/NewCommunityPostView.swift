import SwiftUI
import SwiftData

/// Native sheet for composing a new local demonstration community post.
struct NewCommunityPostView: View {
    let prefilledProcedureID: String?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(CatalogStore.self) private var catalogStore
    @Query private var profiles: [StudentProfile]
    @Query private var existingPosts: [CommunityPost]

    @State private var title: String = ""
    @State private var bodyText: String = ""
    @State private var category: CommunityCategory = .general
    @State private var relatedProcedureID: String = ""
    @State private var isPublishing: Bool = false
    @State private var publishError: String?

    private var canPublish: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var authorName: String {
        profiles.first?.displayName ?? "Student"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Post Details") {
                    TextField("Title (e.g. Question about Codice Fiscale)", text: $title)

                    Picker("Category", selection: $category) {
                        ForEach(CommunityCategory.allCases) { cat in
                            Text(cat.title).tag(cat)
                        }
                    }

                    Picker("Related guide (optional)", selection: $relatedProcedureID) {
                        Text("None").tag("")
                        ForEach(catalogStore.procedures) { item in
                            Text(item.title).tag(item.id)
                        }
                    }
                }

                Section("Your Question or Tip") {
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 130)
                }

                if let publishError {
                    Section {
                        Text("Could not publish post: \(publishError)")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .disabled(isPublishing)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isPublishing {
                        ProgressView()
                    } else {
                        Button("Post") {
                            Task { await publishPost() }
                        }
                        .fontWeight(.semibold)
                        .disabled(!canPublish)
                    }
                }
            }
            .onAppear {
                if let prefilledProcedureID, let proc = catalogStore.item(withID: prefilledProcedureID) {
                    relatedProcedureID = prefilledProcedureID
                    category = communityCategory(for: proc.category)
                }
            }
        }
    }

    private func communityCategory(for guideCategory: GuideCategory) -> CommunityCategory {
        switch guideCategory {
        case .legalDocuments: return .documents
        case .university: return .university
        case .transportation: return .transportation
        case .everydayLife: return .housing
        }
    }

    @MainActor
    private func publishPost() async {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty, !trimmedBody.isEmpty else { return }

        isPublishing = true
        publishError = nil
        defer { isPublishing = false }

        let existingIDs = existingPosts.map(\.id)
        let localID = CommunityIDGenerator.nextPostID(for: category, existingIDs: existingIDs)

        let post = CommunityPost(
            id: localID,
            authorName: authorName,
            authorAvatarSymbol: "person.crop.circle.fill",
            publishedAt: .now,
            category: category,
            title: trimmedTitle,
            bodyText: trimmedBody,
            helpfulCount: 0,
            relatedProcedureID: relatedProcedureID.isEmpty ? nil : relatedProcedureID,
            isLocalDemonstration: !BackendConfig.isConfigured
        )

        if BackendConfig.isConfigured {
            if let error = await CommunitySyncService.publishPost(post, existingLocalIDs: existingIDs) {
                publishError = error
                return
            }
        }

        modelContext.insert(post)
        try? modelContext.save()
        dismiss()
    }
}
