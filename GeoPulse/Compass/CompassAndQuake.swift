// CompassAndQuake.swift
// Extracted from GeoPulse.swift: lines 11466-12317
// Module: 指南针状态、地震预警与相关页面

import SwiftUI
#if canImport(ActivityKit)
import ActivityKit
#endif
import AudioToolbox
import AVFoundation
import UIKit
import Network
import CoreTelephony
import CoreLocation
import CoreMotion
import Compression
import Foundation
import Darwin
import CoreFoundation
import SafariServices
import MapKit
import Speech
import MessageUI
import ContactsUI
import UserNotifications

// 天气名英文翻译：weatherText 存的是中文（中央气象台 info 或 Open-Meteo 映射），
// 英文模式显示前统一走这里。长词在前，避免“雷阵雨”先被“阵雨/雨”替换坏。
func weatherNameEn(_ text: String) -> String {
    let pairs: [(String, String)] = [
        ("雷阵雨伴有冰雹", "Thunderstorm with hail"),
        ("特大暴雨", "Extreme rainstorm"),
        ("强沙尘暴", "Severe sandstorm"),
        ("大暴雨", "Heavy rainstorm"),
        ("雷阵雨", "Thunderstorms"),
        ("晴间多云", "Partly cloudy"),
        ("沙尘暴", "Sandstorm"),
        ("毛毛雨", "Drizzle"),
        ("雨夹雪", "Sleet"),
        ("冻雨", "Freezing rain"),
        ("暴雨", "Rainstorm"),
        ("大雨", "Heavy rain"),
        ("中雨", "Moderate rain"),
        ("小雨", "Light rain"),
        ("阵雨", "Showers"),
        ("雷雨", "Thunderstorms"),
        ("暴雪", "Blizzard"),
        ("大雪", "Heavy snow"),
        ("中雪", "Moderate snow"),
        ("小雪", "Light snow"),
        ("阵雪", "Snow showers"),
        ("大雾", "Dense fog"),
        ("浮尘", "Dust"),
        ("扬沙", "Blowing sand"),
        ("冰雹", "Hail"),
        ("多云", "Cloudy"),
        ("晴", "Sunny"),
        ("阴", "Overcast"),
        ("雾", "Fog"),
        ("霾", "Haze"),
        ("雨", "Rain"),
        ("雪", "Snow"),
        ("转", " to ")
    ]
    var result = text
    for (zh, en) in pairs {
        result = result.replacingOccurrences(of: zh, with: en)
    }
    return result
}

final class CM7: NSObject, ObservableObject, CLLocationManagerDelegate { static let shared = CM7(); var islandTimer: Timer?
    @Published var heading: Double = 0
    @Published var trueHeading: Double = -1
    @Published var magneticHeading: Double = 0
    @Published var altitude: Double = 0
    @Published var accuracy: Double = 0
    @Published var latitude: Double = 0
    @Published var longitude: Double = 0
    @Published var pressure: Double = 0
    @Published var place: String = "—"
    @Published var placeEn: String = "—"
    var placeOnline = false
    var lastIslandUpdate = Date.distantPast
    var lastIslandHeading = -999.0
    var tv7: Double { if abs(tiltX) > 3.0 / 4.0 && abs(tiltX) > abs(tiltY) { var a = atan2(tiltY, tiltX) * 180 / Double.pi; if a > 90 { a -= 180 }; if a < -90 { a += 180 }; return a }; if abs(tiltY) > 3.0 / 4.0 && abs(tiltY) > abs(tiltX) { return (tiltY < 0 ? atan2(tiltX, -tiltY) : atan2(-tiltX, tiltY)) * 180 / Double.pi }; if tiltAngle > 130 { return (abs(tiltY) >= abs(tiltX) ? tiltY : tiltX) < 0 ? -(180 - tiltAngle) : 180 - tiltAngle }; return (abs(tiltY) >= abs(tiltX) ? tiltY : tiltX) < 0 ? -tiltAngle : tiltAngle }
    var lastPlaceLat: Double = 999
    var lastPlaceLon: Double = 999
    @Published var tiltX: Double = 0
    @Published var tiltY: Double = 0
    @Published var tiltAngle: Double = 0
    @Published var tiltZ: Double = 0
    @Published var tubeLandscape: Bool = false
    @Published var speedKmh: Double = 0
    @Published var weatherText: String = ""
    @Published var weatherIcon: String = "cloud.sun.fill"
        var quake: String = ""
        var quakeCountdown: Int = -1
        var quakeEnd: Double = 0
    @Published var weatherDetail: String = ""
    @Published var windSpeed: Double = 0
    @Published var windDir: Double = 0
    @Published var windText: String = ""
    @Published var windGust: Double = 0
    @Published var humidity: Double = -1
    @Published var aqi: Double = -1
    @Published var uvIndex: Double = -1
    @Published var feelsLike: Double = -999
    @Published var visibilityKm: Double = -1
    var lastWeatherFetch = Date.distantPast
    var lastQuakePoll = Date.distantPast
    var quakeWS: URLSessionWebSocketTask?
    var quakeWSRetry = 1.0
    var eewWS: URLSessionWebSocketTask?
    var eewRetry = 1.0
    var lastWindFetch = Date.distantPast
    var qweatherWindAt = Date.distantPast
    var lastWeatherNotifyCheck = Date.distantPast
    private let altimeter = CMAltimeter()
    private let motion = CMMotionManager()
    private let manager = CLLocationManager()
    private var lastHeadingUpdate = Date.distantPast
    private var declination: Double = 0
    private var sensorsStarted = false
    override init() { super.init(); manager.delegate = self; manager.headingFilter = 0.5; manager.desiredAccuracy = kCLLocationAccuracyBest; manager.distanceFilter = kCLDistanceFilterNone }
    func start() { GN7.load(); startQuakeWS(); startEEWWS();
if islandTimer == nil { islandTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in if !(UserDefaults.standard.string(forKey: "quake.island") ?? "").isEmpty { let c = max(0, Int((UserDefaults.standard.double(forKey: "quake.end") - Date().timeIntervalSince1970).rounded()));
if c == 0 {
if UserDefaults.standard.bool(forKey: "quake.arrivedNotified") && Date().timeIntervalSince1970 - UserDefaults.standard.double(forKey: "quake.end") > 60 {
    UserDefaults.standard.set(UserDefaults.standard.string(forKey: "quake.island") ?? "", forKey: "quake.done");
    UserDefaults.standard.set("", forKey: "quake.island");
    UserDefaults.standard.removeObject(forKey: "quake.arrivedNotified");
    self?.pushIsland(force: true)
}
if !(UserDefaults.standard.bool(forKey: "quake.arrivedNotified")) { AudioServicesPlayAlertSound(kSystemSoundID_Vibrate); UserDefaults.standard.set(true, forKey: "quake.arrivedNotified");
postQuakeNotification(UserDefaults.standard.string(forKey: "quake.island") ?? "", 0);
let islandText = UserDefaults.standard.string(forKey: "quake.island") ?? "";
if !islandText.isEmpty && !islandText.contains("四川雅安 5.3级") {
    var records = UserDefaults.standard.stringArray(forKey: "quakeRecords") ?? [];
    let recordText = islandText + "\n震源深度" + (UserDefaults.standard.string(forKey: "quake.depth") ?? "") + "公里\n北纬" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lat")) + " 东经" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lon")) + "\n地震波已到达\n" + DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short);
    if !records.contains(where: { $0.hasPrefix(islandText) }) {
        records.insert(recordText, at: 0);
        UserDefaults.standard.set(Array(records.prefix(50)), forKey: "quakeRecords")
    }
} } };
if c > 0 { try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers]); try? AVAudioSession.sharedInstance().setActive(true); QuakeSound.shared.beep();
UserDefaults.standard.set(max(0, c - 1), forKey: "quake.countdown");
postQuakeNotification(UserDefaults.standard.string(forKey: "quake.island") ?? "", c);
AudioServicesPlayAlertSound(kSystemSoundID_Vibrate);
AudioServicesPlaySystemSound(1520);

