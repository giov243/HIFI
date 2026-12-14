import SwiftUI
import SwiftData
import UniformTypeIdentifiers

/// Native sheet for adding or editing a personal Wallet document, attaching a local file
/// or scan, and linking expiration dates to Deadlines & local notifications.
struct AddEditDocumentView: View {
    let existingDocument: Document?
    let prefilledTitle: String?
    let prefilledCategory: DocumentCategory?
    let prefilledLinkedProcedureID: String?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var existingDeadlines: [Deadline]

    @State private var title: String = ""
    @State private var category: DocumentCategory = .personal
    @State private var status: DocumentStatus = .active
    @State private var hasIssueDate: Bool = false
    @State private var issueDate: Date = .now
    @State private var hasExpirationDate: Bool = false
    @State private var expirationDate: Date = Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now
    @State private var renewalReminderEnabled: Bool = true
    @State private var notes: String = ""
    @State private var attachmentRelativePath: String?
    @State private var linkedProcedureID: String?

    @State private var showingFileImporter = false
    @State private var showingScanner = false
    @State private var errorMessage: String?

    private let draftID: String

    init(
        existingDocument: Document? = nil,
        prefilledTitle: String? = nil,
        prefilledCategory: DocumentCategory? = nil,
        prefilledLinkedProcedureID: String? = nil
    ) {
        self.existingDocument = existingDocument
        self.prefilledTitle = prefilledTitle
        self.prefilledCategory = prefilledCategory
        self.prefilledLinkedProcedureID = prefilledLinkedProcedureID
        self.draftID = existingDocument?.id ?? UUID().uuidString
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Document Details") {
                    TextField("Document title (e.g. Tax Code)", text: $title)

                    Picker("Category", selection: $category) {
                        ForEach(DocumentCategory.allCases) { cat in
                            Label(cat.title, systemImage: cat.iconName).tag(cat)
                        }
                    }

                    Picker("Status", selection: $status) {
                        ForEach(DocumentStatus.allCases) { st in
                            Text(st.label).tag(st)
                        }
                    }
                }

                Section {
                    Toggle("Issue date", isOn: $hasIssueDate)
                    if hasIssueDate {
                        DatePicker("Issued on", selection: $issueDate, displayedComponents: .date)
                    }

                    Toggle("Expiration date", isOn: $hasExpirationDate)
                    if hasExpirationDate {
                        DatePicker("Expires on", selection: $expirationDate, displayedComponents: .date)
                        Toggle("Create renewal reminder", isOn: $renewalReminderEnabled)
                    }
                } header: {
                    Text("Dates & Renewal")
                } footer: {
                    Text("Enabling a renewal reminder creates an upcoming deadline on Home and schedules local notifications.")
                }

                Section {
                    if let path = attachmentRelativePath {
                        HStack {
                            Label(path, systemImage: "paperclip")
                                .font(.footnote)
                                .lineLimit(1)
                            Spacer()
                            Button("Remove", role: .destructive) {
                                DocumentAttachmentStore.deleteAttachment(at: path)
                                attachmentRelativePath = nil
                            }
                            .font(.footnote)
                        }
                    }

                    Button {
                        showingFileImporter = true
                    } label: {
                        Label("Import PDF or Image", systemImage: "doc.badge.plus")
                    }

                    if DocumentScannerView.isSupported {
                        Button {
                            showingScanner = true
                        } label: {
                            Label("Scan Document with Camera", systemImage: "doc.viewfinder")
                        }
                    } else {
                        Label("Camera scanning requires a physical iPhone or iPad", systemImage: "doc.viewfinder")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Local Attachment")
                } footer: {
                    Text("Attachments are stored locally on your device using iOS file protection.")
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 72)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(existingDocument == nil ? "Add Document" : "Edit Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveDocument() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .fileImporter(
                isPresented: $showingFileImporter,
                allowedContentTypes: [.pdf, .image],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    do {
                        if let old = attachmentRelativePath {
                            DocumentAttachmentStore.deleteAttachment(at: old)
                        }
                        attachmentRelativePath = try DocumentAttachmentStore.importFile(from: url, documentID: draftID)
                        errorMessage = nil
                    } catch {
                        errorMessage = "Could not import file: \(error.localizedDescription)"
                    }
                case .failure(let error):
                    errorMessage = "Import failed: \(error.localizedDescription)"
                }
            }
            .fullScreenCover(isPresented: $showingScanner) {
                DocumentScannerView(
                    onScanComplete: { image in
                        showingScanner = false
                        do {
                            if let old = attachmentRelativePath {
                                DocumentAttachmentStore.deleteAttachment(at: old)
                            }
                            attachmentRelativePath = try DocumentAttachmentStore.saveScannedImage(image, documentID: draftID)
                            errorMessage = nil
                        } catch {
                            errorMessage = "Could not save scan: \(error.localizedDescription)"
                        }
                    },
                    onCancel: {
                        showingScanner = false
                    }
                )
                .ignoresSafeArea()
            }
            .onAppear(perform: populateInitialValues)
        }
    }

    private func populateInitialValues() {
        if let doc = existingDocument {
            title = doc.title
            category = doc.category
            status = doc.status
            if let issue = doc.issueDate {
                hasIssueDate = true
                issueDate = issue
            }
            if let expiry = doc.expirationDate {
                hasExpirationDate = true
                expirationDate = expiry
            }
            renewalReminderEnabled = doc.renewalReminderEnabled
            notes = doc.notes
            attachmentRelativePath = doc.attachmentRelativePath
            linkedProcedureID = doc.linkedProcedureID
        } else {
            if let prefilledTitle { title = prefilledTitle }
            if let prefilledCategory { category = prefilledCategory }
            linkedProcedureID = prefilledLinkedProcedureID
        }
    }

    private func saveDocument() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        let targetIssueDate = hasIssueDate ? issueDate : nil
        let targetExpiryDate = hasExpirationDate ? expirationDate : nil
        let computedStatus = DocumentReminderSync.recommendedStatus(
            currentStatus: status,
            expirationDate: targetExpiryDate
        )

        let savedDoc: Document
        if let doc = existingDocument {
            doc.title = trimmedTitle
            doc.category = category
            doc.status = computedStatus
            doc.issueDate = targetIssueDate
            doc.expirationDate = targetExpiryDate
            doc.renewalReminderEnabled = hasExpirationDate && renewalReminderEnabled
            doc.notes = notes
            doc.attachmentRelativePath = attachmentRelativePath
            doc.linkedProcedureID = linkedProcedureID
            doc.isDemonstrationData = false
            savedDoc = doc
        } else {
            savedDoc = Document(
                id: draftID,
                title: trimmedTitle,
                category: category,
                issueDate: targetIssueDate,
                expirationDate: targetExpiryDate,
                status: computedStatus,
                notes: notes,
                attachmentRelativePath: attachmentRelativePath,
                renewalReminderEnabled: hasExpirationDate && renewalReminderEnabled,
                linkedProcedureID: linkedProcedureID,
                isDemonstrationData: false
            )
            modelContext.insert(savedDoc)
        }

        try? modelContext.save()

        let syncedDeadline = DocumentReminderSync.syncReminder(
            for: savedDoc,
            existingDeadlines: existingDeadlines,
            context: modelContext
        )

        if let syncedDeadline {
            Task {
                await NotificationService.shared.requestAuthorization()
                await NotificationService.shared.syncNotifications(for: syncedDeadline)
            }
        }

        dismiss()
    }
}
