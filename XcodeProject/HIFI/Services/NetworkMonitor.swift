import Foundation
import Network
import Observation

/// Monitors network reachability so Map can honestly inform the user when online basemap tiles
/// may be unavailable and surface the offline places list.
@Observable
final class NetworkMonitor {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "edu.afp.naples.network-monitor")

    var isConnected: Bool = true

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.isConnected = connected
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }
}
