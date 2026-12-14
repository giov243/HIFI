import SwiftUI
import SwiftData

/// Native sheet for creating or editing a deadline/reminder with configurable
/// local notification intervals (7 days, 3 days, 1 day, on the deadline).
struct AddEditDeadlineView: View {
    let existingDeadline: Deadline?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(CatalogStore.self) private var catalogStore

    @State private var title: String = ""
    @State private var dueDate: Date = Calendar.current.date(byAdding: .day, value: 3, to: .now) ?? .now
    @State private var priority: DeadlinePriority = .medium
    @State private var associatedProcedureID: String = ""
    @State private var notificationEnabled: Bool = true
    @State private var selectedIntervals: Set<ReminderInterval> = Set(ReminderInterval.allCases)

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Reminder Details") {
                    TextField("Title (e.g. Questura appointment)", text: $title)

                    DatePicker("Date", selection: $dueDate, displayedComponents: .date)

                    Picker("Priority", selection: $priority) {
                        ForEach(DeadlinePriority.allCases) { p in
                            Text(p.label).tag(p)
                        }
                    }

                    Picker("Related procedure", selection: $associatedProcedureID) {
                        Text("None (Personal reminder)").tag("")
                        ForEach(catalogStore.actionableProcedures) { proc in
                            Text(proc.title).tag(proc.id)
                        }
                    }
                }

                Section {
                    Toggle("Local notifications", isOn: $notificationEnabled)

                    if notificationEnabled {
                        ForEach(ReminderInterval.allCases) { interval in
                            Toggle(
                                interval.label,
                                isOn: Binding(
                                    get: { selectedIntervals.contains(interval) },
                                    set: { isOn in
                                        if isOn {
                                            selectedIntervals.insert(interval)
                                        } else {
                                            selectedIntervals.remove(interval)
                                        }
                                    }
                                )
                            )
                        }
                    }
                } header: {
                    Text("Notification Schedule")
                } footer: {
                    Text("Notifications are automatically canceled if you mark the deadline or its linked procedure as completed.")
                }
            }
            .navigationTitle(existingDeadline == nil ? "New Reminder" : "Edit Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveDeadline() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: populateInitialValues)
        }
    }

    private func populateInitialValues() {
        guard let existing = existingDeadline else { return }
        title = existing.title
        dueDate = existing.dueDate
        priority = existing.priority
        associatedProcedureID = existing.associatedProcedureID ?? ""
        notificationEnabled = existing.notificationEnabled
    }

    private func saveDeadline() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let procID = associatedProcedureID.isEmpty ? nil : associatedProcedureID
        let linkedSymbol = procID.flatMap { catalogStore.item(withID: $0)?.iconName } ?? "calendar.badge.clock"

        let targetDeadline: Deadline
        if let existing = existingDeadline {
            existing.title = trimmed
            existing.dueDate = dueDate
            existing.priority = priority
            existing.associatedProcedureID = procID
            existing.notificationEnabled = notificationEnabled
            existing.symbolName = linkedSymbol
            targetDeadline = existing
        } else {
            targetDeadline = Deadline(
                title: trimmed,
                associatedProcedureID: procID,
                dueDate: dueDate,
                priority: priority,
                isCompleted: false,
                notificationEnabled: notificationEnabled,
                symbolName: linkedSymbol,
                isUserCreated: true
            )
            modelContext.insert(targetDeadline)
        }

        try? modelContext.save()

        let intervals = Array(selectedIntervals)
        Task {
            if notificationEnabled {
                await NotificationService.shared.requestAuthorization()
            }
            await NotificationService.shared.syncNotifications(for: targetDeadline, intervals: intervals)
        }

        dismiss()
    }
}
