import SwiftUI
import SwiftData

enum GuidesContentFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case procedures = "Procedures"
    case resources = "Resources"
    case opportunities = "Opportunities"

    var id: String { rawValue }
}

struct GuidesView: View {
    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore
    @Environment(\.modelContext) private var modelContext

    @Query private var progressRecords: [UserProgress]

    @State private var searchText = ""
    @State private var contentFilter: GuidesContentFilter = .all

    private var progressByProcedureID: [String: UserProgress] {
        Dictionary(uniqueKeysWithValues: progressRecords.map { ($0.procedureID, $0) })
    }

    private func filteredItems(for category: GuideCategory) -> [Procedure] {
        catalogStore.items(in: category).filter { item in
            let matchesKind: Bool
            switch contentFilter {
            case .all: matchesKind = true
            case .procedures: matchesKind = item.contentKind == .procedure
            case .resources: matchesKind = item.contentKind == .resource
            case .opportunities: matchesKind = item.contentKind == .opportunity
            }

            guard matchesKind else { return false }

            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }

            return item.title.localizedCaseInsensitiveContains(query)
                || (item.subtitle?.localizedCaseInsensitiveContains(query) ?? false)
                || item.shortDescription.localizedCaseInsensitiveContains(query)
                || item.category.title.localizedCaseInsensitiveContains(query)
        }
    }

    private var hasAnyVisibleResults: Bool {
        GuideCategory.allCases.contains { !filteredItems(for: $0).isEmpty }
    }

    var body: some View {
        @Bindable var state = appState

        NavigationStack(path: $state.guidesPath) {
            Group {
                if !hasAnyVisibleResults {
                    EmptyStateView(
                        title: "No Matching Guides",
                        systemImage: "magnifyingglass",
                        description: "Try a different search term or reset your filter.",
                        actionTitle: "Reset Filters"
                    ) {
                        searchText = ""
                        contentFilter = .all
                    }
                } else {
                    List {
                        Section {
                            Picker("Filter guides", selection: $contentFilter) {
                                ForEach(GuidesContentFilter.allCases) { filter in
                                    Text(filter.rawValue).tag(filter)
                                }
                            }
                            .pickerStyle(.segmented)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        }

                        ForEach(GuideCategory.allCases) { category in
                            let items = filteredItems(for: category)
                            if !items.isEmpty {
                                Section {
                                    ForEach(items) { item in
                                        NavigationLink(value: item.id) {
                                            guideRow(for: item)
                                        }
                                    }
                                } header: {
                                    Label(category.title, systemImage: category.iconName)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(category.accentColor)
                                        .textCase(nil)
                                }
                            }
                        }

                        Section {
                            Text("Administrative requirements may change over time. Always verify final details with your university or Italian public authorities.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable {
                        await catalogStore.syncIfNeeded(force: true)
                    }
                }
            }
            .navigationTitle("Guides")
            .searchable(text: $searchText, prompt: "Search procedures, resources, tips")
            .navigationDestination(for: String.self) { itemID in
                if let item = catalogStore.item(withID: itemID) {
                    if item.isActionableProcedure {
                        ProcedureDetailView(procedure: item)
                    } else {
                        ResourceDetailView(item: item)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func guideRow(for item: Procedure) -> some View {
        let record = progressByProcedureID[item.id]

        HStack(spacing: 12) {
            CategoryIconView(
                symbolName: item.iconName,
                color: item.category.accentColor,
                size: 38,
                cornerRadius: 10
            )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(item.title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)

                    if item.isActionableProcedure, record?.isInJourney == true {
                        Text("Journey")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.brandLavender)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.brandLavender.opacity(0.14))
                            .clipShape(Capsule())
                    }
                }

                if item.isActionableProcedure {
                    let summary = ProgressCalculator.procedureProgress(for: item, record: record)
                    if let subtitle = item.subtitle, summary.status == .notStarted {
                        Text("\(subtitle) · \(item.steps.count) steps")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } else {
                        Text(summary.stepCountSubtitle)
                            .font(.footnote)
                            .foregroundStyle(summary.status == .waitingForApproval ? .orange : .secondary)
                            .lineLimit(1)
                    }
                } else {
                    HStack(spacing: 6) {
                        Text(item.contentKind.badgeLabel)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(Capsule())

                        if let subtitle = item.subtitle {
                            Text(subtitle)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
            }

            Spacer(minLength: 6)

            if item.isActionableProcedure {
                let summary = ProgressCalculator.procedureProgress(for: item, record: record)
                CircularProgressView(
                    progress: summary.fraction,
                    percentage: summary.percentage,
                    status: summary.status,
                    accentColor: item.category.accentColor,
                    size: 34,
                    lineWidth: 2.8
                )
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    GuidesView()
        .environment(AppState())
        .environment(CatalogStore())
        .modelContainer(SeedDataService.makePreviewContainer())
}
