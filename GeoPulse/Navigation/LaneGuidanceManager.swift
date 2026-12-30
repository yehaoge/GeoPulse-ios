import Foundation
import Combine
import CoreLocation

final class LaneGuidanceManager: ObservableObject {
    @Published private(set) var maneuvers: [LaneGuidanceManeuver] = []
    @Published private(set) var laneManeuvers: [LaneGuidanceManeuver] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var currentManeuver: LaneGuidanceManeuver?
    private var loadGeneration = 0

    private let service: ValhallaLaneService

    init(service: ValhallaLaneService = ValhallaLaneService()) {
        self.service = service
    }

    @MainActor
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

    @MainActor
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
            guard let coordinate = maneuver.endCoordinate ?? maneuver.coordinate,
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
        let lanes = maneuver.lanes ?? []
        let recommended = Set(
            lanes.flatMap { $0.recommendedDirectionValues }
        )
        let valid = Set(
            lanes.flatMap { $0.validDirectionValues }
        )
        let directions = recommended.isEmpty ? valid : recommended
        guard !directions.isEmpty else {
            return false
        }
        let text = instruction.lowercased()
        if text.contains("掉头") || text.contains("u-turn") {
            return directions.contains(.reverse)
        }
        if text.contains("环岛")
            || text.contains("roundabout")
            || text.contains("匝道")
            || text.contains("ramp") {
            return !directions.isDisjoint(
                with: [.through, .slightLeft, .slightRight, .mergeToLeft, .mergeToRight]
            )
        }
        if text.contains("合流") || text.contains("merge") {
            return !directions.isDisjoint(
                with: [.mergeToLeft, .mergeToRight, .through]
            )
        }
        if text.contains("左") || text.contains("left") {
            return !directions.isDisjoint(
                with: [.sharpLeft, .left, .slightLeft, .mergeToLeft]
            )
        }
        if text.contains("右") || text.contains("right") {
            return !directions.isDisjoint(
                with: [.sharpRight, .right, .slightRight, .mergeToRight]
            )
        }
        if text.contains("直行")
            || text.contains("继续")
            || text.contains("保持")
            || text.contains("straight")
            || text.contains("continue")
            || text.contains("keep") {
            return directions.contains(.through)
        }
        return false
    }

    @MainActor
    func clear() {
        loadGeneration += 1
        maneuvers = []
        laneManeuvers = []
        currentManeuver = nil
        errorMessage = nil
        isLoading = false
    }
}