if c - 1 <= 1 { self?.pushIsland(force: true) } } };
if Date().timeIntervalSince(self?.lastHeadingUpdate ?? .distantPast) > 3 { self?.manager.startUpdatingHeading() }
self?.pushIsland() } };
if UserDefaults.standard.bool(forKey: "feature.dynamicIsland") || UserDefaults.standard.object(forKey: "compass.quakeAlert") == nil || UserDefaults.standard.bool(forKey: "compass.quakeAlert") { manager.requestAlwaysAuthorization();
manager.allowsBackgroundLocationUpdates = true;
manager.pausesLocationUpdatesAutomatically = false } else { manager.requestWhenInUseAuthorization() };
manager.startUpdatingLocation();
manager.startUpdatingHeading();
if !sensorsStarted { sensorsStarted = true
if CMAltimeter.isRelativeAltitudeAvailable() { altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] d, _ in if let d = d { self?.pressure = d.pressure.doubleValue * 10 } } };
if motion.isDeviceMotionAvailable { motion.deviceMotionUpdateInterval = 1.0 / 120.0;
motion.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: .main) { [weak self] d, _ in guard let self = self, let d = d else { return };
// Heading comes from CLHeading trueHeading (Apple compass value).
// Device-motion yaw was offset by ~90 degrees and disagreed.
let g = d.gravity;
if abs(g.x - self.tiltX) > 0.0005 { self.tiltX = g.x }
if abs(g.y - self.tiltY) > 0.0005 { self.tiltY = g.y }
if abs(g.z - self.tiltZ) > 0.0005 { self.tiltZ = g.z }
let angle = atan2(sqrt(g.x*g.x+g.y*g.y), -g.z) * 180 / .pi
if abs(angle - self.tiltAngle) > 0.01 { self.tiltAngle = angle } } } } }
    func validWeatherNumber(_ value: Double?, _ minValue: Double, _ maxValue: Double) -> Double? {
        guard let value = value, value.isFinite, value >= minValue, value <= maxValue else { return nil }
        return value
    }
    func nmcWeatherDetail(humidity: Double, direct: String, power: String, rain: Double) -> String {
        let humidityText = validWeatherNumber(humidity, 0, 100).map { "湿度 \(Int($0.rounded()))%" } ?? "湿度 --"
        let directText = direct.isEmpty || direct.contains("9999") ? "无风向" : direct
        let powerText = power.isEmpty || power.contains("9999") ? "" : " \(power)"
        let rainText = validWeatherNumber(rain, 0, 9000).map { String(format: "%.1f", $0) } ?? "--"
        return "\(humidityText)\n\(directText)\(powerText)\n降水量 \(rainText)mm"
    }
    func fw7(_ c: CLLocationCoordinate2D) { let inChina = c.latitude > 18 && c.latitude < 54 && c.longitude > 73 && c.longitude < 135;
if inChina && place != "—" { lastWeatherFetch = Date();
fw9();
fw8(c);
return };
if !weatherText.isEmpty && Date().timeIntervalSince(lastWeatherFetch) < 600 { return };
if Date().timeIntervalSince(lastWeatherFetch) < 30 { return };
lastWeatherFetch = Date();
fetchQWeatherWind(c);
guard let url = URL(string: NCVault.f(16219, ["\(c.latitude)", "\(c.longitude)"])) else { return };
URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let cur = obj["current"] as? [String: Any], let temp = cur["temperature_2m"] as? Double, let code = cur["weather_code"] as? Int else { return };
let hum = cur["relative_humidity_2m"] as? Double ?? 0;
let rain = cur["precipitation"] as? Double ?? 0;
let wd = cur["wind_direction_10m"] as? Double ?? 0;
let ws = cur["wind_speed_10m"] as? Double ?? 0;
let wg = cur["wind_gusts_10m"] as? Double ?? 0;
DispatchQueue.main.async { if Date().timeIntervalSince(self?.qweatherWindAt ?? Date.distantPast) > 600 { self?.windSpeed = ws;
self?.windDir = wd;
self?.windGust = wg } };
let dirs = ["北","东北","东","东南","南","西南","西","西北"];
let wdir = dirs[Int((wd + 22.5) / 45) % 8] + "风";
DispatchQueue.main.async { let name = code == 0 ? "晴" : code <= 2 ? "多云" : code == 3 ? "阴" : code >= 95 ? "雷阵雨" : code >= 71 && code <= 86 ? "雪" : code >= 51 ? "雨" : "多云";
self?.humidity = self?.validWeatherNumber(hum, 0, 100) ?? -1;
let humidityText = self?.validWeatherNumber(hum, 0, 100).map { "湿度 \(Int($0.rounded()))%" } ?? "湿度 --";
let rainText = self?.validWeatherNumber(rain, 0, 9000).map { String(format: "%.1f", $0) } ?? "--";
self?.weatherDetail = "\(humidityText)\n\(wdir)\n降水量 \(rainText)mm";
self?.weatherText = "\(name) \(Int(temp.rounded()))°";
self?.weatherIcon = name == "晴" ? "sun.max.fill" : name == "雷阵雨" ? "cloud.bolt.rain.fill" : name == "雨" ? "cloud.rain.fill" : name == "雪" ? "cloud.snow.fill" : name == "阴" ? "cloud.fill" : "cloud.sun.fill" } }.resume() }
    func fw8(_ c: CLLocationCoordinate2D) { if Date().timeIntervalSince(lastWindFetch) < (windSpeed == 0 && windDir == 0 ? 30 : 600) { return };
lastWindFetch = Date();
fetchQWeatherWind(c);
if aqi < 0 { let cached = UserDefaults.standard.double(forKey: "cachedAQI");
if cached > 0 { aqi = cached } };
if weatherText.isEmpty, let wt = UserDefaults.standard.string(forKey: "cachedWeatherText"), let wd = UserDefaults.standard.string(forKey: "cachedWeatherDetail"), !wt.contains("9999"), !wd.contains("9999") { weatherText = wt;
weatherDetail = wd;
weatherIcon = UserDefaults.standard.string(forKey: "cachedWeatherIcon") ?? "cloud.sun.fill" };
guard let url = URL(string: NCVault.f(16220, ["\(c.latitude)", "\(c.longitude)"])) else { return };
URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let cur = obj["current"] as? [String: Any] else { return };
DispatchQueue.main.async { if Date().timeIntervalSince(self?.qweatherWindAt ?? Date.distantPast) > 600 { self?.windDir = self?.validWeatherNumber((cur["wind_direction_10m"] as? NSNumber)?.doubleValue, 0, 360) ?? 0;
self?.windSpeed = self?.validWeatherNumber((cur["wind_speed_10m"] as? NSNumber)?.doubleValue, 0, 400) ?? 0;
self?.windGust = self?.validWeatherNumber((cur["wind_gusts_10m"] as? NSNumber)?.doubleValue, 0, 500) ?? 0 };
self?.feelsLike = self?.validWeatherNumber((cur["apparent_temperature"] as? NSNumber)?.doubleValue, -80, 60) ?? -999;
if let hourly = obj["hourly"] as? [String: Any], let uvs = (hourly["uv_index"] as? [NSNumber])?.map { $0.doubleValue } { let h = Calendar.current.component(.hour, from: Date());
if h < uvs.count { self?.uvIndex = self?.validWeatherNumber(uvs[h], 0, 20) ?? -1 };
let china = c.latitude >= 18 && c.latitude <= 54 && c.longitude >= 73 && c.longitude <= 135;
if !china, let viss = (hourly["visibility"] as? [NSNumber])?.map({ $0.doubleValue }), h < viss.count { self?.visibilityKm = viss[h] / 1000 } } } }.resume();
let inChina = c.latitude >= 18 && c.latitude <= 54 && c.longitude >= 73 && c.longitude <= 135;
if !inChina, let aqurl = URL(string: NCVault.f(16221, ["\(c.latitude)", "\(c.longitude)"])) { URLSession.shared.dataTask(with: aqurl) { [weak self] data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let cur = obj["current"] as? [String: Any], let aq = cur["us_aqi"] as? Double else { return };
DispatchQueue.main.async { self?.aqi = aq;
UserDefaults.standard.set(aq, forKey: "cachedAQI") } }.resume() };
if inChina, let vurl = URL(string: NCVault.f(16222, ["\(c.longitude - 0.6)", "\(c.latitude - 0.6)", "\(c.longitude + 0.6)", "\(c.latitude + 0.6)"])) { URLSession.shared.dataTask(with: vurl) { [weak self] data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let features = obj["features"] as? [[String: Any]] else { return };
var best: (dist: Double, value: Double)? = nil;
var latest = "";
for f in features { guard let props = f["properties"] as? [String: Any], let value = (props["value"] as? NSNumber)?.doubleValue, let report = props["reportTime"] as? String, let geo = f["geometry"] as? [String: Any], let coords = geo["coordinates"] as? [NSNumber], coords.count >= 2 else { continue };
if latest.isEmpty { latest = report };
if report != latest { continue };
let dLat = coords[1].doubleValue - c.latitude, dLon = coords[0].doubleValue - c.longitude, dist = dLat * dLat + dLon * dLon;
if best == nil || dist < best!.dist { best = (dist, value) } };
if let best = best { DispatchQueue.main.async { self?.visibilityKm = best.value / 1000 } } }.resume() };
if inChina, let aurl = URL(string: NCVault.s(16223)) { URLSession.shared.dataTask(with: aurl) { [weak self] data, _, _ in guard let data = data, let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return };
var best: Double = -1;
var bd = 1e9;
for it in arr { if let la = Double(it["Latitude"] as? String ?? ""), let lo = Double(it["Longitude"] as? String ?? ""), let aq = Double(it["AQI"] as? String ?? "") { let d = (la-c.latitude)*(la-c.latitude)+(lo-c.longitude)*(lo-c.longitude);
if d < bd { bd = d;
best = aq } } };
DispatchQueue.main.async { if best >= 0 { self?.aqi = best;
UserDefaults.standard.set(best, forKey: "cachedAQI") } } }.resume() } }
    func weatherNotifyEnabled(_ key: String) -> Bool {
        if UserDefaults.standard.object(forKey: "weather.notify.master") != nil
            && !UserDefaults.standard.bool(forKey: "weather.notify.master") {
            return false
        }
        if UserDefaults.standard.object(forKey: key) == nil { return true }
        return UserDefaults.standard.bool(forKey: key)
    }
    func postWeatherNotification(category: String, titleZh: String, titleEn: String, bodyZh: String, bodyEn: String) {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let today = dayFormatter.string(from: Date())
        let sentKey = "weather.notify.sent." + category
        if UserDefaults.standard.string(forKey: sentKey) == today { return }
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional else { return }
            UserDefaults.standard.set(today, forKey: sentKey)
            let zh = LanguageManager.current == .zh
            let content = UNMutableNotificationContent()
            content.title = zh ? titleZh : titleEn
            content.body = zh ? bodyZh : bodyEn
            content.sound = .default
            let request = UNNotificationRequest(
                identifier: "weather-" + category + "-" + today,
                content: content,
                trigger: nil
            )
            UNUserNotificationCenter.current().add(request)
        }
    }
    func checkWeatherNotifications() {
        if Date().timeIntervalSince(lastWeatherNotifyCheck) < 600 { return }
        lastWeatherNotifyCheck = Date()
        let text = weatherText
        let placeText = place == "—" ? "" : place
        var rainMm = -1.0
        for line in weatherDetail.split(separator: "\n") {
            if line.contains("降水量") {
                let digits = line.filter { $0.isNumber || $0 == "." }
                rainMm = Double(digits) ?? -1
            }
        }
        if weatherNotifyEnabled("weather.notify.typhoon")
            && (text.contains("台风") || windGust >= 89) {
            postWeatherNotification(
                category: "typhoon",
                titleZh: "🌀 台风通知",
                titleEn: "🌀 Typhoon Alert",
                bodyZh: "\(placeText) \(text)，阵风 \(Int(windGust.rounded()))公里/时，请注意防风。",
                bodyEn: "\(placeText) \(weatherNameEn(text)), gusts \(Int(windGust.rounded())) km/h. Stay safe from strong wind."
            )
        }
        if weatherNotifyEnabled("weather.notify.rainstorm")
            && (text.contains("暴雨") || text.contains("大雨") || rainMm >= 16) {
            postWeatherNotification(
                category: "rainstorm",
                titleZh: "🌧 暴雨通知",
                titleEn: "🌧 Heavy Rain Alert",
                bodyZh: "\(placeText) \(text)，降水量 \(rainMm >= 0 ? String(format: "%.1f", rainMm) : "--")mm，请注意防汛。",
                bodyEn: "\(placeText) \(weatherNameEn(text)). Watch for flooding."
            )
        }
        if weatherNotifyEnabled("weather.notify.lightning")
            && (text.contains("雷") || text.contains("闪电")) {
            postWeatherNotification(
                category: "lightning",
                titleZh: "⚡ 闪电通知",
                titleEn: "⚡ Lightning Alert",
                bodyZh: "\(placeText) \(text)，请远离空旷地带和高处。",
                bodyEn: "\(placeText) \(weatherNameEn(text)). Stay away from open areas and high ground."
            )
        }
        if weatherNotifyEnabled("weather.notify.air") && aqi >= 150 {
            postWeatherNotification(
                category: "air",
                titleZh: "😷 空气通知",
                titleEn: "😷 Air Quality Alert",
                bodyZh: "\(placeText) 空气质量 \(Int(aqi.rounded()))，污染较重，建议戴口罩、减少户外活动。",
                bodyEn: "\(placeText) AQI \(Int(aqi.rounded())). Consider a mask and less outdoor activity."
            )
        }
        if weatherNotifyEnabled("weather.notify.uv") && uvIndex >= 6 {
            postWeatherNotification(
                category: "uv",
                titleZh: "☀️ 紫外线通知",
                titleEn: "☀️ UV Alert",
                bodyZh: "\(placeText) 紫外线 \(Int(uvIndex.rounded()))，较强，请注意防晒。",
                bodyEn: "\(placeText) UV index \(Int(uvIndex.rounded())). Please use sun protection."
            )
        }
    }
    func fetchQWeatherWind(_ c: CLLocationCoordinate2D) {
        let lat = String(format: "%.2f", c.latitude)
        let lon = String(format: "%.2f", c.longitude)
        guard let url = URL(string: NCVault.f(16235, [lat, lon])) else { return }
        var request = URLRequest(url: url)
        request.setValue(NCVault.s(16236), forHTTPHeaderField: "X-QW-Api-Key")
        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
            guard let data = data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let wind = obj["wind"] as? [String: Any],
                  let direction = wind["direction"] as? [String: Any],
                  let speed = wind["speed"] as? [String: Any],
                  let degree = (direction["degree"] as? NSNumber)?.doubleValue,
                  let speedValue = (speed["value"] as? NSNumber)?.doubleValue else { return }
            let speedUnit = speed["unit"] as? String ?? "m/s"
            let gust = obj["windGust"] as? [String: Any]
            let gustValue = (gust?["value"] as? NSNumber)?.doubleValue
            let gustUnit = gust?["unit"] as? String ?? speedUnit
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard let dir = self.validWeatherNumber(degree, 0, 360) else { return }
                let speedKmh = speedUnit == "km/h" ? speedValue : speedValue * 3.6
                guard let spd = self.validWeatherNumber(speedKmh, 0, 400) else { return }
                self.windDir = dir
                self.windSpeed = spd
                if let gustValue = gustValue {
                    let gustKmh = gustUnit == "km/h" ? gustValue : gustValue * 3.6
                    if let gst = self.validWeatherNumber(gustKmh, 0, 500) {
                        self.windGust = gst
                    }
                }
                self.qweatherWindAt = Date()
            }
        }.resume()
    }
    func fw9() { let placeText = place;
if let cached = UserDefaults.standard.string(forKey: "nmcStation"), UserDefaults.standard.string(forKey: "nmcPlace") == placeText, let wURL = URL(string: NCVault.f(16224, ["\(cached)"])) { URLSession.shared.dataTask(with: wURL) { [weak self] d3, _, _ in guard let d3 = d3, let o = try? JSONSerialization.jsonObject(with: d3) as? [String: Any], let data = o["data"] as? [String: Any], let real = data["real"] as? [String: Any], let rw = real["weather"] as? [String: Any], let temp = rw["temperature"] as? Double, let predict = data["predict"] as? [String: Any], let detail = predict["detail"] as? [[String: Any]], let first = detail.first, let day = first["day"] as? [String: Any], let w = day["weather"] as? [String: Any], let info = w["info"] as? String, let hum = rw["humidity"] as? Double, let rain = rw["rain"] as? Double, let wind = real["wind"] as? [String: Any], let direct = wind["direct"] as? String, let power = wind["power"] as? String else { return };
DispatchQueue.main.async { guard let self = self, self.validWeatherNumber(temp, -80, 60) != nil else { return };
let visRaw = (rw["visibility"] as? NSNumber)?.doubleValue ?? (rw["vis"] as? NSNumber)?.doubleValue ?? (real["visibility"] as? NSNumber)?.doubleValue ?? -1;
if visRaw >= 0 && visRaw < 9000 { self.visibilityKm = visRaw > 100 ? visRaw / 1000 : visRaw };
self.humidity = self.validWeatherNumber(hum, 0, 100) ?? -1;
self.weatherDetail = self.nmcWeatherDetail(humidity: hum, direct: direct, power: power, rain: rain);
self.weatherText = "\(info.contains("9999") ? "多云" : info) \(Int(temp.rounded()))°";
UserDefaults.standard.set(self.weatherText, forKey: "cachedWeatherText");
UserDefaults.standard.set(self.weatherDetail, forKey: "cachedWeatherDetail");
self.weatherIcon = info.contains("雨") ? "cloud.rain.fill" : info.contains("雪") ? "cloud.snow.fill" : info.contains("晴") ? "sun.max.fill" : info.contains("阴") ? "cloud.fill" : "cloud.sun.fill" } }.resume();
return };
guard let pURL = URL(string: NCVault.s(16225)) else { return };
URLSession.shared.dataTask(with: pURL) { [weak self] d, _, _ in guard let d = d, let provs = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]], let prov = provs.first(where: { placeText.contains(($0["name"] as? String ?? "").replacingOccurrences(of: "省", with: "")) }), let pCode = prov["code"] as? String, let cURL = URL(string: NCVault.f(16226, ["\(pCode)"])) else { return };
URLSession.shared.dataTask(with: cURL) { [weak self] d2, _, _ in guard let d2 = d2, let cities = try? JSONSerialization.jsonObject(with: d2) as? [[String: Any]], let city = cities.first(where: { placeText.contains($0["city"] as? String ?? "___") }), let code = city["code"] as? String, let wURL = URL(string: NCVault.f(16224, ["\(code)"])) else { return };
UserDefaults.standard.set(code, forKey: "nmcStation");
UserDefaults.standard.set(placeText, forKey: "nmcPlace");
URLSession.shared.dataTask(with: wURL) { [weak self] d3, _, _ in guard let d3 = d3, let o = try? JSONSerialization.jsonObject(with: d3) as? [String: Any], let data = o["data"] as? [String: Any], let real = data["real"] as? [String: Any], let rw = real["weather"] as? [String: Any], let temp = rw["temperature"] as? Double, let predict = data["predict"] as? [String: Any], let detail = predict["detail"] as? [[String: Any]], let first = detail.first, let day = first["day"] as? [String: Any], let w = day["weather"] as? [String: Any], let info = w["info"] as? String, let hum = rw["humidity"] as? Double, let rain = rw["rain"] as? Double, let wind = real["wind"] as? [String: Any], let direct = wind["direct"] as? String, let power = wind["power"] as? String else { return };
DispatchQueue.main.async { guard let self = self, self.validWeatherNumber(temp, -80, 60) != nil else { return };
let visRaw = (rw["visibility"] as? NSNumber)?.doubleValue ?? (rw["vis"] as? NSNumber)?.doubleValue ?? (real["visibility"] as? NSNumber)?.doubleValue ?? -1;
if visRaw >= 0 && visRaw < 9000 { self.visibilityKm = visRaw > 100 ? visRaw / 1000 : visRaw };
self.humidity = self.validWeatherNumber(hum, 0, 100) ?? -1;
self.weatherDetail = self.nmcWeatherDetail(humidity: hum, direct: direct, power: power, rain: rain);
self.weatherText = "\(info.contains("9999") ? "多云" : info) \(Int(temp.rounded()))°";
UserDefaults.standard.set(self.weatherText, forKey: "cachedWeatherText");
UserDefaults.standard.set(self.weatherDetail, forKey: "cachedWeatherDetail");
self.weatherIcon = info.contains("雨") ? "cloud.rain.fill" : info.contains("雪") ? "cloud.snow.fill" : info.contains("晴") ? "sun.max.fill" : info.contains("阴") ? "cloud.fill" : "cloud.sun.fill" } }.resume() }.resume() }.resume() }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last { altitude = loc.altitude; accuracy = loc.horizontalAccuracy; speedKmh = loc.speed >= 0 ? loc.speed * 3.6 : 0; latitude = loc.coordinate.latitude; longitude = loc.coordinate.longitude
            if !placeOnline && (place == "—" || abs(loc.coordinate.latitude - lastPlaceLat) > 0.05 || abs(loc.coordinate.longitude - lastPlaceLon) > 0.05) {
                if let offline = GN7.nearest(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude, zh: true) { place = offline; lastPlaceLat = loc.coordinate.latitude; lastPlaceLon = loc.coordinate.longitude }
                if let offlineEn = GN7.nearest(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude, zh: false) { placeEn = offlineEn }
            }
            fw7(loc.coordinate); checkWeatherNotifications(); pushIsland(); pollQuakeBackground()
            CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "zh_CN")) { [weak self] marks, err in
                if err == nil, let m = marks?.first {
                    let t = [m.country, m.administrativeArea, m.locality, m.subLocality].compactMap { $0 }.joined(separator: " ")
                    if !t.isEmpty { self?.place = t; self?.placeOnline = true; self?.fw7(loc.coordinate) }
                } else { self?.placeOnline = false }
            }
            CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "en_US")) { [weak self] marks, err in
                if err == nil, let m = marks?.first {
                    let t = [m.country, m.administrativeArea, m.locality, m.subLocality].compactMap { $0 }.joined(separator: ", ")
                    if !t.isEmpty { self?.placeEn = t }
                }
            }
        }
    }
    func startQuakeWS() { if quakeWS != nil { return }; let u = NCVault.s(16227).replacingOccurrences(of: "https://api.", with: "wss://ws-api.").replacingOccurrences(of: ".json", with: ""); guard let url = URL(string: u) else { return }; let t = URLSession.shared.webSocketTask(with: url); quakeWS = t; t.resume(); receiveQuakeWS() }
    func receiveQuakeWS() { quakeWS?.receive { [weak self] r in guard let self = self else { return }; switch r { case .success(let m): self.quakeWSRetry = 1; if case .string(let str) = m, let d = str.data(using: .utf8) { self.handleQuakeData(d) }; if case .data(let d) = m { self.handleQuakeData(d) }; self.receiveQuakeWS(); case .failure: self.quakeWS = nil; self.lastQuakePoll = Date.distantPast; self.pollQuakeBackground(); let wait = self.quakeWSRetry + Double.random(in: 0...0.5); self.quakeWSRetry = min(30, self.quakeWSRetry * 2); DispatchQueue.main.asyncAfter(deadline: .now() + wait) { self.startQuakeWS(); self.lastQuakePoll = Date.distantPast; self.pollQuakeBackground() } } } }
    func startEEWWS() { if eewWS != nil { return }; let u = NCVault.s(16227).replacingOccurrences(of: "https://api.", with: "wss://ws-api.").replacingOccurrences(of: "cenc_eqlist.json", with: "cenc_eew"); guard let url = URL(string: u) else { return }; let t = URLSession.shared.webSocketTask(with: url); eewWS = t; t.resume(); receiveEEWWS() }
    func receiveEEWWS() { eewWS?.receive { [weak self] r in guard let self = self else { return }; switch r { case .success(let m): self.eewRetry = 1; if case .string(let str) = m, let d = str.data(using: .utf8) { self.handleEEWData(d) }; if case .data(let d) = m { self.handleEEWData(d) }; self.receiveEEWWS(); case .failure: self.eewWS = nil; let wait = self.eewRetry + Double.random(in: 0...0.5); self.eewRetry = min(30, self.eewRetry * 2); DispatchQueue.main.asyncAfter(deadline: .now() + wait) { self.startEEWWS() } } } }
    func handleEEWData(_ data: Data) {
        guard UserDefaults.standard.object(forKey: "compass.quakeAlert") == nil || UserDefaults.standard.bool(forKey: "compass.quakeAlert") else { return }
        guard latitude.isFinite, longitude.isFinite,
              (-90...90).contains(latitude), (-180...180).contains(longitude),
              !(latitude == 0 && longitude == 0),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }; func num(_ keys: [String]) -> Double? { for k in keys { if let v = obj[k] as? Double { return v }; if let v = obj[k] as? String, let d = Double(v) { return d } }; return nil }; func str(_ keys: [String]) -> String { for k in keys { if let v = obj[k] as? String, !v.isEmpty { return v }; if let v = obj[k] as? Double { return String(v) } }; return "" }; guard let la = num(["latitude","lat","Latitude"]), let lo = num(["longitude","lon","lng","Longitude"]),
              la.isFinite, lo.isFinite, (-90...90).contains(la), (-180...180).contains(lo) else { return }; let loc = str(["HypoCenter","location","place","name","Location"]); let mag = str(["magnitude","mag","Magnitude"]); if loc.isEmpty || mag.isEmpty { return }; let p1 = latitude * Double.pi / 180; let p2 = la * Double.pi / 180; let dp = (la - latitude) * Double.pi / 180; let dl = (lo - longitude) * Double.pi / 180; let a = sin(dp/2)*sin(dp/2) + cos(p1)*cos(p2)*sin(dl/2)*sin(dl/2); let dist = Int(6371 * 2 * atan2(sqrt(a), sqrt(max(0, 1 - min(1, a))))); let radius = UserDefaults.standard.object(forKey: "quake.radius") == nil ? 500.0 : UserDefaults.standard.double(forKey: "quake.radius"); guard radius.isFinite, radius > 0 else { return }; let islandText = UserDefaults.standard.string(forKey: "quake.island") ?? "";
    let doneText = UserDefaults.standard.string(forKey: "quake.done") ?? "";
    let prefixZh = "\(loc) \(mag)级";
    let prefixEn = "\(loc) M\(mag)";
    if Double(dist) < radius,
       let origin = quakeOriginDate(str(["OriginTime","originTime","time","Time"])),
       (-30...600).contains(Date().timeIntervalSince(origin)),
       !islandText.hasPrefix(prefixZh), !islandText.hasPrefix(prefixEn),
       !doneText.hasPrefix(prefixZh), !doneText.hasPrefix(prefixEn) {
        let cd = max(0, Int(Double(dist) / 3.5 - max(0, Date().timeIntervalSince(origin))));
        let text = quakeMessage(loc, mag, dist); UserDefaults.standard.set(text, forKey: "quake.island"); UserDefaults.standard.set(str(["depth","Depth"]), forKey: "quake.depth"); UserDefaults.standard.set(la, forKey: "quake.lat"); UserDefaults.standard.set(lo, forKey: "quake.lon"); UserDefaults.standard.set(cd, forKey: "quake.countdown"); UserDefaults.standard.set(Date().timeIntervalSince1970 + Double(cd), forKey: "quake.end"); UserDefaults.standard.removeObject(forKey: "quake.alerted"); UserDefaults.standard.set(false, forKey: "quake.arrivedPosted"); UserDefaults.standard.set(false, forKey: "quake.arrivedNotified"); DispatchQueue.main.async { postQuakeNotification(text, cd); self.pushIsland(force: true); NotificationCenter.default.post(name: Notification.Name("quakeAlertStarted"), object: nil) } } }
    func pollQuakeBackground() { if Date().timeIntervalSince(lastQuakePoll) < 2 { return }; lastQuakePoll = Date(); if UserDefaults.standard.object(forKey: "compass.quakeAlert") != nil && !UserDefaults.standard.bool(forKey: "compass.quakeAlert") { return }; guard latitude != 0 || longitude != 0, let url = URL(string: NCVault.s(16227)) else { return }; URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in guard let data = data else { return }; self?.handleQuakeData(data) }.resume() }
    func handleQuakeData(_ data: Data) {
        guard UserDefaults.standard.object(forKey: "compass.quakeAlert") == nil || UserDefaults.standard.bool(forKey: "compass.quakeAlert") else { return }
        guard latitude.isFinite, longitude.isFinite,
              (-90...90).contains(latitude), (-180...180).contains(longitude),
              !(latitude == 0 && longitude == 0),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        let radius = UserDefaults.standard.object(forKey: "quake.radius") == nil
            ? 500.0
            : UserDefaults.standard.double(forKey: "quake.radius")
        guard radius.isFinite, radius > 0 else { return }
        var best: (loc: String, mag: String, la: Double, lo: Double, dist: Int, depth: String, time: String)?
        for number in 1...20 {
            guard let item = obj["No\(number)"] as? [String: Any],
                  let la = Double(item["latitude"] as? String ?? ""),
                  let lo = Double(item["longitude"] as? String ?? ""),
                  (-90...90).contains(la),
                  (-180...180).contains(lo),
                  let loc = item["location"] as? String,
                  let mag = item["magnitude"] as? String else {
                continue
            }
            let p1 = latitude * Double.pi / 180
            let p2 = la * Double.pi / 180
            let dp = (la - latitude) * Double.pi / 180
            let dl = (lo - longitude) * Double.pi / 180
            let a = sin(dp / 2) * sin(dp / 2)
                + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
            let dist = Int(6371 * 2 * atan2(sqrt(min(1, a)), sqrt(max(0, 1 - min(1, a)))))
            guard Double(dist) < radius else { continue }
            guard let eventTime = quakeOriginDate(item["time"] as? String ?? ""),
                  (-30...600).contains(Date().timeIntervalSince(eventTime)) else {
                continue
            }
            let prefix = "\(loc) \(mag)级"
            let prefixEn = "\(loc) M\(mag)"
            let islandText = UserDefaults.standard.string(forKey: "quake.island") ?? ""
            let doneText = UserDefaults.standard.string(forKey: "quake.done") ?? ""
            if islandText.hasPrefix(prefix) || islandText.hasPrefix(prefixEn) { continue }
            if doneText.hasPrefix(prefix) || doneText.hasPrefix(prefixEn) { continue }
            if best == nil || dist < best!.dist {
                best = (loc, mag, la, lo, dist, item["depth"] as? String ?? "", item["time"] as? String ?? "")
            }
        }
        guard let quake = best, let origin = quakeOriginDate(quake.time) else { return }
        let countdown = max(0, Int(Double(quake.dist) / 3.5 - max(0, Date().timeIntervalSince(origin))))
        let text = quakeMessage(quake.loc, quake.mag, quake.dist)
        UserDefaults.standard.set(text, forKey: "quake.island")
        var history = UserDefaults.standard.stringArray(forKey: "quakeHistory") ?? []
        let historyItem = "\(quake.loc)  \(quake.mag)级\n震源深度\(quake.depth)公里\n北纬\(String(format: "%.2f", quake.la)) 东经\(String(format: "%.2f", quake.lo))\n\(quake.time)|\(quake.la)|\(quake.lo)"
        if !history.contains(where: { $0.hasPrefix("\(quake.loc)  \(quake.mag)级") }) {
            history.insert(historyItem, at: 0)
            UserDefaults.standard.set(Array(history.prefix(50)), forKey: "quakeHistory")
        }
        UserDefaults.standard.set(quake.depth, forKey: "quake.depth")
        UserDefaults.standard.set(quake.la, forKey: "quake.lat")
        UserDefaults.standard.set(quake.lo, forKey: "quake.lon")
        UserDefaults.standard.set(countdown, forKey: "quake.countdown")
        UserDefaults.standard.set(
            Date().timeIntervalSince1970 + Double(countdown),
            forKey: "quake.end"
        )
        UserDefaults.standard.removeObject(forKey: "quake.alerted")
        UserDefaults.standard.set(false, forKey: "quake.arrivedPosted")
        UserDefaults.standard.set(false, forKey: "quake.arrivedNotified")
        DispatchQueue.main.async {
            postQuakeNotification(text, countdown)
            self.pushIsland(force: true)
            NotificationCenter.default.post(name: Notification.Name("quakeAlertStarted"), object: nil)
        }
    }
    func pushIsland(force: Bool = false) {
        if #available(iOS 16.2, *), Activity<CompassAttributes>.activities.isEmpty { lastIslandUpdate = Date.distantPast; lastIslandHeading = -999 }
        let now = Date(); let dh = abs(heading - lastIslandHeading); let wrapped = min(dh, 360 - dh)
        // 0.25s so CarPlay / lock compass and speed feel live;
        // frequent Live Activity updates are already declared.
        // The system may still coalesce updates on its side.
        let minInterval = 0.25
        if !force && now.timeIntervalSince(lastIslandUpdate) < minInterval { return }
        if !force && MN7.shared.navigating && wrapped < 1 && now.timeIntervalSince(lastIslandUpdate) < 0.5 { return }
        if !force { let q = UserDefaults.standard.string(forKey: "quake.island") ?? ""; let qc = UserDefaults.standard.double(forKey: "quake.end") - now.timeIntervalSince1970; if !q.isEmpty && qc > 1 && UserDefaults.standard.string(forKey: "quake.alerted") == q { return } }
        lastIslandUpdate = now; lastIslandHeading = heading
        if #available(iOS 16.2, *) {
            let dirs = ["北","北偏东","东北","东偏北","东","东偏南","东南","南偏东","南","南偏西","西南","西偏南","西","西偏北","西北","北偏西"]
            let idx = Int((heading + 45.0 / 4.0) / (45.0 / 2.0)) % 16
            let state = CompassAttributes.ContentState(heading: heading, direction: dirs[idx], level: "", tilt: UserDefaults.standard.bool(forKey: "compass.tubeLevel") ? tv7 : tiltAngle, altitude: altitude, pressure: pressure, place: (UserDefaults.standard.string(forKey: "track.live") ?? "") + ((UserDefaults.standard.string(forKey: "track.live") ?? "").isEmpty ? "" : " · ") + (place == "—" ? "" : place), latitude: (UserDefaults.standard.bool(forKey: "feature.lockCoords") || UserDefaults.standard.object(forKey: "feature.carCoords") == nil || UserDefaults.standard.bool(forKey: "feature.carCoords")) ? gcj02Coordinate(CLLocationCoordinate2D(latitude: latitude, longitude: longitude)).latitude : 0, longitude: (UserDefaults.standard.bool(forKey: "feature.lockCoords") || UserDefaults.standard.object(forKey: "feature.carCoords") == nil || UserDefaults.standard.bool(forKey: "feature.carCoords")) ? gcj02Coordinate(CLLocationCoordinate2D(latitude: latitude, longitude: longitude)).longitude : 0, tiltX: tiltX, tiltY: tiltY, speed: speedKmh, bigSpeed: UserDefaults.standard.object(forKey: "feature.islandSpeed") == nil || UserDefaults.standard.bool(forKey: "feature.islandSpeed") ? speedKmh : -1, smallMode: UserDefaults.standard.object(forKey: "feature.smallMode") == nil ? 0 : UserDefaults.standard.integer(forKey: "feature.smallMode"), weather: weatherText, weatherIcon: weatherIcon, aqi: aqi, humidity: humidity, windDir: windDir, windText: weatherDetail.split(separator: "\n").count > 1 ? String(weatherDetail.split(separator: "\n")[1]) : "", feelsLike: feelsLike, quake: UserDefaults.standard.string(forKey: "quake.island") ?? "", quakeCountdown: max(0, Int((UserDefaults.standard.double(forKey: "quake.end") - Date().timeIntervalSince1970).rounded())), quakeEnd: UserDefaults.standard.double(forKey: "quake.end"), islandLevel: UserDefaults.standard.bool(forKey: "feature.islandLevel"), lockCompass: UserDefaults.standard.object(forKey: "feature.lockCompass") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockCompass"), lockLevel: false, lockSpeed: UserDefaults.standard.object(forKey: "feature.lockSpeed") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockSpeed"), lockAltitude: UserDefaults.standard.object(forKey: "feature.lockAltitude") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockAltitude"), lockPressure: UserDefaults.standard.object(forKey: "feature.lockPressure") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockPressure"), lockCoords: UserDefaults.standard.object(forKey: "feature.lockCoords") == nil ? false : UserDefaults.standard.bool(forKey: "feature.lockCoords"), lockPlace: UserDefaults.standard.object(forKey: "feature.lockPlace") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockPlace"), lockWeather: UserDefaults.standard.object(forKey: "feature.lockWeather") == nil ? true : UserDefaults.standard.bool(forKey: "feature.lockWeather"), carSpeed: UserDefaults.standard.object(forKey: "feature.carSpeed") == nil ? true : UserDefaults.standard.bool(forKey: "feature.carSpeed"), carCoords: UserDefaults.standard.object(forKey: "feature.carCoords") == nil ? true : UserDefaults.standard.bool(forKey: "feature.carCoords"), carPlace: UserDefaults.standard.object(forKey: "feature.carPlace") == nil ? true : UserDefaults.standard.bool(forKey: "feature.carPlace"), carAltitude: UserDefaults.standard.object(forKey: "feature.carAltitude") == nil ? true : UserDefaults.standard.bool(forKey: "feature.carAltitude"), carPressure: UserDefaults.standard.object(forKey: "feature.carPressure") == nil ? true : UserDefaults.standard.bool(forKey: "feature.carPressure"), navActive: MN7.shared.navigating || MN7.shared.arrived, navInstruction: MN7.shared.instruction, navTurnDistance: MN7.shared.islandTurnText, navRemaining: MN7.shared.islandRemainingText, navArrival: MN7.shared.islandArrivalText, navDestination: MN7.shared.destinationName, mileSpeed: UserDefaults.standard.bool(forKey: "compass.mileSpeed"), navSpeed: MN7.shared.currentSpeedKmh, navIcon: MN7.shared.islandIcon, navCameraText: MN7.shared.navigating ? MN7.shared.cameraText : "", navSpeedLimitText: MN7.shared.navigating ? MN7.shared.speedLimitText : "", navCameraIsLight: MN7.shared.navigating && MN7.shared.cameraAlertIsLight, navOverspeeding: MN7.shared.navigating && MN7.shared.isOverspeeding)
            Task { for extra in Activity<CompassAttributes>.activities.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }; if Activity<CompassAttributes>.activities.isEmpty, UserDefaults.standard.bool(forKey: "feature.lockScreen") { _ = try? Activity<CompassAttributes>.request(attributes: CompassAttributes(), content: .init(state: state, staleDate: Date().addingTimeInterval(3600))) }; for a in Activity<CompassAttributes>.activities { await a.update(.init(state: state, staleDate: Date().addingTimeInterval(3600)), alertConfiguration: (!state.quake.isEmpty && UserDefaults.standard.string(forKey: "quake.alerted") != state.quake) ? { UserDefaults.standard.set(state.quake, forKey: "quake.alerted"); return AlertConfiguration(title: LanguageManager.current == .zh ? "地震预警" : "Earthquake Warning", body: "\(state.quake)", sound: .default) }() : nil) } }
        }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        // 横屏时方向要按屏幕上方算，不然地图箭头偏90度。
        let interfaceOrientation = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.interfaceOrientation }
            .first ?? .portrait
        switch interfaceOrientation {
        case .landscapeLeft:
            manager.headingOrientation = .landscapeRight
        case .landscapeRight:
            manager.headingOrientation = .landscapeLeft
        case .portraitUpsideDown:
            manager.headingOrientation = .portraitUpsideDown
        case .portrait:
            manager.headingOrientation = .portrait
        default:
            break
        }
        // Negative accuracy means the reading is invalid
        // (magnetic interference); keep the last good heading
        // instead of freezing on a bogus value. The 1s timer
        // restarts heading updates if valid readings stall.
        guard newHeading.headingAccuracy >= 0 else { return }
        trueHeading = newHeading.trueHeading; magneticHeading = newHeading.magneticHeading
        let shownHeading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        if shownHeading >= 0 {
            var headingDiff = shownHeading - heading
            if headingDiff > 180 { headingDiff -= 360 }
            if headingDiff < -180 { headingDiff += 360 }
            if abs(headingDiff) > 0.3 {
                heading = shownHeading
                lastHeadingUpdate = Date()
            }
        }
        if newHeading.trueHeading >= 0 {
            declination = newHeading.trueHeading - newHeading.magneticHeading
        }
        // Always push on heading change, not only while
        // navigating: outside navigation the CarPlay compass
        // otherwise waited for the 1s timer / location callback.
        // pushIsland throttles and stays quiet during a quake
        // countdown, and each push carries the latest speed.
        pushIsland()
    }
}
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
struct UpdatePageView: View {
    let zh: Bool
    let version: String
    let notes: String
    let link: String
    @Environment(\.presentationMode) private var presentationMode
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.0, green: 0.45, blue: 1.0), Color(red: 0.05, green: 0.65, blue: 1.0), Color(red: 0.45, green: 0.85, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(Color.white.opacity(0.14)).frame(width: 280, height: 280).offset(x: 150, y: -320)
            Circle().fill(Color(red: 0.0, green: 0.78, blue: 0.85).opacity(0.18)).frame(width: 220, height: 220).offset(x: -160, y: 300)
            VStack(spacing: 16) {
                ZStack { Circle().fill(Color.white.opacity(0.18)).frame(width: 84, height: 84); Circle().stroke(Color.white.opacity(0.45), lineWidth: 1).frame(width: 84, height: 84); Image(systemName: "arrow.down.circle.fill").font(.system(size: 44)).foregroundColor(.white) }
                Text((zh ? "发现新版本 " : "New version ") + version).font(.system(size: 26, weight: .bold)).foregroundColor(.white)
                Text((zh ? "当前版本 " : "Current version ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.5")).foregroundColor(.white.opacity(0.8))
                ScrollView { Text(notes).foregroundColor(.white).frame(maxWidth: .infinity, alignment: .leading) }
                    .padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.16))).overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.4), lineWidth: 1))
                Link(destination: URL(string: link)!) { Text(zh ? "更新" : "Update").font(.headline).foregroundColor(Color(red: 0.0, green: 0.3, blue: 0.9)).frame(maxWidth: .infinity).padding(.vertical, 16).background(Capsule().fill(Color.white.opacity(0.92))) }
                Button { presentationMode.wrappedValue.dismiss() } label: { Text(zh ? "关闭" : "Close").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 16).background(Capsule().fill(Color.white.opacity(0.18))).overlay(Capsule().stroke(Color.white.opacity(0.45), lineWidth: 1)) }
            }
            .padding(24)
        }
    }
}
struct QuakeSMSView: UIViewControllerRepresentable {
    var recipients: [String]
    var bodyText: String
    @Environment(\.presentationMode) private var presentationMode
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let vc = MFMessageComposeViewController()
        vc.recipients = recipients
        vc.body = bodyText
        vc.messageComposeDelegate = context.coordinator
        return vc
    }
    func updateUIViewController(_ vc: MFMessageComposeViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        var parent: QuakeSMSView
        init(_ parent: QuakeSMSView) { self.parent = parent }
        func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) { parent.presentationMode.wrappedValue.dismiss() }
    }
}
struct EmergencyContactPicker: UIViewControllerRepresentable {
    var onPick: (String, String) -> Void
    @Environment(\.presentationMode) private var presentationMode
    func makeUIViewController(context: Context) -> CNContactPickerViewController {
        let vc = CNContactPickerViewController()
        vc.delegate = context.coordinator
        vc.displayedPropertyKeys = [CNContactPhoneNumbersKey]
        return vc
    }
    func updateUIViewController(_ vc: CNContactPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    final class Coordinator: NSObject, CNContactPickerDelegate {
        var parent: EmergencyContactPicker
        init(_ parent: EmergencyContactPicker) { self.parent = parent }
        func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
            let name = [contact.familyName, contact.givenName].joined()
            if let phone = contact.phoneNumbers.first?.value.stringValue { parent.onPick(name.isEmpty ? phone : name, phone) }
            parent.presentationMode.wrappedValue.dismiss()
        }
        func contactPickerDidCancel(_ picker: CNContactPickerViewController) { parent.presentationMode.wrappedValue.dismiss() }
    }
}
struct CV7: View {
    @ObservedObject var lang: LanguageManager
    @ObservedObject private var compass = CM7.shared
    @State private var copiedCoords = false
    @State private var copiedPlace = false
    @State private var targetHeading: Double? = nil
    @AppStorage("compass.tubeLevel") private var tubeLevel = false
    @AppStorage("compass.mileSpeed") private var mileSpeed = false
    @AppStorage("compass.quakeAlert") private var quakeAlert = true
    @State private var showQuakes = false
    @State private var showQuakeDistance = false
    @State private var quakeCustom = ""
    @State private var quakeRadius = UserDefaults.standard.double(forKey: "quake.radius") == 0 ? 500.0 : UserDefaults.standard.double(forKey: "quake.radius")
    @State private var quakeItems: [String] = []
    @State private var quakeAlertText = ""
    @State private var showQuakeAlert = false
    @State private var quakePollTimer: Timer?
    @State private var quakeCountdown = 45
    @State private var interfaceCorrection = 0.0
    @State private var showEmergencyContacts = false
    @State private var emergencyContacts: [String] = UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []
    @State private var newContactName = ""
    @State private var newContactPhone = ""
    @State private var showContactPicker = false
    @State private var showQuakeSMS = false
    @State private var showQuakeOffWarning = false
    @State private var showWeatherNotify = false
    @StateObject private var quakeFlash = SOSFlash()
    @StateObject private var quakeTicker = QuakeSecondTicker()
    private func saveEmergencyContacts() { UserDefaults.standard.set(emergencyContacts, forKey: "quake.emergencyContacts") }
    private var quakeSMSText: String {
        let quake = (UserDefaults.standard.string(forKey: "quake.island") ?? "").replacingOccurrences(of: "距你", with: "距我")
        let place = compass.place == "—" ? "" : compass.place
        let smsCoord = gcj02Coordinate(CLLocationCoordinate2D(latitude: compass.latitude, longitude: compass.longitude))
        let coords = compass.latitude == 0 && compass.longitude == 0 ? "" : (lang.lang == .zh ? "\n经纬度：\(smsCoord.latitude >= 0 ? "北纬" : "南纬")\(String(format: "%.5f", abs(smsCoord.latitude)))° \(smsCoord.longitude >= 0 ? "东经" : "西经")\(String(format: "%.5f", abs(smsCoord.longitude)))°" : "\nLocation \(place)\nCoordinates \(String(format: "%.5f, %.5f", smsCoord.latitude, smsCoord.longitude))")
        let timeFormatter = DateFormatter(); timeFormatter.locale = Locale(identifier: lang.lang == .zh ? "zh_CN" : "en_US"); timeFormatter.dateFormat = lang.lang == .zh ? "yyyy年M月d日 HH:mm" : "MMM d, yyyy HH:mm"
        let wind = (lang.lang == .zh ? "\n风：\(Int(compass.windSpeed.rounded()))公里/时\n阵风：\(Int(compass.windGust.rounded()))公里/时\n方向：\(Int(compass.windDir.rounded()))°\n时间：" : "\nWind \(Int(compass.windSpeed.rounded())) km/h\nGust \(Int(compass.windGust.rounded())) km/h\nDir \(Int(compass.windDir.rounded()))°\nTime ") + timeFormatter.string(from: Date())
        let altitudePressure = lang.lang == .zh ? "\n海拔：\(Int(compass.altitude.rounded()))米\n气压：\(String(format: "%.1f", compass.pressure))hPa" : "\nAltitude \(Int(compass.altitude.rounded())) m\nPressure \(String(format: "%.1f", compass.pressure)) hPa"
        let weather = compass.weatherText.isEmpty ? altitudePressure + wind : "\n" + wt7 + "\n" + wd7 + altitudePressure + wind
        if lang.lang == .zh { return "\(quake)\n地震震源深度：\(UserDefaults.standard.string(forKey: "quake.depth") ?? "")公里\n地震经纬度：北纬\(String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lat"))) 东经\(String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lon")))\n\(quakeCountdown > 1 ? "地震波还有：\(quakeCountdown)秒到达" : "地震波已到达！")\n\(place.isEmpty ? "" : "我现在在\(place)，")请注意安全。\n地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯。\(coords)\(weather)" }
        return "\(quake).\n\(quakeCountdown > 1 ? "Earthquake wave arrives in \(quakeCountdown) seconds!" : "Earthquake wave has arrived!")\n\(place.isEmpty ? "" : "I am at \(place). ")Stay safe, keep away from glass and tall objects.\(coords)\(weather)"
    }
    private func updateInterfaceCorrection() {
        switch UIApplication.shared.windows.first?.windowScene?.interfaceOrientation {
        case .landscapeRight: interfaceCorrection = 90
        case .landscapeLeft: interfaceCorrection = -90
        case .portraitUpsideDown: interfaceCorrection = 180
        default: interfaceCorrection = 0
        }
    }
    private var bubbleOffset: CGSize {
        let x = -compass.tiltX * 160, y = compass.tiltY * 160
        switch interfaceCorrection {
        case 90: return CGSize(width: max(-38, min(38, -y)), height: max(-38, min(38, x)))
        case -90: return CGSize(width: max(-38, min(38, y)), height: max(-38, min(38, -x)))
        case 180: return CGSize(width: max(-38, min(38, -x)), height: max(-38, min(38, -y)))
        default: return CGSize(width: max(-38, min(38, x)), height: max(-38, min(38, y)))
        }
    }
    private var tv8: Bool { abs(compass.tiltY) >= abs(compass.tiltX) && abs(compass.tiltZ) < 0.08 }
    private var ta7: Double { if abs(compass.tiltX) > 3.0 / 4.0 && abs(compass.tiltX) > abs(compass.tiltY) { var a = atan2(compass.tiltY, compass.tiltX) * 180 / Double.pi; if a > 90 { a -= 180 }; if a < -90 { a += 180 }; return a }; if abs(compass.tiltY) > 3.0 / 4.0 && abs(compass.tiltY) > abs(compass.tiltX) { return (compass.tiltY < 0 ? atan2(compass.tiltX, -compass.tiltY) : atan2(-compass.tiltX, compass.tiltY)) * 180 / Double.pi }; if compass.tiltAngle > 130 { return (abs(compass.tiltY) >= abs(compass.tiltX) ? compass.tiltY : compass.tiltX) < 0 ? -(180 - compass.tiltAngle) : 180 - compass.tiltAngle }; return (abs(compass.tiltY) >= abs(compass.tiltX) ? compass.tiltY : compass.tiltX) < 0 ? -compass.tiltAngle : compass.tiltAngle }
    private var hd7: Double {
        guard let t = targetHeading else { return 0 }
        var d = t - compass.heading
        while d > 180 { d -= 360 }
        while d < -180 { d += 360 }
        return d
    }
    private func tt7(_ t: Double) -> String { let dev: Double = hd7; let aligned: Bool = abs(dev) < 3; if lang.lang == .zh { return aligned ? "目标 \(Int(t))° · 已对准" : "目标 \(Int(t))° · 偏离 \(Int(abs(dev)))°，向\(dev > 0 ? "右" : "左")转" }; return aligned ? "Target \(Int(t))° · Aligned" : "Target \(Int(t))° · Off by \(Int(abs(dev)))°, turn \(dev > 0 ? "right" : "left")" }
    var placeText: String = "—"
    private func dirName(_ az: Double) -> String { let zh = ["北","北偏东","东北","东偏北","东","东偏南","东南","南偏东","南","南偏西","西南","西偏南","西","西偏北","西北","北偏西"]; let en = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"]; let idx = Int((az + 45.0 / 4.0) / (45.0 / 2.0)) % 16; return lang.lang == .zh ? zh[idx] : en[idx] }
    private var sun: (rise: String, set: String, length: String, riseAz: Double, setAz: Double, golden: String, curAz: Double, curAlt: Double)? {
        let lat = compass.latitude, lon = compass.longitude
        if lat == 0 && lon == 0 { return nil }
        let cal = Calendar.current
        let now = Date()
        let doy = Double(cal.ordinality(of: .day, in: .year, for: now) ?? 1)
        let gamma = 2 * Double.pi / 365 * (doy - 1)
        let eqtime = 229.18 * (0.000075 + 0.001868 * cos(gamma) - 0.032077 * sin(gamma) - 0.014615 * cos(2 * gamma) - 0.040849 * sin(2 * gamma))
        let decl = 0.006918 - 0.399912 * cos(gamma) + 0.070257 * sin(gamma) - 0.006758 * cos(2 * gamma) + 0.000907 * sin(2 * gamma) - 0.002697 * cos(3 * gamma) + 0.00148 * sin(3 * gamma)
        let latRad = lat * Double.pi / 180
        let cosHA = cos(90.833 * Double.pi / 180) / (cos(latRad) * cos(decl)) - tan(latRad) * tan(decl)
        if cosHA < -1 || cosHA > 1 { return nil }
        let ha = acos(cosHA) * 180 / Double.pi
        let tz = Double(TimeZone.current.secondsFromGMT(for: now)) / 60
        func fmt(_ mins: Double) -> String { var m = Int(mins.rounded()) % 1440; if m < 0 { m += 1440 }; return String(format: "%02d:%02d", m / 60, m % 60) }
        let riseMin = 720 - 4 * (lon + ha) - eqtime + tz
        let setMin = 720 - 4 * (lon - ha) - eqtime + tz
        let alt = -0.833 * Double.pi / 180
        let cosAz = (sin(decl) - sin(alt) * sin(latRad)) / (cos(alt) * cos(latRad))
        let az = acos(min(1, max(-1, cosAz))) * 180 / Double.pi
        let len = Int((setMin - riseMin).rounded())
        let comps = cal.dateComponents([.hour, .minute], from: now)
        let localMin = Double((comps.hour ?? 0) * 60 + (comps.minute ?? 0))
        let haNow = (localMin + eqtime + 4 * lon - tz) / 4 - 180
        let haRad = haNow * Double.pi / 180
        let curAlt = asin(sin(decl) * sin(latRad) + cos(decl) * cos(latRad) * cos(haRad)) * 180 / Double.pi
        var curAz = atan2(sin(haRad), cos(haRad) * sin(latRad) - tan(decl) * cos(latRad)) * 180 / Double.pi + 180
        if curAz >= 360 { curAz -= 360 }
        return (fmt(riseMin), fmt(setMin), String(format: "%d:%02d", len / 60, len % 60), az, 360 - az, fmt(setMin - 46), curAz, curAlt)
    }
    private var moon: (rise: String, set: String, phase: String, riseDir: String, setDir: String)? {
        if compass.latitude == 0 && compass.longitude == 0 { return nil }
        let synodic = 29.530588853
        let known = Date(timeIntervalSince1970: 947182440)
        var age = Date().timeIntervalSince(known) / 86400
        age = age.truncatingRemainder(dividingBy: synodic)
        if age < 0 { age += synodic }
        func fmt(_ mins: Double) -> String { var m = Int(mins.rounded()) % 1440; if m < 0 { m += 1440 }; return String(format: "%02d:%02d", m / 60, m % 60) }
        let rise = 360 + age * 50.47
        let namesZh = ["新月", "娥眉月", "上弦月", "盈凸月", "满月", "亏凸月", "下弦月", "残月"]
        let namesEn = ["New", "Crescent", "First Quarter", "Gibbous", "Full", "Gibbous", "Last Quarter", "Crescent"]
        let idx = Int((age / synodic * 8).rounded()) % 8
        let cal = Calendar.current; let doy = Double(cal.ordinality(of: .day, in: .year, for: Date()) ?? 1)
        let sunLon = (280.46 + 0.9856474 * doy).truncatingRemainder(dividingBy: 360)
        let moonLon = (sunLon + age * 360 / synodic) * Double.pi / 180
        let moonDec = asin(sin(23.44 * Double.pi / 180) * sin(moonLon))
        let latRad = compass.latitude * Double.pi / 180
        let cosAz = sin(moonDec) / cos(latRad)
        let riseAz = acos(min(1, max(-1, cosAz))) * 180 / Double.pi
        return (fmt(rise), fmt(rise + 745), lang.lang == .zh ? namesZh[idx] : namesEn[idx], dirName(riseAz), dirName(360 - riseAz))
    }

    private var galaxy: (dir: String, az: Double, best: String, alt: Double)? {
        let lat = compass.latitude, lon = compass.longitude
        if lat == 0 && lon == 0 { return nil }
        let now = Date()
        let jd = now.timeIntervalSince1970 / 86400 + 2440587.5
        let t = (jd - 2451545.0) / 36525
        var gmst = 280.46061837 + 360.98564736629 * (jd - 2451545.0) + 0.000387933 * t * t
        gmst = gmst.truncatingRemainder(dividingBy: 360); if gmst < 0 { gmst += 360 }
        var lst = gmst + lon; lst = lst.truncatingRemainder(dividingBy: 360); if lst < 0 { lst += 360 }
        let ra = 266.405, dec = -28.936
        var ha = lst - ra; while ha > 180 { ha -= 360 }; while ha < -180 { ha += 360 }
        let latRad = lat * Double.pi / 180, decRad = dec * Double.pi / 180, haRad = ha * Double.pi / 180
        let alt = asin(sin(decRad) * sin(latRad) + cos(decRad) * cos(latRad) * cos(haRad)) * 180 / Double.pi
        var az = atan2(sin(haRad), cos(haRad) * sin(latRad) - tan(decRad) * cos(latRad)) * 180 / Double.pi + 180
        if az >= 360 { az -= 360 }; if az < 0 { az += 360 }
        var diff = ra - lst; while diff < 0 { diff += 360 }
        let bestDate = now.addingTimeInterval(diff / 15 * 3600)
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        let dirsZh = ["北","北偏东","东北","东偏北","东","东偏南","东南","南偏东","南","南偏西","西南","西偏南","西","西偏北","西北","北偏西"]
        let dirsEn = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let idx = Int((az + 45.0 / 4.0) / (45.0 / 2.0)) % 16
        return (lang.lang == .zh ? dirsZh[idx] : dirsEn[idx], az, f.string(from: bestDate), alt)
    }
    func fq7() { guard let url = URL(string: NCVault.s(16227)) else { return };
URLSession.shared.dataTask(with: url) { data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return };
var items: [String] = [];
for i in 1...20 { if let it = obj["No\(i)"] as? [String: Any], let loc = it["location"] as? String, let mag = it["magnitude"] as? String, let time = it["time"] as? String, let depth = it["depth"] as? String, let lat = it["latitude"] as? String, let lon = it["longitude"] as? String { items.append("\(loc)  \(mag)级\n\(time)") } };
DispatchQueue.main.async { quakeItems = items };
if quakeAlert { CM7.shared.handleQuakeData(data) };
if let u2 = URL(string: NCVault.s(16228)) { URLSession.shared.dataTask(with: u2) { d2, _, _ in guard let d2 = d2, let o2 = try? JSONSerialization.jsonObject(with: d2) as? [String: Any], let feats = o2["features"] as? [[String: Any]] else { return };
var extra: [String] = [];
for f in feats.prefix(10) { if let props = f["properties"] as? [String: Any], let place = props["place"] as? String, let mag = props["mag"] as? Double { extra.append("\(place)  \(mag)级") } };
DispatchQueue.main.async { quakeItems = items + extra;
 } }.resume() } }.resume() }
    private var wt7: String { lang.lang == .zh ? compass.weatherText : weatherNameEn(compass.weatherText) }
    private var wd7: String { let base = lang.lang == .zh ? compass.weatherDetail : compass.weatherDetail.replacingOccurrences(of: "湿度", with: "Humidity").replacingOccurrences(of: "降水量", with: "Rain").replacingOccurrences(of: "西南风", with: "SW wind").replacingOccurrences(of: "西北风", with: "NW wind").replacingOccurrences(of: "东南风", with: "SE wind").replacingOccurrences(of: "东北风", with: "NE wind").replacingOccurrences(of: "南风", with: "S wind").replacingOccurrences(of: "北风", with: "N wind").replacingOccurrences(of: "西风", with: "W wind").replacingOccurrences(of: "东风", with: "E wind").replacingOccurrences(of: "无风向", with: "No wind direction").replacingOccurrences(of: "微风", with: "light breeze").replacingOccurrences(of: "级", with: " force"); let aqi = compass.aqi >= 0 ? (lang.lang == .zh ? "\n空气质量 \(Int(compass.aqi.rounded()))" : "\nAQI \(Int(compass.aqi.rounded()))") : ""; let uv = compass.uvIndex >= 0 ? (lang.lang == .zh ? "\n紫外线 \(Int(compass.uvIndex.rounded()))" : "\nUV \(Int(compass.uvIndex.rounded()))") : ""; let feels = compass.feelsLike > -900 ? (lang.lang == .zh ? "\n体感温度 \(Int(compass.feelsLike.rounded()))°" : "\nFeels like \(Int(compass.feelsLike.rounded()))°") : ""; let vis = compass.visibilityKm >= 0 ? (lang.lang == .zh ? "\n能见度 \(String(format: "%.1f", compass.visibilityKm))公里" : "\nVisibility \(String(format: "%.1f", compass.visibilityKm)) km") : ""; return base + aqi + uv + feels + vis }
    private var direction: String {
        let dirsZh = ["北","北偏东","东北","东偏北","东","东偏南","东南","南偏东","南","南偏西","西南","西偏南","西","西偏北","西北","北偏西"]
        let dirsEn = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let idx = Int((compass.heading + 45.0 / 4.0) / (45.0 / 2.0)) % 16
        return lang.lang == .zh ? dirsZh[idx] : dirsEn[idx]
    }
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85)], startPoint:.top, endPoint:.bottom).ignoresSafeArea()
            ScrollView {
            VStack(spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    Text(lang.lang == .zh ? "指南针" : "Compass").font(.system(size:28, weight:.bold)).foregroundColor(.white)
                    Spacer(minLength: 0)
                    Button { showWeatherNotify = true } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "bell.badge.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text(lang.lang == .zh ? "天气预报通知" : "Weather Alerts")
                                .font(.system(size: 14, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.22)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.55), lineWidth: 1))
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Button { showQuakeDistance = true } label: { Image(systemName: "gearshape.fill").foregroundColor(.yellow).multilineTextAlignment(.center).frame(maxWidth:.infinity,alignment:.center).frame(width: 34) }
                        Text(lang.lang == .zh ? "地震预警" : "Quake Alert").font(.system(size: 15, weight: .semibold)).foregroundColor(.white).lineLimit(1).fixedSize(horizontal: true, vertical: false).offset(x: 0)
                        Spacer()
                        Toggle("", isOn: Binding(get: { quakeAlert }, set: { value in if value { quakeAlert = true } else { showQuakeOffWarning = true } })).labelsHidden().accentColor(.red).scaleEffect(1.0)
                    }
                    HStack(spacing: 6) {
                        Button(lang.lang == .zh ? "模拟" : "Test") { QuakeSound.shared.stop(); quakeCountdown = 20; UserDefaults.standard.set("四川雅安 5.3级 距你320公里", forKey: "quake.island"); UserDefaults.standard.set(20, forKey: "quake.countdown"); UserDefaults.standard.set(Date().timeIntervalSince1970 + 20, forKey: "quake.end"); UserDefaults.standard.removeObject(forKey: "quake.alerted"); UserDefaults.standard.set(false,forKey:"quake.arrivedPosted"); UserDefaults.standard.set(false,forKey:"quake.arrivedNotified"); showQuakeAlert = true; postQuakeNotification("四川雅安 5.3级 距你320公里", 20); CM7.shared.pushIsland(force: true); MN7.shared.stopSpeakingForQuake();  quakeAlertText = "四川雅安 5.3级 距你320公里 \(quakeCountdown)秒后到达 地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯" }.font(.system(size: 15, weight: .semibold)).foregroundColor(.yellow).offset(x: 0)
                        Button { showQuakes = true; fq7() } label: {
                            HStack(spacing: 8) {
                                Text(lang.lang == .zh ? "地震信息" : "Quakes").font(.system(size: 15, weight: .semibold)).foregroundColor(.white).offset(x: 0)
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.8))
                            }.contentShape(Rectangle())
                        }
                    }
                    HStack(spacing: 6) {
                        Text(lang.lang == .zh ? "模拟" : "Test").font(.system(size: 15, weight: .semibold)).opacity(0)
                        Button { emergencyContacts = UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []; showEmergencyContacts = true } label: {
                            HStack(spacing: 8) {
                                Text(lang.lang == .zh ? "紧急联系人" : "Emergency").font(.system(size: 15, weight: .semibold)).foregroundColor(.white).offset(x: 0)
                                Spacer()
                                if !emergencyContacts.isEmpty { Text("\(emergencyContacts.count)").font(.system(size: 14, weight: .bold)).foregroundColor(.red).frame(minWidth: 26, minHeight: 26).background(Circle().fill(Color.white)) }
                                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundColor(.white.opacity(0.8))
                            }.contentShape(Rectangle())
                        }
                    }
                }
                .padding(.horizontal, 6).padding(.vertical, 8)
                .frame(width: UIScreen.main.bounds.width < UIScreen.main.bounds.height ? 190 : 230)
                .background(RoundedRectangle(cornerRadius: 22).fill(LinearGradient(colors: [Color(red: 0.85, green: 0.08, blue: 0.10), Color(red: 0.45, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom)))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.45), lineWidth: 1)).frame(width: 0, height: 0).opacity(0)
                }
                ZStack {
                    Circle().fill(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green.opacity(0.55) : Color.white.opacity(0.18)).frame(width: 110, height: 110).overlay(Circle().stroke(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green : Color.white.opacity(0.9), lineWidth: 1.5))
                    Circle().stroke(!tubeLevel && compass.tiltAngle < 0.5 ? Color.green : Color.white.opacity(0.7), lineWidth: 1).frame(width: 56, height: 56)
                    Rectangle().fill(Color.white.opacity(0.8)).frame(width: 1, height: 150)
                    Rectangle().fill(Color.white.opacity(0.8)).frame(width: 150, height: 1)
                    if tubeLevel {
                        Circle().fill(abs(ta7) < 0.5 ? Color.green : Color.black.opacity(0.55)).frame(width: 110, height: 110).overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                        ZStack {
                            HStack { Rectangle().fill(Color.white).frame(width: 10, height: 2); Spacer(); Rectangle().fill(Color.white).frame(width: 10, height: 2) }.frame(width: 108)
                            Text("\(Int(ta7.rounded()))°").font(.system(size: 44, weight: .light)).foregroundColor(.white)
                        }.rotationEffect(.degrees((sqrt(compass.tiltX * compass.tiltX + compass.tiltY * compass.tiltY) > 0.35 ? -atan2(compass.tiltX, -compass.tiltY) * 180 / Double.pi : 0) + interfaceCorrection))
                    } else {
                        Circle().fill(compass.tiltAngle < 0.5 ? Color.green : Color(red: 0.0, green: 0.9, blue: 0.6)).frame(width: 34, height: 34).overlay(Circle().stroke(Color.white, lineWidth: 1.5)).offset(bubbleOffset)
                    }
                    ZStack {
                        ForEach(0..<180) { i in
                            Rectangle().fill(Color.white).frame(width: i % 15 == 0 ? 3 : 1, height: i % 15 == 0 ? 20 : 13).offset(y: -132).rotationEffect(.degrees(Double(i) * 2))
                        }
                        Text("0").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 0)).offset(y: -164).rotationEffect(.degrees(0))
                        Text("30").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 30)).offset(y: -164).rotationEffect(.degrees(30))
                        Text("60").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 60)).offset(y: -164).rotationEffect(.degrees(60))
                        Text("90").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 90)).offset(y: -164).rotationEffect(.degrees(90))
                        Text("120").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 120)).offset(y: -164).rotationEffect(.degrees(120))
                        Text("150").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 150)).offset(y: -164).rotationEffect(.degrees(150))
                        Text("180").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 180)).offset(y: -164).rotationEffect(.degrees(180))
                        Text("210").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 210)).offset(y: -164).rotationEffect(.degrees(210))
                        Text("240").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 240)).offset(y: -164).rotationEffect(.degrees(240))
                        Text("270").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 270)).offset(y: -164).rotationEffect(.degrees(270))
                        Text("300").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 300)).offset(y: -164).rotationEffect(.degrees(300))
                        Text("330").font(.system(size: 17)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 330)).offset(y: -164).rotationEffect(.degrees(330))
                        Text(lang.lang == .zh ? "北" : "N").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 0)).offset(y: -92).rotationEffect(.degrees(0))
                        Text(lang.lang == .zh ? "东" : "E").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 90)).offset(y: -92).rotationEffect(.degrees(90))
                        Text(lang.lang == .zh ? "南" : "S").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 180)).offset(y: -92).rotationEffect(.degrees(180))
                        Text(lang.lang == .zh ? "西" : "W").font(.system(size: 30, weight: .medium)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - 270)).offset(y: -92).rotationEffect(.degrees(270))
                        Image(systemName: "triangle.fill").font(.system(size: 14)).foregroundColor(.red).offset(y: -148)
                        if let sun = sun {
                            Image(systemName: "sunrise.fill").font(.system(size: 22)).foregroundColor(.orange).offset(y: -118).rotationEffect(.degrees(sun.riseAz))
                            Image(systemName: "sunset.fill").font(.system(size: 22)).foregroundColor(.orange).offset(y: -118).rotationEffect(.degrees(sun.setAz))
                            Image(systemName: "moon.fill").font(.system(size: 24)).foregroundColor(.white).rotationEffect(.degrees(compass.heading - (sun.curAz + 180).truncatingRemainder(dividingBy: 360))).offset(y: -118).rotationEffect(.degrees((sun.curAz + 180).truncatingRemainder(dividingBy: 360)))
                            Image(systemName: "sun.max.fill").font(.system(size: 30)).foregroundColor(.yellow).offset(y: -118).rotationEffect(.degrees(sun.curAz))
                        }
                        if let galaxy = galaxy {
                            Image(systemName: "sparkles").font(.system(size: 24)).foregroundColor(Color(red: 0.75, green: 0.9, blue: 1.0)).offset(y: -118).rotationEffect(.degrees(galaxy.az))
                        }
                    }.rotationEffect(.degrees(-compass.heading)).compatAnimation(nil, value: compass.heading)
                    if targetHeading != nil && abs(hd7) > 0.5 {
                        Path { p in
                            p.addArc(center: CGPoint(x: 140, y: 140), radius: 117, startAngle: .degrees(-90), endAngle: .degrees(-90 + hd7), clockwise: hd7 < 0)
                            p.addArc(center: CGPoint(x: 140, y: 140), radius: 68, startAngle: .degrees(-90 + hd7), endAngle: .degrees(-90), clockwise: hd7 > 0)
                            p.closeSubpath()
                        }.fill(Color.orange.opacity(0.55)).frame(width: 280, height: 280)
                    }
                    Rectangle().fill(Color.white).frame(width: 4, height: 42).offset(y: -166)
                    if let t = targetHeading {
                        Image(systemName: "triangle.fill").font(.system(size: 20)).foregroundColor(.red).rotationEffect(.degrees(180)).offset(y: -131).rotationEffect(.degrees(hd7))
                        Text("\(Int(t))°").font(.system(size: 17, weight: .bold)).foregroundColor(.red).rotationEffect(.degrees(-hd7)).offset(y: -190).rotationEffect(.degrees(hd7))
                        Text("\(Int(abs(hd7)))°").font(.system(size: 15, weight: .bold)).foregroundColor(.white).padding(.horizontal, 8).padding(.vertical, 3).background(Color.orange).clipShape(Capsule()).rotationEffect(.degrees(hd7 / 2)).offset(y: -178).rotationEffect(.degrees(hd7 / 2))
                    }
                }
                .frame(width: 340, height: 340)
                .contentShape(Circle())
                .onTapGesture {
                    if targetHeading == nil { targetHeading = compass.heading } else { targetHeading = nil }
                }
                Text("\(Int(compass.heading))°").font(.system(size: 56, weight: .semibold)).foregroundColor(.white).frame(maxWidth: .infinity, alignment: .center).compatAnimation(nil, value: compass.heading)
                ZStack {
                    VStack(spacing: 10) { Text(direction).font(.system(size: 23, weight: .semibold)).foregroundColor(.white).compatAnimation(nil, value: compass.heading).compatAnimation(nil, value: direction); Text((tubeLevel ? abs(ta7) : compass.tiltAngle) < 0.5 ? (lang.lang == .zh ? (tubeLevel && tv8 ? "已垂直" : "已水平") : (tubeLevel && tv8 ? "Vertical" : "Level")) : (lang.lang == .zh ? "倾角 \(String(format: "%.1f", tubeLevel ? abs(ta7) : compass.tiltAngle))°" : "Tilt \(String(format: "%.1f", tubeLevel ? abs(ta7) : compass.tiltAngle))°")).font(.system(size: 23, weight: .semibold)).foregroundColor((tubeLevel ? abs(ta7) : compass.tiltAngle) < 0.5 ? .green : .white) }
                    HStack { Spacer(); HStack(spacing: 0) {
                        Button { tubeLevel = false } label: { Text(lang.lang == .zh ? "牛眼" : "Bull").font(.system(size: 13, weight: .semibold)).foregroundColor(tubeLevel ? .white : .black).frame(width: 52, height: 28).background(tubeLevel ? Color.clear : Color.white).clipShape(Capsule()) }
                        Button { tubeLevel = true } label: { Text(lang.lang == .zh ? "管式" : "Tube").font(.system(size: 13, weight: .semibold)).foregroundColor(tubeLevel ? .black : .white).frame(width: 52, height: 28).background(tubeLevel ? Color.white : Color.clear).clipShape(Capsule()) }
                    }.padding(2).background(Color.white.opacity(0.25)).clipShape(Capsule()).overlay(Capsule().stroke(LinearGradient(colors: [Color.white.opacity(0.85), Color(red: 0.75, green: 0.88, blue: 1.0).opacity(0.45), Color.white.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 3)) }
                }
                ZStack { HStack { VStack(alignment: .leading, spacing: 2) { Image(systemName: compass.weatherIcon).font(.system(size: 48)).foregroundColor(.white);
Text(wt7).multilineTextAlignment(.leading).font(.system(size: 18, weight: .semibold)).foregroundColor(.white);
Text(wd7)
.font(.system(size: 15, weight: .semibold))
.foregroundColor(.white)
.multilineTextAlignment(.leading)
.lineLimit(nil)
.fixedSize(horizontal: false, vertical: true)
.frame(width: lang.lang == .zh ? 130 : 145, alignment: .leading)
}
.frame(width: lang.lang == .zh ? 130 : 145, alignment: .leading)
.offset(y: -140);
Spacer();
VStack(spacing: 2) { ZStack { Circle().fill(Color.white.opacity(0.12)).frame(width: 72, height: 72);
ForEach(0..<60, id: \.self) { i in Rectangle().fill(Color.white.opacity(0.8)).frame(width: 1, height: 8).offset(y: -42).rotationEffect(.degrees(Double(i) * 6)) };
Text(lang.lang == .zh ? "北" : "N").font(.system(size: 12)).foregroundColor(.white).offset(y: -58);
Text(lang.lang == .zh ? "南" : "S").font(.system(size: 12)).foregroundColor(.white).offset(y: 58);
Text(lang.lang == .zh ? "西" : "W").font(.system(size: 12)).foregroundColor(.white).offset(x: -58);
Text(lang.lang == .zh ? "东" : "E").font(.system(size: 12)).foregroundColor(.white).offset(x: 58);
ZStack { Capsule().fill(Color.white).frame(width: 3, height: 10).offset(y: -41);
Circle().fill(Color.white).frame(width: 12, height: 12).offset(y: -48) }.rotationEffect(.degrees(compass.windDir));
ZStack { Capsule().fill(Color.white).frame(width: 3, height: 10).offset(y: 41);
Image(systemName: "triangle.fill").font(.system(size: 14)).foregroundColor(.white).rotationEffect(.degrees(180)).offset(y: 48) }.rotationEffect(.degrees(compass.windDir));
VStack(spacing: 0) { Text("\(Int(compass.windSpeed.rounded()))").font(.system(size: 20, weight: .bold)).foregroundColor(.white);
Text(lang.lang == .zh ? "公里/时" : "km/h").font(.system(size: 11)).foregroundColor(.white) } }.frame(width: 110, height: 110);
Text(lang.lang == .zh ? "风 \(Int(compass.windSpeed.rounded()))公里/时\n阵风 \(Int(compass.windGust.rounded()))公里/时\n方向 \(Int(compass.windDir.rounded()))°" : "Wind \(Int(compass.windSpeed.rounded())) km/h\nGust \(Int(compass.windGust.rounded())) km/h\nDir \(Int(compass.windDir.rounded()))°").font(.system(size: 18, weight: .semibold)).foregroundColor(.white).multilineTextAlignment(.center).fixedSize().offset(y: 15) }.scaleEffect(0.8).frame(width: 110).offset(x: 100, y: -155);
Spacer() }.frame(height: 12);
EmptyView() }
                if targetHeading != nil { Text(tt7(targetHeading!)).font(.system(size: 22, weight: .bold)).foregroundColor(abs(hd7) < 3 ? .green : .orange).frame(height: 28).offset(y: -36) }
                HStack {
                    ZStack { VStack { Text(lang.lang == .zh ? "速度" : "Speed").font(.system(size: 20)).foregroundColor(.white); Text(mileSpeed ? "\(Int((compass.speedKmh * 0.621371).rounded())) mph" : "\(Int(compass.speedKmh.rounded())) km/h").font(.system(size: 32, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.6) }.frame(maxWidth: .infinity).offset(y: -6); HStack { Spacer(); HStack(spacing: 0) { Button { mileSpeed = false } label: { Text(lang.lang == .zh ? "公里" : "km").font(.system(size: 11, weight: .semibold)).foregroundColor(mileSpeed ? .white : .black).frame(width: 40, height: 22).background(mileSpeed ? Color.clear : Color.white).clipShape(Capsule()) }; Button { mileSpeed = true } label: { Text(lang.lang == .zh ? "英里" : "mi").font(.system(size: 11, weight: .semibold)).foregroundColor(mileSpeed ? .black : .white).frame(width: 40, height: 22).background(mileSpeed ? Color.white : Color.clear).clipShape(Capsule()) } }.padding(2).background(Color.white.opacity(0.25)).clipShape(Capsule()).overlay(Capsule().stroke(Color.white.opacity(0.7), lineWidth: 3)).offset(y: 22) } }
                }.padding().liquidGlass(corner: 20).padding(.top, targetHeading != nil ? -42 : -34)
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "真北" : "True North").foregroundColor(.white); Text(compass.trueHeading >= 0 ? "\(Int(compass.trueHeading))°" : "—").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "磁北" : "Magnetic").foregroundColor(.white); Text("\(Int(compass.magneticHeading))°").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "磁偏角" : "Declination").foregroundColor(.white); Text(compass.trueHeading >= 0 ? String(format: "%.1f°", compass.trueHeading - compass.magneticHeading > 180 ? compass.trueHeading - compass.magneticHeading - 360 : compass.trueHeading - compass.magneticHeading < -180 ? compass.trueHeading - compass.magneticHeading + 360 : compass.trueHeading - compass.magneticHeading) : "—").foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                if let sun = sun {
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "日出" : "Sunrise").foregroundColor(.white); Text("\(sun.rise) \(dirName(sun.riseAz))").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "日落" : "Sunset").foregroundColor(.white); Text("\(sun.set) \(dirName(sun.setAz))").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "黄金时刻" : "Golden Hour").foregroundColor(.white); Text(sun.golden).foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                if let moon = moon {
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "月出" : "Moonrise").foregroundColor(.white); Text("\(moon.rise) \(moon.riseDir)").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "月落" : "Moonset").foregroundColor(.white); Text("\(moon.set) \(moon.setDir)").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "月相" : "Phase").foregroundColor(.white); Text(moon.phase).foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                }
                }
                if let galaxy = galaxy {
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "银河方向" : "Milky Way").foregroundColor(.white); Text("\(galaxy.dir) \(Int(galaxy.az.rounded()))°").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "最佳时间" : "Best Time").foregroundColor(.white); Text(galaxy.best).foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "银河高度" : "Altitude").foregroundColor(.white); Text("\(Int(galaxy.alt.rounded()))°").foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                }
                MetricTapBounce(shrink: 0.98) {
                HStack {
                    VStack { Text(lang.lang == .zh ? "海拔" : "Altitude").foregroundColor(.white); Text("\(Int(compass.altitude)) \(lang.lang == .zh ? "米" : "m")").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "气压" : "Pressure").foregroundColor(.white); Text("\(Int(compass.pressure)) hPa").foregroundColor(.white) }.frame(maxWidth: .infinity)
                    VStack { Text(lang.lang == .zh ? "定位精度" : "Accuracy").foregroundColor(.white); Text("\(Int(max(compass.accuracy,0))) \(lang.lang == .zh ? "米" : "m")").foregroundColor(.white) }.frame(maxWidth: .infinity)
                }.padding().liquidGlass(corner: 20)
                }
                MetricTapBounce(shrink: 0.98) {
                VStack(spacing: 4) {
                    Text(copiedCoords ? (lang.lang == .zh ? "已复制" : "Copied") : (lang.lang == .zh ? "经纬度坐标（点按复制）" : "Coordinates (tap to copy)")).foregroundColor(.white)
                    HStack {
                        VStack { Text(compass.latitude >= 0 ? (lang.lang == .zh ? "北纬" : "N") : (lang.lang == .zh ? "南纬" : "S")).foregroundColor(.white); Text(String(format: "%.5f°", abs(gcj02Coordinate(CLLocationCoordinate2D(latitude: compass.latitude, longitude: compass.longitude)).latitude))).lineLimit(1).fixedSize(horizontal: false, vertical: true).foregroundColor(.white) }.frame(maxWidth: .infinity)
                        VStack { Text(compass.longitude >= 0 ? (lang.lang == .zh ? "东经" : "E") : (lang.lang == .zh ? "西经" : "W")).foregroundColor(.white); Text(String(format: "%.5f°", abs(gcj02Coordinate(CLLocationCoordinate2D(latitude: compass.latitude, longitude: compass.longitude)).longitude))).lineLimit(1).fixedSize(horizontal: false, vertical: true).foregroundColor(.white) }.frame(maxWidth: .infinity)
                    }
                }.padding().liquidGlass(corner: 20)
                .contentShape(Rectangle())
                .onTapGesture {
                    UIPasteboard.general.string = String(format: "%.6f, %.6f", gcj02Coordinate(CLLocationCoordinate2D(latitude: compass.latitude, longitude: compass.longitude)).latitude, gcj02Coordinate(CLLocationCoordinate2D(latitude: compass.latitude, longitude: compass.longitude)).longitude)
                    copiedCoords = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedCoords = false }
                }
                }
                MetricTapBounce(shrink: 0.98) {
                HStack { VStack(alignment: .leading) { Text(copiedPlace ? (lang.lang == .zh ? "已复制" : "Copied") : (lang.lang == .zh ? "位置（点按复制）" : "Place (tap to copy)")).foregroundColor(.white); Text(placeText != "—" ? placeText : compass.place).foregroundColor(.white) }; Spacer() }.padding().liquidGlass(corner: 20)
                .contentShape(Rectangle())
                .onTapGesture {
                    UIPasteboard.general.string = placeText != "—" ? placeText : compass.place
                    copiedPlace = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedPlace = false }
                }
                }
                Button { compass.start() } label: { Label(lang.lang == .zh ? "刷新定位" : "Refresh Location", systemImage: "location.circle").frame(maxWidth: .infinity).contentShape(Rectangle()) }.padding().foregroundColor(.white).background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color(red: 0.35, green: 0.65, blue: 1.0), Color(red: 0.0, green: 0.35, blue: 0.95)], startPoint: .top, endPoint: .bottom)))
            }.padding()
            }
        }
        .onAppear { updateInterfaceCorrection(); compass.start(); quakePollTimer?.invalidate(); quakePollTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in if quakeAlert { fq7() } }; if quakeItems.isEmpty { quakeItems = UserDefaults.standard.stringArray(forKey: "quakeHistory") ?? [] }; if quakeAlert { fq7() } }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { updateInterfaceCorrection() } }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("quakeAlertStarted"))) { _ in
            QuakeSound.shared.stop()
            quakeCountdown = UserDefaults.standard.integer(forKey: "quake.countdown")
            quakeAlertText = UserDefaults.standard.string(forKey: "quake.island") ?? ""
            showQuakeAlert = true
            MN7.shared.stopSpeakingForQuake()
        }
        .overlay(Group { if showQuakeOffWarning { ZStack { Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { showQuakeOffWarning = false }; VStack(spacing: 16) { HStack(spacing: 8) { Image(systemName: "exclamationmark.triangle.fill").font(.title2).foregroundColor(.yellow); Text(lang.lang == .zh ? "警告！" : "Warning!").font(.system(size:20, weight:.bold)).foregroundColor(.white) }; Text(lang.lang == .zh ? "为了你的人身安全，你是否关闭地震预警提醒！" : "For your safety, do you want to turn off earthquake alerts?").font(.headline).foregroundColor(.white).multilineTextAlignment(.center); HStack(spacing: 12) { Button { quakeAlert = false; showQuakeOffWarning = false } label: { Text(lang.lang == .zh ? "是的" : "Yes").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 13).background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.22))) }; Button { showQuakeOffWarning = false } label: { Text(lang.lang == .zh ? "否" : "No").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 13).background(RoundedRectangle(cornerRadius: 24).fill(Color.white)) } } }.padding(22).frame(maxWidth: 330).background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color(red: 0.85, green: 0.08, blue: 0.10), Color(red: 0.45, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom))).overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white.opacity(0.45), lineWidth: 1)).shadow(radius: 18) } } })
        .fullScreenCover(isPresented: $showQuakeAlert) { ZStack { Color.clear.onReceive(quakeTicker.$now) { _ in if showQuakeAlert { quakeCountdown = UserDefaults.standard.integer(forKey: "quake.countdown");
if quakeCountdown == 0 { QuakeSound.shared.play() } else { try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers]); try? AVAudioSession.sharedInstance().setActive(true); QuakeSound.shared.beep() };
AudioServicesPlayAlertSound(kSystemSoundID_Vibrate);
UINotificationFeedbackGenerator().notificationOccurred(.error) } };
LinearGradient(colors: [Color.red, Color(red: 0.6, green: 0, blue: 0)], startPoint: .top, endPoint: .bottom).ignoresSafeArea();
ScrollView { VStack(spacing: 16) { Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 70)).foregroundColor(.white);
Text(lang.lang == .zh ? "地震预警" : "Earthquake Alert").font(.system(size: 44, weight: .bold)).foregroundColor(.white);
Text(UserDefaults.standard.string(forKey: "quake.island") ?? "").font(.system(size:20, weight:.bold)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal,16);
Text(lang.lang == .zh ? "地震震源深度：" + (UserDefaults.standard.string(forKey: "quake.depth") ?? "") + "公里" : "Depth: " + (UserDefaults.standard.string(forKey: "quake.depth") ?? "") + " km").foregroundColor(.white);
Text(lang.lang == .zh ? "地震经纬度：北纬" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lat")) + " 东经" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lon")) : "Epicenter: " + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lat")) + ", " + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lon"))).foregroundColor(.white);
QuakeCountdownText(lang: lang);
Text(lang.lang == .zh ? "地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯" : "Stay calm, take cover, then evacuate. Protect your head. Do not use elevators.").font(.system(size:20, weight:.bold)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal, 24).foregroundColor(.white).multilineTextAlignment(.center).padding();
Button { if MFMessageComposeViewController.canSendText() { showQuakeSMS = true } } label: { Text(lang.lang == .zh ? "发送短信给家人" : "Text family").frame(width:280,height:56).contentShape(Capsule()) }.buttonStyle(.plain).font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: 280, height: 56).background(Capsule().fill(Color.green)).contentShape(Capsule());
FlashlightSOSButton(lang: lang, flash: quakeFlash);
Button { quakeFlash.stop();
QuakeSound.shared.stop();
showQuakeAlert = false;
UNUserNotificationCenter.current().removeAllDeliveredNotifications();
UNUserNotificationCenter.current().removeAllPendingNotificationRequests();
UserDefaults.standard.removeObject(forKey: "quake.arrivedNotified");
UserDefaults.standard.removeObject(forKey: "quake.arrivedPosted");
if !(UserDefaults.standard.string(forKey: "quake.island") ?? "").contains("四川雅安") { UserDefaults.standard.set(UserDefaults.standard.string(forKey: "quake.island") ?? "", forKey: "quake.done") };
var qh = UserDefaults.standard.stringArray(forKey: "quakeRecords") ?? [];
let qt = (UserDefaults.standard.string(forKey: "quake.island") ?? "") + "\n震源深度" + (UserDefaults.standard.string(forKey: "quake.depth") ?? "") + "公里\n北纬" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lat")) + " 东经" + String(format: "%.2f", UserDefaults.standard.double(forKey: "quake.lon")) + "\n地震波已到达\n" + DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short);
if !(UserDefaults.standard.string(forKey: "quake.island") ?? "").contains("四川雅安 5.3级"), !qh.contains(where: { $0.hasPrefix(UserDefaults.standard.string(forKey: "quake.island") ?? "") }) { qh.insert(qt, at: 0);
UserDefaults.standard.set(Array(qh.prefix(50)), forKey: "quakeRecords") };
UserDefaults.standard.set("", forKey: "quake.island");
CM7.shared.pushIsland(force: true);
MN7.shared.resumeSpeakingAfterQuake() } label: { Text(lang.lang == .zh ? "知道了" : "OK").frame(width:240,height:56).contentShape(Capsule()) }.buttonStyle(.plain).font(.system(size:20, weight:.bold)).foregroundColor(.red).frame(width: 240, height: 56).background(Capsule().fill(Color.white)).contentShape(Capsule()) } } }.sheet(isPresented: $showQuakeSMS) { QuakeSMSView(recipients: emergencyContacts.compactMap { $0.split(separator: "|").last.map(String.init) }, bodyText: quakeSMSText) }.onDisappear { quakeFlash.stop() } }
        .fullScreenCover(isPresented: $showWeatherNotify) { WeatherNotifyPage(lang: lang) }
        .fullScreenCover(isPresented: $showEmergencyContacts) { ZStack { LinearGradient(colors: [Color(red: 0.85, green: 0.08, blue: 0.10), Color(red: 0.45, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom).ignoresSafeArea();
VStack(spacing: 14) { HStack { Text(lang.lang == .zh ? "紧急联系人" : "Emergency Contacts").font(.system(size:20, weight:.bold)).foregroundColor(.white);
Spacer();
Text("\(emergencyContacts.count)").font(.headline).foregroundColor(.white) }.padding(.horizontal).padding(.top, 8);
Text(lang.lang == .zh ? "地震预警时，点「发送短信给家人」会同时发给下面所有人。只保存在本机。" : "When the quake wave arrives, one tap texts everyone below. Stored on this phone only.").font(.subheadline).foregroundColor(.white.opacity(0.85)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal);
ScrollView { VStack(spacing: 10) { if emergencyContacts.isEmpty { Text(lang.lang == .zh ? "还没有紧急联系人，先添加家人" : "No emergency contacts yet").foregroundColor(.white).padding(.top, 30) };
ForEach(Array(emergencyContacts.enumerated()), id: \.offset) { pair in HStack(spacing: 12) { Image(systemName: "person.circle.fill").font(.system(size: 36)).foregroundColor(.white);
VStack(alignment: .leading, spacing: 2) { Text(pair.element.split(separator: "|").first.map(String.init) ?? pair.element).font(.headline).foregroundColor(.white);
Text(pair.element.split(separator: "|").last.map(String.init) ?? "").font(.subheadline).foregroundColor(.white.opacity(0.8)) };
Spacer();
Button { emergencyContacts.remove(at: pair.offset);
saveEmergencyContacts() } label: { Image(systemName: "trash").foregroundColor(.white).frame(width: 40, height: 40) } }.padding(.horizontal, 14).padding(.vertical, 10).background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.16))) } }.padding(.horizontal) };
VStack(spacing: 10) { HStack(spacing: 10) { TextField(lang.lang == .zh ? "名字" : "Name", text: $newContactName).padding(12).background(RoundedRectangle(cornerRadius: 14).fill(Color.white));
TextField(lang.lang == .zh ? "手机号" : "Phone", text: $newContactPhone).keyboardType(.phonePad).padding(12).background(RoundedRectangle(cornerRadius: 14).fill(Color.white)) };
HStack(spacing: 10) { Button { showContactPicker = true } label: { Text(lang.lang == .zh ? "从通讯录选择" : "Pick from Contacts").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 14).background(RoundedRectangle(cornerRadius: 24).fill(Color.white)) };
Button { let phone = newContactPhone.trimmingCharacters(in: .whitespaces);
if !phone.isEmpty { emergencyContacts.append("\(newContactName.isEmpty ? phone : newContactName)|\(phone)");
saveEmergencyContacts();
newContactName = "";
newContactPhone = "" } } label: { Text(lang.lang == .zh ? "添加" : "Add").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(RoundedRectangle(cornerRadius: 24).fill(Color.green)) } } }.padding(.horizontal);
Button { showEmergencyContacts = false } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 16).background(RoundedRectangle(cornerRadius: 28).fill(Color.white.opacity(0.92))) }.padding(.horizontal, 24).padding(.bottom, 16) } }.sheet(isPresented: $showContactPicker) { EmergencyContactPicker { name, phone in emergencyContacts.append("\(name)|\(phone)");
saveEmergencyContacts() } } }
        .fullScreenCover(isPresented: $showQuakeDistance) { ZStack { LinearGradient(colors: [Color(red: 0.85, green: 0.08, blue: 0.10), Color(red: 0.45, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom).ignoresSafeArea();
ScrollView { VStack(spacing: 12) { Text(lang.lang == .zh ? "提醒距离" : "Alert distance").font(.system(size:20, weight:.bold)).foregroundColor(.white);
Text(verbatim: lang.lang == .zh ? "当前 \(Int(quakeRadius))公里" : "Current \(Int(quakeRadius)) km").font(.system(size:20, weight:.bold)).foregroundColor(.yellow);
ForEach([100,300,500,1000], id: \.self) { r in Button { quakeRadius = Double(r);
UserDefaults.standard.set(Double(r), forKey: "quake.radius");
showQuakeDistance = false } label: { HStack { Text(verbatim: lang.lang == .zh ? "\(r)公里" : "\(r) km").font(.system(size:20, weight:.bold)).foregroundColor(.white);
Spacer();
if Int(quakeRadius) == r { Image(systemName: "checkmark").foregroundColor(.red) } }.padding().background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.16))) } };
HStack { TextField(lang.lang == .zh ? "输入公里数" : "Enter km", text: $quakeCustom).keyboardType(.numberPad).padding().background(RoundedRectangle(cornerRadius: 16).fill(Color.white));
Button { if let v = Double(quakeCustom), v > 0 { quakeRadius = v;
UserDefaults.standard.set(v, forKey: "quake.radius");
quakeCustom = "";
showQuakeDistance = false } } label: { Text(lang.lang == .zh ? "确定" : "OK").font(.system(size:20, weight:.bold)).foregroundColor(.red).padding().background(RoundedRectangle(cornerRadius: 16).fill(Color.yellow)) } };
Text(lang.lang == .zh ? "建议：为了你的人生安全推荐默认500公里提醒距离！" : "Tip: for your safety, the default 500 km alert distance is recommended!").font(.system(size:18,weight:.bold)).foregroundColor(.white.opacity(0.8));
Button(lang.lang == .zh ? "关闭" : "Close") { showQuakeDistance = false }.buttonStyle(.plain).font(.system(size:20, weight:.bold)).foregroundColor(.red).frame(width: 240, height: 56).background(Capsule().fill(Color.white)).contentShape(Capsule()) }.padding() } } }
        .fullScreenCover(isPresented: $showQuakes) { ZStack { LinearGradient(colors: [Color(red: 0.85, green: 0.08, blue: 0.10), Color(red: 0.45, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom).ignoresSafeArea(); VStack(spacing: 12) { HStack { Text(lang.lang == .zh ? "地震信息" : "Earthquakes").font(.system(size:20, weight:.bold)).foregroundColor(.white); Spacer(); Button(lang.lang == .zh ? "清空历史" : "Clear") { quakeItems = []; UserDefaults.standard.removeObject(forKey: "quakeHistory") }.foregroundColor(.white) }.padding(); ScrollView { VStack(spacing: 10) { ForEach((UserDefaults.standard.stringArray(forKey: "quakeRecords") ?? []) + quakeItems, id: \.self) { item in Text(item).foregroundColor(.white).frame(maxWidth: .infinity, alignment: .leading).padding().background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.16))) } }.padding(.horizontal) }; Divider(); Button { showQuakes = false } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 16).background(RoundedRectangle(cornerRadius: 28).fill(Color.white.opacity(0.92))) }.padding(.horizontal, 24).padding(.vertical, 16) } } }
    }
}
struct WeatherNotifyPage: View {
    @ObservedObject var lang: LanguageManager
    @ObservedObject private var compass = CM7.shared
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("weather.notify.master") private var master = true
    @AppStorage("weather.notify.typhoon") private var typhoon = true
    @AppStorage("weather.notify.rainstorm") private var rainstorm = true
    @AppStorage("weather.notify.lightning") private var lightning = true
    @AppStorage("weather.notify.air") private var air = true
    @AppStorage("weather.notify.uv") private var uv = true
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
    private func row(icon: String, color: Color, titleZh: String, titleEn: String,
                     detailZh: String, detailEn: String,
                     isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(lang.lang == .zh ? titleZh : titleEn)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                Text(lang.lang == .zh ? detailZh : detailEn)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .accentColor(.orange)
                .disabled(!master)
                .opacity(master ? 1 : 0.4)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.16)))
        .contentShape(Rectangle())
    }
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.60, blue: 1.0),
                         Color(red: 0.0, green: 0.28, blue: 0.85)],
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.yellow)
                    Text(lang.lang == .zh ? "天气预报通知" : "Weather Alerts")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.lang == .zh ? "总开关" : "All Alerts")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        Text(lang.lang == .zh ? "关闭后下面全部不通知" : "Off stops every alert below")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    Spacer()
                    Toggle("", isOn: $master)
                        .labelsHidden()
                        .accentColor(.orange)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.22)))
                .padding(.horizontal)
                ScrollView {
                    VStack(spacing: 10) {
                        row(icon: compatSymbol("tropicalstorm", "cloud.bolt.rain.fill"), color: Color(red: 0.0, green: 0.78, blue: 0.85),
                            titleZh: "台风通知", titleEn: "Typhoon",
                            detailZh: "台风天气或阵风达到 89 公里/时提醒",
                            detailEn: "Typhoon weather or gusts reaching 89 km/h",
                            isOn: $typhoon)
                        row(icon: "cloud.heavyrain.fill", color: .blue,
                            titleZh: "暴雨通知", titleEn: "Heavy Rain",
                            detailZh: "大雨、暴雨或降水量较大时提醒",
                            detailEn: "Heavy rain or large rainfall",
                            isOn: $rainstorm)
                        row(icon: "cloud.bolt.rain.fill", color: .yellow,
                            titleZh: "闪电通知", titleEn: "Lightning",
                            detailZh: "雷阵雨、打雷时提醒",
                            detailEn: "Thunderstorms and lightning",
                            isOn: $lightning)
                        row(icon: compatSymbol("aqi.medium", "wind"), color: .orange,
                            titleZh: "空气通知", titleEn: "Air Quality",
                            detailZh: "空气质量达到 150 时提醒，当前 \(compass.aqi >= 0 ? String(Int(compass.aqi.rounded())) : "--")",
                            detailEn: "When AQI reaches 150, now \(compass.aqi >= 0 ? String(Int(compass.aqi.rounded())) : "--")",
                            isOn: $air)
                        row(icon: "sun.max.fill", color: .yellow,
                            titleZh: "紫外线通知", titleEn: "UV Index",
                            detailZh: "紫外线达到 6 时提醒，当前 \(compass.uvIndex >= 0 ? String(Int(compass.uvIndex.rounded())) : "--")",
                            detailEn: "When UV reaches 6, now \(compass.uvIndex >= 0 ? String(Int(compass.uvIndex.rounded())) : "--")",
                            isOn: $uv)
                    }
                    .padding(.horizontal)
                }
                Text(lang.lang == .zh
                     ? "提醒：天气预报通知和实时活动、后台APP刷新一定要打开始终允许，否则收不到通知！软件被杀掉后无法检查，每类每天最多通知一次。"
                     : "Tip: keep notifications, Live Activities and Background App Refresh always allowed, or alerts cannot arrive. If the app is killed it cannot check. Each type alerts at most once a day.")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.yellow)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                Button { presentationMode.wrappedValue.dismiss() } label: {
                    Text(lang.lang == .zh ? "关闭" : "Close")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 28).fill(Color.white.opacity(0.92)))
                        .contentShape(Rectangle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
        .onAppear { if master { requestNotificationPermission() } }
        .onChange(of: master) { value in
            if value { requestNotificationPermission() }
        }
    }
}
struct RefreshCircleBackground: View {
    var body: some View {
        if #available(iOS 26.0, *) {
            Circle().fill(Color.white.opacity(0.9))
        } else {
            Circle().fill(Color.white)
        }
    }
}
struct MetricTapBounce<Content: View>: View {
    let shrink: CGFloat
    let content: Content
    @State private var tapped = false
    init(shrink: CGFloat = 0.92, @ViewBuilder content: () -> Content) {
        self.shrink = shrink
        self.content = content()
    }
    var body: some View {
        content
            .scaleEffect(tapped ? shrink : 1.0)
            .brightness(tapped ? 0.08 : 0)
            .simultaneousGesture(TapGesture().onEnded {
                withAnimation(.easeOut(duration: 0.08)) { tapped = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.35)) { tapped = false }
                }
            })
    }
}
struct TabBarHidden: ViewModifier { var hidden: Bool; func body(content: Content) -> some View { if #available(iOS 16.0, *) { content.toolbar(hidden ? .hidden : .visible, for: .tabBar) } else { content } } }
struct CategoryIcon: View { let i: Int; var body: some View { let icons: [String] = ["fuelpump.fill", "fork.knife", "bag.fill", "cup.and.saucer.fill", compatSymbol("takeoutbag.and.cup.and.straw.fill", "bag.fill"), "storefront.fill", "desktopcomputer", "cart.fill"]; let colors: [Color] = [.blue, .orange, .yellow, Color(red: 0.64, green: 0.42, blue: 0.25), .orange, .green, .pink, .yellow]; Image(systemName: icons[i]).foregroundColor(colors[i]).frame(width: 34) } }
struct MicButton: View { let active: Bool; let action: () -> Void; var body: some View { Button(action: action) { Image(systemName: "mic.fill").font(.headline).foregroundColor(active ? .white : .gray).frame(width: 34, height: 34).background(Circle().fill(active ? Color.blue : Color.clear)) } } }
struct RouteOptionRow: View { let idx: Int; let r: MKRoute; let selected: Bool; let action: () -> Void; var body: some View { Button(action: action) { HStack { Text(routeSummary(r)).font(.system(size:20, weight:.bold)); Spacer(); if selected { Image(systemName: "checkmark.circle.fill").foregroundColor(.blue) } }.padding(10).background(RoundedRectangle(cornerRadius: 14).fill(selected ? Color.blue.opacity(0.14) : Color.gray.opacity(0.10))) }.buttonStyle(.plain) } }
func routeSummary(_ r: MKRoute) -> String { return "\(Int(r.expectedTravelTime / 60)) 分钟 · \(String(format: "%.1f", r.distance / 1000)) 公里" }
// MARK: - 地震预警共用工具
// 数据源时间是北京时间（UTC+8），不能按手机所在时区解析
func quakeOriginDate(_ text: String) -> Date? {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 8 * 3600)
    for format in ["yyyy-MM-dd HH:mm:ss", "yyyy/MM/dd HH:mm:ss"] {
        formatter.dateFormat = format
        if let date = formatter.date(from: text) { return date }
    }
    return nil
}
func quakeMessage(_ loc: String, _ mag: String, _ dist: Int) -> String {
    LanguageManager.current == .zh ? "\(loc) \(mag)级 距你\(dist)公里" : "\(loc) M\(mag), \(dist) km away"
}
func postQuakeNotification(_ text: String, _ countdown: Int) { if countdown<=0 { if UserDefaults.standard.bool(forKey:"quake.arrivedPosted") {return}; UserDefaults.standard.set(true,forKey:"quake.arrivedPosted") }; guard UserDefaults.standard.object(forKey: "feature.quakeNotify") == nil || UserDefaults.standard.bool(forKey: "feature.quakeNotify") else { return }; let c = UNMutableNotificationContent(); let zh = LanguageManager.current == .zh; c.title = zh ? "⚠ 地震预警" : "⚠ Earthquake Warning"; if UIApplication.shared.applicationState != .active { c.sound = .default }; c.body = text + "\n" + (countdown > 0 ? (zh ? "地震波还有：\(countdown)秒到达" : "Shaking arrives in \(countdown)s") : (zh ? "地震波已到达" : "Seismic wave has arrived")) + "\n" + (zh ? "地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯" : "Stay calm, take cover, then evacuate. Protect your head. Do not use elevators.");  if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }; UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]) { _,_ in }; UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "quake-\(Date().timeIntervalSince1970)", content: c, trigger: nil)) }
// A Timer.publish autoconnect stored in a View struct is recreated
// every time SwiftUI rebuilds the view (the compass page rebuilds
// constantly from motion updates), so its one-second interval never
// elapses and the countdown freezes. A StateObject ticker survives
// rebuilds, so the timer keeps running. TimelineView needs iOS 15;
// this also drives the countdown text on iOS 14.
final class QuakeSecondTicker: ObservableObject {
    @Published var now = Date()
    private var timer: Timer?

