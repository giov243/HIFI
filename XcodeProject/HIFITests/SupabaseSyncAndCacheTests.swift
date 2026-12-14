import XCTest
import SwiftData
@testable import HIFI

@MainActor
final class SupabaseSyncAndCacheTests: XCTestCase {

    func testPostgRESTProcedurePayloadDecodesAndSortsSteps() throws {
        let json = """
        [
          {
            "id": "tax-code",
            "title": "Tax code (Updated 2026)",
            "subtitle": "Codice fiscale",
            "category": "legal_documents",
            "icon_name": "doc.text",
            "content_kind": "procedure",
            "short_description": "Updated live from Supabase Studio.",
            "applicability": "allStudents",
            "estimated_completion_time": "1-3 days",
            "default_due_offset_days": 5,
            "relevant_place_ids": ["place-agenzia-entrate-napoli"],
            "related_procedure_ids": ["university-enrollment"],
            "prerequisite_procedure_ids": [],
            "produces_document_title": "Tax Code",
            "produces_document_category": "personal",
            "is_demonstration_content": false,
            "procedure_steps": [
              {
                "id": "tax-code-2",
                "procedure_id": "tax-code",
                "step_order": 2,
                "title": "Second step",
                "description": "Gather copies",
                "instructions": ["Bring passport"],
                "required_documents": ["Passport"],
                "cost": "Free"
              },
              {
                "id": "tax-code-1",
                "procedure_id": "tax-code",
                "step_order": 1,
                "title": "First step",
                "description": "Check portal",
                "instructions": ["Download AA4/8"],
                "required_documents": ["Form AA4/8"],
                "official_website_url": "https://www.agenziaentrate.gov.it",
                "official_website_label": "Agenzia delle Entrate"
              }
            ],
            "official_sources": [
              {
                "id": "src-1",
                "title": "Official Tax Portal",
                "url": "https://www.agenziaentrate.gov.it",
                "note": "Verified"
              }
            ]
          }
        ]
        """.data(using: .utf8)!

        let dtos = try SupabaseRESTClient.makeDecoder().decode([ProcedureDTO].self, from: json)
        let procedure = try XCTUnwrap(dtos.first?.toDomain())

        XCTAssertEqual(procedure.id, "tax-code")
        XCTAssertEqual(procedure.title, "Tax code (Updated 2026)")
        XCTAssertEqual(procedure.steps.map(\.id), ["tax-code-1", "tax-code-2"])
        XCTAssertEqual(procedure.officialSources.count, 1)
        XCTAssertEqual(procedure.producesDocumentCategory, .personal)
    }

    func testCatalogStoreCachesRemoteUpdatesOfflineAndPreservesUserProgress() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("CatalogCacheTest-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let cacheURL = tempDir.appendingPathComponent("catalog_cache.json")

        let updatedTaxCode = Procedure(
            id: "tax-code",
            title: "Tax code — Live Remote Update",
            category: .legalDocuments,
            shortDescription: "Updated via Supabase without an App Store release.",
            steps: [
                ProcedureStep(id: "tax-code-1", order: 1, title: "Updated Step 1", description: "New instructions"),
                ProcedureStep(id: "tax-code-2", order: 2, title: "Updated Step 2", description: "New instructions")
            ]
        )

        let store1 = CatalogStore(cacheURL: cacheURL)
        store1.applyCachedEnvelope(
            CachedCatalogEnvelope(
                version: 7,
                syncedAt: .now,
                procedures: [updatedTaxCode],
                places: NaplesPlacesCatalog.allPlaces
            )
        )

        // Simulate app relaunch completely offline using the persisted cache file
        let store2 = CatalogStore(cacheURL: cacheURL)
        XCTAssertEqual(store2.catalogVersion, 7)
        XCTAssertEqual(store2.item(withID: "tax-code")?.title, "Tax code — Live Remote Update")

        // Verify existing student progress using stable ID "tax-code-1" stays 50% intact!
        let existingProgress = UserProgress(
            procedureID: "tax-code",
            completedStepIDs: ["tax-code-1"],
            isInJourney: true
        )
        let summary = ProgressCalculator.procedureProgress(
            for: try XCTUnwrap(store2.item(withID: "tax-code")),
            record: existingProgress
        )
        XCTAssertEqual(summary.completedSteps, 1)
        XCTAssertEqual(summary.totalSteps, 2)
        XCTAssertEqual(summary.percentage, 50)
    }

    func testCommunityMergeReplacesDemoPlaceholdersAndPreservesHelpfulState() throws {
        let schema = Schema([
            StudentProfile.self,
            UserProgress.self,
            Deadline.self,
            Document.self,
            CommunityPost.self,
            CommunityReply.self
        ])
        let container = try ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
        )
        let context = container.mainContext

        // Insert a demo placeholder + an already synced post marked helpful by the user
        let demoPlaceholder = CommunityPost(
            id: "demo-post-old",
            authorName: "Demo",
            title: "Placeholder",
            bodyText: "Should be removed once remote posts arrive"
        )
        let existingRemote = CommunityPost(
            id: "remote-post-1",
            authorName: "Sara",
            category: .documents,
            title: "Original title",
            bodyText: "Original body",
            helpfulCount: 3,
            isMarkedHelpfulByUser: true,
            isLocalDemonstration: false
        )
        context.insert(demoPlaceholder)
        context.insert(existingRemote)
        try context.save()

        let remoteDTO = CommunityPostDTO(
            id: "remote-post-1",
            authorName: "Sara",
            authorAvatarSymbol: "person.crop.circle.fill",
            category: "documents",
            title: "Updated Remote Title",
            bodyText: "Updated body from PostgreSQL",
            helpfulCount: 5,
            relatedProcedureId: "tax-code",
            createdAt: .now,
            communityReplies: [
                CommunityReplyDTO(
                    id: "remote-reply-1",
                    postId: "remote-post-1",
                    authorName: "Luca",
                    authorAvatarSymbol: "person.crop.circle",
                    bodyText: "Great tip!",
                    createdAt: .now
                )
            ]
        )

        let before = try context.fetch(FetchDescriptor<CommunityPost>())
        CommunitySyncService.mergeRemotePosts([remoteDTO], existingPosts: before, context: context)

        let after = try context.fetch(FetchDescriptor<CommunityPost>())
        XCTAssertEqual(after.count, 1)
        let merged = try XCTUnwrap(after.first)
        XCTAssertEqual(merged.id, "remote-post-1")
        XCTAssertEqual(merged.title, "Updated Remote Title")
        XCTAssertEqual(merged.helpfulCount, 5)
        XCTAssertTrue(merged.isMarkedHelpfulByUser)
        XCTAssertFalse(merged.isLocalDemonstration)
        XCTAssertEqual(merged.replies.count, 1)
        XCTAssertEqual(merged.replies.first?.authorName, "Luca")
    }
}
