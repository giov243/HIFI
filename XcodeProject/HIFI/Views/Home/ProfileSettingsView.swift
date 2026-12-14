import SwiftUI
import SwiftData

/// Profile & Settings sheet accessible from the Home screen toolbar.
/// Editing passport origin or student type recalculates applicable procedures while preserving completed steps.
struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(CatalogStore.self) private var catalogStore

    @Query private var profiles: [StudentProfile]
    @Query private var progressRecords: [UserProgress]
    @Query private var deadlines: [Deadline]
    @Query private var communityPosts: [CommunityPost]

    @State private var firstName: String = ""
    @State private var passportOrigin: PassportOrigin = .euEEASwitzerland
    @State private var university: NaplesUniversity = .federicoII
    @State private var preferredLanguage: PreferredLanguage = .english
    @State private var studentType: StudentType = .exchange
    @State private var hasArrivedInNaples: Bool = false
    @State private var hasArrivalDate: Bool = false
    @State private var expectedArrivalDate: Date = .now
    @State private var durationOfStayMonths: Int = 6
    @State private var notificationsEnabled: Bool = false
    @State private var supabaseURL: String = ""
    @State private var supabaseAnonKey: String = ""
    @State private var syncFeedback: String?
    @State private var showingResetConfirmation = false

    private var profile: StudentProfile? {
        profiles.first
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Information") {
                    TextField("First name", text: $firstName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()

                    Picker("Passport origin", selection: $passportOrigin) {
                        ForEach(PassportOrigin.allCases) { origin in
                            Text(origin.title).tag(origin)
                        }
                    }

                    Picker("University", selection: $university) {
                        ForEach(NaplesUniversity.allCases) { uni in
                            Text(uni.displayName).tag(uni)
                        }
                    }

                    Picker("Study program", selection: $studentType) {
                        ForEach(StudentType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }

                Section {
                    Toggle("Already arrived in Naples", isOn: $hasArrivedInNaples)

                    Toggle("Set expected arrival date", isOn: $hasArrivalDate)
                    if hasArrivalDate {
                        DatePicker(
                            "Arrival date",
                            selection: $expectedArrivalDate,
                            displayedComponents: .date
                        )
                    }

                    Stepper(value: $durationOfStayMonths, in: 1...60) {
                        HStack {
                            Text("Duration of stay")
                            Spacer()
                            Text("\(durationOfStayMonths) \(durationOfStayMonths == 1 ? "month" : "months")")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Journey Details")
                } footer: {
                    Text("Updating your passport origin or study program recalculates recommended procedures while preserving your completed steps.")
                }

                Section {
                    Toggle("Deadline & renewal reminders", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, newValue in
                            if newValue {
                                Task {
                                    let granted = await NotificationService.shared.requestAuthorization()
                                    if granted {
                                        await NotificationService.shared.syncAllDeadlines(deadlines)
                                    }
                                }
                            } else {
                                for deadline in deadlines {
                                    NotificationService.shared.cancelNotifications(forDeadlineID: deadline.id)
                                }
                            }
                        }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Receive local alerts 7 days, 3 days, 1 day before, and on administrative deadlines or document expirations.")
                }

                Section {
                    Picker("Preferred language", selection: $preferredLanguage) {
                        ForEach(PreferredLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                } header: {
                    Text("Language")
                } footer: {
                    if !preferredLanguage.isSupportedLanguage {
                        Text("English is currently the supported app language. Your preference is saved for upcoming translations.")
                    }
                }

                Section {
                    LabeledContent("Catalog", value: "\(catalogStore.procedures.count) guides · \(catalogStore.places.count) places")

                    Text(catalogStore.syncStatusLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    TextField("Supabase Project URL (https://...supabase.co)", text: $supabaseURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                    SecureField("Supabase anon public key", text: $supabaseAnonKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button {
                        Task { await saveAndSyncSupabase() }
                    } label: {
                        HStack {
                            Label("Save & Sync Now", systemImage: "arrow.triangle.2.circlepath")
                            Spacer()
                            if catalogStore.isSyncing {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(catalogStore.isSyncing)

                    if let syncFeedback {
                        Text(syncFeedback)
                            .font(.caption)
                            .foregroundStyle(catalogStore.lastSyncError == nil ? .green : .orange)
                    }

                    if BackendConfig.isConfigured || catalogStore.catalogVersion > 0 {
                        Button("Disconnect & Use Bundled Offline Catalog", role: .destructive) {
                            BackendConfig.clearRuntimeCredentials()
                            supabaseURL = BackendConfig.supabaseURLString
                            supabaseAnonKey = BackendConfig.supabaseAnonKey
                            catalogStore.resetToBundledCatalog()
                            syncFeedback = "Switched back to bundled offline catalog."
                        }
                        .font(.footnote)
                    }
                } header: {
                    Text("Cloud Sync (Supabase Free Tier)")
                } footer: {
                    Text("Connect your free Supabase PostgreSQL project (see Backend/SUPABASE_SETUP.md) to update guides, steps, places, and Community live. Your Wallet documents remain stored privately on this device only.")
                }

                Section {
                    Button {
                        if let profile {
                            saveChanges(to: profile)
                            SeedDataService.applyDemonstrationProgress(
                                for: profile,
                                progressRecords: progressRecords,
                                deadlines: deadlines,
                                context: modelContext
                            )
                            dismiss()
                        }
                    } label: {
                        Label("Load sample progress", systemImage: "sparkles")
                    }

                    Button(role: .destructive) {
                        showingResetConfirmation = true
                    } label: {
                        Label("Replay Onboarding", systemImage: "arrow.counterclockwise")
                    }
                } header: {
                    Text("Data & Onboarding")
                } footer: {
                    Text("Load sample checklist progress for testing without altering guide definitions.")
                }
            }
            .navigationTitle("Profile & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let profile {
                            saveChanges(to: profile)
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .confirmationDialog(
                "Replay Onboarding?",
                isPresented: $showingResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Show Onboarding Again", role: .destructive) {
                    profile?.hasCompletedOnboarding = false
                    try? modelContext.save()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your saved checklist progress will remain intact.")
            }
            .onAppear(perform: loadProfile)
        }
    }

    private func loadProfile() {
        guard let profile else { return }
        firstName = profile.firstName
        passportOrigin = profile.passportOrigin
        university = profile.university
        preferredLanguage = profile.preferredLanguage
        studentType = profile.studentType
        hasArrivedInNaples = profile.hasArrivedInNaples
        if let arrival = profile.expectedArrivalDate {
            hasArrivalDate = true
            expectedArrivalDate = arrival
        } else {
            hasArrivalDate = false
        }
        durationOfStayMonths = profile.durationOfStayMonths ?? 6
        notificationsEnabled = profile.notificationsEnabled
        supabaseURL = BackendConfig.supabaseURLString
        supabaseAnonKey = BackendConfig.supabaseAnonKey
    }

    private func saveAndSyncSupabase() async {
        BackendConfig.saveRuntimeCredentials(url: supabaseURL, anonKey: supabaseAnonKey)

        guard BackendConfig.isConfigured else {
            syncFeedback = "Enter both your Supabase Project URL and anon key to enable live sync."
            return
        }

        await catalogStore.syncIfNeeded(force: true)
        let communityErr = await CommunitySyncService.refreshCommunity(
            existingPosts: communityPosts,
            context: modelContext
        )

        if let err = catalogStore.lastSyncError ?? communityErr {
            syncFeedback = "Sync issue: \(err)"
        } else {
            if let profile {
                JourneyPersonalizer.synchronizeJourney(
                    for: profile,
                    catalog: catalogStore.procedures,
                    existingProgress: progressRecords,
                    existingDeadlines: deadlines,
                    context: modelContext
                )
            }
            syncFeedback = "Synced v\(catalogStore.catalogVersion): \(catalogStore.procedures.count) guides & \(catalogStore.places.count) places."
        }
    }

    private func saveChanges(to profile: StudentProfile) {
        let trimmed = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            profile.firstName = trimmed
        }
        profile.passportOrigin = passportOrigin
        profile.university = university
        profile.preferredLanguage = preferredLanguage
        profile.studentType = studentType
        profile.hasArrivedInNaples = hasArrivedInNaples
        profile.expectedArrivalDate = hasArrivalDate ? expectedArrivalDate : nil
        profile.durationOfStayMonths = durationOfStayMonths
        profile.notificationsEnabled = notificationsEnabled
        profile.updatedAt = .now

        JourneyPersonalizer.synchronizeJourney(
            for: profile,
            catalog: catalogStore.procedures,
            existingProgress: progressRecords,
            existingDeadlines: deadlines,
            context: modelContext
        )
    }
}

#Preview {
    ProfileSettingsView()
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