    init(interval: TimeInterval = 1) {
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            self?.now = Date()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    deinit {
        timer?.invalidate()
    }
}

struct QuakeCountdownText: View {
    @ObservedObject var lang: LanguageManager
    @StateObject private var ticker = QuakeSecondTicker(interval: 0.25)

    init(lang: LanguageManager) {
        _lang = ObservedObject(wrappedValue: lang)
    }

    var body: some View {
        let end = UserDefaults.standard.double(forKey: "quake.end")
        let c = max(0, Int(ceil(end - ticker.now.timeIntervalSince1970)))
        Text(countdownText(c))
            .font(.system(size: 40, weight: .bold).monospacedDigit())
            .foregroundColor(.yellow)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, alignment: .center)
            .compatAnimation(nil, value: c)
    }

    private func countdownText(_ c: Int) -> String {
        if c > 0 {
            return lang.lang == .zh ? "\(c)秒后到达" : "\(c)s until arrival"
        }
        return lang.lang == .zh ? "地震波已到达" : "Wave arrived"
    }
}
struct QP7: View { @ObservedObject var lang: LanguageManager;
@AppStorage("feature.quakeNotify") private var notify = true;
@State private var items: [String] = [];
@State private var showAlert = false;
@State private var showSOS = false;
@State private var radius = UserDefaults.standard.object(forKey:"quake.radius") == nil ? 500.0 : UserDefaults.standard.double(forKey:"quake.radius");
@State private var custom = "";
@State private var showSafetyDetail = false;
@State private var countdown = 20;
@StateObject private var quakeTicker = QuakeSecondTicker();
@State private var showContacts = false;
@State private var showOffWarning = false;
@State private var showInfo = false;
func load() { guard let url = URL(string: NCVault.s(16231)) else { return };
URLSession.shared.dataTask(with: url) { data, _, _ in guard let data = data, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return };
var list: [String] = [];
for i in 1...20 { if let it = obj["No\(i)"] as? [String: Any], let loc = it["location"] as? String, let mag = it["magnitude"] as? String, let time = it["time"] as? String, let depth = it["depth"] as? String, let lat = it["latitude"] as? String, let lon = it["longitude"] as? String { list.append("\(loc)  \(mag)级\n震源深度\(depth)公里\n北纬\(lat) 东经\(lon)\n\(time)|\(lat)|\(lon)") } };
DispatchQueue.main.async { items = list } }.resume() };
private var cardBG: some View { RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.93, blue: 0.93).opacity(0.96)) }
// Canvas needs iOS 15; the same pictograms are drawn with Shape
// paths so they also render on iOS 14.
private struct SafetyGlyph: View {
    let kind: String
    var body: some View {
        ZStack {
            SafetyGlyphShape(kind: kind, crossOnly: false)
                .fill(Color(red: 0.62, green: 0.03, blue: 0.06))
            SafetyGlyphShape(kind: kind, crossOnly: true)
                .fill(Color.white)
        }
        .frame(width: 62, height: 62)
    }
}

