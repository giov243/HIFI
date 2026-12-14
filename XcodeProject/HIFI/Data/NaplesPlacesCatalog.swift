import Foundation
import MapKit

/// Curated offline-stored points of interest in Naples across all 8 map categories.
/// All coordinates and general areas correspond to Naples neighborhoods/landmarks.
/// Opening hours and exact counter addresses are intentionally omitted unless verified against official sources.
enum NaplesPlacesCatalog {
    static let naplesCenter = CLLocationCoordinate2D(latitude: 40.8518, longitude: 14.2681)
    static let defaultRegion = MKCoordinateRegion(
        center: naplesCenter,
        span: MKCoordinateSpan(latitudeDelta: 0.065, longitudeDelta: 0.065)
    )

    static let allPlaces: [Place] = [
        // MARK: - Public Offices
        Place(
            id: "place-agenzia-entrate-napoli",
            name: "Agenzia delle Entrate — Naples Area",
            category: .publicOffices,
            address: "Centro Direzionale / Naples (verify territorial office on portal)",
            shortDescription: "Italian Revenue Agency offices handling Codice Fiscale (Tax Code) applications and rental contract registration.",
            openingHours: nil,
            latitude: 40.8576,
            longitude: 14.2815,
            relatedProcedureID: "tax-code",
            isDemonstrationData: true
        ),
        Place(
            id: "place-poste-napoli-centro",
            name: "Poste Italiane — Piazza Matteotti Area",
            category: .publicOffices,
            address: "Piazza Matteotti, Napoli (check Sportello Amico availability)",
            shortDescription: "Central post office area where authorized Sportello Amico counters distribute and accept Permesso di Soggiorno postal kits.",
            openingHours: nil,
            latitude: 40.8442,
            longitude: 14.2506,
            relatedProcedureID: "residence-permit",
            isDemonstrationData: true
        ),
        Place(
            id: "place-questura-napoli",
            name: "Questura di Napoli — Immigration Area",
            category: .publicOffices,
            address: "Via Medina / Naples Immigration Office (verify assigned desk on receipt)",
            shortDescription: "Provincial Police Headquarters and Immigration Office for residence permit fingerprinting appointments and card pickup.",
            openingHours: nil,
            latitude: 40.8424,
            longitude: 14.2528,
            relatedProcedureID: "residence-permit",
            isDemonstrationData: true
        ),

        // MARK: - Universities
        Place(
            id: "place-federico-ii",
            name: "University of Naples Federico II",
            category: .universities,
            address: "Corso Umberto I, Napoli",
            shortDescription: "Historic main rectorate and central student offices of Università degli Studi di Napoli Federico II.",
            openingHours: nil,
            latitude: 40.8473,
            longitude: 14.2577,
            relatedProcedureID: "university-enrollment",
            isDemonstrationData: true
        ),
        Place(
            id: "place-lorientale",
            name: "University of Naples L'Orientale",
            category: .universities,
            address: "Palazzo Giusso / Piazza San Domenico Maggiore Area, Napoli",
            shortDescription: "Historic center campuses specializing in languages, humanities, and international studies.",
            openingHours: nil,
            latitude: 40.8484,
            longitude: 14.2547,
            relatedProcedureID: "university-enrollment",
            isDemonstrationData: true
        ),
        Place(
            id: "place-parthenope",
            name: "University of Naples Parthenope",
            category: .universities,
            address: "Via Ammiraglio Ferdinando Acton Area, Napoli",
            shortDescription: "Waterfront main campus of Università degli Studi di Napoli Parthenope near Piazza Municipio.",
            openingHours: nil,
            latitude: 40.8371,
            longitude: 14.2535,
            relatedProcedureID: "university-enrollment",
            isDemonstrationData: true
        ),
        Place(
            id: "place-suor-orsola",
            name: "University Suor Orsola Benincasa",
            category: .universities,
            address: "Corso Vittorio Emanuele Area, Napoli",
            shortDescription: "Hillside historic monastery campus overlooking the Bay of Naples.",
            openingHours: nil,
            latitude: 40.8434,
            longitude: 14.2427,
            relatedProcedureID: "university-enrollment",
            isDemonstrationData: true
        ),

        // MARK: - Transportation
        Place(
            id: "place-garibaldi-station",
            name: "Napoli Centrale & Piazza Garibaldi Hub",
            category: .transportation,
            address: "Piazza Garibaldi, Napoli",
            shortDescription: "Primary railway station and interchange for Metro Linea 1, Metro Linea 2, Circumvesuviana, airport Alibus, and transport pass desks.",
            openingHours: nil,
            latitude: 40.8529,
            longitude: 14.2729,
            relatedProcedureID: "transport-pass",
            isDemonstrationData: true
        ),
        Place(
            id: "place-toledo-metro",
            name: "Toledo Metro Station (Linea 1)",
            category: .transportation,
            address: "Via Toledo, Napoli",
            shortDescription: "Central Metro Linea 1 art station connecting downtown shopping streets, universities, and Vomero.",
            openingHours: nil,
            latitude: 40.8427,
            longitude: 14.2489,
            relatedProcedureID: "metro-buses-funiculars",
            isDemonstrationData: true
        ),
        Place(
            id: "place-molo-beverello",
            name: "Molo Beverello Ferry Terminal",
            category: .transportation,
            address: "Molo Beverello, Napoli",
            shortDescription: "Main hydrofoil and ferry departure pier for Capri, Ischia, Procida, and Sorrento.",
            openingHours: nil,
            latitude: 40.8375,
            longitude: 14.2564,
            relatedProcedureID: "regional-transportation",
            isDemonstrationData: true
        ),

        // MARK: - Healthcare
        Place(
            id: "place-asl-napoli",
            name: "ASL Napoli 1 Centro Area",
            category: .healthcare,
            address: "Centro Storico / Naples (check your assigned district office)",
            shortDescription: "Local Health Authority offices for voluntary student SSN registration and selecting a family doctor (Medico di Base).",
            openingHours: nil,
            latitude: 40.8543,
            longitude: 14.2512,
            relatedProcedureID: "healthcare-registration",
            isDemonstrationData: true
        ),
        Place(
            id: "place-cardarelli-area",
            name: "Zona Ospedaliera (Hospital District)",
            category: .healthcare,
            address: "Zona Ospedaliera / Policlinico Area, Napoli",
            shortDescription: "Major Naples hospital district accessible via Metro Linea 1 (Policlinico station).",
            openingHours: nil,
            latitude: 40.8669,
            longitude: 14.2229,
            relatedProcedureID: "healthcare-services",
            isDemonstrationData: true
        ),

        // MARK: - Restaurants & Cafés
        Place(
            id: "place-piazza-bellini-cafes",
            name: "Piazza Bellini Cafés & Study Spots",
            category: .restaurantsAndCafes,
            address: "Piazza Bellini, Centro Storico, Napoli",
            shortDescription: "Popular student square lined with bookshop cafés, espresso bars, and informal evening hangouts.",
            openingHours: nil,
            latitude: 40.8501,
            longitude: 14.2519,
            relatedProcedureID: nil,
            isDemonstrationData: true
        ),
        Place(
            id: "place-via-tribunali-dining",
            name: "Via dei Tribunali Food Quarter",
            category: .restaurantsAndCafes,
            address: "Via dei Tribunali, Centro Storico, Napoli",
            shortDescription: "Historic street famous for affordable Neapolitan pizzerias, street food, and student-friendly trattorias.",
            openingHours: nil,
            latitude: 40.8511,
            longitude: 14.2582,
            relatedProcedureID: nil,
            isDemonstrationData: true
        ),

        // MARK: - Entertainment
        Place(
            id: "place-lungomare",
            name: "Lungomare Caracciolo & Castel dell'Ovo",
            category: .entertainment,
            address: "Via Partenope / Lungomare, Napoli",
            shortDescription: "Pedestrian waterfront promenade ideal for sunset walks, jogging, and meeting fellow students.",
            openingHours: nil,
            latitude: 40.8294,
            longitude: 14.2478,
            relatedProcedureID: "student-associations",
            isDemonstrationData: true
        ),
        Place(
            id: "place-mann-museum",
            name: "Museo Archeologico Nazionale (MANN)",
            category: .entertainment,
            address: "Piazza Museo, Napoli",
            shortDescription: "World-renowned archaeological museum housing Pompeii artifacts; check youth and student discount eligibility.",
            openingHours: nil,
            latitude: 40.8534,
            longitude: 14.2505,
            relatedProcedureID: "student-benefits",
            isDemonstrationData: true
        ),

        // MARK: - Supermarkets & Essentials
        Place(
            id: "place-pignasecca-market",
            name: "Mercato della Pignasecca",
            category: .supermarketsAndEssentials,
            address: "Via Pignasecca, Montesanto, Napoli",
            shortDescription: "Lively daily street market near Montesanto station offering fresh produce, bakeries, and everyday student groceries.",
            openingHours: nil,
            latitude: 40.8473,
            longitude: 14.2470,
            relatedProcedureID: "essential-local-services",
            isDemonstrationData: true
        ),
        Place(
            id: "place-vomero-essentials",
            name: "Vomero Shopping & Essentials (Piazza Vanvitelli)",
            category: .supermarketsAndEssentials,
            address: "Piazza Vanvitelli, Vomero, Napoli",
            shortDescription: "Residential hilltop neighborhood with supermarkets, pharmacies, mobile carrier stores, and banks.",
            openingHours: nil,
            latitude: 40.8442,
            longitude: 14.2314,
            relatedProcedureID: "sim-card",
            isDemonstrationData: true
        ),

        // MARK: - Accommodation
        Place(
            id: "place-fuorigrotta-housing",
            name: "Fuorigrotta Student Area",
            category: .accommodation,
            address: "Fuorigrotta / Piazzale Tecchio Area, Napoli",
            shortDescription: "Well-connected residential area popular with engineering and science students near Metro Linea 2 and Cumana.",
            openingHours: nil,
            latitude: 40.8256,
            longitude: 14.1932,
            relatedProcedureID: "accommodation",
            isDemonstrationData: true
        ),
        Place(
            id: "place-centro-storico-housing",
            name: "Centro Storico Student District",
            category: .accommodation,
            address: "Spaccanapoli / Università Area, Napoli",
            shortDescription: "Central neighborhood within walking distance of humanities campuses, libraries, and metro lines.",
            openingHours: nil,
            latitude: 40.8492,
            longitude: 14.2562,
            relatedProcedureID: "accommodation",
            isDemonstrationData: true
        )
    ]

    static func place(withID id: String) -> Place? {
        allPlaces.first { $0.id == id }
    }

    static func filteredPlaces(
        category: PlaceCategory,
        query: String = "",
        favoriteIDs: Set<String> = [],
        favoritesOnly: Bool = false
    ) -> [Place] {
        allPlaces.filter { place in
            if category != .all && place.category != category {
                return false
            }
            if favoritesOnly && !favoriteIDs.contains(place.id) {
                return false
            }
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return true }
            return place.name.localizedCaseInsensitiveContains(trimmed)
                || place.address.localizedCaseInsensitiveContains(trimmed)
                || place.shortDescription.localizedCaseInsensitiveContains(trimmed)
                || place.category.title.localizedCaseInsensitiveContains(trimmed)
        }
    }
}
