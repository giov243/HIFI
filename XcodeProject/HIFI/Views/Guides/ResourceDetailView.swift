import SwiftUI

/// Dedicated informational screen for Resources and Opportunities so informational
/// guides are never forced into artificial checklists.
struct ResourceDetailView: View {
    let item: Procedure
    @Environment(CatalogStore.self) private var catalogStore

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 14) {
                        CategoryIconView(
                            symbolName: item.iconName,
                            color: item.category.accentColor,
                            size: 48,
                            cornerRadius: 13
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.contentKind.badgeLabel)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(item.category.accentColor)
                                .textCase(.uppercase)

                            Text(item.title)
                                .font(.title3.weight(.bold))

                            if let subtitle = item.subtitle {
                                Text(subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Text(item.shortDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            ForEach(item.infoSections) { section in
                Section(section.heading) {
                    Text(section.body)
                        .font(.subheadline)
                        .foregroundStyle(.primary)

                    ForEach(section.bulletPoints, id: \.self) { point in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(item.category.accentColor)
                                .padding(.top, 7)
                            Text(point)
                                .font(.subheadline)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            if !item.officialSources.isEmpty {
                Section("Official Sources") {
                    ForEach(item.officialSources) { source in
                        Link(destination: source.url) {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(source.title)
                                        .font(.subheadline.weight(.medium))
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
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
                }
            }

            if !item.relatedProcedureIDs.isEmpty {
                let related = item.relatedProcedureIDs.compactMap { catalogStore.item(withID: $0) }
                if !related.isEmpty {
                    Section("Related Guides") {
                        ForEach(related) { rel in
                            NavigationLink(value: rel.id) {
                                HStack(spacing: 12) {
                                    CategoryIconView(
                                        symbolName: rel.iconName,
                                        color: rel.category.accentColor,
                                        size: 32,
                                        cornerRadius: 8
                                    )
                                    Text(rel.title)
                                        .font(.subheadline.weight(.medium))
                                }
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