private struct SafetyGlyphShape: Shape {
    let kind: String
    let crossOnly: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if crossOnly {
            addCross(to: &path)
            return path
        }
        if kind == "勿慌乱" {
            addCircle(to: &path, x: 43, y: 15, r: 7)
            addPolygon(to: &path, points: [
                (38, 20), (24, 28), (16, 44), (16, 52),
                (28, 52), (30, 40), (38, 34), (44, 44),
                (44, 52), (52, 52), (52, 36), (44, 24)
            ])
            addPolygon(to: &path, points: [
                (24, 30), (12, 42), (18, 47), (30, 36)
            ])
        } else if kind == "先躲避" {
            addRect(to: &path, x: 42, y: 8, w: 14, h: 46)
            addCircle(to: &path, x: 24, y: 14, r: 6)
            addPolygon(to: &path, points: [
                (22, 20), (14, 34), (20, 38), (26, 28),
                (34, 34), (40, 30), (30, 20)
            ])
            addPolygon(to: &path, points: [
                (20, 36), (8, 50), (14, 54), (26, 42),
                (30, 52), (38, 52), (32, 36)
            ])
        } else if kind == "后撤离" {
            addRect(to: &path, x: 14, y: 8, w: 10, h: 46)
            addRect(to: &path, x: 14, y: 8, w: 34, h: 9)
            addRect(to: &path, x: 40, y: 8, w: 8, h: 46)
            addCircle(to: &path, x: 34, y: 26, r: 5)
            addPolygon(to: &path, points: [
                (32, 31), (26, 44), (30, 47), (35, 38),
                (38, 48), (43, 48), (38, 31)
            ])
        } else {
            addShield(to: &path)
        }
        return path
    }

    private func addCross(to path: inout Path) {
        let knownKinds = ["勿慌乱", "先躲避", "后撤离"]
        if knownKinds.contains(kind) {
            return
        }
        addRect(to: &path, x: 28, y: 20, w: 6, h: 20)
        addRect(to: &path, x: 21, y: 27, w: 20, h: 6)
    }

    private func addShield(to path: inout Path) {
        path.move(to: CGPoint(x: 31, y: 6))
        path.addLine(to: CGPoint(x: 50, y: 13))
        path.addLine(to: CGPoint(x: 50, y: 30))
        path.addQuadCurve(
            to: CGPoint(x: 31, y: 56),
            control: CGPoint(x: 50, y: 48)
        )
        path.addQuadCurve(
            to: CGPoint(x: 12, y: 30),
            control: CGPoint(x: 12, y: 48)
        )
        path.addLine(to: CGPoint(x: 12, y: 13))
        path.closeSubpath()
    }

    private func addPolygon(
        to path: inout Path,
        points: [(CGFloat, CGFloat)]
    ) {
        guard let first = points.first else { return }
        path.move(to: CGPoint(x: first.0, y: first.1))
        for point in points.dropFirst() {
            path.addLine(to: CGPoint(x: point.0, y: point.1))
        }
        path.closeSubpath()
    }

    private func addCircle(
        to path: inout Path,
        x: CGFloat,
        y: CGFloat,
        r: CGFloat
    ) {
        path.addEllipse(
            in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
        )
    }

    private func addRect(
        to path: inout Path,
        x: CGFloat,
        y: CGFloat,
        w: CGFloat,
        h: CGFloat
    ) {
        path.addRect(CGRect(x: x, y: y, width: w, height: h))
    }
}
private func safetyIcon(_ icon: String, _ text: String, _ label: String) -> some View {
    VStack(spacing: 8) {
        Group { if let ui = SafetyIcons.image(text) { Image(uiImage: ui).resizable().scaledToFit() } else { SafetyGlyph(kind: text) } }.frame(width: 72, height: 72)
        Text(label).font(.system(size: 17, weight: .semibold)).foregroundColor(.black).lineLimit(1).fixedSize(horizontal: false, vertical: true)
    }.frame(maxWidth: .infinity)
}
private func infoRowView(_ item: String) -> some View {
    let main = item.split(separator: "|").first.map(String.init) ?? item
    let lines = main.split(separator: "\n").map(String.init)
    let title = lines.first ?? main
    let magParts = title.components(separatedBy: "级"); let mag = magParts.count > 1 ? (magParts[0].split(separator: " ").last.map(String.init) ?? "") + "级" : (title.split(separator: " ").last.map(String.init) ?? "")
    return HStack(alignment: .top, spacing: 12) {
        ZStack { Circle().fill(LinearGradient(colors: [Color.red, Color(red: 0.65, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom)).frame(width: 56, height: 56); Text(mag).font(.system(size: 15, weight: .bold)).foregroundColor(.white).lineLimit(1).fixedSize(horizontal: false, vertical: true) }
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 18, weight: .bold)).lineLimit(2).fixedSize(horizontal: false, vertical: true).foregroundColor(.black)
            ForEach(Array(lines.dropFirst()), id: \.self) { line in Text(line).font(.system(size: 16)).foregroundColor(Color.black.opacity(0.75)).frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading) }
        }
        Spacer()
        Image(systemName: "chevron.right").foregroundColor(.gray)
    }.padding(12).background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.65))).contentShape(RoundedRectangle(cornerRadius: 20))
}
var body: some View {
    ZStack {
        LinearGradient(colors: [Color(red: 0.92, green: 0.08, blue: 0.10), Color(red: 0.55, green: 0.02, blue: 0.05), Color(red: 0.35, green: 0.01, blue: 0.04)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
        VStack { HStack { Spacer(); ZStack { Circle().stroke(Color.white.opacity(0.18), lineWidth: 1).frame(width: 190, height: 190); Circle().stroke(Color.white.opacity(0.14), lineWidth: 1).frame(width: 130, height: 130); Image(systemName: "waveform.path.ecg").font(.system(size: 74, weight: .light)).foregroundColor(Color.white.opacity(0.55)) }.offset(x: 30, y: -30) }; Spacer() }.allowsHitTesting(false)
        ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 52)).foregroundColor(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lang.lang == .zh ? "地震预警" : "Earthquake").font(.system(size: 34, weight: .bold)).foregroundColor(.white)
                        Text(lang.lang == .zh ? "防震减灾 · 守护安全" : "Stay safe").font(.system(size: 16, weight: .semibold)).foregroundColor(Color.white.opacity(0.85))
                    }
                    Spacer()
                }
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        HStack(spacing: 6) { Image(systemName: "antenna.radiowaves.left.and.right"); Text(notify ? (lang.lang == .zh ? "地震预警已开启" : "Alerts on") : (lang.lang == .zh ? "地震预警已关闭" : "Alerts off")).font(.system(size: 17, weight: .bold)) }
                            .foregroundColor(.white).padding(.horizontal, 14).padding(.vertical, 8).background(Capsule().fill(Color.red))
                        Spacer()
                        Toggle("", isOn: Binding(get: { notify }, set: { v in if v { notify = true; UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in } } else { showOffWarning = true } })).labelsHidden().accentColor(.red)
                    }
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "megaphone.fill").foregroundColor(.red)
                        Text(lang.lang == .zh ? "提醒：GeoPulse的通知权限和实时活动还有后台APP刷新一定要打开始终允许否则无地震预警通知！" : "Reminder: keep GeoPulse notifications, Live Activities and Background App Refresh always allowed, otherwise you will not get earthquake alerts!").font(.system(size: 18, weight: .semibold)).foregroundColor(.red)
                    }
                }.padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.86, blue: 0.86).opacity(0.55))).liquidGlass(corner: 24)
                VStack(spacing: 14) {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(lang.lang == .zh ? "预警距离" : "Alert distance").font(.system(size: 18, weight: .semibold)).foregroundColor(.black)
                            HStack(spacing: 6) { Image(systemName: "location.fill").foregroundColor(.red); Text(verbatim: lang.lang == .zh ? "当前 \(Int(radius)) 公里" : "Current \(Int(radius)) km").font(.system(size: 22, weight: .bold)).foregroundColor(.red).lineLimit(1).minimumScaleFactor(0.8) }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                        Divider().frame(height: 54)
                        Button { showContacts = true } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(lang.lang == .zh ? "紧急联系人" : "Emergency Contacts").font(.system(size: 18, weight: .semibold)).foregroundColor(.black)
                                HStack(spacing: 8) { Image(systemName: "person.2.fill").foregroundColor(.black); Text(lang.lang == .zh ? "\((UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []).count)人" : "\((UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []).count)").font(.system(size: 22, weight: .bold)).foregroundColor(.black); Image(systemName: "chevron.right").foregroundColor(.gray) }
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    Divider()
                    HStack(spacing: 8) {
                        ForEach([100, 300, 500, 1000], id: \.self) { r in
                            Button { radius = Double(r); UserDefaults.standard.set(Double(r), forKey: "quake.radius") } label: {
                                Text(verbatim: lang.lang == .zh ? "\(r) 公里" : "\(r) km").font(.system(size: 18, weight: .bold)).foregroundColor(Int(radius) == r ? .white : .black).frame(maxWidth: .infinity).padding(.vertical, 12).lineLimit(1).minimumScaleFactor(0.75).background(Capsule().fill(Int(radius) == r ? Color.red : Color.white.opacity(0.65))).contentShape(Capsule())
                            }.buttonStyle(.plain)
                        }
                    }
                    HStack(spacing: 10) {
                        HStack(spacing: 8) { Image(systemName: "location").foregroundColor(.gray); TextField(lang.lang == .zh ? "输入公里数" : "Enter km", text: $custom).keyboardType(.numberPad) }
                            .padding(.horizontal, 14).padding(.vertical, 13).background(Capsule().fill(Color.white.opacity(0.75)))
                        Button { if let v = Double(custom), v > 0 { radius = v; UserDefaults.standard.set(v, forKey: "quake.radius"); custom = "" } } label: {
                            Text(lang.lang == .zh ? "确定" : "OK").font(.system(size: 20, weight: .bold)).foregroundColor(.white).padding(.horizontal, 26).padding(.vertical, 13).background(Capsule().fill(Color.red)).contentShape(Capsule())
                        }.buttonStyle(.plain)
                    }
                    HStack(spacing: 8) { Image(systemName: "location.circle").foregroundColor(.gray); Text(lang.lang == .zh ? "建议：为了你的人生安全推荐默认500公里提醒距离！" : "Tip: for your safety, the default 500 km alert distance is recommended!").font(.system(size: 17, weight: .semibold)).foregroundColor(Color.black.opacity(0.65)) }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.86, blue: 0.86).opacity(0.55))).liquidGlass(corner: 24)
                Button {
                    countdown = 20
                    UserDefaults.standard.set("四川雅安 5.3级 距你320公里", forKey: "quake.island")
                    UserDefaults.standard.set(20, forKey: "quake.countdown")
                    UserDefaults.standard.set(Date().timeIntervalSince1970 + 20, forKey: "quake.end")
                    UserDefaults.standard.removeObject(forKey: "quake.arrivedNotified")
                    UserDefaults.standard.removeObject(forKey: "quake.arrivedPosted")
                    postQuakeNotification("四川雅安 5.3级 距你320公里", 20)
                    CM7.shared.pushIsland(force: true)
                    showAlert = true
                } label: {
                    HStack { Spacer(); Image(systemName: "location.fill"); Text(lang.lang == .zh ? "模拟地震" : "Simulate").font(.system(size: 24, weight: .bold)); Spacer(); Image(systemName: "chevron.right") }
                        .foregroundColor(.white).padding(.vertical, 18).padding(.horizontal, 20)
                        .background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [Color(red: 1, green: 0.25, blue: 0.25), Color(red: 0.85, green: 0.02, blue: 0.05)], startPoint: .top, endPoint: .bottom)))
                        .contentShape(RoundedRectangle(cornerRadius: 28))
                }.buttonStyle(.plain)
                Button { showSOS = true } label: {
                    HStack { Spacer(); Text(lang.lang == .zh ? "SOS 紧急求救" : "SOS Emergency").font(.system(size: 24, weight: .bold)); Spacer(); Image(systemName: "chevron.right") }
                        .foregroundColor(.red).padding(.vertical, 18).padding(.horizontal, 20)
                        .background(RoundedRectangle(cornerRadius: 28).fill(Color.white))
                        .contentShape(RoundedRectangle(cornerRadius: 28))
                }.buttonStyle(.plain)
                .fullScreenCover(isPresented: $showSOS) { SOSPage(lang: lang) }
                Button {
                    UserDefaults.standard.set(
                        true,
                        forKey: "shelter.pending"
                    )
                    NotificationCenter.default.post(
                        name: Notification.Name("shelterShowMap"),
                        object: nil
                    )
                } label: {
                    HStack {
                        Spacer()
                        Image(systemName: "house.fill")
                        Text(
                            lang.lang == .zh
                                ? "地震后避难所"
                                : "Earthquake shelters"
                        )
                        .font(.system(size: 24, weight: .bold))
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 18)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.green)
                    )
                    .contentShape(
                        RoundedRectangle(cornerRadius: 28)
                    )
                }
                .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) { ZStack { Image(systemName: "shield.fill").font(.system(size: 30)).foregroundColor(.red); Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundColor(.white) }; Text(lang.lang == .zh ? "地震避险要点" : "Safety").font(.system(size: 22, weight: .bold)).foregroundColor(.red); Spacer(); Button { showSafetyDetail.toggle() } label: { HStack(spacing: 4) { Text(lang.lang == .zh ? "查看详情" : "Details"); Image(systemName: "chevron.right") }.font(.system(size: 17)).foregroundColor(.gray).contentShape(Rectangle()) }.buttonStyle(.plain) }
                    HStack(spacing: 8) {
                        safetyIcon("person.fill", "勿慌乱", lang.lang == .zh ? "勿慌乱" : "Stay calm")
                        safetyIcon("figure.walk", "先躲避", lang.lang == .zh ? "先躲避" : "Take cover")
                        safetyIcon("rectangle.portrait.and.arrow.right", "后撤离", lang.lang == .zh ? "后撤离" : "Evacuate")
                        safetyIcon("shield.fill", "保护头", lang.lang == .zh ? "保护头" : "Protect head")
                    }
                    if showSafetyDetail { Text(lang.lang == .zh ? "勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯" : "Stay calm").font(.system(size: 17, weight: .semibold)).foregroundColor(Color.black.opacity(0.75)) }
                }.padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.86, blue: 0.86).opacity(0.55))).liquidGlass(corner: 24)
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) { Image(systemName: "waveform.path.ecg").foregroundColor(.white).padding(7).background(Circle().fill(Color.red)); Text(lang.lang == .zh ? "地震波已到达记录" : "Arrived records").font(.system(size: 20, weight: .bold)).foregroundColor(.black); Spacer(); Button(lang.lang == .zh ? "清空" : "Clear") { UserDefaults.standard.set([String](), forKey: "quakeRecords"); items = items }.foregroundColor(.gray) }
                    ScrollView { VStack(spacing: 10) { ForEach(UserDefaults.standard.stringArray(forKey: "quakeRecords") ?? [], id: \.self) { infoRowView($0) } } }.frame(height: 150)
                    if (UserDefaults.standard.stringArray(forKey: "quakeRecords") ?? []).isEmpty { Text(lang.lang == .zh ? "暂无记录" : "No records").foregroundColor(.gray) }
                }.padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.86, blue: 0.86).opacity(0.55))).liquidGlass(corner: 24)
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) { Image(systemName: "list.bullet").foregroundColor(.red); Text(lang.lang == .zh ? "地震信息" : "Earthquakes").font(.system(size: 20, weight: .bold)).foregroundColor(.black); Spacer() }
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(items, id: \.self) { item in
                                Button {
                                    let parts = item.split(separator: "|")
                                    if parts.count >= 3 {
                                        UserDefaults.standard.set(Double(parts[1]) ?? 0, forKey: "quake.mapLat")
                                        UserDefaults.standard.set(Double(parts[2]) ?? 0, forKey: "quake.mapLon")
                                        UserDefaults.standard.set(String(parts[0]), forKey: "quake.mapInfo")
                                        NotificationCenter.default.post(name: Notification.Name("quakeShowMap"), object: nil)
                                    }
                                } label: { infoRowView(item) }.buttonStyle(.plain)
                            }
                            if items.isEmpty { Text(lang.lang == .zh ? "加载中…" : "Loading…").foregroundColor(.gray) }
                        }
                    }.frame(height: 340)
                }.padding(18).background(RoundedRectangle(cornerRadius: 24).fill(Color(red: 1, green: 0.86, blue: 0.86).opacity(0.55))).liquidGlass(corner: 24)
            }.padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 48)
        }
    }
