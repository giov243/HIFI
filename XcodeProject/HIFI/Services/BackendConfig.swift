import Foundation

/// Central configuration for connecting to a free Supabase PostgreSQL project.
/// Paste your Project URL and anon public key below for release builds, OR configure them
/// live at runtime from Profile & Settings -> Cloud Sync (Supabase).
enum BackendConfig {
    // MARK: - Compile-time defaults (replace with your free Supabase project values)
    static let defaultSupabaseURL: String = "https://jizzfezvyfvpktziypbi.supabase.co"
    static let defaultSupabaseAnonKey: String = "sb_publishable_rzB6SWi0-FtkPE2pj6H9gg_A1PJffV4"

    private static let urlOverrideKey = "supabase_url_override_v1"
    private static let keyOverrideKey = "supabase_anon_key_override_v1"

    static var supabaseURLString: String {
        let override = UserDefaults.standard.string(forKey: urlOverrideKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !override.isEmpty { return override }
        return defaultSupabaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static var supabaseAnonKey: String {
        let override = UserDefaults.standard.string(forKey: keyOverrideKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !override.isEmpty { return override }
        return defaultSupabaseAnonKey.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static var baseURL: URL? {
        let raw = supabaseURLString
        guard !raw.isEmpty else { return nil }
        let normalized = raw.hasSuffix("/") ? String(raw.dropLast()) : raw
        return URL(string: normalized)
    }

    static var isConfigured: Bool {
        baseURL != nil && !supabaseAnonKey.isEmpty
    }

    static func saveRuntimeCredentials(url: String, anonKey: String) {
        UserDefaults.standard.set(url.trimmingCharacters(in: .whitespacesAndNewlines), forKey: urlOverrideKey)
        UserDefaults.standard.set(anonKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: keyOverrideKey)
    }

    static func clearRuntimeCredentials() {
        UserDefaults.standard.removeObject(forKey: urlOverrideKey)
        UserDefaults.standard.removeObject(forKey: keyOverrideKey)
    }
}
