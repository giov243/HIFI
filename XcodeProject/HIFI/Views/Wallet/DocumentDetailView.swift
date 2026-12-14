import SwiftUI
import SwiftData
import UIKit

/// Detailed document view with attachment preview, sharing, editing, related procedure navigation, and deletion.
struct DocumentDetailView: View {
    let document: Document

    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var existingDeadlines: [Deadline]

    @State private var showingEditSheet = false
    @State private var showingDeleteConfirm = false

    private var attachmentURL: URL? {
        DocumentAttachmentStore.fileURL(for: document.attachmentRelativePath)
    }

    private var linkedProcedure: Procedure? {
        guard let id = document.linkedProcedureID else { return nil }
        return catalogStore.item(withID: id)
    }

    var body: some View {
        List {
            Section {
                DocumentCardView(document: document)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section("Document Information") {
                LabeledContent("Category", value: document.category.title)
                LabeledContent(
                    "Status",
                    value: DocumentReminderSync.recommendedStatus(
                        currentStatus: document.status,
                        expirationDate: document.expirationDate
                    ).label
                )

                if let issueDate = document.issueDate {
                    LabeledContent("Issue date", value: DateFormatters.shortDate.string(from: issueDate))
                }
                if let expirationDate = document.expirationDate {
                    LabeledContent("Expiration date", value: DateFormatters.shortDate.string(from: expirationDate))
                    LabeledContent("Renewal reminder", value: document.renewalReminderEnabled ? "Enabled" : "Off")
                }
            }

            if let url = attachmentURL {
                Section("Stored Attachment") {
                    if let uiImage = UIImage(contentsOfFile: url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                        Label(url.lastPathComponent, systemImage: "doc.fill")
                            .font(.subheadline)
                    }

                    ShareLink(item: url) {
                        Label("Share Attachment", systemImage: "square.and.arrow.up")
                    }
                }
            }

            if !document.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Section("Notes") {
                    Text(document.notes)
                        .font(.subheadline)
                }
            }

            if let linkedProcedure {
                Section("Related Guide") {
                    Button {
                        appState.openProcedure(linkedProcedure.id, on: .guides)
                    } label: {
                        HStack(spacing: 12) {
                            CategoryIconView(
                                symbolName: linkedProcedure.iconName,
                                color: linkedProcedure.category.accentColor,
                                size: 34,
                                cornerRadius: 9
                            )
                            Text(linkedProcedure.title)
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    showingDeleteConfirm = true
                } label: {
                    Label("Delete Document", systemImage: "trash")
                }
            } footer: {
                Text("This personal archive is for your own organization and is not an official government digital identity wallet.")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddEditDocumentView(existingDocument: document)
        }
        .confirmationDialog(
            "Delete this document?",
            isPresented: $showingDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Document", role: .destructive) {
                DocumentAttachmentStore.deleteAttachment(at: document.attachmentRelativePath)
                DocumentReminderSync.removeReminder(
                    for: document,
                    existingDeadlines: existingDeadlines,
                    context: modelContext
                )
                modelContext.delete(document)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The document record, local attachment, and any renewal reminder will be removed.")
        }
    }
}