.onAppear { load();
if notify { UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]) { _,_ in } } }.overlay(Group { if showOffWarning { ZStack { Color.black.opacity(0.45).ignoresSafeArea();
VStack(spacing:16) { HStack { Image(systemName:"exclamationmark.triangle.fill").foregroundColor(.yellow);
Text(lang.lang == .zh ? "警告" : "Warning").font(.system(size:24,weight:.bold)).foregroundColor(.white) };
Text(lang.lang == .zh ? "为了你的人生安全\n你是否关闭地震预警提醒！" : "For your safety,\nturn off earthquake alerts?").foregroundColor(.white).multilineTextAlignment(.center);
HStack(spacing:12) { Button { notify=false;
showOffWarning=false } label: { Text(lang.lang == .zh ? "是的" : "Yes").font(.system(size:20,weight:.bold)).foregroundColor(.white).frame(maxWidth:.infinity).padding().background(Capsule().fill(Color.red)).contentShape(Capsule()) };
Button { showOffWarning=false } label: { Text(lang.lang == .zh ? "否" : "No").font(.system(size:20,weight:.bold)).foregroundColor(.red).frame(maxWidth:.infinity).padding().background(Capsule().fill(Color.white)).contentShape(Capsule()) } } }.padding(24).background(RoundedRectangle(cornerRadius:28).fill(LinearGradient(colors:[Color(red:0.85,green:0.08,blue:0.10),Color(red:0.35,green:0.02,blue:0.05)],startPoint:.top,endPoint:.bottom))).padding(.horizontal,32) } } }).fullScreenCover(isPresented: $showContacts) { EmergencyContactsPage(lang: lang, show: $showContacts) }.fullScreenCover(isPresented: $showAlert) {
            QuakeAlertPage(lang: lang, countdown: $countdown, showAlert: $showAlert)
        }
        .onReceive(quakeTicker.$now) { _ in
            if showAlert {
                countdown = max(0, Int(ceil(UserDefaults.standard.double(forKey: "quake.end") - Date().timeIntervalSince1970)))
                UserDefaults.standard.set(countdown, forKey: "quake.countdown")
                if countdown == 0 { QuakeSound.shared.play() }
            }
        }
    }
}
// SOS 闪光灯求救：按摩尔斯电码 ··· －－－ ··· 循环闪烁后置闪光灯。
// 没有闪光灯的设备只闪屏幕上的 SOS 圆圈。关闭页面或点停止都会熄灯。
final class SOSFlash: ObservableObject {
    @Published var isOn = false
    @Published var isLit = false
    private var work: DispatchWorkItem?
    private var index = 0
    // (亮/灭, 秒)：短闪 0.2、长闪 0.6、间隔 0.2、字母间隔 0.6、循环间隔 1.4
    private let pattern: [(Bool, Double)] = [
        (true, 0.2), (false, 0.2), (true, 0.2), (false, 0.2), (true, 0.2), (false, 0.6),
        (true, 0.6), (false, 0.2), (true, 0.6), (false, 0.2), (true, 0.6), (false, 0.6),
        (true, 0.2), (false, 0.2), (true, 0.2), (false, 0.2), (true, 0.2), (false, 1.4)
    ]

