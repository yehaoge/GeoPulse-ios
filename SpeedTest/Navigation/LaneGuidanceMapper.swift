import Foundation

/// Keeps only maneuvers that contain actual lane data.
/// No lane information is fabricated when the server omits it.
enum LaneGuidanceMapper {
    static func laneManeuvers(
        from maneuvers: [LaneGuidanceManeuver]
    ) -> [LaneGuidanceManeuver] {
        maneuvers.filter { $0.hasLaneData }
    }

    static func recommendedLaneIndexes(
        for lanes: [LaneGuidanceLane]
    ) -> Set<Int> {
        Set(lanes.enumerated().compactMap { index, lane in
            lane.isRecommended ? index : nil
        })
    }

    static func directionLabel(for lane: LaneGuidanceLane) -> String {
        let names = lane.directionValues.map(\.displayName)
        return names.isEmpty ? "方向未知" : names.joined(separator: " / ")
    }
}
