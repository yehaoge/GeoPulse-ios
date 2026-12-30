import Foundation
import CoreLocation

/// Valhalla lane direction bitmask values.
enum LaneDirection: Int, CaseIterable, Codable {
    case none = 1
    case through = 2
    case sharpLeft = 4
    case left = 8
    case slightLeft = 16
    case slightRight = 32
    case right = 64
    case sharpRight = 128
    case reverse = 256
    case mergeToLeft = 512
    case mergeToRight = 1024

    var symbolName: String {
        switch self {
        case .none: return "arrow.up"
        case .through: return "arrow.up"
        case .sharpLeft: return "arrow.turn.up.left"
        case .left: return "arrow.turn.up.left"
        case .slightLeft: return "arrow.up.left"
        case .slightRight: return "arrow.up.right"
        case .right: return "arrow.turn.up.right"
        case .sharpRight: return "arrow.turn.up.right"
        case .reverse: return "arrow.uturn.up"
        case .mergeToLeft: return "arrow.merge"
        case .mergeToRight: return "arrow.merge"
        }
    }

    var displayName: String {
        switch self {
        case .none: return "方向未指定"
        case .through: return "直行"
        case .sharpLeft: return "急左转"
        case .left: return "左转"
        case .slightLeft: return "向左"
        case .slightRight: return "向右"
        case .right: return "右转"
        case .sharpRight: return "急右转"
        case .reverse: return "掉头"
        case .mergeToLeft: return "向左汇入"
        case .mergeToRight: return "向右汇入"
        }
    }
}

/// A lane in Valhalla's maneuver.lanes response.
struct LaneGuidanceLane: Decodable, Identifiable {
    let directions: Int
    let valid: Int?
    let active: Int?

    var id: Int { directions ^ (valid ?? 0) ^ (active ?? 0) }

    var directionValues: [LaneDirection] {
        LaneDirection.allCases.filter {
            directions & $0.rawValue != 0
        }
    }

    var validDirectionValues: [LaneDirection] {
        guard let valid else {
            return directionValues
        }
        return LaneDirection.allCases.filter {
            directions & valid & $0.rawValue != 0
        }
    }

    var recommendedDirectionValues: [LaneDirection] {
        guard let active else {
            return []
        }
        return LaneDirection.allCases.filter {
            directions & active & $0.rawValue != 0
        }
    }

    var isRecommended: Bool {
        !recommendedDirectionValues.isEmpty
    }

    var isValid: Bool {
        !validDirectionValues.isEmpty
    }
}

struct LaneGuidanceManeuver: Decodable, Identifiable {
    let instruction: String?
    let length: Double?
    let type: Int?
    let lanes: [LaneGuidanceLane]?
    let beginShapeIndex: Int?
    let endShapeIndex: Int?
    let streetNames: [String]?
    var latitude: Double?
    var longitude: Double?
    var endLatitude: Double?
    var endLongitude: Double?

    enum CodingKeys: String, CodingKey {
        case instruction
        case length
        case type
        case lanes
        case beginShapeIndex = "begin_shape_index"
        case endShapeIndex = "end_shape_index"
        case streetNames = "street_names"
    }

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else {
            return nil
        }
        return CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }

    var endCoordinate: CLLocationCoordinate2D? {
        guard let endLatitude, let endLongitude else {
            return nil
        }
        return CLLocationCoordinate2D(
            latitude: endLatitude,
            longitude: endLongitude
        )
    }

    var id: String {
        "\(type ?? -1)-\(instruction ?? "")-\(length ?? 0)"
    }

    var hasLaneData: Bool {
        guard let lanes else { return false }
        return !lanes.isEmpty
    }
}

struct LaneGuidanceLeg: Decodable {
    let maneuvers: [LaneGuidanceManeuver]?
    let shape: String?
}

struct LaneGuidanceTrip: Decodable {
    let legs: [LaneGuidanceLeg]?
}

struct LaneGuidanceResponse: Decodable {
    let trip: LaneGuidanceTrip?
    let error: String?
    let status: Int?
}

struct LaneGuidanceRequest: Encodable {
    struct Location: Encodable {
        let lat: Double
        let lon: Double
    }

    let locations: [Location]
    let costing: String
    let directions_type: String
    let units: String
    let language: String
    let turn_lanes: Bool

    init(
        origin: CLLocationCoordinate2D,
        destination: CLLocationCoordinate2D,
        language: String
    ) {
        self.locations = [
            Location(lat: origin.latitude, lon: origin.longitude),
            Location(lat: destination.latitude, lon: destination.longitude)
        ]
        self.costing = "auto"
        self.directions_type = "instructions"
        self.units = "kilometers"
        self.language = language
        self.turn_lanes = true
    }
}