    func toggle() {
        if isOn {
            stop()
        } else {
            start()
        }
    }

    func start() {
        guard !isOn else { return }
        isOn = true
        index = 0
        UIApplication.shared.isIdleTimerDisabled = true
        step()
    }

    func stop() {
        isOn = false
        work?.cancel()
        work = nil
        setTorch(false)
        isLit = false
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func step() {
        guard isOn else { return }
        let item = pattern[index % pattern.count]
        index += 1
        setTorch(item.0)
        isLit = item.0
        let next = DispatchWorkItem { [weak self] in
            self?.step()
        }
        work = next
        DispatchQueue.main.asyncAfter(
            deadline: .now() + item.1,
            execute: next
        )
    }

    private func setTorch(_ on: Bool) {
        guard let device = AVCaptureDevice.default(for: .video) else {
            return
        }
        guard device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            device.torchMode = on ? .on : .off
            device.unlockForConfiguration()
        } catch {
        }
    }

    deinit {
        work?.cancel()
        setTorch(false)
    }
}

// 地震预警页共用闪光灯求救按钮，和 SOS 页同一套闪烁。
struct FlashlightSOSButton: View {
    @ObservedObject var lang: LanguageManager
    @ObservedObject var flash: SOSFlash

    var body: some View {
        Button {
            flash.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(
                    systemName: flash.isOn
                        ? compatSymbol("flashlight.on.fill", "lightbulb.fill")
                        : compatSymbol("flashlight.off.fill", "lightbulb")
                )
                Text(buttonTitle)
            }
            .frame(width: 280, height: 56)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .font(.system(size: 20, weight: .bold))
        .foregroundColor(.white)
        .frame(width: 280, height: 56)
        .background(Capsule().fill(Color.orange))
        .contentShape(Capsule())
    }

