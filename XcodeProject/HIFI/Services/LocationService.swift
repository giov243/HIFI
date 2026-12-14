import Foundation
import CoreLocation
import Observation

/// Requests location permission strictly on demand when the user taps Current Location.
@Observable
final class LocationService: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    var authorizationStatus: CLAuthorizationStatus
    var userCoordinate: CLLocationCoordinate2D?
    var permissionDeniedMessage: String?

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestCurrentLocation() {
        permissionDeniedMessage = nil

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            permissionDeniedMessage = "Location access is turned off. You can still browse all Naples locations or enable access in iOS Settings."
        @unknown default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            permissionDeniedMessage = nil
            manager.requestLocation()
        } else if authorizationStatus == .denied || authorizationStatus == .restricted {
            permissionDeniedMessage = "Location access is turned off. You can still explore all Naples locations without sharing your location."
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        userCoordinate = locations.last?.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Keep the map usable even if GPS fix fails (e.g., on Simulator without a simulated location).
    }
}
