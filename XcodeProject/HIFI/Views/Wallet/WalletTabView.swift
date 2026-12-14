import SwiftUI
import SwiftData

/// Personal document archive inspired by Apple Wallet's clarity and simplicity.
/// Explicitly distinguished from an official digital identity wallet.
struct WalletTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Document.createdAt, order: .reverse) private var documents: [Document]
    @Query private var existingDeadlines: [Deadline]

    @AppStorage("walletBiometricLockEnabled") private var biometricLockEnabled: Bool = false
    @State private var isUnlocked: Bool = true
    @State private var authErrorMessage: String?

    @State private var searchText: String = ""
    @State private var showingAddSheet: Bool = false
    @State private var prefillTitle: String?
    @State private var prefillCategory: DocumentCategory?
    @State private var prefillLinkedProcedureID: String?

    private var filteredDocuments: [Document] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return documents }
        return documents.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
            || $0.category.title.localizedCaseInsensitiveContains(trimmed)
            || $0.notes.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private func documents(in category: DocumentCategory) -> [Document] {
        filteredDocuments.filter { $0.category == category }
    }

    var body: some View {
        NavigationStack {
            Group {
                if biometricLockEnabled && !isUnlocked {
                    lockedWalletView
                } else if documents.isEmpty {
                    emptyWalletView
                } else if filteredDocuments.isEmpty {
                    EmptyStateView(
                        title: "No Matching Documents",
                        systemImage: "magnifyingglass",
                        description: "Try a different search query.",
                        actionTitle: "Clear Search"
                    ) {
                        searchText = ""
                    }
                } else {
                    walletDocumentsList
                }
            }
            .background(Theme.appBackground.ignoresSafeArea())
            .navigationTitle("Wallet")
            .searchable(text: $searchText, prompt: "Search documents")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Toggle(isOn: Binding(
                            get: { biometricLockEnabled },
                            set: { newValue in
                                biometricLockEnabled = newValue
                                isUnlocked = !newValue
                                if newValue {
                                    Task { await unlockWallet() }
                                }
                            }
                        )) {
                            Label("Lock with \(BiometricAuthService.biometryLabel)", systemImage: BiometricAuthService.biometrySymbolName)
                        }

                        if biometricLockEnabled && isUnlocked {
                            Button {
                                isUnlocked = false
                            } label: {
                                Label("Lock Wallet Now", systemImage: "lock.fill")
                            }
                        }

                        Divider()

                        Button {
                            loadFictionalDemoDocuments()
                        } label: {
                            Label("Add Fictional Sample Documents", systemImage: "sparkles")
                        }
                    } label: {
                        Image(systemName: biometricLockEnabled ? "lock.shield" : "ellipsis.circle")
                    }
                    .accessibilityLabel("Wallet privacy and options")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        prefillTitle = nil
                        prefillCategory = nil
                        prefillLinkedProcedureID = nil
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Add document")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditDocumentView(
                    prefilledTitle: prefillTitle,
                    prefilledCategory: prefillCategory,
                    prefilledLinkedProcedureID: prefillLinkedProcedureID
                )
            }
            .onAppear {
                if biometricLockEnabled {
                    isUnlocked = false
                }
                consumePendingDocumentHandoff()
            }
            .onChange(of: appState.pendingWalletDocumentTitle) { _, _ in
                consumePendingDocumentHandoff()
            }
        }
    }

    // MARK: - Wallet List

    private var walletDocumentsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                personalArchiveDisclaimer

                ForEach(DocumentCategory.allCases) { category in
                    let categoryDocs = documents(in: category)
                    if !categoryDocs.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(category.title, systemImage: category.iconName)
                                .font(.headline)
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 4)

                            ForEach(categoryDocs) { doc in
                                NavigationLink {
                                    DocumentDetailView(document: doc)
                                } label: {
                                    DocumentCardView(document: doc)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.horizontalPadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
    }

    // MARK: - Empty & Locked States

    private var emptyWalletView: some View {
        VStack(spacing: 18) {
            EmptyStateView(
                title: "Your Personal Document Archive",
                systemImage: "wallet.bifold",
                description: "Store copies of your Tax Code, Residence Permit, Enrollment Certificate, and Transport Pass with expiration reminders. This is an in-app archive, not an official digital ID.",
                actionTitle: "Add First Document"
            ) {
                prefillTitle = nil
                prefillCategory = nil
                prefillLinkedProcedureID = nil
                showingAddSheet = true
            }

            Button("Load Fictional Sample Documents") {
                loadFictionalDemoDocuments()
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Theme.brandLavender)
            .padding(.bottom, 24)
        }
    }

    private var lockedWalletView: some View {
        VStack(spacing: 16) {
            Image(systemName: BiometricAuthService.biometrySymbolName)
                .font(.system(size: 46))
                .foregroundStyle(Theme.brandLavender)

            Text("Wallet Locked")
                .font(.title2.weight(.bold))

            Text("Unlock with \(BiometricAuthService.biometryLabel) to view your saved student documents.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            if let authErrorMessage {
                Text(authErrorMessage)
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }

            Button {
                Task { await unlockWallet() }
            } label: {
                Label("Unlock Wallet", systemImage: BiometricAuthService.biometrySymbolName)
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.actionBlue)
            .clipShape(Capsule())
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var personalArchiveDisclaimer: some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle")
                .foregroundStyle(Theme.brandLavender)
            Text("Personal archive stored locally on your device. Not an official government digital identity wallet.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.appSurface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Actions

    private func unlockWallet() async {
        let result = await BiometricAuthService.authenticate(
            reason: "Unlock your personal student document archive."
        )
        await MainActor.run {
            if result.succeeded {
                isUnlocked = true
                authErrorMessage = nil
            } else {
                authErrorMessage = result.errorMessage
            }
        }
    }

    private func consumePendingDocumentHandoff() {
        guard let title = appState.pendingWalletDocumentTitle else { return }
        prefillTitle = title
        prefillCategory = appState.pendingWalletDocumentCategory ?? .personal
        prefillLinkedProcedureID = appState.pendingWalletLinkedProcedureID
        appState.pendingWalletDocumentTitle = nil
        appState.pendingWalletDocumentCategory = nil
        appState.pendingWalletLinkedProcedureID = nil

        if !biometricLockEnabled || isUnlocked {
            showingAddSheet = true
        }
    }

    private func loadFictionalDemoDocuments() {
        let existingIDs = Set(documents.map(\.id))
        let calendar = Calendar.current

        let samples: [Document] = [
            Document(
                id: "demo-doc-tax-code",
                title: "Tax Code (Codice Fiscale)",
                category: .personal,
                issueDate: calendar.date(byAdding: .day, value: -14, to: .now),
                expirationDate: nil,
                status: .active,
                notes: "Fictional demonstration entry — replace with your official Agenzia delle Entrate certificate.",
                renewalReminderEnabled: false,
                linkedProcedureID: "tax-code",
                isDemonstrationData: true
            ),
            Document(
                id: "demo-doc-enrollment",
                title: "University Enrollment Certificate",
                category: .university,
                issueDate: calendar.date(byAdding: .day, value: -20, to: .now),
                expirationDate: calendar.date(byAdding: .month, value: 9, to: .now),
                status: .active,
                notes: "Fictional demonstration enrollment certificate for student discounts and library access.",
                renewalReminderEnabled: true,
                linkedProcedureID: "university-enrollment",
                isDemonstrationData: true
            ),
            Document(
                id: "demo-doc-transport",
                title: "Naples Transport Pass",
                category: .transportation,
                issueDate: calendar.date(byAdding: .day, value: -23, to: .now),
                expirationDate: calendar.date(byAdding: .day, value: 7, to: .now),
                status: .expiringSoon,
                notes: "Fictional demonstration monthly pass expiring soon to showcase renewal reminders.",
                renewalReminderEnabled: true,
                linkedProcedureID: "transport-pass",
                isDemonstrationData: true
            )
        ]

        for sample in samples where !existingIDs.contains(sample.id) {
            modelContext.insert(sample)
            _ = DocumentReminderSync.syncReminder(
                for: sample,
                existingDeadlines: existingDeadlines,
                context: modelContext
            )
        }
        try? modelContext.save()
    }
}

#Preview {
    WalletTabView()
        .environment(AppState())
        .modelContainer(SeedDataService.makePreviewContainer())
}
