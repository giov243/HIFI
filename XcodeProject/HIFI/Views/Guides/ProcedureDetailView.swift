import SwiftUI
import SwiftData

/// Reusable interactive detail screen rendered dynamically for any Procedure.
/// All completion state reads from and writes directly to the single SwiftData source of truth.
struct ProcedureDetailView: View {
    let procedure: Procedure

    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.modelContext) private var modelContext

    @Query private var progressRecords: [UserProgress]
    @Query private var allDeadlines: [Deadline]

    @State private var selectedStep: ProcedureStep?
    @State private var hapticTrigger = 0

    private var progressByProcedureID: [String: UserProgress] {
        Dictionary(uniqueKeysWithValues: progressRecords.map { ($0.procedureID, $0) })
    }

    private var record: UserProgress? {
        progressByProcedureID[procedure.id]
    }

    private var summary: ProcedureProgressSummary {
        ProgressCalculator.procedureProgress(for: procedure, record: record)
    }

    private var procedureDeadline: Deadline? {
        allDeadlines.first { $0.associatedProcedureID == procedure.id && !$0.isCompleted }
    }

    private var prerequisiteProcedures: [Procedure] {
        procedure.prerequisiteProcedureIDs.compactMap { catalogStore.item(withID: $0) }
    }

    private var relatedProcedures: [Procedure] {
        procedure.relatedProcedureIDs.compactMap { catalogStore.item(withID: $0) }
    }

    var body: some View {
        List {
            // MARK: Header Overview
            Section {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top, spacing: 14) {
                        CategoryIconView(
                            symbolName: procedure.iconName,
                            color: procedure.category.accentColor,
                            size: 48,
                            cornerRadius: 13
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(procedure.title)
                                .font(.title3.weight(.bold))

                            if let subtitle = procedure.subtitle {
                                Text(subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Text(procedure.shortDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    // Metadata chips
                    VStack(alignment: .leading, spacing: 6) {
                        Label(procedure.applicability.descriptionText, systemImage: "person.badge.shield.checkmark")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        if let estimated = procedure.estimatedCompletionTime {
                            Label("Estimated time: \(estimated)", systemImage: "clock")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if let deadline = procedureDeadline {
                            Label(
                                "\(deadline.title): \(DateFormatters.deadlineRelativeText(for: deadline.dueDate))",
                                systemImage: "calendar.badge.clock"
                            )
                            .font(.caption.weight(.medium))
                            .foregroundStyle(deadline.isOverdue ? .red : (deadline.isUrgent ? .orange : Theme.brandLavender))
                        }
                    }

                    // Dynamic progress bar
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(summary.status.label)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(statusColor)
                            Spacer()
                            Text("\(summary.percentage)% · \(summary.completedSteps) of \(summary.totalSteps) steps")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        }

                        ProgressView(value: summary.fraction)
                            .tint(statusColor)
                            .animation(.snappy(duration: 0.3), value: summary.fraction)
                    }
                    .padding(.top, 2)

                    // Journey membership action
                    journeyActionButton
                }
                .padding(.vertical, 4)
            }

            // MARK: Post-Completion Wallet Prompt
            if summary.status == .completed,
               let docTitle = procedure.producesDocumentTitle,
               let docCategory = procedure.producesDocumentCategory {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "wallet.bifold.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.actionBlue)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Save to your Wallet")
                                .font(.subheadline.weight(.semibold))
                            Text("Keep your \(docTitle) handy and track renewal dates.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button("Add") {
                            appState.openWalletToAddDocument(
                                title: docTitle,
                                category: docCategory,
                                linkedProcedureID: procedure.id
                            )
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .tint(Theme.actionBlue)
                    }
                    .padding(.vertical, 4)
                }
            }

            // MARK: Prerequisites (Non-blocking)
            if !prerequisiteProcedures.isEmpty {
                Section {
                    ForEach(prerequisiteProcedures) { prereq in
                        let prereqRecord = progressByProcedureID[prereq.id]
                        let prereqSummary = ProgressCalculator.procedureProgress(for: prereq, record: prereqRecord)
                        let isFulfilled = prereqSummary.status == .completed

                        VStack(alignment: .leading, spacing: 8) {
                            NavigationLink(value: prereq.id) {
                                HStack(spacing: 10) {
                                    Image(systemName: isFulfilled ? "checkmark.circle.fill" : "exclamationmark.circle")
                                        .foregroundStyle(isFulfilled ? .green : .orange)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(prereq.title)
                                            .font(.subheadline.weight(.medium))
                                        Text(isFulfilled ? "Requirement met" : "Recommended before completing this procedure")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }

                            if !isFulfilled {
                                Button {
                                    markFulfilledExternally(for: prereq)
                                } label: {
                                    Label("I already have this outside the app", systemImage: "checkmark.seal")
                                        .font(.caption.weight(.medium))
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                } header: {
                    Text("Prerequisites")
                } footer: {
                    Text("You can still read and check off steps below at any time.")
                }
            }

            // MARK: Interactive Checklist (Reminders-inspired)
            Section {
                ForEach(procedure.steps.sorted(by: { $0.order < $1.order })) { step in
                    checklistRow(for: step)
                }
            } header: {
                Text("Checklist")
            } footer: {
                Text("Tap a circle to mark a step done or undo it. Tap any step for instructions and required documents.")
            }

            // MARK: Administrative Status Controls
            Section {
                Toggle(
                    "Waiting for approval",
                    isOn: Binding(
                        get: { record?.isWaitingForApproval ?? false },
                        set: { newValue in
                            let activeRecord = ensureProgressRecord(addToJourney: true)
                            activeRecord.isWaitingForApproval = newValue
                            if newValue {
                                activeRecord.isMarkedNotApplicable = false
                            }
                            activeRecord.updatedAt = .now
                            try? modelContext.save()
                        }
                    )
                )
                .disabled(summary.status == .completed || summary.status == .notApplicable)

                Toggle(
                    "Already completed outside the app",
                    isOn: Binding(
                        get: { record?.fulfilledExternally ?? false },
                        set: { newValue in
                            let activeRecord = ensureProgressRecord(addToJourney: true)
                            activeRecord.fulfilledExternally = newValue
                            if newValue {
                                activeRecord.isWaitingForApproval = false
                                activeRecord.isMarkedNotApplicable = false
                            }
                            activeRecord.updatedAt = .now
                            JourneyPersonalizer.syncDeadlines(
                                for: procedure,
                                record: activeRecord,
                                allDeadlines: allDeadlines,
                                context: modelContext
                            )
                        }
                    )
                )

                Toggle(
                    "Not applicable to me",
                    isOn: Binding(
                        get: { record?.isMarkedNotApplicable ?? false },
                        set: { newValue in
                            let activeRecord = ensureProgressRecord(addToJourney: false)
                            activeRecord.isMarkedNotApplicable = newValue
                            if newValue {
                                activeRecord.isWaitingForApproval = false
                                activeRecord.fulfilledExternally = false
                            }
                            activeRecord.updatedAt = .now
                            JourneyPersonalizer.syncDeadlines(
                                for: procedure,
                                record: activeRecord,
                                allDeadlines: allDeadlines,
                                context: modelContext
                            )
                        }
                    )
                )
            } header: {
                Text("Procedure Status")
            } footer: {
                Text("Use \"Waiting for approval\" after submitting documents while awaiting an official decision—submission is tracked separately from final completion.")
            }

            // MARK: Cross-Section Actions (Map & Community)
            Section("Locations & Community") {
                if let placeID = procedure.relevantPlaceIDs.first {
                    Button {
                        appState.openMap(for: placeID, category: mapCategoryForProcedure)
                    } label: {
                        Label("Show relevant location on Map", systemImage: "map")
                    }
                }

                Button {
                    appState.openCommunity(for: procedure.id)
                } label: {
                    Label("Ask the community about this procedure", systemImage: "person.2")
                }
            }

            // MARK: Official Sources
            if !procedure.officialSources.isEmpty {
                Section {
                    ForEach(procedure.officialSources) { source in
                        Link(destination: source.url) {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(source.title)
                                        .font(.subheadline.weight(.medium))
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                                if let note = source.note {
                                    Text(note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Official Sources")
                } footer: {
                    Text("Verify current fees, forms, and office hours on the official portal.")
                }
            }

            // MARK: Related Guides
            if !relatedProcedures.isEmpty {
                Section("Related Guides") {
                    ForEach(relatedProcedures) { related in
                        NavigationLink(value: related.id) {
                            HStack(spacing: 12) {
                                CategoryIconView(
                                    symbolName: related.iconName,
                                    color: related.category.accentColor,
                                    size: 32,
                                    cornerRadius: 8
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(related.title)
                                        .font(.subheadline.weight(.medium))
                                    Text(related.category.title)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(procedure.title)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: hapticTrigger)
        .sheet(item: $selectedStep) { step in
            StepDetailView(
                procedure: procedure,
                step: step,
                isCompleted: isStepCompleted(step.id),
                onToggleCompletion: {
                    toggleStep(step)
                },
                onShowOnMap: { placeID in
                    selectedStep = nil
                    appState.openMap(for: placeID, category: mapCategoryForProcedure)
                }
            )
        }
    }

    // MARK: - Subviews

    private var statusColor: Color {
        switch summary.status {
        case .completed: return .green
        case .waitingForApproval: return .orange
        case .notApplicable: return .secondary
        case .inProgress, .notStarted: return procedure.category.accentColor
        }
    }

    private var mapCategoryForProcedure: PlaceCategory {
        switch procedure.category {
        case .legalDocuments: return .publicOffices
        case .university: return .universities
        case .transportation: return .transportation
        case .everydayLife: return .accommodation
        }
    }

    @ViewBuilder
    private var journeyActionButton: some View {
        let isInJourney = record?.isInJourney ?? false

        Button {
            let activeRecord = ensureProgressRecord(addToJourney: !isInJourney)
            activeRecord.isInJourney = !isInJourney
            if activeRecord.isInJourney {
                activeRecord.isMarkedNotApplicable = false
            }
            activeRecord.updatedAt = .now
            try? modelContext.save()
            hapticTrigger += 1
        } label: {
            Label(
                isInJourney ? "In your journey" : "Add to my journey",
                systemImage: isInJourney ? "checkmark.circle.fill" : "plus.circle.fill"
            )
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(isInJourney ? Theme.brandLavender : Theme.actionBlue)
        .controlSize(.regular)
    }

    @ViewBuilder
    private func checklistRow(for step: ProcedureStep) -> some View {
        let completed = isStepCompleted(step.id)

        HStack(alignment: .top, spacing: 12) {
            Button {
                toggleStep(step)
            } label: {
                Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(completed ? .green : procedure.category.accentColor)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(completed ? "Mark step \(step.order) incomplete" : "Mark step \(step.order) complete")

            Button {
                selectedStep = step
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(step.order). \(step.title)")
                        .font(.body.weight(.medium))
                        .foregroundStyle(completed ? .secondary : .primary)
                        .strikethrough(completed, color: .secondary)
                        .multilineTextAlignment(.leading)

                    Text(step.description)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 10) {
                        if let duration = step.estimatedDuration {
                            Label(duration, systemImage: "clock")
                        }
                        if !step.requiredDocuments.isEmpty {
                            Label("\(step.requiredDocuments.count) docs", systemImage: "doc")
                        }
                        if let deadlineHint = step.deadlineHint {
                            Label(deadlineHint, systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.orange)
                        }
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Image(systemName: "info.circle")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
                .padding(.top, 6)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
        .animation(.snappy(duration: 0.25), value: completed)
    }

    // MARK: - Persistence Mutations

    private func isStepCompleted(_ stepID: String) -> Bool {
        if record?.fulfilledExternally == true { return true }
        return record?.isStepCompleted(stepID) ?? false
    }

    private func ensureProgressRecord(addToJourney: Bool) -> UserProgress {
        if let existing = record {
            if addToJourney {
                existing.isInJourney = true
            }
            return existing
        }

        let created = UserProgress(
            procedureID: procedure.id,
            completedStepIDs: [],
            isInJourney: addToJourney
        )
        modelContext.insert(created)
        return created
    }

    private func toggleStep(_ step: ProcedureStep) {
        let activeRecord = ensureProgressRecord(addToJourney: true)
        if activeRecord.fulfilledExternally {
            // Convert external fulfillment into explicit per-step tracking when the user unticks a step
            activeRecord.fulfilledExternally = false
            activeRecord.completedStepIDs = procedure.steps.map(\.id).filter { $0 != step.id }
        } else {
            activeRecord.toggleStep(step.id, totalSteps: procedure.steps.count)
        }
        activeRecord.isMarkedNotApplicable = false
        JourneyPersonalizer.syncDeadlines(
            for: procedure,
            record: activeRecord,
            allDeadlines: allDeadlines,
            context: modelContext
        )
        hapticTrigger += 1
    }

    private func markFulfilledExternally(for prereq: Procedure) {
        if let existing = progressByProcedureID[prereq.id] {
            existing.fulfilledExternally = true
            existing.isMarkedNotApplicable = false
            existing.updatedAt = .now
            JourneyPersonalizer.syncDeadlines(
                for: prereq,
                record: existing,
                allDeadlines: allDeadlines,
                context: modelContext
            )
        } else {
            let newRecord = UserProgress(
                procedureID: prereq.id,
                completedStepIDs: [],
                isInJourney: false,
                fulfilledExternally: true
            )
            modelContext.insert(newRecord)
            try? modelContext.save()
        }
        hapticTrigger += 1
    }
}

#Preview {
    NavigationStack {
        ProcedureDetailView(procedure: GuideCatalog.item(withID: "tax-code")!)
    }
    .environment(AppState())
    .environment(CatalogStore())
    .modelContainer(SeedDataService.makePreviewContainer())
}
