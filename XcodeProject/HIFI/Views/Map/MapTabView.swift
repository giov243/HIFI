import SwiftUI
import MapKit

/// Dedicated Naples exploration Map tab inspired by Apple Maps.
/// Features category filters, locally stored POIs, offline list fallback,
/// on-demand location permission, favorites, and seamless Guides-to-Map handoff.
struct MapTabView: View {
    @Environment(AppState.self) private var appState
    @Environment(CatalogStore.self) private var catalogStore

    @State private var cameraPosition: MapCameraPosition = .region(NaplesPlacesCatalog.defaultRegion)
    @State private var selectedCategory: PlaceCategory = .all
    @State private var searchText: String = ""
    @State private var favoritesOnly: Bool = false
    @State private var selectedPlace: Place?
    @State private var showingPlacesSheet: Bool = false
    @State private var showOfflineListMode: Bool = false

    @State private var locationService = LocationService()
    @State private var networkMonitor = NetworkMonitor()

    @AppStorage("favoritePlaceIDs") private var favoritePlaceIDsRaw: String = ""

    private var favoriteIDs: Set<String> {
        Set(favoritePlaceIDsRaw.split(separator: ",").map(String.init))
    }

    private var filteredPlaces: [Place] {
        catalogStore.filteredPlaces(
            category: selectedCategory,
            query: searchText,
            favoriteIDs: favoriteIDs,
            favoritesOnly: favoritesOnly
        )
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                if showOfflineListMode {
                    offlinePlacesListView
                } else {
                    interactiveMapView
                }

                // Floating top search & category filters over Map (hidden when in full list mode since list has its own header)
                if !showOfflineListMode {
                    VStack(spacing: 8) {
                        floatingSearchBar
                        MapFilterView(selectedCategory: $selectedCategory)

                        if !networkMonitor.isConnected {
                            offlineNoticeBanner
                        }

                        if let deniedMsg = locationService.permissionDeniedMessage {
                            locationNoticeBanner(deniedMsg)
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle(showOfflineListMode ? "Saved Places" : "Naples Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.snappy(duration: 0.25)) {
                            favoritesOnly.toggle()
                        }
                    } label: {
                        Image(systemName: favoritesOnly ? "star.fill" : "star")
                            .foregroundStyle(favoritesOnly ? .orange : Theme.actionBlue)
                    }
                    .accessibilityLabel(favoritesOnly ? "Show all places" : "Show favorite places only")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.snappy(duration: 0.25)) {
                            showOfflineListMode.toggle()
                        }
                    } label: {
                        Label(
                            showOfflineListMode ? "Map" : "List",
                            systemImage: showOfflineListMode ? "map" : "list.bullet"
                        )
                    }
                    .accessibilityLabel(showOfflineListMode ? "Switch to map view" : "Switch to offline places list")
                }
            }
            .sheet(item: $selectedPlace) { place in
                PlaceDetailView(
                    place: place,
                    isFavorite: favoriteIDs.contains(place.id),
                    onToggleFavorite: { toggleFavorite(place.id) },
                    onOpenRelatedProcedure: { procedureID in
                        appState.openProcedure(procedureID, on: .guides)
                    }
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showingPlacesSheet) {
                placesResultsSheet
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .onAppear {
                handlePendingMapNavigation()
            }
            .onChange(of: appState.pendingMapPlaceID) { _, _ in
                handlePendingMapNavigation()
            }
            .onChange(of: locationService.userCoordinate?.latitude) { _, _ in
                if let coord = locationService.userCoordinate {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        cameraPosition = .region(
                            MKCoordinateRegion(
                                center: coord,
                                span: MKCoordinateSpan(latitudeDelta: 0.025, longitudeDelta: 0.025)
                            )
                        )
                    }
                }
            }
        }
    }

    // MARK: - Interactive Map View

    private var interactiveMapView: some View {
        ZStack(alignment: .bottom) {
            Map(position: $cameraPosition) {
                UserAnnotation()

                ForEach(filteredPlaces) { place in
                    Annotation(place.name, coordinate: place.coordinate, anchor: .bottom) {
                        Button {
                            focusAndSelect(place)
                        } label: {
                            PlaceAnnotationView(
                                place: place,
                                isSelected: selectedPlace?.id == place.id,
                                isFavorite: favoriteIDs.contains(place.id)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapCompass()
                MapScaleView()
            }
            .ignoresSafeArea(edges: .bottom)

            // Bottom floating controls: Current location + Naples recenter + Expandable results bar
            VStack(spacing: 10) {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Button {
                            locationService.requestCurrentLocation()
                        } label: {
                            Image(systemName: "location.fill")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.actionBlue)
                                .frame(width: 44, height: 44)
                                .background(.regularMaterial)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 2)
                        }
                        .accessibilityLabel("Center on current location")

                        Button {
                            withAnimation(.easeInOut(duration: 0.45)) {
                                cameraPosition = .region(NaplesPlacesCatalog.defaultRegion)
                            }
                        } label: {
                            Image(systemName: "scope")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                                .frame(width: 44, height: 44)
                                .background(.regularMaterial)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 2)
                        }
                        .accessibilityLabel("Recenter map on Naples")
                    }
                }

                // Bottom results trigger bar (Apple Maps-inspired)
                Button {
                    showingPlacesSheet = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: selectedCategory.iconName)
                            .foregroundStyle(selectedCategory.color)

                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(filteredPlaces.count) \(filteredPlaces.count == 1 ? "place" : "places") in Naples")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(
                                selectedCategory == .all
                                ? "Tap to browse saved offline locations"
                                : "Filtered by \(selectedCategory.title)"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.up")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    // MARK: - Floating Search Bar

    private var floatingSearchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search Naples places, offices, campuses", text: $searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
        .padding(.horizontal, 16)
    }

    private var offlineNoticeBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "wifi.slash")
                .foregroundStyle(.orange)
            Text("Offline: Map tiles may be unavailable. Saved Naples places remain available in List view.")
                .font(.caption)
                .foregroundStyle(.primary)
            Spacer()
            Button("Open List") {
                showOfflineListMode = true
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.actionBlue)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func locationNoticeBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "location.slash")
                .foregroundStyle(.secondary)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                locationService.permissionDeniedMessage = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    // MARK: - Offline / Full Places List Mode

    private var offlinePlacesListView: some View {
        VStack(spacing: 0) {
            MapFilterView(selectedCategory: $selectedCategory)
                .padding(.vertical, 6)
                .background(Theme.appBackground)

            if !networkMonitor.isConnected {
                HStack(spacing: 8) {
                    Image(systemName: "wifi.slash")
                        .foregroundStyle(.orange)
                    Text("Viewing locally stored Naples places offline. Live map tiles require an internet connection.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.appBackground)
            }

            if filteredPlaces.isEmpty {
                EmptyStateView(
                    title: "No Matching Places",
                    systemImage: "mappin.slash",
                    description: "Try selecting All categories or clearing your search.",
                    actionTitle: "Reset Filters"
                ) {
                    selectedCategory = .all
                    searchText = ""
                    favoritesOnly = false
                }
            } else {
                List(filteredPlaces) { place in
                    placeListRow(place) {
                        showOfflineListMode = false
                        focusAndSelect(place)
                    }
                }
                .listStyle(.insetGrouped)
                .refreshable {
                    await catalogStore.syncIfNeeded(force: true)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search locally stored Naples places")
    }

    // MARK: - Expandable Results Sheet

    private var placesResultsSheet: some View {
        NavigationStack {
            Group {
                if filteredPlaces.isEmpty {
                    EmptyStateView(
                        title: "No Places Found",
                        systemImage: "mappin.slash",
                        description: "No saved Naples locations match this filter.",
                        actionTitle: "Show All"
                    ) {
                        selectedCategory = .all
                        searchText = ""
                        favoritesOnly = false
                    }
                } else {
                    List {
                        Section {
                            ForEach(filteredPlaces) { place in
                                placeListRow(place) {
                                    showingPlacesSheet = false
                                    focusAndSelect(place)
                                }
                            }
                        } footer: {
                            Text("All curated places are stored locally so addresses, categories, and descriptions remain accessible offline.")
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(selectedCategory == .all ? "Naples Places" : selectedCategory.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        showingPlacesSheet = false
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func placeListRow(_ place: Place, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                CategoryIconView(
                    symbolName: place.category.iconName,
                    color: place.category.color,
                    size: 38,
                    cornerRadius: 10
                )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(place.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        if favoriteIDs.contains(place.id) {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                        }
                    }

                    Text(place.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers & Guides-to-Map Integration

    private func focusAndSelect(_ place: Place) {
        withAnimation(.easeInOut(duration: 0.45)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: place.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
                )
            )
        }
        selectedPlace = place
    }

    private func toggleFavorite(_ placeID: String) {
        var ids = favoriteIDs
        if ids.contains(placeID) {
            ids.remove(placeID)
        } else {
            ids.insert(placeID)
        }
        favoritePlaceIDsRaw = ids.sorted().joined(separator: ",")
    }

    private func handlePendingMapNavigation() {
        guard let placeID = appState.pendingMapPlaceID else { return }

        if let place = catalogStore.place(withID: placeID) {
            showOfflineListMode = false
            favoritesOnly = false
            searchText = ""
            selectedCategory = appState.pendingMapCategory ?? place.category

            // Ensure the target place is visible even if the guide's category differs slightly from the POI category
            if selectedCategory != .all && selectedCategory != place.category {
                selectedCategory = place.category
            }

            focusAndSelect(place)
        }

        appState.pendingMapPlaceID = nil
        appState.pendingMapCategory = nil
    }
}

#Preview {
    MapTabView()
        .environment(AppState())
        .environment(CatalogStore())
}
