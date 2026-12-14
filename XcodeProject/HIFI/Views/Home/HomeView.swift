import SwiftUI
import SwiftData

enum HomeProcedureFilter: Equatable, Hashable {
    case all
    case inProgress
    case notStarted
    case waitingForApproval
    case completed
    case category(GuideCategory)

    var label: String {
        switch self {
        case .all: return "All"
        case .inProgress: return "In progress"
        case .notStarted: return "Not started"
        case .waitingForApproval: return "Waiting for approval"
        case .completed: return "Completed"
        case .category(let cat): return cat.title
        }
    }
}

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @Query private var profiles: [StudentProfile]
    @Query private var progressRecords: [UserProgress]
    @Query(sort: \Deadline.dueDate, order: .forward) private var deadlines: [Deadline]

    @State private var activeFilter: HomeProcedureFilter = .all
    @State private var showingSettings = false
    @State private var showingEmergencyContacts = false
    @State private var showingDeadlines = false

    private var profile: StudentProfile? {
        profiles.first
    }

    private var progressByProcedureID: [String: UserProgress] {
        Dictionary(uniqueKeysWithValues: progressRecords.map { ($0.procedureID, $0) })
    }

    private var journeyProcedures: [Procedure] {
        catalogStore.actionableProcedures.filter { procedure in
            guard let record = progressByProcedureID[procedure.id] else { return false }
            return record.isInJourney && !record.isMarkedNotApplicable
        }
    }

    private var filteredProcedures: [Procedure] {
        journeyProcedures.filter { procedure in
            let summary = ProgressCalculator.procedureProgress(
                for: procedure,
                record: progressByProcedureID[procedure.id]
            )
            switch activeFilter {
            case .all:
                return true
            case .inProgress:
                return summary.status == .inProgress
            case .notStarted:
                return summary.status == .notStarted
            case .waitingForApproval:
                return summary.status == .waitingForApproval
            case .completed:
                return summary.status == .completed
            case .category(let category):
                return procedure.category == category
            }
        }
    }

    private var overallProgress: OverallProgressSummary {
        ProgressCalculator.overallProgress(
            procedures: catalogStore.actionableProcedures,
            progressByProcedureID: progressByProcedureID
        )
    }

    private var upcomingDeadlines: [Deadline] {
        deadlines
            .filter { deadline in
                guard !deadline.isCompleted else { return false }
                if let procID = deadline.associatedProcedureID,
                   let record = progressByProcedureID[procID] {
                    return record.isInJourney && !record.isMarkedNotApplicable
                }
                return true
            }
            .sorted { lhs, rhs in
                if lhs.isOverdue != rhs.isOverdue { return lhs.isOverdue }
                if lhs.dueDate != rhs.dueDate { return lhs.dueDate < rhs.dueDate }
                return lhs.priority == .high && rhs.priority != .high
            }
    }

    var body: some View {
        @Bindable var state = appState

        NavigationStack(path: $state.homePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.sectionSpacing) {
                    greetingHeader

                    OverallProgressView(summary: overallProgress)

                    if !upcomingDeadlines.isEmpty {
                        upcomingDeadlinesSection
                    }

                    progressTrackingSection

                    emergencyContactsEntry
                }
                .padding(.horizontal, Theme.horizontalPadding)
                .padding(.top, 6)
                .padding(.bottom, 28)
            }
            .background(Theme.appBackground.ignoresSafeArea())
            .refreshable {
                await catalogStore.syncIfNeeded(force: true)
            }
            .navigationTitle(AppIdentity.workingTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingDeadlines = true
                    } label: {
                        Image(systemName: "bell")
                            .fontWeight(.medium)
                    }
                    .accessibilityLabel("Deadlines and Reminders")

                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .fontWeight(.medium)
                    }
                    .accessibilityLabel("Profile and Settings")
                }
            }
            .navigationDestination(for: String.self) { procedureID in
                if let item = catalogStore.item(withID: procedureID) {
                    if item.isActionableProcedure {
                        ProcedureDetailView(procedure: item)
                    } else {
                        ResourceDetailView(item: item)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                ProfileSettingsView()
            }
            .sheet(isPresented: $showingEmergencyContacts) {
                EmergencyContactsView()
            }
            .sheet(isPresented: $showingDeadlines) {
                DeadlinesListView()
            }
            .onAppear {
                if let profile, progressRecords.isEmpty {
                    JourneyPersonalizer.synchronizeJourney(
                        for: profile,
                        catalog: catalogStore.procedures,
                        existingProgress: progressRecords,
                        existingDeadlines: deadlines,
                        context: modelContext
                    )
                }
                WidgetSyncService.publish(
                    procedures: catalogStore.actionableProcedures,
                    progressRecords: progressRecords,
                    deadlines: deadlines
                )
            }
            .onChange(of: overallProgress) { _, _ in
                WidgetSyncService.publish(
                    procedures: catalogStore.actionableProcedures,
                    progressRecords: progressRecords,
                    deadlines: deadlines
                )
            }
            .onChange(of: deadlines.count) { _, _ in
                WidgetSyncService.publish(
                    procedures: catalogStore.actionableProcedures,
                    progressRecords: progressRecords,
                    deadlines: deadlines
                )
            }
        }
    }

    // MARK: - Greeting Header

    private var greetingHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Hello,")
                .font(.system(.largeTitle, design: .default).weight(.bold))
                .foregroundStyle(.primary)

            Text(profile?.displayName ?? "Student")
                .font(.system(.largeTitle, design: .default).weight(.bold))
                .foregroundStyle(Theme.brandLavender)
                .padding(.leading, dynamicTypeSize.isAccessibilitySize ? 0 : 36)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Hello, \(profile?.displayName ?? "Student")")
    }

    // MARK: - Upcoming Deadlines

    private var upcomingDeadlinesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Upcoming Deadlines")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Button("Manage") {
                    showingDeadlines = true
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.actionBlue)
            }

            VStack(spacing: 0) {
                let visibleDeadlines = Array(upcomingDeadlines.prefix(4))
                ForEach(Array(visibleDeadlines.enumerated()), id: \.element.id) { index, deadline in
                    Button {
                        if let procedureID = deadline.associatedProcedureID {
                            appState.openProcedure(procedureID, on: .home)
                        } else if deadline.associatedDocumentID != nil {
                            appState.selectedTab = .wallet
                        } else {
                            showingDeadlines = true
                        }
                    } label: {
                        DeadlineRowView(deadline: deadline)
                    }
                    .buttonStyle(.plain)

                    if index < visibleDeadlines.count - 1 {
                        Divider()
                            .padding(.leading, 62)
                    }
                }
            }
            .background(Theme.appSurface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
    }

    // MARK: - Your Progress Tracking

    private var progressTrackingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Your Progress Tracking")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Menu {
                    filterButton(.all)
                    Divider()
                    filterButton(.inProgress)
                    filterButton(.notStarted)
                    filterButton(.waitingForApproval)
                    filterButton(.completed)
                    Divider()
                    Menu("By category") {
                        ForEach(GuideCategory.allCases) { category in
                            filterButton(.category(category))
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(activeFilter == .all ? "Filter" : activeFilter.label)
                            .font(.subheadline.weight(.medium))
                        Image(systemName: "chevron.down")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Theme.actionBlue)
                    .padding(.vertical, 4)
                    .padding(.leading, 8)
                }
                .accessibilityLabel("Filter procedures, currently \(activeFilter.label)")
            }

            if filteredProcedures.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checklist")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text(journeyProcedures.isEmpty ? "No procedures in your journey yet" : "No matching procedures")
                        .font(.subheadline.weight(.semibold))
                    Text(
                        journeyProcedures.isEmpty
                        ? "Browse Guides to add procedures to your personalized journey."
                        : "Try switching the filter to see your other procedures."
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                    if activeFilter != .all {
                        Button("Show all") {
                            activeFilter = .all
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.actionBlue)
                    } else {
                        Button("Browse Guides") {
                            appState.selectedTab = .guides
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.actionBlue)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
                .padding(.horizontal, 16)
                .background(Theme.appSurface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(filteredProcedures.enumerated()), id: \.element.id) { index, procedure in
                        let summary = ProgressCalculator.procedureProgress(
                            for: procedure,
                            record: progressByProcedureID[procedure.id]
                        )

                        NavigationLink(value: procedure.id) {
                            ProcedureRowView(procedure: procedure, progressSummary: summary)
                        }
                        .buttonStyle(.plain)

                        if index < filteredProcedures.count - 1 {
                            Divider()
                                .padding(.leading, 68)
                        }
                    }
                }
                .background(Theme.appSurface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
            }
        }
    }

    @ViewBuilder
    private func filterButton(_ filter: HomeProcedureFilter) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.25)) {
                activeFilter = filter
            }
        } label: {
            if activeFilter == filter {
                Label(filter.label, systemImage: "checkmark")
            } else {
                Text(filter.label)
            }
        }
    }

    // MARK: - Emergency Contacts Entry Point

    private var emergencyContactsEntry: some View {
        Button {
            showingEmergencyContacts = true
        } label: {
            HStack(spacing: 14) {
                CategoryIconView(
                    symbolName: "phone.badge.waveform.fill",
                    color: .red
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Emergency Contacts")
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                    Text("Available offline · 112, 118, 113, 115")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(Theme.appSurface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens offline emergency numbers for Italy and Naples")
    }
}

#Preview {
    HomeView()
        .environment(AppState())
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
