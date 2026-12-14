import SwiftUI
import SwiftData

/// Full reminder & deadline management screen accessible from Home and Settings.
/// Supports creating custom deadlines, editing dates, marking done/undone, and managing notifications.
struct DeadlinesListView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Deadline.dueDate, order: .forward) private var allDeadlines: [Deadline]

    @State private var showingAddSheet = false
    @State private var editingDeadline: Deadline?
    @State private var calendarAlertMessage: String?
    @State private var notificationService = NotificationService.shared

    private var upcomingDeadlines: [Deadline] {
        allDeadlines.filter { !$0.isCompleted }
    }

    private var completedDeadlines: [Deadline] {
        allDeadlines.filter(\.isCompleted)
    }

    var body: some View {
        NavigationStack {
            List {
                // Contextual notification permission banner
                if notificationService.authorizationStatus == .notDetermined {
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Stay ahead of Italian deadlines", systemImage: "bell.badge.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.brandLavender)

                            Text("Enable local notifications to receive timely reminders 7 days, 3 days, and 1 day before administrative appointments, scholarships, and document renewals.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            Button("Enable Notifications") {
                                Task {
                                    let granted = await NotificationService.shared.requestAuthorization()
                                    if granted {
                                        await NotificationService.shared.syncAllDeadlines(allDeadlines)
                                    }
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.actionBlue)
                            .controlSize(.small)
                        }
                        .padding(.vertical, 4)
                    }
                } else if notificationService.authorizationStatus == .denied {
                    Section {
                        Label {
                            Text("Notifications are disabled in iOS Settings. Deadlines will still appear in-app on your Home screen.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } icon: {
                            Image(systemName: "bell.slash")
                                .foregroundStyle(.orange)
                        }
                    }
                }

                // Upcoming
                Section("Upcoming") {
                    if upcomingDeadlines.isEmpty {
                        Text("No upcoming deadlines. Tap + to add an appointment, visa date, or renewal reminder.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(upcomingDeadlines) { deadline in
                            deadlineManagementRow(deadline)
                        }
                        .onDelete { offsets in
                            deleteDeadlines(at: offsets, from: upcomingDeadlines)
                        }
                    }
                }

                // Completed
                if !completedDeadlines.isEmpty {
                    Section("Completed") {
                        ForEach(completedDeadlines) { deadline in
                            deadlineManagementRow(deadline)
                        }
                        .onDelete { offsets in
                            deleteDeadlines(at: offsets, from: completedDeadlines)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Deadlines & Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Add reminder")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditDeadlineView(existingDeadline: nil)
            }
            .sheet(item: $editingDeadline) { deadline in
                AddEditDeadlineView(existingDeadline: deadline)
            }
            .alert(
                "Calendar",
                isPresented: Binding(
                    get: { calendarAlertMessage != nil },
                    set: { if !$0 { calendarAlertMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) { calendarAlertMessage = nil }
            } message: {
                Text(calendarAlertMessage ?? "")
            }
            .task {
                await NotificationService.shared.refreshAuthorizationStatus()
            }
        }
    }

    @ViewBuilder
    private func deadlineManagementRow(_ deadline: Deadline) -> some View {
        HStack(spacing: 12) {
            Button {
                toggleCompletion(for: deadline)
            } label: {
                Image(systemName: deadline.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(deadline.isCompleted ? .green : (deadline.isOverdue ? .red : Theme.actionBlue))
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(deadline.isCompleted ? "Mark reminder incomplete" : "Mark reminder completed")

            Button {
                editingDeadline = deadline
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(deadline.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(deadline.isCompleted ? .secondary : .primary)
                        .strikethrough(deadline.isCompleted)

                    HStack(spacing: 8) {
                        Text(DateFormatters.deadlineRelativeText(for: deadline.dueDate))
                            .foregroundStyle(deadline.isCompleted ? Color.secondary : (deadline.isOverdue ? Color.red : (deadline.isUrgent ? Color.orange : Color.secondary)))

                        Text("·")
                            .foregroundStyle(.tertiary)

                        Text(DateFormatters.shortDate.string(from: deadline.dueDate))
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if deadline.notificationEnabled && !deadline.isCompleted {
                Image(systemName: "bell.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.brandLavender)
                    .accessibilityLabel("Notifications active")
            }

            if let procedureID = deadline.associatedProcedureID {
                Button {
                    dismiss()
                    appState.openProcedure(procedureID, on: .home)
                } label: {
                    Image(systemName: "arrow.forward.circle")
                        .foregroundStyle(Theme.actionBlue)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open linked procedure")
            }
        }
        .padding(.vertical, 2)
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                Task {
                    let result = await CalendarExportService.addDeadlineToCalendar(
                        title: deadline.title,
                        dueDate: deadline.dueDate
                    )
                    await MainActor.run {
                        calendarAlertMessage = result.message
                    }
                }
            } label: {
                Label("Calendar", systemImage: "calendar.badge.plus")
            }
            .tint(Theme.brandLavender)
        }
        .contextMenu {
            Button {
                Task {
                    let result = await CalendarExportService.addDeadlineToCalendar(
                        title: deadline.title,
                        dueDate: deadline.dueDate
                    )
                    await MainActor.run {
                        calendarAlertMessage = result.message
                    }
                }
            } label: {
                Label("Add to iOS Calendar", systemImage: "calendar.badge.plus")
            }
        }
    }

    private func toggleCompletion(for deadline: Deadline) {
        deadline.isCompleted.toggle()
        try? modelContext.save()
        Task {
            await NotificationService.shared.syncNotifications(for: deadline)
        }
    }

    private func deleteDeadlines(at offsets: IndexSet, from list: [Deadline]) {
        for index in offsets {
            let deadline = list[index]
            NotificationService.shared.cancelNotifications(forDeadlineID: deadline.id)
            modelContext.delete(deadline)
        }
        try? modelContext.save()
    }
}