    var buttonTitle: String {
        if flash.isOn {
            return lang.lang == .zh
                ? "停止闪光灯求救"
                : "Stop flashlight SOS"
        }
        return lang.lang == .zh
            ? "闪光灯求救"
            : "Flashlight SOS"
    }
}

struct SOSPage: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.presentationMode) var presentationMode
    @State private var showSMS = false
    @StateObject private var flash = SOSFlash()

    var body: some View {
        ZStack {
            Color(red: 0.75, green: 0, blue: 0).ignoresSafeArea()
            VStack(spacing: 24) {
                Text(lang.lang == .zh ? "紧急求救" : "Emergency")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                ZStack {
                    Circle()
                        .fill(flash.isLit ? Color.yellow : Color.white)
                        .frame(width: 200, height: 200)
                    Text("SOS")
                        .font(.system(size: 64, weight: .bold))
                        .foregroundColor(.red)
                }
                .onDisappear {
                    flash.stop()
                }
                Text(
                    lang.lang == .zh
                        ? "点下面发位置给家人"
                        : "Send your location to family"
                )
                .font(.system(size: 20))
                .foregroundColor(.white)
                Text(CM7.shared.place)
                    .foregroundColor(.white)
                Button {
                    if MFMessageComposeViewController.canSendText() {
                        showSMS = true
                    }
                } label: {
                    Text(lang.lang == .zh ? "发送短信给家人" : "Text family")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .background(Capsule().fill(Color.green))
                .contentShape(Capsule())
                .padding(.horizontal, 30)
                flashButton
                if flash.isOn {
                    Text(
                        lang.lang == .zh
                            ? "闪光灯正按 SOS 闪烁：··· －－－ ···"
                            : "Flashing SOS: ··· −−− ···"
                    )
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                }
                Button {
                    flash.stop()
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Text(lang.lang == .zh ? "关闭" : "Close")
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color.white))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 30)
    }.padding() }.sheet(isPresented: $showSMS) { QuakeSMSView(recipients: (UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []).compactMap { $0.split(separator: "|").last.map(String.init) }, bodyText: lang.lang == .zh ? ("紧急求救！\n我现在在\(CM7.shared.place)，请注意安全\n经纬度：北纬\(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).latitude)) 东经\(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).longitude))\n天气：\(CM7.shared.weatherText)\n海拔：\(Int(CM7.shared.altitude.rounded()))米\n气压：\(String(format: "%.1f", CM7.shared.pressure))hPa\n时间：\(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))") : ("SOS Emergency!\nI am at \(CM7.shared.placeEn == "—" ? CM7.shared.place : CM7.shared.placeEn), please help\nCoordinates: \(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).latitude)), \(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).longitude))\nWeather: \(weatherNameEn(CM7.shared.weatherText))\nAltitude: \(Int(CM7.shared.altitude.rounded())) m\nPressure: \(String(format: "%.1f", CM7.shared.pressure)) hPa\nTime: \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))")) } }
}
extension SOSPage {
    var flashButton: some View {
        Button {
            flash.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: flashButtonIcon)
                Text(flashButtonTitle)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .font(.system(size: 20, weight: .bold))
        .foregroundColor(.white)
        .background(Capsule().fill(Color.orange))
        .contentShape(Capsule())
        .padding(.horizontal, 30)
    }

