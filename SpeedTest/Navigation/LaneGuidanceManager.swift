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
        to destination: CLLocationCoordinate2D,
        language: String
    ) async {
        loadGeneration += 1
        let generation = loadGeneration
        isLoading = true
        errorMessage = nil
        maneuvers = []
        laneManeuvers = []
        currentManeuver = nil
        defer {
            if generation == loadGeneration {
                isLoading = false
            }
        }

        do {
            let result = try await service.fetchManeuvers(
                from: origin,
                to: destination,
                language: language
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
        distanceToTurn: Double,
        stepEnd: CLLocationCoordinate2D?
    ) {
        guard let stepEnd, distanceToTurn <= 900 else {
            currentManeuver = nil
            return
        }
        let stepEndLocation = CLLocation(
            latitude: stepEnd.latitude,
            longitude: stepEnd.longitude
        )
        let candidates = laneManeuvers.compactMap { maneuver
            -> (LaneGuidanceManeuver, Double)? in
            guard let coordinate = maneuver.coordinate,
                  Self.directionMatches(
                    instruction: instruction,
                    maneuver: maneuver
                  ) else {
                return nil
            }
            let point = CLLocation(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
            let endDistance = stepEndLocation.distance(from: point)
            let currentDistance = location.distance(from: point)
            guard endDistance <= 220,
                  currentDistance <= distanceToTurn + 220 else {
                return nil
            }
            return (maneuver, endDistance)
        }
        currentManeuver = candidates.min {
            $0.1 < $1.1
        }?.0
    }

    private static func directionMatches(
        instruction: String,
        maneuver: LaneGuidanceManeuver
    ) -> Bool {
        let directions = Set(
            (maneuver.lanes ?? [])
                .filter { $0.isRecommended }
                .flatMap { $0.directionValues }
        )
        if instruction.contains("左") || instruction.lowercased().contains("left") {
            return !directions.isDisjoint(
                with: [.sharpLeft, .left, .slightLeft, .mergeToLeft]
            )
        }
        if instruction.contains("右") || instruction.lowercased().contains("right") {
            return !directions.isDisjoint(
                with: [.sharpRight, .right, .slightRight, .mergeToRight]
            )
        }
        if instruction.contains("掉头") || instruction.lowercased().contains("u-turn") {
            return directions.contains(.reverse)
        }
        return true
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
