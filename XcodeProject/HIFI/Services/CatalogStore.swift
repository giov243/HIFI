import Foundation
import Observation

struct CachedCatalogEnvelope: Codable {
    let version: Int
    let syncedAt: Date
    let procedures: [Procedure]
    let places: [Place]
}

/// Offline-first observable catalog store serving Guides, Steps, and Naples Places.
///
/// Strategy:
/// 1. Starts instantaneously from local JSON disk cache (if synced before) or bundled fallback data.
/// 2. When Supabase is configured and network is available, checks `catalog_metadata.version`
///    and refreshes procedures, steps, sources, and places cleanly in the background.
/// 3. Student progress in SwiftData references stable IDs (`procedure.id`, `step.id`),
///    so remote catalog updates never erase a student's completed steps.
@Observable
final class CatalogStore {
    private(set) var procedures: [Procedure]
    private(set) var places: [Place]
    private(set) var catalogVersion: Int = 0
    private(set) var lastSyncedAt: Date?
    private(set) var isSyncing: Bool = false
    private(set) var lastSyncError: String?

    private let cacheURL: URL
    private let client: SupabaseRESTClient

    init(
        cacheURL: URL? = nil,
        client: SupabaseRESTClient = SupabaseRESTClient()
    ) {
        self.client = client
        self.cacheURL = cacheURL ?? Self.defaultCacheURL()

        if let cached = Self.loadCache(from: self.cacheURL) {
            self.procedures = cached.procedures
            self.places = cached.places
            self.catalogVersion = cached.version
            self.lastSyncedAt = cached.syncedAt
        } else {
            self.procedures = GuideCatalog.allItems
            self.places = NaplesPlacesCatalog.allPlaces
        }
    }

    // MARK: - Query Helpers

    var actionableProcedures: [Procedure] {
        procedures.filter(\.isActionableProcedure)
    }

    func item(withID id: String) -> Procedure? {
        procedures.first { $0.id == id }
    }

    func items(in category: GuideCategory) -> [Procedure] {
        procedures.filter { $0.category == category }
    }

    func place(withID id: String) -> Place? {
        places.first { $0.id == id }
    }

    func filteredPlaces(
        category: PlaceCategory,
        query: String = "",
        favoriteIDs: Set<String> = [],
        favoritesOnly: Bool = false
    ) -> [Place] {
        places.filter { place in
            if category != .all && place.category != category {
                return false
            }
            if favoritesOnly && !favoriteIDs.contains(place.id) {
                return false
            }
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return true }
            return place.name.localizedCaseInsensitiveContains(trimmed)
                || place.address.localizedCaseInsensitiveContains(trimmed)
                || place.shortDescription.localizedCaseInsensitiveContains(trimmed)
                || place.category.title.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var syncStatusLabel: String {
        if !BackendConfig.isConfigured {
            return "Offline bundled catalog (connect Supabase to enable live updates)"
        }
        if isSyncing {
            return "Syncing with Supabase..."
        }
        if let lastSyncedAt {
            return "Supabase v\(catalogVersion) · Synced \(DateFormatters.shortDate.string(from: lastSyncedAt))"
        }
        return "Supabase configured · Ready to sync"
    }

    // MARK: - Remote Sync

    @MainActor
    func syncIfNeeded(force: Bool = false) async {
        guard BackendConfig.isConfigured else {
            lastSyncError = nil
            return
        }
        guard !isSyncing else { return }

        isSyncing = true
        lastSyncError = nil
        defer { isSyncing = false }

        do {
            let remoteVersion = try await client.fetchCatalogVersion()
            if !force && remoteVersion <= catalogVersion && lastSyncedAt != nil {
                return
            }

            async let fetchedProcedures = client.fetchProcedures()
            async let fetchedPlaces = client.fetchPlaces()

            let (remoteProcedures, remotePlaces) = try await (fetchedProcedures, fetchedPlaces)

            // Merge cleanly: use remote procedures/places when non-empty while preserving bundled
            // items only if the remote database hasn't been seeded yet.
            let nextProcedures = remoteProcedures.isEmpty ? GuideCatalog.allItems : remoteProcedures
            let nextPlaces = remotePlaces.isEmpty ? NaplesPlacesCatalog.allPlaces : remotePlaces
            let now = Date.now

            self.procedures = nextProcedures
            self.places = nextPlaces
            self.catalogVersion = remoteVersion
            self.lastSyncedAt = now

            let envelope = CachedCatalogEnvelope(
                version: remoteVersion,
                syncedAt: now,
                procedures: nextProcedures,
                places: nextPlaces
            )
            saveCache(envelope)
        } catch {
            lastSyncError = error.localizedDescription
        }
    }

    @MainActor
    func applyCachedEnvelope(_ envelope: CachedCatalogEnvelope) {
        self.procedures = envelope.procedures
        self.places = envelope.places
        self.catalogVersion = envelope.version
        self.lastSyncedAt = envelope.syncedAt
        saveCache(envelope)
    }

    @MainActor
    func resetToBundledCatalog() {
        try? FileManager.default.removeItem(at: cacheURL)
        self.procedures = GuideCatalog.allItems
        self.places = NaplesPlacesCatalog.allPlaces
        self.catalogVersion = 0
        self.lastSyncedAt = nil
        self.lastSyncError = nil
    }

    // MARK: - Disk Persistence

    private static func defaultCacheURL() -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("CatalogCache", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent("catalog_cache_v1.json")
    }

    private static func loadCache(from url: URL) -> CachedCatalogEnvelope? {
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(CachedCatalogEnvelope.self, from: data),
              !decoded.procedures.isEmpty else {
            return nil
        }
        return decoded
    }

    private func saveCache(_ envelope: CachedCatalogEnvelope) {
        let dir = cacheURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        guard let data = try? JSONEncoder().encode(envelope) else { return }
        try? data.write(to: cacheURL, options: [.atomic])
    }
}