    var flashButtonIcon: String {
        return flash.isOn
            ? compatSymbol("flashlight.on.fill", "lightbulb.fill")
            : compatSymbol("flashlight.off.fill", "lightbulb")
    }

    var flashButtonTitle: String {
        if flash.isOn {
            return lang.lang == .zh
                ? "停止闪光灯求救"
                : "Stop flashlight SOS"
        }
        return lang.lang == .zh
            ? "闪光灯求救"
            : "Flashlight SOS"
    }
}

struct QuakeAlertPage: View {
    @ObservedObject var lang: LanguageManager
    @Binding var countdown: Int
    @Binding var showAlert: Bool
    @State private var showSMS = false
    @StateObject private var flash = SOSFlash()
    @StateObject private var ticker = QuakeSecondTicker()
    var body: some View {
        ZStack {
            Color.red.ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 70)).foregroundColor(.white)
                Text(lang.lang == .zh ? "地震预警" : "Earthquake Warning").font(.system(size: 44, weight: .bold)).foregroundColor(.white)
                Text(lang.lang == .zh ? "四川雅安 5.3级 距你320公里" : "Ya'an, Sichuan M5.3, 320 km away").font(.system(size:20, weight:.bold)).foregroundColor(.white)
                Text(lang.lang == .zh ? "地震震源深度：10公里" : "Depth: 10 km").foregroundColor(.white)
                Text(lang.lang == .zh ? "地震经纬度：北纬29.98 东经103.01" : "Epicenter: 29.98, 103.01").foregroundColor(.white)
                QuakeCountdownText(lang: lang)
                Text(lang.lang == .zh ? "地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯" : "Stay calm, take cover, then evacuate. Protect your head. Do not use elevators.").font(.system(size:20, weight:.bold)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal, 24)
                Button { showSMS = true } label: { Text(lang.lang == .zh ? "发送短信给家人" : "Text family").frame(width:280,height:56).contentShape(Capsule()) }.buttonStyle(.plain).font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: 280, height: 56).background(Capsule().fill(Color.green)).contentShape(Capsule())
                FlashlightSOSButton(lang: lang, flash: flash)
                Button {
                    QuakeSound.shared.stop()
                    flash.stop()
                    showAlert = false
                    UNUserNotificationCenter.current().removeAllDeliveredNotifications()
                    UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
                    UserDefaults.standard.set("", forKey: "quake.island")
                    CM7.shared.pushIsland(force: true)
                } label: { Text(lang.lang == .zh ? "知道了" : "OK").frame(width:240,height:56).contentShape(Capsule()) }
                .buttonStyle(.plain).font(.system(size:20, weight:.bold)).foregroundColor(.red).frame(width: 240, height: 56).background(Capsule().fill(Color.white)).contentShape(Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }.onDisappear { flash.stop() }.onReceive(ticker.$now) { _ in if countdown > 0 { countdown = max(0, Int(ceil(UserDefaults.standard.double(forKey: "quake.end") - Date().timeIntervalSince1970))); AudioServicesPlaySystemSound(1520); if countdown == 0 { QuakeSound.shared.play() } } }.sheet(isPresented: $showSMS) { QuakeSMSView(recipients: (UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []).compactMap { $0.split(separator: "|").last.map(String.init) }, bodyText: lang.lang == .zh ? ("四川雅安 5.3级 距我320公里\n地震震源深度：10公里\n地震经纬度：北纬29.98 东经103.01\n" + (countdown > 0 ? "地震波还有：\(countdown)秒到达" : "地震波已到达") + "\n我现在在\(CM7.shared.place)，请注意安全\n地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯\n经纬度：北纬\(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).latitude)) 东经\(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).longitude))\n天气：\(CM7.shared.weatherText)\n海拔：\(Int(CM7.shared.altitude.rounded()))米\n气压：\(String(format: "%.1f", CM7.shared.pressure))hPa\n风：\(Int(CM7.shared.windSpeed.rounded()))公里/时 \n阵风：\(Int(CM7.shared.windGust.rounded()))公里/时 \n方向：\(Int(CM7.shared.windDir.rounded()))°\n时间：\(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))") : ("Ya'an, Sichuan M5.3, 320 km from me\nDepth: 10 km\nEpicenter: 29.98, 103.01\n" + (countdown > 0 ? "Wave arrives in \(countdown)s" : "Wave arrived") + "\nI am at \(CM7.shared.placeEn == "—" ? CM7.shared.place : CM7.shared.placeEn), please stay safe\nStay calm, take cover, then evacuate. Protect your head. Do not use elevators.\nCoordinates: \(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).latitude)), \(String(format: "%.5f", gcj02Coordinate(CLLocationCoordinate2D(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude)).longitude))\nWeather: \(weatherNameEn(CM7.shared.weatherText))\nAltitude: \(Int(CM7.shared.altitude.rounded())) m\nPressure: \(String(format: "%.1f", CM7.shared.pressure)) hPa\nTime: \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))")) }
    }
}
struct EmergencyContactsPage: View {
    @ObservedObject var lang: LanguageManager
    @Binding var show: Bool
    @State private var contacts: [String] = UserDefaults.standard.stringArray(forKey: "quake.emergencyContacts") ?? []
    @State private var name = ""
    @State private var phone = ""
    @State private var showPicker = false
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red:0.85,green:0.08,blue:0.10), Color(red:0.45,green:0.02,blue:0.05)], startPoint:.top, endPoint:.bottom).ignoresSafeArea()
            VStack(spacing: 14) {
                HStack { Text(lang.lang == .zh ? "紧急联系人" : "Emergency Contacts").font(.system(size:20, weight:.bold)).foregroundColor(.white); Spacer() }.padding(.horizontal)
                Text(lang.lang == .zh ? "地震预警时，点「发送短信给家人」会同时发给下面所有人。只保存在本机。" : "Stored on this phone only.").font(.subheadline).foregroundColor(.white.opacity(0.85)).frame(maxWidth:.infinity, alignment:.leading).padding(.horizontal)
                ScrollView { VStack(spacing: 10) {
                    if contacts.isEmpty { Text(lang.lang == .zh ? "还没有紧急联系人，先添加家人" : "No contacts yet").foregroundColor(.white).padding(.top, 30) }
                    ForEach(Array(contacts.enumerated()), id: \.offset) { pair in
                        HStack { Image(systemName:"person.circle.fill").font(.system(size:36)).foregroundColor(.white); VStack(alignment:.leading) { Text(pair.element.split(separator:"|").first.map(String.init) ?? pair.element).font(.headline).foregroundColor(.white); Text(pair.element.split(separator:"|").last.map(String.init) ?? "").foregroundColor(.white.opacity(0.8)) }; Spacer(); Button { contacts.remove(at: pair.offset); UserDefaults.standard.set(contacts, forKey:"quake.emergencyContacts") } label: { Image(systemName:"trash").foregroundColor(.white) } }
                        .padding().background(RoundedRectangle(cornerRadius:18).fill(Color.white.opacity(0.16)))
                    }
                }.padding(.horizontal) }
                HStack(spacing: 10) { TextField(lang.lang == .zh ? "名字" : "Name", text: $name).padding(12).background(RoundedRectangle(cornerRadius:14).fill(Color.white)); TextField(lang.lang == .zh ? "手机号" : "Phone", text: $phone).keyboardType(.phonePad).padding(12).background(RoundedRectangle(cornerRadius:14).fill(Color.white)) }.padding(.horizontal)
                HStack(spacing: 10) {
                    Button { showPicker = true } label: { Text(lang.lang == .zh ? "从通讯录选择" : "Contacts").font(.headline).foregroundColor(.white).frame(maxWidth:.infinity).padding(.vertical,14).background(Capsule().fill(Color.green)).contentShape(Capsule()) }
                    Button { if !phone.isEmpty { contacts.append("\(name.isEmpty ? phone : name)|\(phone)"); UserDefaults.standard.set(contacts, forKey:"quake.emergencyContacts"); name=""; phone="" } } label: { Text(lang.lang == .zh ? "添加" : "Add").font(.headline).foregroundColor(.red).frame(maxWidth:.infinity).padding(.vertical,14).background(Capsule().fill(Color.white)).contentShape(Capsule()) }
                }.padding(.horizontal)
                Button { show = false } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.red).frame(maxWidth:.infinity).padding(.vertical,14).background(Capsule().fill(Color.red.opacity(0.15))).contentShape(Capsule()) }.padding(.horizontal).padding(.bottom, 20)
            }.padding(.top, 20)
        }
        .sheet(isPresented: $showPicker) { EmergencyContactPicker { n, ph in contacts.append("\(n)|\(ph)"); UserDefaults.standard.set(contacts, forKey:"quake.emergencyContacts") } }
    }
}
