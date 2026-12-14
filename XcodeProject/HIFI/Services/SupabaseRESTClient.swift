import Foundation

enum SupabaseClientError: LocalizedError {
    case notConfigured
    case invalidURL
    case httpError(statusCode: Int, message: String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Supabase is not configured yet. Add your free Project URL and anon key in Settings or BackendConfig.swift."
        case .invalidURL:
            return "The configured Supabase URL is invalid."
        case .httpError(let statusCode, let message):
            return "Server returned HTTP \(statusCode): \(message)"
        case .decodingError(let detail):
            return "Could not decode response: \(detail)"
        }
    }
}

// MARK: - Supabase PostgREST DTOs

struct CatalogMetadataDTO: Codable {
    let id: String
    let version: Int
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, version
        case updatedAt = "updated_at"
    }
}

struct ProcedureStepDTO: Codable {
    let id: String
    let procedureId: String?
    let stepOrder: Int
    let title: String
    let description: String
    let instructions: [String]?
    let requiredDocuments: [String]?
    let estimatedDuration: String?
    let cost: String?
    let officialWebsiteUrl: String?
    let officialWebsiteLabel: String?
    let placeId: String?
    let locationHint: String?
    let deadlineHint: String?
    let dependencyStepIds: [String]?

    enum CodingKeys: String, CodingKey {
        case id, title, description, instructions, cost
        case procedureId = "procedure_id"
        case stepOrder = "step_order"
        case requiredDocuments = "required_documents"
        case estimatedDuration = "estimated_duration"
        case officialWebsiteUrl = "official_website_url"
        case officialWebsiteLabel = "official_website_label"
        case placeId = "place_id"
        case locationHint = "location_hint"
        case deadlineHint = "deadline_hint"
        case dependencyStepIds = "dependency_step_ids"
    }

    func toDomain() -> ProcedureStep {
        ProcedureStep(
            id: id,
            order: stepOrder,
            title: title,
            description: description,
            instructions: instructions ?? [],
            requiredDocuments: requiredDocuments ?? [],
            estimatedDuration: estimatedDuration,
            cost: cost,
            officialWebsiteURL: officialWebsiteUrl.flatMap(URL.init(string:)),
            officialWebsiteLabel: officialWebsiteLabel,
            placeID: placeId,
            locationHint: locationHint,
            deadlineHint: deadlineHint,
            dependencyStepIDs: dependencyStepIds ?? []
        )
    }
}

struct OfficialSourceDTO: Codable {
    let id: String
    let title: String
    let url: String
    let note: String?

    func toDomain() -> OfficialSource? {
        guard let parsedURL = URL(string: url) else { return nil }
        return OfficialSource(id: id, title: title, url: parsedURL, note: note)
    }
}

struct ProcedureDTO: Codable {
    let id: String
    let title: String
    let subtitle: String?
    let category: String
    let iconName: String?
    let contentKind: String?
    let shortDescription: String
    let applicability: String?
    let estimatedCompletionTime: String?
    let defaultDueOffsetDays: Int?
    let infoSections: [ResourceSection]?
    let relevantPlaceIds: [String]?
    let relatedProcedureIds: [String]?
    let prerequisiteProcedureIds: [String]?
    let producesDocumentTitle: String?
    let producesDocumentCategory: String?
    let isDemonstrationContent: Bool?
    let procedureSteps: [ProcedureStepDTO]?
    let officialSources: [OfficialSourceDTO]?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, category, applicability
        case iconName = "icon_name"
        case contentKind = "content_kind"
        case shortDescription = "short_description"
        case estimatedCompletionTime = "estimated_completion_time"
        case defaultDueOffsetDays = "default_due_offset_days"
        case infoSections = "info_sections"
        case relevantPlaceIds = "relevant_place_ids"
        case relatedProcedureIds = "related_procedure_ids"
        case prerequisiteProcedureIds = "prerequisite_procedure_ids"
        case producesDocumentTitle = "produces_document_title"
        case producesDocumentCategory = "produces_document_category"
        case isDemonstrationContent = "is_demonstration_content"
        case procedureSteps = "procedure_steps"
        case officialSources = "official_sources"
    }

    func toDomain() -> Procedure {
        let mappedCategory = GuideCategory(rawValue: category) ?? .everydayLife
        let mappedKind = contentKind.flatMap(GuideContentKind.init(rawValue:)) ?? .procedure
        let mappedApplicability = applicability.flatMap(ProcedureApplicability.init(rawValue:)) ?? .allStudents
        let mappedDocCategory = producesDocumentCategory.flatMap(DocumentCategory.init(rawValue:))
        let sortedSteps = (procedureSteps ?? []).map { $0.toDomain() }.sorted { $0.order < $1.order }
        let mappedSources = (officialSources ?? []).compactMap { $0.toDomain() }

        return Procedure(
            id: id,
            title: title,
            subtitle: subtitle,
            category: mappedCategory,
            iconName: iconName ?? mappedCategory.iconName,
            contentKind: mappedKind,
            shortDescription: shortDescription,
            applicability: mappedApplicability,
            estimatedCompletionTime: estimatedCompletionTime,
            defaultDueOffsetDays: defaultDueOffsetDays,
            steps: sortedSteps,
            infoSections: infoSections ?? [],
            officialSources: mappedSources,
            relevantPlaceIDs: relevantPlaceIds ?? [],
            relatedProcedureIDs: relatedProcedureIds ?? [],
            prerequisiteProcedureIDs: prerequisiteProcedureIds ?? [],
            producesDocumentTitle: producesDocumentTitle,
            producesDocumentCategory: mappedDocCategory,
            isDemonstrationContent: isDemonstrationContent ?? false
        )
    }
}

