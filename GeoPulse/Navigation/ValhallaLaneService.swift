import Foundation
import CoreLocation

enum ValhallaLaneServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case server(String)
    case noRoute

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Valhalla 服务地址无效"
        case .invalidResponse: return "Valhalla 返回的数据无法识别"
        case .server(let message): return message
        case .noRoute: return "没有找到可用路线"
        }
    }
}

/// Calls a Valhalla-compatible routing server.
/// Do not treat a public demo instance as a guaranteed production service.
struct ValhallaLaneService {
    let endpoint: URL
    let clientID: String

    init(
        endpoint: URL = URL(string: "https://valhalla1.openstreetmap.de/route")!,
        clientID: String = "GeoPulse-iOS"
    ) {
        self.endpoint = endpoint
        self.clientID = clientID
    }

    func fetchManeuvers(
        from origin: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D,
        language: String
    ) async throws -> [LaneGuidanceManeuver] {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(clientID, forHTTPHeaderField: "X-Client-Id")
        request.httpBody = try JSONEncoder().encode(
            LaneGuidanceRequest(
                origin: origin,
                destination: destination,
                language: language
            )
        )

        let (data, response) = try await URLSession.shared.compatData(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ValhallaLaneServiceError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw ValhallaLaneServiceError.server(message)
        }

        let decoded = try JSONDecoder().decode(LaneGuidanceResponse.self, from: data)
        if let error = decoded.error, !error.isEmpty {
            throw ValhallaLaneServiceError.server(error)
        }
        guard let legs = decoded.trip?.legs, !legs.isEmpty else {
            throw ValhallaLaneServiceError.noRoute
        }
        return legs.flatMap { leg in
            let coordinates = Self.decodeShape(leg.shape)
            return (leg.maneuvers ?? []).map { maneuver in
                var result = maneuver
                if let index = maneuver.beginShapeIndex,
                   coordinates.indices.contains(index) {
                    result.latitude = coordinates[index].latitude
                    result.longitude = coordinates[index].longitude
                }
                if let index = maneuver.endShapeIndex,
                   coordinates.indices.contains(index) {
                    result.endLatitude = coordinates[index].latitude
                    result.endLongitude = coordinates[index].longitude
                }
                return result
            }
        }
    }
}


private extension ValhallaLaneService {
    static func decodeShape(
        _ shape: String?
    ) -> [CLLocationCoordinate2D] {
        guard let shape, !shape.isEmpty else {
            return []
        }

        var coordinates: [CLLocationCoordinate2D] = []
        var latitude = 0
        var longitude = 0
        var index = shape.startIndex

        func nextValue() -> Int? {
            var result = 0
            var shift = 0

            while index < shape.endIndex {
                guard let byte = shape[index].asciiValue else {
                    return nil
                }
                index = shape.index(after: index)
                let value = Int(byte) - 63
                result |= (value & 0x1f) << shift
                shift += 5
                if value < 0x20 {
                    return (result & 1) != 0
                        ? ~(result >> 1)
                        : result >> 1
                }
            }
            return nil
        }

        while index < shape.endIndex {
            guard let latitudeDelta = nextValue(),
                  let longitudeDelta = nextValue() else {
                break
            }
            latitude += latitudeDelta
            longitude += longitudeDelta
            coordinates.append(
                CLLocationCoordinate2D(
                    latitude: Double(latitude) / 1_000_000,
                    longitude: Double(longitude) / 1_000_000
                )
            )
        }
        return coordinates
    }
}
