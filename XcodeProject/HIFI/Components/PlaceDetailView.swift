import SwiftUI
import MapKit

/// Expandable native bottom sheet showing place details, related procedure link,
/// favorite toggle, and Apple Maps / Directions actions.
struct PlaceDetailView: View {
    let place: Place
    let isFavorite: Bool
    let onToggleFavorite: () -> Void
    let onOpenRelatedProcedure: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(CatalogStore.self) private var catalogStore

    private var relatedProcedure: Procedure? {
        guard let id = place.relatedProcedureID else { return nil }
        return catalogStore.item(withID: id)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top, spacing: 12) {
                            CategoryIconView(
                                symbolName: place.category.iconName,
                                color: place.category.color,
                                size: 46,
                                cornerRadius: 12
                            )

                            VStack(alignment: .leading, spacing: 4) {
                                Text(place.category.title)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(place.category.color)
                                    .textCase(.uppercase)

                                Text(place.name)
                                    .font(.title3.weight(.bold))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }

                        Text(place.shortDescription)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 10) {
                            Button {
                                openInAppleMaps(directions: true)
                            } label: {
                                Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.actionBlue)

                            Button {
                                openInAppleMaps(directions: false)
                            } label: {
                                Label("Apple Maps", systemImage: "map")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 4)
                }

                Section("Location Details") {
                    LabeledContent {
                        Text(place.address)
                            .multilineTextAlignment(.trailing)
                    } label: {
                        Label("Area", systemImage: "mappin.and.ellipse")
                    }

                    LabeledContent {
                        Text(place.openingHours ?? "Verify on official portal")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                    } label: {
                        Label("Hours", systemImage: "clock")
                    }

                    Button {
                        onToggleFavorite()
                    } label: {
                        Label(
                            isFavorite ? "Saved in Favorites" : "Save to Favorites",
                            systemImage: isFavorite ? "star.fill" : "star"
                        )
                        .foregroundStyle(isFavorite ? .orange : Theme.actionBlue)
                    }
                }

                if let relatedProcedure {
                    Section("Related Guide") {
                        Button {
                            dismiss()
                            onOpenRelatedProcedure(relatedProcedure.id)
                        } label: {
                            HStack(spacing: 12) {
                                CategoryIconView(
                                    symbolName: relatedProcedure.iconName,
                                    color: relatedProcedure.category.accentColor,
                                    size: 36,
                                    cornerRadius: 10
                                )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(relatedProcedure.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text("Open guide & checklist")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }

                if place.isDemonstrationData {
                    Section {
                        Text("Curated local reference point stored offline on your device. Confirm exact counter addresses and opening hours before visiting.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Place Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func openInAppleMaps(directions: Bool) {
        let placemark = MKPlacemark(coordinate: place.coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = place.name

        if directions {
            mapItem.openInMaps(launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeTransit
            ])
        } else {
            mapItem.openInMaps(launchOptions: [
                MKLaunchOptionsMapCenterKey: NSValue(mkCoordinate: place.coordinate),
                MKLaunchOptionsMapSpanKey: NSValue(mkCoordinateSpan: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015))
            ])
        }
    }
}
