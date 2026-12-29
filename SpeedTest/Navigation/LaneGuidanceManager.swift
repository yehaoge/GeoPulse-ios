import Foundation
import Combine
import CoreLocation

@MainActor
final class LaneGuidanceManager: ObservableObject {
    @Published private(set) var maneuvers: [LaneGuidanceManeuver] = []
    @Published private(set) var laneManeuvers: [LaneGuidanceManeuver] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var currentManeuver: LaneGuidanceManeuver?
    private var loadGeneration = 0

    private let service: ValhallaLaneService

    nonisolated init(service: ValhallaLaneService = ValhallaLaneService()) {
        self.service = service
    }

    func loadGuidance(
        from origin: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D
    ) async {
        loadGeneration += 1
        let generation = loadGeneration
        isLoading = true
        errorMessage = nil
        currentManeuver = nil
        defer {
            if generation == loadGeneration {
                isLoading = false
            }
        }

        do {
            let result = try await service.fetchManeuvers(
                from: origin,
                to: destination
            )
            guard generation == loadGeneration else {
                return
            }
            maneuvers = result
            laneManeuvers = LaneGuidanceMapper.laneManeuvers(from: result)
            if laneManeuvers.isEmpty {
                errorMessage = "这条路线暂时没有可用的车道数据"
            }
        } catch {
            guard generation == loadGeneration else {
                return
            }
            // Existing MapKit navigation should continue unaffected.
            maneuvers = []
            laneManeuvers = []
            errorMessage = error.localizedDescription
        }
    }

    func updateCurrentManeuver(
        location: CLLocation,
        instruction: String,
        distanceToTurn: Double
    ) {
        let limit = max(900, distanceToTurn + 350)
        let candidates = laneManeuvers.compactMap { maneuver
            -> (LaneGuidanceManeuver, Double)? in
            guard let coordinate = maneuver.coordinate else {
                return nil
            }
            let point = CLLocation(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
            let distance = location.distance(from: point)
            guard distance <= limit else {
                return nil
            }
            return (maneuver, distance)
        }
        currentManeuver = candidates.min {
            $0.1 < $1.1
        }?.0
    }

    func clear() {
        loadGeneration += 1
        maneuvers = []
        laneManeuvers = []
        currentManeuver = nil
        errorMessage = nil
        isLoading = false
    }
}
