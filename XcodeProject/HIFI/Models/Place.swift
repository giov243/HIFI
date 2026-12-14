import Foundation
import CoreLocation

struct Place: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let category: PlaceCategory
    let address: String
    let shortDescription: String
    let openingHours: String?
    let latitude: Double
    let longitude: Double
    let relatedProcedureID: String?
    let isDemonstrationData: Bool

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