struct PlaceDTO: Codable {
    let id: String
    let name: String
    let category: String
    let address: String
    let shortDescription: String
    let openingHours: String?
    let latitude: Double
    let longitude: Double
    let relatedProcedureId: String?
    let isDemonstrationContent: Bool?

    enum CodingKeys: String, CodingKey {
        case id, name, category, address, latitude, longitude
        case shortDescription = "short_description"
        case openingHours = "opening_hours"
        case relatedProcedureId = "related_procedure_id"
        case isDemonstrationContent = "is_demonstration_content"
    }

    func toDomain() -> Place {
        Place(
            id: id,
            name: name,
            category: PlaceCategory(rawValue: category) ?? .publicOffices,
            address: address,
            shortDescription: shortDescription,
            openingHours: openingHours,
            latitude: latitude,
            longitude: longitude,
            relatedProcedureID: relatedProcedureId,
            isDemonstrationData: isDemonstrationContent ?? false
        )
    }
}

struct CommunityReplyDTO: Codable {
    let id: String
    let postId: String
    let authorName: String
    let authorAvatarSymbol: String?
    let bodyText: String
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case postId = "post_id"
        case authorName = "author_name"
        case authorAvatarSymbol = "author_avatar_symbol"
        case bodyText = "body_text"
        case createdAt = "created_at"
    }
}

struct CommunityPostDTO: Codable {
    let id: String
    let authorName: String
    let authorAvatarSymbol: String?
    let category: String
    let title: String
    let bodyText: String
    let helpfulCount: Int?
    let relatedProcedureId: String?
    let createdAt: Date?
    let communityReplies: [CommunityReplyDTO]?

    enum CodingKeys: String, CodingKey {
        case id, category, title
        case authorName = "author_name"
        case authorAvatarSymbol = "author_avatar_symbol"
        case bodyText = "body_text"
        case helpfulCount = "helpful_count"
        case relatedProcedureId = "related_procedure_id"
        case createdAt = "created_at"
        case communityReplies = "community_replies"
    }
}

// MARK: - Lightweight Native URLSession PostgREST Client (Zero Third-Party Dependencies)

