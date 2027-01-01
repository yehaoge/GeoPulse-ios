// CompassActivityAttributes.swift
// Extracted from original GeoPulse.swift.

import Foundation
import Darwin
#if canImport(ActivityKit)
import ActivityKit
func islandSupported() -> Bool { var sys = utsname(); uname(&sys); let m = withUnsafePointer(to: &sys.machine) { $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(validatingUTF8: $0) ?? "" } }; if m.hasPrefix("iPhone") { let parts = m.dropFirst(6).split(separator: ","); if let major = Int(parts.first ?? "") { return major >= 15 || m == "iPhone15,2" || m == "iPhone15,3" } }; return false }
@available(iOS 16.1, *)
struct CompassAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var heading: Double
        var direction: String
        var level: String = "牛眼"
        var tilt: Double = 0
        var altitude: Double = 0
        var pressure: Double = 0
        var place: String = ""
        var latitude: Double = 0
        var longitude: Double = 0
        var tiltX: Double = 0
        var tiltY: Double = 0
        var speed: Double = 0
        var bigSpeed: Double = 0
        var smallMode: Int = 0
        var weather: String = ""
        var weatherIcon: String = "cloud.sun.fill"
        var aqi: Double = -1
        var humidity: Double = -1
        var windDir: Double = -1
        var windText: String = ""
        var feelsLike: Double = -999
        var quake: String = ""
        var quakeCountdown: Int = -1
        var quakeEnd: Double = 0
        var islandLevel: Bool = false
        var lockCompass: Bool = true
        var lockLevel: Bool = true
        var lockSpeed: Bool = true
        var lockAltitude: Bool = true
        var lockPressure: Bool = true
        var lockCoords: Bool = true
        var lockPlace: Bool = true
        var lockWeather: Bool = true
        var carSpeed: Bool = true
        var carCoords: Bool = true
        var carPlace: Bool = true
        var carAltitude: Bool = true
        var carPressure: Bool = true
        var navActive: Bool = false
        var navInstruction: String = ""
        var navTurnDistance: String = ""
        var navRemaining: String = ""
        var navArrival: String = ""
        var navDestination: String = ""
        var mileSpeed: Bool = false
        var navSpeed: Double = 0
        var navIcon: String = "arrow.up"
        var navCameraText: String = ""
        var navSpeedLimitText: String = ""
        var navCameraIsLight: Bool = false
        var navOverspeeding: Bool = false
    }
}
#endif
// retrigger
// retrigger2
// retrigger3
// retrigger
// retrigger2
