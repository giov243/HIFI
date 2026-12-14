import XCTest
@testable import HIFI

final class MapCatalogTests: XCTestCase {

    func testAllEightMapCategoriesHaveCuratedPlaces() {
        for category in PlaceCategory.allCases where category != .all {
            let matches = NaplesPlacesCatalog.filteredPlaces(category: category)
            XCTAssertFalse(matches.isEmpty, "Expected at least one Naples place for \(category.title)")
            XCTAssertTrue(matches.allSatisfy { $0.category == category })
        }
    }

    func testSelectingAllRestoresEveryPlace() {
        let allPlaces = NaplesPlacesCatalog.filteredPlaces(category: .all)
        XCTAssertEqual(allPlaces.count, NaplesPlacesCatalog.allPlaces.count)
    }

    func testEveryGuidePlaceReferenceExistsInNaplesCatalog() {
        for item in GuideCatalog.allItems {
            for placeID in item.relevantPlaceIDs {
                XCTAssertNotNil(
                    NaplesPlacesCatalog.place(withID: placeID),
                    "Guide \(item.id) references missing placeID: \(placeID)"
                )
            }
            for step in item.steps {
                if let stepPlaceID = step.placeID {
                    XCTAssertNotNil(
                        NaplesPlacesCatalog.place(withID: stepPlaceID),
                        "Step \(step.id) references missing placeID: \(stepPlaceID)"
                    )
                }
            }
        }
    }

    func testOfflineLocalSearchAndFavoritesFiltering() {
        let results = NaplesPlacesCatalog.filteredPlaces(
            category: .all,
            query: "Garibaldi"
        )
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.id, "place-garibaldi-station")

        let favResults = NaplesPlacesCatalog.filteredPlaces(
            category: .all,
            favoriteIDs: ["place-federico-ii"],
            favoritesOnly: true
        )
        XCTAssertEqual(favResults.map(\.id), ["place-federico-ii"])
    }
}