struct SupabaseRESTClient {
    let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)

            let fractional = ISO8601DateFormatter()
            fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractional.date(from: string) {
                return date
            }

            let standard = ISO8601DateFormatter()
            standard.formatOptions = [.withInternetDateTime]
            if let date = standard.date(from: string) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid ISO8601 date: \(string)"
            )
        }
        return decoder
    }

    // MARK: - Catalog Endpoints

    func fetchCatalogVersion() async throws -> Int {
        let data = try await sendRequest(
            path: "/rest/v1/catalog_metadata",
            queryItems: [
                URLQueryItem(name: "select", value: "id,version,updated_at"),
                URLQueryItem(name: "id", value: "eq.main")
            ]
        )
        let rows = try Self.makeDecoder().decode([CatalogMetadataDTO].self, from: data)
        return rows.first?.version ?? 1
    }

    func fetchProcedures() async throws -> [Procedure] {
        let data = try await sendRequest(
            path: "/rest/v1/procedures",
            queryItems: [
                URLQueryItem(name: "select", value: "*,procedure_steps(*),official_sources(*)"),
                URLQueryItem(name: "is_published", value: "eq.true"),
                URLQueryItem(name: "order", value: "display_order.asc")
            ]
        )
        let dtos = try Self.makeDecoder().decode([ProcedureDTO].self, from: data)
        return dtos.map { $0.toDomain() }
    }

    func fetchPlaces() async throws -> [Place] {
        let data = try await sendRequest(
            path: "/rest/v1/places",
            queryItems: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "is_published", value: "eq.true")
            ]
        )
        let dtos = try Self.makeDecoder().decode([PlaceDTO].self, from: data)
        return dtos.map { $0.toDomain() }
    }

    // MARK: - Community Endpoints

    func fetchCommunityPosts() async throws -> [CommunityPostDTO] {
        let data = try await sendRequest(
            path: "/rest/v1/community_posts",
            queryItems: [
                URLQueryItem(name: "select", value: "*,community_replies(*)"),
                URLQueryItem(name: "is_hidden", value: "eq.false"),
                URLQueryItem(name: "order", value: "created_at.desc")
            ]
        )
        return try Self.makeDecoder().decode([CommunityPostDTO].self, from: data)
    }

    func fetchCommunityPostIDs() async throws -> [String] {
        struct IDRow: Decodable { let id: String }
        let data = try await sendRequest(
            path: "/rest/v1/community_posts",
            queryItems: [URLQueryItem(name: "select", value: "id")]
        )
        let rows = try JSONDecoder().decode([IDRow].self, from: data)
        return rows.map(\.id)
    }

    func fetchCommunityReplyIDs(forPostID postID: String) async throws -> [String] {
        struct IDRow: Decodable { let id: String }
        let data = try await sendRequest(
            path: "/rest/v1/community_replies",
            queryItems: [
                URLQueryItem(name: "select", value: "id"),
                URLQueryItem(name: "post_id", value: "eq.\(postID)")
            ]
        )
        let rows = try JSONDecoder().decode([IDRow].self, from: data)
        return rows.map(\.id)
    }

    func createCommunityPost(
        id: String,
        authorName: String,
        authorAvatarSymbol: String,
        category: CommunityCategory,
        title: String,
        bodyText: String,
        relatedProcedureID: String?
    ) async throws {
        struct Payload: Encodable {
            let id: String
            let author_name: String
            let author_avatar_symbol: String
            let category: String
            let title: String
            let body_text: String
            let related_procedure_id: String?
        }
        let body = try JSONEncoder().encode(
            Payload(
                id: id,
                author_name: authorName,
                author_avatar_symbol: authorAvatarSymbol,
                category: category.rawValue,
                title: title,
                body_text: bodyText,
                related_procedure_id: relatedProcedureID
            )
        )
        _ = try await sendRequest(path: "/rest/v1/community_posts", method: "POST", body: body)
    }

    func createCommunityReply(
        id: String,
        postID: String,
        authorName: String,
        authorAvatarSymbol: String,
        bodyText: String
    ) async throws {
        struct Payload: Encodable {
            let id: String
            let post_id: String
            let author_name: String
            let author_avatar_symbol: String
            let body_text: String
        }
        let body = try JSONEncoder().encode(
            Payload(
                id: id,
                post_id: postID,
                author_name: authorName,
                author_avatar_symbol: authorAvatarSymbol,
                body_text: bodyText
            )
        )
        _ = try await sendRequest(path: "/rest/v1/community_replies", method: "POST", body: body)
    }

    func adjustHelpfulCount(postID: String, delta: Int) async throws -> Int {
        struct Payload: Encodable {
            let target_post_id: String
            let delta: Int
        }
        let body = try JSONEncoder().encode(Payload(target_post_id: postID, delta: delta))
        let data = try await sendRequest(path: "/rest/v1/rpc/adjust_post_helpful", method: "POST", body: body)
        return (try? JSONDecoder().decode(Int.self, from: data)) ?? 0
    }

    func submitReport(postID: String?, replyID: String?, reason: String, note: String?) async throws {
        struct Payload: Encodable {
            let post_id: String?
            let reply_id: String?
            let reason: String
            let reporter_note: String?
        }
        let body = try JSONEncoder().encode(
            Payload(post_id: postID, reply_id: replyID, reason: reason, reporter_note: note)
        )
        _ = try await sendRequest(path: "/rest/v1/community_reports", method: "POST", body: body)
    }

    // MARK: - HTTP Execution

    private func sendRequest(
        path: String,
        queryItems: [URLQueryItem] = [],
        method: String = "GET",
        body: Data? = nil
    ) async throws -> Data {
        guard let baseURL = BackendConfig.baseURL, BackendConfig.isConfigured else {
            throw SupabaseClientError.notConfigured
        }

        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw SupabaseClientError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let finalURL = components.url else {
            throw SupabaseClientError.invalidURL
        }

        var request = URLRequest(url: finalURL)
        request.httpMethod = method
        request.timeoutInterval = 15
        let key = BackendConfig.supabaseAnonKey
        request.setValue(key, forHTTPHeaderField: "apikey")
        // Legacy JWT anon keys (eyJ...) also use Authorization: Bearer;
        // new Supabase opaque publishable keys (sb_publishable_...) must only be sent in `apikey`.
        if !key.hasPrefix("sb_") {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        }
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            if !path.contains("/rpc/") {
                request.setValue("return=minimal", forHTTPHeaderField: "Prefer")
            }
            request.httpBody = body
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw SupabaseClientError.httpError(statusCode: -1, message: "No HTTP response")
        }
        guard (200...299).contains(http.statusCode) else {
            let text = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw SupabaseClientError.httpError(statusCode: http.statusCode, message: text)
        }
        return data
    }
}
