// MapNavigation.swift
// Extracted from GeoPulse.swift: lines 1-2560
// Module: 地图、搜索、路线规划与轨迹记录

import SwiftUI
import Combine
import AudioToolbox
import AVFoundation
import UIKit
import Network
import CoreTelephony
import CoreLocation
import CoreMotion
import UniformTypeIdentifiers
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
import HealthKit
import Photos

struct DetailBottomBar: View { let zh: Bool; let plus: Bool; let starred: Bool; let add: ()->Void; let star: ()->Void; let more: ()->Void; var body: some View { HStack(spacing: 12) { Button { add() } label: { Image(systemName: plus ? "plus" : "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.black).frame(width: 34, height: 34) }.accessibilityLabel(zh ? "添加到地点" : "Add to places"); Button { star() } label: { Image(systemName: starred ? "star.fill" : "star").font(.title3).foregroundColor(starred ? .black : .gray).frame(width: 34, height: 34) }.accessibilityLabel(zh ? "常用" : "Favorites"); Button { more() } label: { Image(systemName: "ellipsis").foregroundColor(.black).frame(width: 34, height: 34) } }.padding(.horizontal, 10).padding(.vertical, 0).glassCapsuleBackground().shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 5).padding(.bottom, 14) } }
struct RecentSearchList: View { let items: [String]; let tap: (String)->Void; let del: (String)->Void; let share: (String)->Void; var body: some View { VStack(spacing: 0) { ForEach(items.indices, id: \.self) { i in RecentSearchRow(item: items[i], tap: { tap(items[i]) }, del: { del(items[i]) }, share: { share(items[i]) }); if i < items.count - 1 { Divider().padding(.leading, 44) } } }.padding(.horizontal, 14).padding(.vertical, 6).background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92))) } }
struct RecentSearchRow: View { let item: String; let tap: ()->Void; let del: ()->Void; let share: ()->Void; var body: some View { HStack(spacing: 12) { Image(systemName: "mappin.circle.fill").font(.system(size: 32)).foregroundColor(.red); Button { tap() } label: { Text(item).font(.headline).foregroundColor(.primary); Spacer() }; Menu { Button { share() } label: { Label("共享", systemImage: "square.and.arrow.up") }; Button { del() } label: { Label("清除", systemImage: "minus.circle").foregroundColor(.red) } } label: { Image(systemName: "ellipsis").foregroundColor(.gray).frame(width: 40, height: 40) } }.padding(.vertical, 9) } }
struct PinBottom: View { let zh: Bool; let locate: ()->Void; let copy: ()->Void; var body: some View { HStack(spacing: 12) { Button { locate() } label: { Text(zh ? "定位到我" : "Locate me").font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 13).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue)) }; Button { copy() } label: { Text(zh ? "复制坐标" : "Copy coordinates").font(.headline).foregroundColor(.blue).frame(maxWidth: .infinity).padding(.vertical, 13).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue.opacity(0.12))) } } } }
// FocusState needs iOS 15; this text field syncs focus through a
// plain Bool binding so search focus works the same on iOS 14.
struct FocusTextField: UIViewRepresentable {
    let placeholder: String
    @Binding var text: String
    @Binding var focused: Bool
    var autocapitalizationNone = false
    var headline = false
    var onCommit: () -> Void = {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.delegate = context.coordinator
        field.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingChanged(_:)),
            for: .editingChanged
        )
        field.autocapitalizationType = autocapitalizationNone ? .none : .sentences
        field.autocorrectionType = autocapitalizationNone ? .no : .default
        field.font = headline
            ? UIFont.systemFont(ofSize: 17, weight: .semibold)
            : UIFont.systemFont(ofSize: 17)
        field.textColor = .label
        field.returnKeyType = .default
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text {
            field.text = text
        }
        if focused && !field.isFirstResponder {
            let coordinator = context.coordinator
            DispatchQueue.main.async {
                if coordinator.parent.focused && !field.isFirstResponder {
                    field.becomeFirstResponder()
                }
            }
        } else if !focused && field.isFirstResponder {
            field.resignFirstResponder()
        }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: FocusTextField

        init(_ parent: FocusTextField) {
            self.parent = parent
        }

        @objc func editingChanged(_ field: UITextField) {
            parent.text = field.text ?? ""
        }

        func textFieldDidBeginEditing(_ field: UITextField) {
            if !parent.focused {
                DispatchQueue.main.async {
                    self.parent.focused = true
                }
            }
        }

        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.focused {
                DispatchQueue.main.async {
                    self.parent.focused = false
                }
            }
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            parent.onCommit()
            return true
        }
    }
}
struct SearchBar: View {
    let zh: Bool
    @Binding var query: String
    @Binding var focused: Bool
    let active: Bool
    let micActive: Bool
    let onSearch: () -> Void
    let onMic: () -> Void
    let onClose: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            SearchIcon()
            SearchField(zh: zh, query: $query, focused: $focused) {
                onSearch()
            }
            MicButton(active: micActive) {
                onMic()
            }
            .accessibilityLabel(zh ? "听写搜索" : "Dictate search")
            if focused || active || !query.isEmpty {
                CloseSearchButton {
                    onClose()
                }
                .accessibilityLabel(zh ? "关闭搜索" : "Close search")
            }
        }
    }
}
struct PinActions: View { let zh: Bool; let route: ()->Void; let nav: ()->Void; let save: ()->Void; let share: ()->Void; let nearby: ()->Void; var body: some View { HStack(spacing: 8) { Button { route() } label: { Text(zh ? "路线" : "Route").font(.system(size:20, weight:.bold)).frame(maxWidth: .infinity).frame(height: 52).background(RoundedRectangle(cornerRadius: 16).fill(Color.blue.opacity(0.12))) }; Button { nav() } label: { Text(zh ? "导航" : "Navigate").font(.system(size:20, weight:.bold)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity).frame(height: 52).background(RoundedRectangle(cornerRadius: 16).fill(Color.blue.opacity(0.12))) }; Button { save() } label: { Text(zh ? "收藏" : "Save").font(.system(size:20, weight:.bold)).frame(maxWidth: .infinity).frame(height: 52).background(RoundedRectangle(cornerRadius: 16).fill(Color.blue.opacity(0.12))) }; Button { share() } label: { Text(zh ? "分享" : "Share").font(.system(size:20, weight:.bold)).frame(maxWidth: .infinity).frame(height: 52).background(RoundedRectangle(cornerRadius: 16).fill(Color.blue.opacity(0.12))) } } }}
struct NearbyList: View { let zh: Bool; let onTap: (String)->Void; var body: some View { VStack(spacing: 0) { ForEach(0..<8, id: \.self) { i in Button { onTap((zh ? ["加油站", "美食", "购物", "咖啡厅", "快餐", "便利店", "网吧", "超市"] : ["gas station", "food", "shopping", "coffee", "fast food", "convenience store", "internet cafe", "supermarket"])[i]) } label: { HStack(spacing: 14) { CategoryIcon(i: i); Text((zh ? ["加油站", "美食", "购物", "咖啡厅", "快餐", "便利店", "网吧", "超市"] : ["Gas station", "Food", "Shopping", "Coffee", "Fast food", "Convenience store", "Internet cafe", "Supermarket"])[i]).font(.headline).foregroundColor(.primary); Spacer() }.padding(.vertical, 13) }; if i < 7 { Divider().padding(.leading, 48) } } }.padding(.horizontal, 14).padding(.vertical, 6).background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92))) } }
struct PlaceIcon: View { let name: String; var body: some View { Image(systemName: name.contains("站") ? "tram.fill" : ((name.contains("学校") || name.contains("学院")) ? "graduationcap.fill" : "mappin.circle.fill")).font(.system(size: 30)).foregroundColor(name.contains("站") ? .blue : .red).frame(width: 42, height: 42).background(Circle().fill(Color.gray.opacity(0.10))) } }
struct SearchField: View {
    let zh: Bool
    @Binding var query: String
    @Binding var focused: Bool
    let onCommit: () -> Void
    var body: some View {
        FocusTextField(
            placeholder: zh ? "搜索地点或经纬度" : "Search place or coordinates",
            text: $query,
            focused: $focused,
            autocapitalizationNone: true,
            onCommit: onCommit
        )
        .frame(maxWidth: .infinity)
        .frame(height: 22)
    }
}
struct SearchIcon: View { var body: some View { Image(systemName: "magnifyingglass").foregroundColor(.gray) } }
struct CloseSearchButton: View { let action: ()->Void; var body: some View { Button(action: action) { Image(systemName: "xmark").font(.headline).foregroundColor(.black).frame(width: 38, height: 38).background(Circle().fill(Color.gray.opacity(0.14))) } } }
struct FavoritesList: View { let favorites: [String]; let zh: Bool; let onTap: (String)->Void; let onDelete: (String)->Void; var body: some View { VStack(spacing: 0) { ForEach(Array(favorites.enumerated()), id: \.offset) { _, item in HStack(spacing: 12) { Button { onTap(item) } label: { FavoriteRow(item: item) }; Button { onDelete(item) } label: { Image(systemName: "trash").foregroundColor(.red).frame(width: 36, height: 36) }; Image(systemName: "chevron.right").foregroundColor(.gray) }.padding(.vertical, 10); if item != favorites.last { Divider().padding(.leading, 42) } } }.padding(.horizontal, 14).padding(.vertical, 6).background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92))) } }
struct FavoriteRow: View { let item: String; var body: some View { HStack(spacing: 12) { Image(systemName: "star.circle.fill").font(.system(size: 30)).foregroundColor(.orange); Text(item).font(.headline).foregroundColor(.primary); Spacer() } } }
//
//  GeoPulse.swift
//  网络测速 / Speed Test（单文件版，iOS 14+，中文 / English）
//
//  使用方法：
//  1. Xcode 新建 iOS App（Interface: SwiftUI, Language: Swift）
//  2. 删除自动生成的 XXXApp.swift 和 ContentView.swift，把本文件拖进项目
//  3. 无需任何额外权限，免费 Apple ID 即可自签运行
//
final class QuakeSound { static let shared = QuakeSound(); var player: AVAudioPlayer?; var beepPlayer: AVAudioPlayer?; func play() { if player?.isPlaying == true { return }; try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers]); try? AVAudioSession.sharedInstance().setActive(true); guard let d = Data(base64Encoded: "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"), let pl = try? AVAudioPlayer(data: d) else { return }; pl.numberOfLoops = -1; pl.volume = 1; pl.play(); player = pl }
    // Countdown beep as real audio through the playback session.
    // AudioServicesPlaySystemSound respects the silent switch and
    // stays on the phone speaker, so CarPlay heard nothing. A
    // generated tone with duckOthers routes to the car speakers
    // and lowers music while it beeps.
    func beep() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if beepPlayer == nil {
            let sampleRate = 44100
            let frames = sampleRate * 18 / 100
            var data = Data()
            func appendLE32(_ value: UInt32) {
                var v = value.littleEndian
                withUnsafeBytes(of: &v) { data.append(contentsOf: $0) }
            }
            func appendLE16(_ value: UInt16) {
                var v = value.littleEndian
                withUnsafeBytes(of: &v) { data.append(contentsOf: $0) }
            }
            data.append(contentsOf: Array("RIFF".utf8))
            appendLE32(UInt32(36 + frames * 2))
            data.append(contentsOf: Array("WAVEfmt ".utf8))
            appendLE32(16)
            appendLE16(1)
            appendLE16(1)
            appendLE32(UInt32(sampleRate))
            appendLE32(UInt32(sampleRate * 2))
            appendLE16(2)
            appendLE16(16)
            data.append(contentsOf: Array("data".utf8))
            appendLE32(UInt32(frames * 2))
            for i in 0..<frames {
                let t = Double(i) / Double(sampleRate)
                let envelope = min(1.0, Double(frames - i) / 800.0)
                let sample = sin(2 * Double.pi * 880 * t) * 0.7 * envelope
                appendLE16(UInt16(bitPattern: Int16(sample * 32767)))
            }
            beepPlayer = try? AVAudioPlayer(data: data)
            beepPlayer?.volume = 1
            beepPlayer?.prepareToPlay()
        }
        beepPlayer?.currentTime = 0
        beepPlayer?.play()
    }
    func stop() {
        UserDefaults.standard.removeObject(forKey: "track.live")
        player?.volume = 0
        beepPlayer?.volume = 0
        player?.stop()
        beepPlayer?.stop()
        player = nil
        beepPlayer = nil
    }
}
struct MapPin: Identifiable { let id = UUID(); let coordinate: CLLocationCoordinate2D }
final class ShelterAnnotation: MKPointAnnotation {}
final class TrackCasingPolyline: MKPolyline {}
final class TrackPolyline: MKPolyline { var speedColor: UIColor = .systemGreen }
final class MT7: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = MT7()
    @Published var recording = UserDefaults.standard.bool(forKey: "mapTrackRecording")
    @Published var points: [[Double]] = MT7.validTrackPoints(
        UserDefaults.standard.array(
            forKey: "mapTrackPoints"
        ) as? [[NSNumber]]
    )

    private static func validTrackPoints(
        _ stored: [[NSNumber]]?
    ) -> [[Double]] {
        (stored ?? []).compactMap { row in
            let values = row.map { $0.doubleValue }
            guard values.count >= 3,
                  (-90...90).contains(values[0]),
                  (-180...180).contains(values[1]),
                  values[2] > 0 else {
                return nil
            }
            return values
        }
    }
    @Published var elapsed = UserDefaults.standard.integer(forKey: "mapTrackElapsed")
    @Published var paused = false
    @Published var pressureHpa = 0.0
    @Published var altitudeM: Double? = nil
    @Published var coordinate: CLLocationCoordinate2D? = nil
    @Published var steps = 0
    private let healthStore = HKHealthStore()
    private var healthAuthorized = false
    @Published var autoPaused = false
    @Published var photoPoints: [[Double]] = []; @Published var waypoints: [String] = []
    private let pedometer = CMPedometer()
    private var lastMoveAt = Date().timeIntervalSince1970
    private let altimeter = CMAltimeter()
    @Published var maxSpeedKmh = UserDefaults.standard.double(forKey: "mapTrackMaxSpeed")
    @Published var history: [String] = UserDefaults.standard.stringArray(forKey: "mapTrackHistory") ?? []
    private var pauseStartedAt = 0.0
    private var lastKmAnnounced = 0
    private let voice = AVSpeechSynthesizer()
    var altitudes: [Double] { points.compactMap { $0.count > 3 ? $0[3] : nil } }
    var descent: Double { let a = altitudes; guard a.count > 1 else { return 0 }; var d = 0.0; for i in 1..<a.count { if a[i] < a[i-1] { d += a[i-1] - a[i] } }; return d }
    var slopePercent: Double { distance > 0 ? (elevationGain - descent) / distance * 100 : 0 }
    var splits: [Double] { guard points.count > 1 else { return [] }; var out: [Double] = []; var acc = 0.0; var last = points.first?[2] ?? 0; for i in 1..<points.count { let a = points[i-1]; let b = points[i]; if (a[0] == 0 && a[1] == 0) || (b[0] == 0 && b[1] == 0) { continue }; acc += CLLocation(latitude: a[0], longitude: a[1]).distance(from: CLLocation(latitude: b[0], longitude: b[1])); if acc >= 1000 { out.append(b[2] - last); last = b[2]; acc = 0 } }; return out }
    var speedsKmh: [Double] { var out: [Double] = []; if points.count > 1 { for i in 1..<points.count { let dt = points[i][2] - points[i-1][2]; if dt > 0 && !(points[i][0] == 0 && points[i][1] == 0) && !(points[i-1][0] == 0 && points[i-1][1] == 0) { let d = CLLocation(latitude: points[i-1][0], longitude: points[i-1][1]).distance(from: CLLocation(latitude: points[i][0], longitude: points[i][1])); out.append(d / dt * 3.6) } } }; return out }
    var pressures: [Double] { points.compactMap { $0.count > 4 && $0[4] > 0 ? $0[4] : nil } }
    var startPoint: [Double]? { points.first { !($0[0] == 0 && $0[1] == 0) } }
    var endPoint: [Double]? { points.last { !($0[0] == 0 && $0[1] == 0) } }
    var elevationGain: Double { var g = 0.0; let a = altitudes; if a.count > 1 { for i in 1..<a.count { if a[i] > a[i-1] { g += a[i] - a[i-1] } } }; return g }
    var paceSecondsPerKm: Double {
        guard distance >= 10, elapsed > 0 else { return 0 }
        return Double(elapsed) / (distance / 1000)
    }
    // 没有体重数据，按约 70 公斤步行粗估，界面标“预估”。
    var estimatedCalories: Double {
        distance / 1000 * 62
    }
    private let manager = CLLocationManager()
    private var timer: Timer?
    private var startedAt = UserDefaults.standard.double(forKey: "mapTrackStartedAt")
    private var awaitingFreshFix = false
    private var freshFixDeadline = 0.0
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 3
        manager.activityType = .otherNavigation
        manager.pausesLocationUpdatesAutomatically = false
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        if recording {
            if startedAt == 0 { startedAt = Date().timeIntervalSince1970 - Double(elapsed); save() }
            manager.startUpdatingLocation()
            startAltimeter()
            // 重启恢复记录时计步器也要重启，并从开始时间累计，
            // 否则步数一直是 0。
            startPedometer(
                from: Date(timeIntervalSince1970: startedAt)
            )
            startTimer()
        }
    }
    var distance: Double {
        guard points.count > 1 else { return 0 }
        var total = 0.0
        for i in 1..<points.count {
            let a = CLLocation(latitude: points[i - 1][0], longitude: points[i - 1][1])
            let b = CLLocation(latitude: points[i][0], longitude: points[i][1])
            let d = a.distance(from: b)
            if !(points[i][0] == 0 && points[i][1] == 0) && !(points[i - 1][0] == 0 && points[i - 1][1] == 0) && points[i][2] - points[i - 1][2] <= 600 && d <= 1000 { total += d }
        }
        return total
    }
    var segments: [[CLLocationCoordinate2D]] {
        var result: [[CLLocationCoordinate2D]] = []
        var current: [CLLocationCoordinate2D] = []
        for i in points.indices {
            if points[i][0] == 0 && points[i][1] == 0 { if current.count > 1 { result.append(current) }; current = []; continue }
            let coordinate = CLLocationCoordinate2D(latitude: points[i][0], longitude: points[i][1])
            if i > 0 && !(points[i - 1][0] == 0 && points[i - 1][1] == 0) {
                let previous = CLLocation(latitude: points[i - 1][0], longitude: points[i - 1][1])
                let gap = points[i][2] - points[i - 1][2]
                let jump = previous.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude))
                if gap > 600 || jump > 1000 {
                    if current.count > 1 { result.append(current) }
                    current = []
                }
            }
            current.append(coordinate)
        }
        if current.count > 1 { result.append(current) }
        return result
    }
    func toggle() { if recording { stop() } else { start() } }
    func start() {
        manager.requestAlwaysAuthorization()
        recording = true
        points = []; photoPoints = []; steps = 0; elapsed = 0; paused = false; autoPaused = false; lastMoveAt = Date().timeIntervalSince1970; maxSpeedKmh = 0; lastKmAnnounced = 0; startedAt = Date().timeIntervalSince1970
        altitudeM = nil
        coordinate = nil
        pressureHpa = 0
        awaitingFreshFix = true
        freshFixDeadline = Date().timeIntervalSince1970 + 10
        manager.startUpdatingLocation()
        startPedometer(from: Date())
        startAltimeter()
        startTimer()
        // 等定位授权弹窗先处理完，再弹健康授权，避免两个弹窗冲突失败。
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.requestHealthAuthorization()
        }
        save()
    }
    private func startPedometer(from date: Date) {
        guard CMPedometer.isStepCountingAvailable() else { return }
        pedometer.startUpdates(from: date) { [weak self] data, _ in
            guard let data = data else { return }
            DispatchQueue.main.async {
                self?.steps = data.numberOfSteps.intValue
            }
        }
    }
    private func startAltimeter() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else { return }
        altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in
            if let data = data {
                self?.pressureHpa = data.pressure.doubleValue * 10
            }
        }
    }
    func stop() {
        guard recording else { return }
        // 短轨迹也要保存：原地不动或很快停止时可能只有 0~1 个点，
        // 以前 points.count > 1 才保存，短轨迹被直接丢弃。
        let hasValidPoint = points.contains { !($0[0] == 0 && $0[1] == 0) }
        if !hasValidPoint,
           let location = manager.location,
           location.horizontalAccuracy >= 0 {
            points.append([
                location.coordinate.latitude,
                location.coordinate.longitude,
                Date().timeIntervalSince1970,
                location.altitude,
                pressureHpa
            ])
        }
        if startedAt > 0 && !paused && !autoPaused {
            let finalElapsed = Int(Date().timeIntervalSince1970 - startedAt)
            elapsed = max(elapsed, finalElapsed)
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        let dateText = formatter.string(from: Date())
        // 轨迹只写入 mapTrackHistory；导航记录 mapTripRecords 只由导航结束写入，
        // 两者不能混。以前这里误把轨迹写进导航记录，显示成“起点：轨迹”。
        // 没有任何定位点时用暂停标记占位，保证记录格式仍是 9 段能正常显示。
        let pts = points.isEmpty
            ? "0,0,0,0"
            : points.map { $0.map { String($0) }.joined(separator: ",") }
                .joined(separator: ";")
        history.insert(
            "轨迹 \(dateText)|\(dateText)|\(String(format: "%.2f", distance / 1000))|\(elapsed)|\(Int(maxSpeedKmh.rounded()))|\(Int(elevationGain.rounded()))|\(steps)|\(photoPoints.count)|\(pts)|0,0",
            at: 0
        )
        if history.count > 20 { history = Array(history.prefix(20)) }
        UserDefaults.standard.set(history, forKey: "mapTrackHistory")
        recording = false; paused = false; altimeter.stopRelativeAltitudeUpdates(); pedometer.stopUpdates()
        altitudeM = nil
        coordinate = nil
        pressureHpa = 0
        timer?.invalidate()
        timer = nil
        manager.stopUpdatingLocation()
        save()
    }

    private func requestHealthAuthorization(retriesLeft: Int = 1) {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard let stepType = HKObjectType.quantityType(
            forIdentifier: .stepCount
        ) else { return }
        healthStore.requestAuthorization(
            toShare: [],
            read: [stepType]
        ) { [weak self] success, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if success {
                    self.healthAuthorized = true
                    self.refreshHealthData()
                    return
                }
                // 失败可能是弹窗冲突，也可能是重签名丢了 HealthKit 权限；
                // 先重试一次，仍失败就只用计步器步数，不显示未授权。
                if retriesLeft > 0 && self.recording {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 3.0
                    ) { [weak self] in
                        self?.requestHealthAuthorization(
                            retriesLeft: retriesLeft - 1
                        )
                    }
                }
            }
        }
    }
    private func refreshHealthData() {
        guard healthAuthorized, recording, startedAt > 0 else { return }
        let start = Date(timeIntervalSince1970: startedAt)
        let predicate = HKQuery.predicateForSamples(
            withStart: start,
            end: Date(),
            options: .strictStartDate
        )
        refreshHealthSteps(predicate)
    }
    private func refreshHealthSteps(_ predicate: NSPredicate) {
        guard let stepType = HKObjectType.quantityType(
            forIdentifier: .stepCount
        ) else { return }
        let query = HKStatisticsQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { [weak self] _, statistics, _ in
            DispatchQueue.main.async {
                if let sum = statistics?.sumQuantity() {
                    let healthSteps = Int(
                        sum.doubleValue(for: .count()).rounded()
                    )
                    if healthSteps > 0 {
                        self?.steps = healthSteps
                    }
                }
            }
        }
        healthStore.execute(query)
    }
    func pauseResume() { if paused { startedAt += Date().timeIntervalSince1970 - pauseStartedAt; paused = false } else { pauseStartedAt = Date().timeIntervalSince1970; paused = true; points.append([0, 0, Date().timeIntervalSince1970, 0]) }; save() }
    func renameHistory(_ index: Int, _ name: String) { guard history.indices.contains(index) else { return }; var parts = history[index].split(separator: "|", maxSplits: 9).map(String.init); if parts.count >= 9 { parts[0] = name; history[index] = parts.joined(separator: "|"); UserDefaults.standard.set(history, forKey: "mapTrackHistory") } }
    func deleteHistory(_ index: Int) { guard history.indices.contains(index) else { return }; history.remove(at: index); UserDefaults.standard.set(history, forKey: "mapTrackHistory") }
    func gpx(_ index: Int) -> String { guard history.indices.contains(index) else { return "" }; let parts = history[index].split(separator: "|", maxSplits: 9).map(String.init); guard parts.count >= 9 else { return "" }; var out = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<gpx version=\"1.1\" creator=\"GeoPulse\"><trk><name>\(parts[0])</name><trkseg>\n"; for pt in parts[8].split(separator: ";") { let v = pt.split(separator: ",").map(String.init); if v.count >= 2, v[0] == "0", v[1] == "0" { out += "</trkseg><trkseg>\n" } else if v.count >= 2 { out += "<trkpt lat=\"\(v[0])\" lon=\"\(v[1])\">" + (v.count > 3 ? "<ele>\(v[3])</ele>" : "") + "</trkpt>\n" } }; return out + "</trkseg></trk></gpx>" }
    func clear() {
        points = []
        elapsed = 0; maxSpeedKmh = 0; lastKmAnnounced = 0
        startedAt = recording ? Date().timeIntervalSince1970 : 0
        save()
    }
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self, self.recording, !self.paused else { return }
            if Date().timeIntervalSince1970 - self.lastMoveAt > 30 { if !self.autoPaused { self.autoPaused = true; self.pauseStartedAt = Date().timeIntervalSince1970 } ; return }
            self.elapsed = max(0, Int(Date().timeIntervalSince1970 - self.startedAt))
            if self.elapsed % 10 == 0 { self.save(); self.refreshHealthData() }
        }
    }
    private func add(_ location: CLLocation, force: Bool = false) {
        guard recording, !paused, location.horizontalAccuracy >= 0, location.horizontalAccuracy <= 100, abs(location.timestamp.timeIntervalSinceNow) < 30 else { return }
        if awaitingFreshFix {
            let fresh = Date().timeIntervalSince(location.timestamp) < 5 && location.horizontalAccuracy <= 65
            if !fresh && Date().timeIntervalSince1970 < freshFixDeadline { return }
            awaitingFreshFix = false
        }
        let timestamp = location.timestamp.timeIntervalSince1970
        if let last = points.last, last[0] != 0 {
            if timestamp <= last[2] { return }
            let previous = CLLocation(latitude: last[0], longitude: last[1])
            if !force && previous.distance(from: location) < 3 { return }
        }
        if location.speed > 0.5 { lastMoveAt = Date().timeIntervalSince1970; if autoPaused { startedAt += Date().timeIntervalSince1970 - pauseStartedAt; autoPaused = false } }
        points.append([location.coordinate.latitude, location.coordinate.longitude, timestamp, location.altitude, pressureHpa])
        if location.speed >= 0 { maxSpeedKmh = max(maxSpeedKmh, location.speed * 3.6) }
        let km = Int(distance / 1000); if km > lastKmAnnounced { lastKmAnnounced = km; let u = AVSpeechUtterance(string: "已记录 \(km) 公里"); u.voice = AVSpeechSynthesisVoice(language: "zh-CN"); voice.speak(u) }
        if points.count > 30000 { points.removeFirst(points.count - 30000) }
        elapsed = max(elapsed, Int(Date().timeIntervalSince1970 - startedAt))
        save()
    }
    private func save() {
        UserDefaults.standard.set(points, forKey: "mapTrackPoints")
        UserDefaults.standard.set(recording, forKey: "mapTrackRecording")
        UserDefaults.standard.set(elapsed, forKey: "mapTrackElapsed")
        UserDefaults.standard.set(startedAt, forKey: "mapTrackStartedAt"); UserDefaults.standard.set(maxSpeedKmh, forKey: "mapTrackMaxSpeed")
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for location in locations {
            if recording,
               location.horizontalAccuracy >= 0,
               abs(location.timestamp.timeIntervalSinceNow) < 30 {
                coordinate = location.coordinate
                if location.verticalAccuracy >= 0 {
                    altitudeM = location.altitude
                }
            }
            add(location)
        }
    }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if recording && (manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse) { manager.startUpdatingLocation() }
    }
}
final class RouteCasingPolyline: MKPolyline {}
final class AlternateRoutePolyline: MKPolyline {}
final class GaodeRoutePolyline: MKPolyline {}
final class NavigationRoutePolyline: MKPolyline {
    // 导航中为 true：绿线加白色方向箭头，和高德一样；
    // 路线预览和轨迹预览保持蓝线不加箭头。
    var showChevrons = false
}

// 导航路线渲染：绿色路线，上面每隔一段画一个白色箭头
// 指向行驶方向。箭头间距按屏幕点算，缩放时疏密不变。
final class RouteChevronRenderer: MKOverlayRenderer {
    private let routePoints: [MKMapPoint]

    init(polyline: MKPolyline) {
        var points: [MKMapPoint] = []
        points.reserveCapacity(polyline.pointCount)
        for i in 0..<polyline.pointCount {
            points.append(polyline.points()[i])
        }
        routePoints = points
        super.init(overlay: polyline)
    }

    override func draw(
        _ mapRect: MKMapRect,
        zoomScale: MKZoomScale,
        in context: CGContext
    ) {
        guard routePoints.count > 1, zoomScale > 0 else { return }
        let unit = 1.0 / Double(zoomScale)
        // 先画绿色路线本体。
        context.setStrokeColor(
            UIColor(red: 0.0, green: 0.65, blue: 0.32, alpha: 1).cgColor
        )
        context.setLineWidth(CGFloat(10 * unit))
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.beginPath()
        context.move(to: point(for: routePoints[0]))
        for routePoint in routePoints.dropFirst() {
            context.addLine(to: point(for: routePoint))
        }
        context.strokePath()
        // 再沿路线每 64 个屏幕点画一个白色箭头。
        // 从路线起点累计距离，保证各瓦片之间箭头位置一致不跳。
        let spacing = 64 * unit
        let visibleRect = mapRect.insetBy(
            dx: CGFloat(-40 * unit),
            dy: CGFloat(-40 * unit)
        )
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(CGFloat(3 * unit))
        var nextMark = spacing / 2
        var travelled = 0.0
        for i in 1..<routePoints.count {
            let a = routePoints[i - 1]
            let b = routePoints[i]
            let dx = b.x - a.x
            let dy = b.y - a.y
            let length = (dx * dx + dy * dy).squareRoot()
            if length <= 0 { continue }
            while nextMark <= travelled + length {
                let t = (nextMark - travelled) / length
                let center = MKMapPoint(
                    x: a.x + dx * t,
                    y: a.y + dy * t
                )
                if visibleRect.contains(center) {
                    drawChevron(
                        center: center,
                        dx: dx / length,
                        dy: dy / length,
                        unit: unit,
                        in: context
                    )
                }
                nextMark += spacing
            }
            travelled += length
        }
    }

    private func drawChevron(
        center: MKMapPoint,
        dx: Double,
        dy: Double,
        unit: Double,
        in context: CGContext
    ) {
        // 箭头尖朝行驶方向，两翼在后方左右。
        let tip = MKMapPoint(
            x: center.x + dx * 5 * unit,
            y: center.y + dy * 5 * unit
        )
        let left = MKMapPoint(
            x: center.x - dx * 3 * unit - dy * 5 * unit,
            y: center.y - dy * 3 * unit + dx * 5 * unit
        )
        let right = MKMapPoint(
            x: center.x - dx * 3 * unit + dy * 5 * unit,
            y: center.y - dy * 3 * unit - dx * 5 * unit
        )
        context.beginPath()
        context.move(to: point(for: left))
        context.addLine(to: point(for: tip))
        context.addLine(to: point(for: right))
        context.strokePath()
    }
}
func gcj02Coordinate(_ coordinate: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
    let lat = coordinate.latitude, lon = coordinate.longitude
    if lon < 72.004 || lon > 137.8347 || lat < 0.8293 || lat > 55.8271 { return coordinate }
    if lat > 22.13 && lat < 22.57 && lon > 113.83 && lon < 114.45 { return coordinate }
    if lat > 22.10 && lat < 22.23 && lon > 113.52 && lon < 113.60 { return coordinate }
    if lat > 21.80 && lat < 25.40 && lon > 119.90 && lon < 122.10 { return coordinate }
    let a = 6378245.0, ee = 0.00669342162296594323
    func transformLat(_ x: Double, _ y: Double) -> Double {
        var ret = -100 + 2 * x + 3 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * sqrt(abs(x))
        ret += (20 * sin(6 * x * Double.pi) + 20 * sin(2 * x * Double.pi)) * 2 / 3
        ret += (20 * sin(y * Double.pi) + 40 * sin(y / 3 * Double.pi)) * 2 / 3
        ret += (160 * sin(y / 12 * Double.pi) + 320 * sin(y * Double.pi / 30)) * 2 / 3
        return ret
    }
    func transformLon(_ x: Double, _ y: Double) -> Double {
        var ret = 300 + x + 2 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * sqrt(abs(x))
        ret += (20 * sin(6 * x * Double.pi) + 20 * sin(2 * x * Double.pi)) * 2 / 3
        ret += (20 * sin(x * Double.pi) + 40 * sin(x / 3 * Double.pi)) * 2 / 3
        ret += (150 * sin(x / 12 * Double.pi) + 300 * sin(x / 30 * Double.pi)) * 2 / 3
        return ret
    }
    var dLat = transformLat(lon - 105, lat - 35)
    var dLon = transformLon(lon - 105, lat - 35)
    let radLat = lat / 180 * Double.pi
    var magic = sin(radLat); magic = 1 - ee * magic * magic
    let sqrtMagic = sqrt(magic)
    dLat = (dLat * 180) / ((a * (1 - ee)) / (magic * sqrtMagic) * Double.pi)
    dLon = (dLon * 180) / (a / sqrtMagic * cos(radLat) * Double.pi)
    return CLLocationCoordinate2D(latitude: lat + dLat, longitude: lon + dLon)
}
func gcj02Location(_ location: CLLocation) -> CLLocation {
    CLLocation(coordinate: gcj02Coordinate(location.coordinate), altitude: location.altitude, horizontalAccuracy: location.horizontalAccuracy, verticalAccuracy: location.verticalAccuracy, course: location.course, speed: location.speed, timestamp: location.timestamp)
}
final class MN7: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = MN7()
    @Published var navigating = false
    // 驾车巡航：没有目的地，地图车头向上跟随，
    // 电子狗按行驶方向报前方摄像头，统计巡航里程和时间。
    // cruising 时 navigating 也为 true，复用导航的
    // 隐藏菜单、地图跟随和灵动岛/锁屏推送。
    @Published var cruising = false
    @Published var cruiseDistance = 0.0
    @Published var cruiseElapsed = 0
    @Published var arrived = false
    // 导航停车记录：驾车导航到达或停稳结束时自动保存
    // 当前位置到停车找车，保存时间变化时界面弹提示。
    @Published var parkingSavedAt = 0.0
    @Published var route: MKRoute?
    @Published var instruction = ""
    var gaodeMode = false
    @Published var distanceToTurn = 0.0
    @Published var remainingDistance = 0.0
    @Published var remainingTime = 0.0
    @Published var currentSpeedKmh = 0.0
    var headingDegrees = 0.0
    @Published var destinationName = ""
    @Published var errorText = ""
    @Published var cameraText = ""
    @Published var cameraPoints: [(Double, Double, String)] = []
    @Published var speedLimitText = ""
    // 电子狗：当前横幅是红绿灯还是测速摄像头，
    // 以及当前速度是否已超过前方限速（横幅变红）。
    @Published var cameraAlertIsLight = false
    @Published var isOverspeeding = false
    @Published var weatherText = ""
    @Published var gpsText = ""
    @Published var laneManeuver: LaneGuidanceManeuver?
    // 路口方向引导箭头：下一个转弯点坐标和方向
    // （0 直行、1 左转、2 右转、3 掉头），地图上画大箭头。
    @Published var nextTurnCoordinate: CLLocationCoordinate2D?
    @Published var nextTurnKind = 0
    // 当前道路名称（从导航指令里解析，解析不到为空不显示）。
    @Published var currentRoadName = ""
    // 备选路线，导航中淡绿显示在主路线下面。
    @Published var alternateRoutes: [MKRoute] = []
    // 路况显示条：每段 0 通畅（绿）、1 缓慢（黄）、2 拥堵（红），
    // 顺序从当前位置往目的地，界面上目的地在上、当前位置箭头在下。
    @Published var trafficBarLevels: [Int] = []
    private var trafficBarSegmentEnds: [Double] = []
    private var trafficBarLastCheck = Date.distantPast
    private var trafficBarGeneration = 0
    private let laneManager = LaneGuidanceManager()
    private var laneTask: Task<Void, Never>?
    private var laneLoadNeeded = false
    private var routeWeatherLastCheck = Date.distantPast
    private var routeWeatherGeneration = 0
    private var routeWeatherAlertedCities: Set<String> = []
    private var cameras: [(Double, Double, String)] = []
    private var cameraFetchAt = Date.distantPast
    private var cameraFetchCenter: CLLocation?
    private var cameraAlerted: Set<String> = []
    // 电子狗按路线判断：已走距离和离路线距离，
    // 每个定位点更新一次，下一拍判断前方摄像头。
    private var routeTravelledDistance = -1.0
    private var routeMatchedDistance = Double.greatestFiniteMagnitude
    private var lastOverspeed = Date.distantPast
    @Published var voiceOn = UserDefaults.standard.object(forKey: "mapNavigationVoice") == nil ? true : UserDefaults.standard.bool(forKey: "mapNavigationVoice")
    // 导航语音语言：mandarin 普通话（Lilian 优先），
    // cantonese 粤语（Sin-ji 优先）。默认普通话，存本机。
    @Published var voiceLanguage =
        UserDefaults.standard.string(
            forKey: "mapNavigationVoiceLanguage"
        ) == "cantonese" ? "cantonese" : "mandarin"
    private let manager = CLLocationManager()
    private let synthesizer = AVSpeechSynthesizer()
    private var steps: [MKRoute.Step] = []
    private var stepIndex = 0
    private var advanceStepIndex = -1
    private var announcedAdvanceThresholds: Set<Int> = []
    private var previousDistanceToTurn: Double?
    private var destination: CLLocationCoordinate2D?
    private var transport = 0
    private var zh = true
    private var calculating = false
    private var calculateGeneration = 0
    private var calculateRetries = 0
    private var awaitingStartFix = false
    private var tripPoints: [[Double]] = []
    private var tripStartedAt = 0.0
    private var tripDistance = 0.0
    // 导航里程：首次规划出的路线全长；巡航里程 tripDistance：实际开过的距离。
    private var tripPlannedDistance = 0.0
    private var tripMaxSpeedKmh = 0.0
    private var tripStartName = ""
    private var lastReroute = Date.distantPast
    private var routeCoordinates: [CLLocationCoordinate2D] = []
    private var routeCumulative: [Double] = []
    private var lastIslandPush = Date.distantPast
    private var cruiseStartedAt: Date?
    private var lastCruiseLocation: CLLocation?
    private var lastRawLocation: CLLocation?
    private var parkingSavedForTrip = false
    private var cruiseTimer: Timer?
    var islandIcon: String {
        if cruising { return "car.fill" }
        if arrived { return "checkmark.circle.fill" }
        if instruction.contains("掉头") || instruction.lowercased().contains("u-turn") { return "arrow.uturn.up" }
        if instruction.contains("左") || instruction.lowercased().contains("left") { return "arrow.turn.up.left" }
        if instruction.contains("右") || instruction.lowercased().contains("right") { return "arrow.turn.up.right" }
        return "arrow.up"
    }
    var islandTurnText: String {
        if cruising {
            return "\(Int(currentSpeedKmh.rounded())) km/h"
        }
        if arrived { return zh ? "已到达" : "Arrived" }
        if distanceToTurn >= 1000 { return String(format: zh ? "%.1f 公里" : "%.1f km", distanceToTurn / 1000) }
        return String(format: zh ? "%.0f 米" : "%.0f m", max(0, distanceToTurn))
    }
    var islandRemainingText: String {
        if cruising {
            let km = cruiseDistance / 1000
            if km >= 1 {
                return zh
                    ? String(format: "已巡航 %.1f 公里", km)
                    : String(format: "Cruised %.1f km", km)
            }
            return zh
                ? "已巡航 \(Int(cruiseDistance)) 米"
                : "Cruised \(Int(cruiseDistance)) m"
        }
        let km = remainingDistance / 1000
        let mins = max(0, Int((remainingTime / 60).rounded()))
        let dist = km >= 1 ? String(format: zh ? "%.1f 公里" : "%.1f km", km) : String(format: zh ? "%.0f 米" : "%.0f m", remainingDistance)
        return zh ? "\(dist) · \(mins) 分钟" : "\(dist) · \(mins) min"
    }
    var cruiseTimeText: String {
        let hours = cruiseElapsed / 3600
        let minutes = (cruiseElapsed % 3600) / 60
        let seconds = cruiseElapsed % 60
        if hours > 0 {
            return String(
                format: "%d:%02d:%02d",
                hours,
                minutes,
                seconds
            )
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
    var islandArrivalText: String {
        if cruising {
            return (zh ? "巡航 " : "Cruise ") + cruiseTimeText
        }
        let f = DateFormatter(); f.locale = Locale(identifier: zh ? "zh_CN" : "en_US"); f.dateFormat = "HH:mm"
        return (zh ? "到达 " : "Arrive ") + f.string(from: Date().addingTimeInterval(remainingTime))
    }
    func pushNavIsland(force: Bool = false) {
        let now = Date()
        if !force && now.timeIntervalSince(lastIslandPush) < 2 { return }
        lastIslandPush = now
        CM7.shared.pushIsland(force: true)
    }
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = 5
        manager.headingFilter = 1
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingHeading()
        manager.pausesLocationUpdatesAutomatically = false
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
    }

    private func wgs84Coordinate(
        fromGCJ02 coordinate: CLLocationCoordinate2D
    ) -> CLLocationCoordinate2D {
        var result = coordinate
        for _ in 0..<3 {
            let converted = gcj02Coordinate(result)
            result = CLLocationCoordinate2D(
                latitude: result.latitude
                    - (converted.latitude - coordinate.latitude),
                longitude: result.longitude
                    - (converted.longitude - coordinate.longitude)
            )
        }
        return result
    }

    private func loadLaneGuidance(from rawLocation: CLLocation) {
        guard transport == 0, let destination else {
            return
        }
        laneLoadNeeded = false
        laneTask?.cancel()
        let origin = rawLocation.coordinate
        let target = wgs84Coordinate(fromGCJ02: destination)
        laneTask = Task { @MainActor [weak self] in
            guard let self else {
                return
            }
            await self.laneManager.loadGuidance(
                from: origin,
                to: target,
                language: self.zh ? "zh-CN" : "en-US"
            )
            self.laneManeuver = self.laneManager.currentManeuver
        }
    }

    private func clearLaneGuidance() {
        laneTask?.cancel()
        laneTask = nil
        laneLoadNeeded = false
        laneManeuver = nil
        Task { @MainActor [weak self] in
            self?.laneManager.clear()
        }
    }

    private func updateLaneGuidance(from rawLocation: CLLocation) {
        guard transport == 0 else {
            laneManeuver = nil
            return
        }
        if laneLoadNeeded {
            loadLaneGuidance(from: rawLocation)
        }
        Task { @MainActor [weak self] in
            guard let self else {
                return
            }
            let end = self.steps.indices.contains(self.stepIndex)
                ? self.stepEnd(self.steps[self.stepIndex])?.coordinate
                : nil
            let wgsEnd = end.map {
                self.wgs84Coordinate(fromGCJ02: $0)
            }
            self.laneManager.updateCurrentManeuver(
                location: rawLocation,
                instruction: self.instruction,
                distanceToTurn: self.distanceToTurn,
                stepEnd: wgsEnd
            )
            self.laneManeuver = self.laneManager.currentManeuver
        }
    }

    func start(
        destination: CLLocationCoordinate2D,
        name: String,
        transport: Int,
        zh: Bool,
        preselectedRoute: MKRoute? = nil
    ) {
        self.destination = destination
        self.destinationName = name
        self.transport = transport
        self.zh = zh
        parkingSavedForTrip = false
        cruising = false
        cruiseTimer?.invalidate()
        cruiseTimer = nil
        cruiseStartedAt = nil
        lastCruiseLocation = nil
        arrived = false
        errorText = ""
        weatherText = ""
        routeWeatherLastCheck = Date.distantPast
        routeWeatherGeneration += 1
        routeWeatherAlertedCities = []
        trafficBarLevels = []
        trafficBarSegmentEnds = []
        trafficBarLastCheck = Date.distantPast
        trafficBarGeneration += 1
        cameraText = ""
        speedLimitText = ""
        cameraAlertIsLight = false
        isOverspeeding = false
        cameraAlerted = []
        routeTravelledDistance = -1
        routeMatchedDistance = Double.greatestFiniteMagnitude
        currentSpeedKmh = CM7.shared.speedKmh
        headingDegrees = CM7.shared.heading
        navigating = true
        calculating = false
        calculateGeneration += 1
        calculateRetries = 0
        tripPoints = []
        tripStartedAt = Date().timeIntervalSince1970
        tripDistance = 0
        tripPlannedDistance = 0
        tripMaxSpeedKmh = 0
        tripStartName = ""
        route = nil
        routeCoordinates = []
        routeCumulative = []
        steps = []
        stepIndex = 0
        nextTurnCoordinate = nil
        currentRoadName = ""
        alternateRoutes = []
        resetAdvanceAnnouncements()
        awaitingStartFix = false
        clearLaneGuidance()
        laneLoadNeeded = transport == 0
        instruction = zh ? "正在定位…" : "Locating…"
        pushNavIsland(force: true)
        manager.activityType = transport == 0 ? .automotiveNavigation : .fitness
        manager.requestAlwaysAuthorization()
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
        // 用户在路线预览里选好的路线直接带进导航，不再重新规划拿第一条。
        if let preselectedRoute {
            applyRoute(preselectedRoute, announce: true)
            return
        }
        if let current = manager.location, current.horizontalAccuracy >= 0, current.horizontalAccuracy <= 65, Date().timeIntervalSince(current.timestamp) < 10 {
            instruction = zh ? "正在规划路线…" : "Planning route…"
            calculate(from: current, announce: true)
        } else {
            awaitingStartFix = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
                guard let self = self, self.awaitingStartFix, self.navigating else { return }
                self.awaitingStartFix = false
                let compassLocation = (CM7.shared.latitude != 0 || CM7.shared.longitude != 0) ? CLLocation(latitude: CM7.shared.latitude, longitude: CM7.shared.longitude) : nil
                if let current = self.manager.location ?? compassLocation {
                    self.instruction = self.zh ? "正在规划路线…" : "Planning route…"
                    self.calculate(from: current, announce: true)
                } else {
                    self.navigating = false
                    self.instruction = ""
                    self.errorText = self.zh ? "还没拿到你的位置，先点定位到我再导航" : "Location not available yet. Tap Locate me first."
                    self.pushNavIsland(force: true)
                }
            }
        }
    }
    // 开始驾车巡航：不设目的地、不规划路线，
    // 地图车头向上跟随，电子狗报前方摄像头，
    // 底部统计已巡航里程、时间和平均速度。
    func startCruise(zh: Bool) {
        self.zh = zh
        transport = 0
        destination = nil
        destinationName = ""
        parkingSavedForTrip = false
        cruising = true
        arrived = false
        errorText = ""
        weatherText = ""
        routeWeatherGeneration += 1
        trafficBarLevels = []
        trafficBarSegmentEnds = []
        trafficBarGeneration += 1
        cameraText = ""
        speedLimitText = ""
        cameraAlertIsLight = false
        isOverspeeding = false
        cameraAlerted = []
        routeTravelledDistance = -1
        routeMatchedDistance = Double.greatestFiniteMagnitude
        currentSpeedKmh = CM7.shared.speedKmh
        headingDegrees = CM7.shared.heading
        cruiseDistance = 0
        cruiseElapsed = 0
        cruiseStartedAt = Date()
        lastCruiseLocation = nil
        navigating = true
        calculating = false
        calculateGeneration += 1
        awaitingStartFix = false
        tripPoints = []
        tripDistance = 0
        tripPlannedDistance = 0
        route = nil
        routeCoordinates = []
        routeCumulative = []
        steps = []
        stepIndex = 0
        distanceToTurn = 0
        remainingDistance = 0
        remainingTime = 0
        nextTurnCoordinate = nil
        currentRoadName = ""
        alternateRoutes = []
        resetAdvanceAnnouncements()
        clearLaneGuidance()
        instruction = zh ? "驾车巡航" : "Driving cruise"
        manager.activityType = .automotiveNavigation
        manager.requestAlwaysAuthorization()
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
        cruiseTimer?.invalidate()
        cruiseTimer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            guard let self = self, self.cruising else {
                return
            }
            if let startedAt = self.cruiseStartedAt {
                self.cruiseElapsed = max(
                    0,
                    Int(Date().timeIntervalSince(startedAt))
                )
            }
            // 停下后定位不再更新，速度不要停在旧数值。
            if let last = self.lastCruiseLocation,
               Date().timeIntervalSince(last.timestamp) > 6 {
                self.currentSpeedKmh = 0
            }
            self.pushNavIsland()
        }
        pushNavIsland(force: true)
        speak(zh ? "开始驾车巡航" : "Driving cruise started")
    }
    private func saveTripRecord() {
        guard tripPoints.count >= 2, tripDistance >= 50 else { return }
        let duration = max(0, Int(Date().timeIntervalSince1970 - tripStartedAt))
        let pointsText = tripPoints.map { String(format: "%.6f,%.6f", $0[0], $0[1]) }.joined(separator: ";")
        let name = destinationName.replacingOccurrences(of: "|", with: " ")
        let startName = tripStartName.replacingOccurrences(of: "|", with: " ")
        // 第 3 段是巡航里程（实际距离），第 8 段是导航里程（规划路线全长）。
        let record = "\(Int(tripStartedAt))|\(name)|\(Int(tripDistance))|\(duration)|\(startName)|\(Int(tripMaxSpeedKmh.rounded()))|\(pointsText)|\(Int(tripPlannedDistance))"
        var records = UserDefaults.standard.stringArray(forKey: "mapTripRecords") ?? []
        records.insert(record, at: 0)
        if records.count > 50 { records = Array(records.prefix(50)) }
        UserDefaults.standard.set(records, forKey: "mapTripRecords")
        tripPoints = []
        tripDistance = 0
        tripPlannedDistance = 0
        tripMaxSpeedKmh = 0
        tripStartName = ""
    }
    // 驾车导航停车记录：到达目的地自动保存当前位置；
    // 手动结束导航/巡航时，车已停稳才保存，行驶中
    // 误点结束不会把半路位置存成停车位置。
    // 步行导航不保存，步行找车不会覆盖停车位置。
    // 存原始 GPS 坐标，和手动保存停车位置同一份记录，
    // 停车找车里可看距离、补楼层备注照片、步行导航找车。
    @discardableResult
    private func saveParkingRecordFromNavigation(
        force: Bool
    ) -> Bool {
        guard transport == 0, !parkingSavedForTrip else {
            return false
        }
        guard let location = lastRawLocation
                ?? manager.location,
              location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= 65,
              Date().timeIntervalSince(
                location.timestamp
              ) < 600 else {
            return false
        }
        if !force {
            let movedEnough = tripDistance >= 50
                || cruiseDistance >= 50
                || arrived
            guard movedEnough else {
                return false
            }
            // 速度超过约 5 km/h 说明还在行驶，不保存。
            if location.speed > 1.4 {
                return false
            }
            // 驾车导航手动结束时，离目的地还远多半是
            // 中途取消或堵车停下，不存成停车位置；
            // 巡航没有目的地，停稳结束就保存。
            if !cruising, !arrived,
               remainingDistance > 500 {
                return false
            }
        }
        let defaults = UserDefaults.standard
        defaults.set(
            location.coordinate.latitude,
            forKey: "mapParkingLatitude"
        )
        defaults.set(
            location.coordinate.longitude,
            forKey: "mapParkingLongitude"
        )
        let savedAt = Date().timeIntervalSince1970
        defaults.set(savedAt, forKey: "mapParkingSavedAt")
        let parkingName = cruising
            ? (zh ? "驾车巡航" : "Driving cruise")
            : destinationName
        defaults.set(parkingName, forKey: "mapParkingName")
        // 新停车位置不能沿用上一个位置的楼层、备注和照片。
        defaults.removeObject(forKey: "mapParkingFloor")
        defaults.removeObject(forKey: "mapParkingNote")
        let oldPhoto = defaults.string(
            forKey: "mapParkingPhoto"
        ) ?? ""
        if !oldPhoto.isEmpty,
           let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
           ).first {
            try? FileManager.default.removeItem(
                at: directory.appendingPathComponent(
                    oldPhoto
                )
            )
        }
        defaults.removeObject(forKey: "mapParkingPhoto")
        parkingSavedForTrip = true
        parkingSavedAt = savedAt
        return true
    }
    func stop() {
        calculating = false
        saveParkingRecordFromNavigation(force: arrived)
        calculateGeneration += 1
        // 巡航没有目的地，不存进导航记录。
        if !cruising {
            saveTripRecord()
        }
        cruising = false
        cruiseTimer?.invalidate()
        cruiseTimer = nil
        cruiseStartedAt = nil
        lastCruiseLocation = nil
        cruiseDistance = 0
        cruiseElapsed = 0
        awaitingStartFix = false
        navigating = false
        arrived = false
        route = nil
        steps = []
        stepIndex = 0
        nextTurnCoordinate = nil
        currentRoadName = ""
        alternateRoutes = []
        resetAdvanceAnnouncements()
        instruction = ""
        distanceToTurn = 0
        remainingDistance = 0
        remainingTime = 0
        currentSpeedKmh = 0
        errorText = ""
        weatherText = ""
        routeWeatherGeneration += 1
        trafficBarLevels = []
        trafficBarSegmentEnds = []
        trafficBarGeneration += 1
        cameraText = ""
        speedLimitText = ""
        cameraAlertIsLight = false
        isOverspeeding = false
        cameraAlerted = []
        cameraPoints = []
        cameras = []
        cameraFetchCenter = nil
        routeTravelledDistance = -1
        routeMatchedDistance = Double.greatestFiniteMagnitude
        clearLaneGuidance()
        manager.stopUpdatingLocation()
        synthesizer.stopSpeaking(at: .immediate)
        pushNavIsland(force: true)
    }
    func toggleVoice() {
        voiceOn.toggle()
        UserDefaults.standard.set(voiceOn, forKey: "mapNavigationVoice")
        if !voiceOn { synthesizer.stopSpeaking(at: .immediate) }
    }
    func setVoiceLanguage(_ language: String) {
        let value = language == "cantonese"
            ? "cantonese"
            : "mandarin"
        guard voiceLanguage != value else { return }
        voiceLanguage = value
        UserDefaults.standard.set(
            value,
            forKey: "mapNavigationVoiceLanguage"
        )
        // 没在导航时试听一句，确认选的是哪种声音；
        // 导航中不打断当前播报，下一句自动换。
        if !navigating {
            speak(
                value == "cantonese"
                    ? "粤语导航语音"
                    : "普通话导航语音"
            )
        }
    }
    private func applyRoute(
        _ newRoute: MKRoute,
        announce: Bool,
        alternates: [MKRoute] = []
    ) {
        calculateRetries = 0
        route = newRoute
        alternateRoutes = alternates
        steps = newRoute.steps.filter { !$0.instructions.isEmpty }
        stepIndex = 0
        resetAdvanceAnnouncements()
        remainingDistance = newRoute.distance
        // 只记首次规划的路线全长，重新规划不改导航里程。
        if tripPlannedDistance <= 0 {
            tripPlannedDistance = newRoute.distance
        }
        remainingTime = newRoute.expectedTravelTime
        instruction = steps.first?.instructions
            ?? (zh ? "沿路线前进" : "Follow the route")
        distanceToTurn = steps.first?.distance ?? newRoute.distance
        updateNextTurnInfo()
        prepareRouteCoordinates(newRoute)
        trafficBarLevels = []
        trafficBarSegmentEnds = []
        trafficBarLastCheck = Date.distantPast
        trafficBarGeneration += 1
        routeTravelledDistance = -1
        routeMatchedDistance = Double.greatestFiniteMagnitude
        pushNavIsland(force: true)
        checkRouteWeatherIfNeeded()
        checkTrafficBarIfNeeded()
        if announce {
            speak((zh ? "开始导航，" : "Starting navigation. ") + instruction)
        }
    }
    private func calculate(from current: CLLocation, announce: Bool) {
        guard let destination = destination, !calculating else { return }
        calculating = true
        calculateGeneration += 1
        let generation = calculateGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in
            guard let self = self, self.navigating, self.calculating, self.calculateGeneration == generation else { return }
            self.calculating = false
            if self.calculateRetries < 2 {
                self.calculateRetries += 1
                self.instruction = self.zh ? "正在重新规划路线…" : "Replanning route…"
                self.calculate(from: self.manager.location ?? current, announce: announce)
            } else {
                self.errorText = self.zh ? "路线规划超时，请检查网络后重新导航" : "Route planning timed out. Check network and retry."
                self.instruction = self.errorText
                self.navigating = false
                self.pushNavIsland(force: true)
            }
        }
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: gcj02Coordinate(current.coordinate)))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination))
        request.transportType = transport == 0 ? .automobile : .walking
        // 驾车要备选路线，导航中淡绿显示；步行不要。
        request.requestsAlternateRoutes = transport == 0
        MKDirections(request: request).calculate { [weak self] response, _ in
            DispatchQueue.main.async {
                guard let self = self, self.calculateGeneration == generation else { return }
                self.calculating = false
                if let newRoute = response?.routes.first {
                    let alternates = Array(
                        (response?.routes ?? []).dropFirst()
                    )
                    self.applyRoute(
                        newRoute,
                        announce: announce,
                        alternates: alternates
                    )
                } else if self.calculateRetries < 2 {
                    self.calculateRetries += 1
                    self.instruction = self.zh ? "正在重新规划路线…" : "Replanning route…"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                        guard let self = self, self.navigating else { return }
                        self.calculate(from: self.manager.location ?? current, announce: announce)
                    }
                } else {
                    self.errorText = self.zh ? "没找到导航路线，换个地点试试" : "No navigation route found."
                    if self.route == nil {
                        self.instruction = self.errorText
                        self.navigating = false
                        self.pushNavIsland(force: true)
                    }
                }
            }
        }
    }
    private func prepareRouteCoordinates(_ route: MKRoute) {
        let count = route.polyline.pointCount
        guard count > 0 else { routeCoordinates = []; routeCumulative = []; return }
        var coordinates = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(latitude: 0, longitude: 0), count: count)
        route.polyline.getCoordinates(&coordinates, range: NSRange(location: 0, length: count))
        routeCoordinates = coordinates
        routeCumulative = [0]
        for i in 1..<coordinates.count {
            let a = CLLocation(latitude: coordinates[i - 1].latitude, longitude: coordinates[i - 1].longitude)
            let b = CLLocation(latitude: coordinates[i].latitude, longitude: coordinates[i].longitude)
            routeCumulative.append((routeCumulative.last ?? 0) + a.distance(from: b))
        }
    }
    private func stepEnd(_ step: MKRoute.Step) -> CLLocation? {
        let count = step.polyline.pointCount
        guard count > 0 else { return nil }
        var coordinates = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(latitude: 0, longitude: 0), count: count)
        step.polyline.getCoordinates(&coordinates, range: NSRange(location: 0, length: count))
        guard let last = coordinates.last else { return nil }
        return CLLocation(latitude: last.latitude, longitude: last.longitude)
    }
    // 更新路口引导箭头和道路名称，路线或步骤变化时调用。
    private func updateNextTurnInfo() {
        if steps.indices.contains(stepIndex),
           let end = stepEnd(steps[stepIndex]) {
            nextTurnCoordinate = end.coordinate
        } else {
            nextTurnCoordinate = nil
        }
        let text = instruction
        let lower = text.lowercased()
        if text.contains("掉头") || lower.contains("u-turn") {
            nextTurnKind = 3
        } else if text.contains("左") || lower.contains("left") {
            nextTurnKind = 1
        } else if text.contains("右") || lower.contains("right") {
            nextTurnKind = 2
        } else {
            nextTurnKind = 0
        }
        currentRoadName = Self.roadName(from: text)
    }

    // 从指令里解析路名，如“朝北四环方向”“沿长安街行驶”。
    // 苹果步骤没有单独的路名字段，解析不到就不显示，不编造。
    private static func roadName(from instruction: String) -> String {
        let patterns = [
            "朝(.+?)方向",
            "沿(.+?)(?:行驶|前进|直行)",
            "进入(.+?)(?:，|。|$)",
            "onto (.+?)(?:,|$)"
        ]
        let generic: Set<String> = [
            "东", "南", "西", "北",
            "东北", "东南", "西北", "西南", "左", "右"
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(
                pattern: pattern
            ) else { continue }
            let range = NSRange(
                instruction.startIndex...,
                in: instruction
            )
            guard let match = regex.firstMatch(
                in: instruction,
                range: range
            ), match.numberOfRanges > 1,
               let nameRange = Range(
                   match.range(at: 1),
                   in: instruction
               ) else { continue }
            let name = String(instruction[nameRange])
                .trimmingCharacters(in: .whitespaces)
            if name.count >= 2, name.count <= 12,
               !generic.contains(name),
               !name.contains("公里"), !name.contains("米") {
                return name
            }
        }
        return ""
    }

    private func resetAdvanceAnnouncements() {
        advanceStepIndex = -1
        announcedAdvanceThresholds = []
        previousDistanceToTurn = nil
    }

    // 当前步骤的指令对应步骤终点的动作。距离从 500 米、200 米
    // 阈值外跨到阈值内时各提前播报一次；同一步骤不重复播报。
    // 新路线或新步骤第一次拿到距离时只记录，不补播已经越过的阈值，
    // 避免开始导航或刚转弯时立刻重复播报同一句指令。
    private func checkAdvanceAnnouncement(
        distance: Double,
        routeMatched: Bool
    ) {
        guard navigating,
              !arrived,
              steps.indices.contains(stepIndex),
              !instruction.isEmpty else {
            return
        }
        if advanceStepIndex != stepIndex {
            advanceStepIndex = stepIndex
            announcedAdvanceThresholds = []
            previousDistanceToTurn = nil
        }
        defer {
            previousDistanceToTurn = distance
        }
        guard let previousDistance = previousDistanceToTurn else {
            return
        }
        let thresholds = [500, 200]
        let crossedThresholds = thresholds.filter { threshold in
            previousDistance > Double(threshold)
                && distance <= Double(threshold)
                && !announcedAdvanceThresholds.contains(threshold)
        }
        guard let threshold = crossedThresholds.min() else {
            return
        }
        // GPS 一次跳过两个阈值时只播较近的一个，另一个视为已过。
        // 语音关闭或地震预警期间 speak 会拦截，这次机会也不再补播；
        // 地震结束后已有恢复播报当前指令的逻辑。
        announcedAdvanceThresholds.formUnion(
            thresholds.filter { $0 >= threshold }
        )
        // 偏离路线或正在重新规划时不播旧指令，也不把这次跨过阈值
        // 留到回到路线后补播，避免距离已经明显小于播报数字。
        guard routeMatched, !calculating else {
            return
        }
        let announcement = zh
            ? "前方\(threshold)米，\(instruction)"
            : "In \(threshold) meters, \(instruction)"
        speak(announcement)
    }

    func stopSpeakingForQuake() { synthesizer.stopSpeaking(at: .immediate) }
    func resumeSpeakingAfterQuake() { if navigating, !cruising, !instruction.isEmpty { speak(instruction) } }

    // MARK: - 路况显示条
    // 苹果地图不提供分段路况数据，路况图层只能画在地图上读不出来。
    // 这里把剩余路线分成最多 8 段，逐段用苹果预计到达时间估算
    // 平均速度上色：>=30 km/h 绿、15-30 黄、<15 红。
    // 是估算值，和高德的实时分段路况不完全一样；查不到就不显示，
    // 不编造。每 3 分钟复查一次，请求逐段顺序发，避免被限流。
    private func checkTrafficBarIfNeeded() {
        guard navigating,
              !arrived,
              transport == 0,
              !routeCoordinates.isEmpty,
              remainingDistance > 800 else {
            return
        }
        guard Date().timeIntervalSince(trafficBarLastCheck) > 180
        else {
            return
        }
        trafficBarLastCheck = Date()
        trafficBarGeneration += 1
        let generation = trafficBarGeneration
        // Real Gaode traffic first; Apple estimate is fallback.
        if fetchGaodeTrafficBar(generation: generation) {
            return
        }
        let total = routeCumulative.last ?? route?.distance ?? 0
        guard total > 0 else { return }
        let travelled = max(0, total - remainingDistance)
        let segmentCount = min(
            8,
            max(2, Int(remainingDistance / 3000))
        )
        let segmentLength = remainingDistance / Double(segmentCount)
        var points: [CLLocationCoordinate2D] = []
        var ends: [Double] = []
        for index in 0...segmentCount {
            let target = travelled + segmentLength * Double(index)
            let pointIndex = routeCumulative.firstIndex(
                where: { $0 >= target }
            ) ?? routeCoordinates.count - 1
            points.append(routeCoordinates[pointIndex])
            if index > 0 {
                ends.append(target)
            }
        }
        fetchTrafficBarSegment(
            points,
            ends: ends,
            index: 0,
            levels: [],
            generation: generation
        )
    }

    private func fetchGaodeTrafficBar(generation: Int) -> Bool {
        guard zh,
              let dest = destination,
              let loc = manager.location else {
            return false
        }
        let key = NCVault.s(16237)
        let base = NCVault.s(16239)
        guard !key.isEmpty, !base.isEmpty else { return false }
        let origin = gcj02Coordinate(loc.coordinate)
        let query = "key=\(key)&origin=\(origin.longitude),\(origin.latitude)&destination=\(dest.longitude),\(dest.latitude)&strategy=4&extensions=all"
        guard let url = URL(string: base + "?" + query) else { return false }
        let total = routeCumulative.last ?? route?.distance ?? 0
        let travelled = max(0, total - remainingDistance)
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self = self else { return }
            var segments: [(Double, Int)] = []
            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let route = obj["route"] as? [String: Any],
               let paths = route["paths"] as? [[String: Any]],
               let path = paths.first,
               let steps = path["steps"] as? [[String: Any]] {
                for step in steps {
                    if let tmcs = step["tmcs"] as? [[String: Any]] {
                        for tmc in tmcs {
                            let distance = Double(tmc["distance"] as? String ?? "") ?? 0
                            let status = tmc["status"] as? String ?? ""
                            let level = status == "3" || status == "4" ? 2 : (status == "2" ? 1 : 0)
                            if distance > 0 {
                                segments.append((distance, level))
                            }
                        }
                    }
                }
            }
            DispatchQueue.main.async {
                guard self.navigating,
                      self.trafficBarGeneration == generation,
                      !segments.isEmpty else {
                    return
                }
                let segmentCount = min(8, max(2, Int(self.remainingDistance / 3000)))
                let segmentLength = self.remainingDistance / Double(segmentCount)
                var levels: [Int] = []
                var ends: [Double] = []
                var cursor = 0.0
                var index = 0
                for part in 0..<segmentCount {
                    let partEnd = segmentLength * Double(part + 1)
                    var worst = 0
                    while index < segments.count && cursor < partEnd {
                        worst = max(worst, segments[index].1)
                        cursor += segments[index].0
                        index += 1
                    }
                    levels.append(worst)
                    ends.append(travelled + partEnd)
                }
                self.trafficBarLevels = levels
                self.trafficBarSegmentEnds = ends
            }
        }.resume()
        return true
    }

    private func fetchTrafficBarSegment(
        _ points: [CLLocationCoordinate2D],
        ends: [Double],
        index: Int,
        levels: [Int],
        generation: Int
    ) {
        guard navigating,
              trafficBarGeneration == generation else {
            return
        }
        guard index + 1 < points.count else {
            trafficBarLevels = levels
            trafficBarSegmentEnds = ends
            return
        }
        let request = MKDirections.Request()
        request.source = MKMapItem(
            placemark: MKPlacemark(coordinate: points[index])
        )
        request.destination = MKMapItem(
            placemark: MKPlacemark(coordinate: points[index + 1])
        )
        request.transportType = .automobile
        request.departureDate = Date()
        MKDirections(request: request).calculateETA {
            [weak self] response, _ in
            DispatchQueue.main.async {
                guard let self = self,
                      self.navigating,
                      self.trafficBarGeneration == generation else {
                    return
                }
                guard let response = response,
                      response.expectedTravelTime > 0,
                      response.distance > 0 else {
                    // 查不到就保留旧显示条，下个周期再试，不编造。
                    return
                }
                let speedKmh = response.distance
                    / response.expectedTravelTime * 3.6
                let level: Int
                if speedKmh >= 30 {
                    level = 0
                } else if speedKmh >= 15 {
                    level = 1
                } else {
                    level = 2
                }
                self.fetchTrafficBarSegment(
                    points,
                    ends: ends,
                    index: index + 1,
                    levels: levels + [level],
                    generation: generation
                )
            }
        }
    }

    // 走过一段就把显示条最下面那段去掉，箭头始终代表当前位置。
    private func trimTrafficBar(travelled: Double) {
        while let firstEnd = trafficBarSegmentEnds.first,
              firstEnd <= travelled,
              !trafficBarLevels.isEmpty {
            trafficBarSegmentEnds.removeFirst()
            trafficBarLevels.removeFirst()
        }
    }

    // MARK: - 沿途经过城市天气提醒
    // 按路线距离采样经过的城市，逐个反查城市名再查当前天气。
    // 横幅显示沿途各城市温度；经过城市有雨、雪、雾或雷雨时语音提醒。
    // 每 30 分钟复查一次，同一城市不重复语音提醒。
    private struct RouteWeatherPoint {
        let coordinate: CLLocationCoordinate2D
        var name: String
        var isDestination: Bool
    }

    private struct RouteWeatherResult {
        let name: String
        let temperature: Double
        let code: Int
        let isDestination: Bool
    }

    private func checkRouteWeatherIfNeeded() {
        guard navigating, !routeCoordinates.isEmpty else { return }
        guard Date().timeIntervalSince(routeWeatherLastCheck) > 1800 else { return }
        routeWeatherLastCheck = Date()
        routeWeatherGeneration += 1
        let generation = routeWeatherGeneration
        let points = routeWeatherSamplePoints()
        guard !points.isEmpty else { return }
        resolveRouteWeatherCities(
            points,
            index: 0,
            resolved: [],
            generation: generation
        )
    }

    private func routeWeatherSamplePoints() -> [RouteWeatherPoint] {
        let total = routeCumulative.last ?? route?.distance ?? 0
        guard total > 0, !routeCoordinates.isEmpty else { return [] }
        let fractions: [Double]
        if total < 30000 {
            fractions = [0.5, 1.0]
        } else if total < 100000 {
            fractions = [0.25, 0.5, 0.75, 1.0]
        } else {
            fractions = [0.15, 0.32, 0.49, 0.66, 0.83, 1.0]
        }
        var samples: [RouteWeatherPoint] = []
        for (offset, fraction) in fractions.enumerated() {
            let target = total * fraction
            let index = routeCumulative.firstIndex(where: { $0 >= target })
                ?? routeCoordinates.count - 1
            let coordinate = routeCoordinates[index]
            let isDestination = offset == fractions.count - 1
            if let previous = samples.last {
                let previousLocation = CLLocation(
                    latitude: previous.coordinate.latitude,
                    longitude: previous.coordinate.longitude
                )
                let location = CLLocation(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude
                )
                if previousLocation.distance(from: location) < 5000 {
                    if isDestination {
                        samples[samples.count - 1] = RouteWeatherPoint(
                            coordinate: coordinate,
                            name: "",
                            isDestination: true
                        )
                    }
                    continue
                }
            }
            samples.append(
                RouteWeatherPoint(
                    coordinate: coordinate,
                    name: "",
                    isDestination: isDestination
                )
            )
        }
        return samples
    }

    private func resolveRouteWeatherCities(
        _ points: [RouteWeatherPoint],
        index: Int,
        resolved: [RouteWeatherPoint],
        generation: Int
    ) {
        guard navigating, routeWeatherGeneration == generation else { return }
        guard index < points.count else {
            fetchRouteWeather(
                resolved,
                index: 0,
                results: [],
                generation: generation
            )
            return
        }
        let point = points[index]
        let location = CLLocation(
            latitude: point.coordinate.latitude,
            longitude: point.coordinate.longitude
        )
        let locale = Locale(identifier: zh ? "zh_CN" : "en_US")
        CLGeocoder().reverseGeocodeLocation(
            location,
            preferredLocale: locale
        ) { [weak self] placemarks, _ in
            guard let self = self,
                  self.navigating,
                  self.routeWeatherGeneration == generation else { return }
            let placemark = placemarks?.first
            var name = placemark?.locality
                ?? placemark?.subLocality
                ?? placemark?.administrativeArea
                ?? ""
            if name.isEmpty {
                if point.isDestination, !self.destinationName.isEmpty {
                    name = self.destinationName
                } else {
                    name = self.zh ? "沿途" : "Along route"
                }
            }
            var next = resolved
            if let existing = next.firstIndex(where: { $0.name == name }) {
                if point.isDestination {
                    next[existing].isDestination = true
                }
            } else {
                next.append(
                    RouteWeatherPoint(
                        coordinate: point.coordinate,
                        name: name,
                        isDestination: point.isDestination
                    )
                )
            }
            self.resolveRouteWeatherCities(
                points,
                index: index + 1,
                resolved: next,
                generation: generation
            )
        }
    }

    private func fetchRouteWeather(
        _ points: [RouteWeatherPoint],
        index: Int,
        results: [RouteWeatherResult],
        generation: Int
    ) {
        guard navigating, routeWeatherGeneration == generation else { return }
        guard index < points.count else {
            applyRouteWeather(results, generation: generation)
            return
        }
        let point = points[index]
        let host = ["api", "open-meteo", "com"].joined(separator: ".")
        let urlText = NCVault.f(
            1,
            [
                host,
                "\(point.coordinate.latitude)",
                "\(point.coordinate.longitude)"
            ]
        )
        guard let url = URL(string: urlText) else {
            fetchRouteWeather(
                points,
                index: index + 1,
                results: results,
                generation: generation
            )
            return
        }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            var next = results
            if let data = data,
               let object = try? JSONSerialization.jsonObject(with: data)
                as? [String: Any],
               let current = object["current"] as? [String: Any],
               let code = current["weather_code"] as? Int,
               let temperature = current["temperature_2m"] as? Double {
                next.append(
                    RouteWeatherResult(
                        name: point.name,
                        temperature: temperature,
                        code: code,
                        isDestination: point.isDestination
                    )
                )
            }
            DispatchQueue.main.async {
                guard let self = self,
                      self.navigating,
                      self.routeWeatherGeneration == generation else { return }
                self.fetchRouteWeather(
                    points,
                    index: index + 1,
                    results: next,
                    generation: generation
                )
            }
        }.resume()
    }

    private func routeWeatherSeverity(_ code: Int) -> String? {
        if code >= 95 {
            return zh ? "雷雨" : "thunderstorms"
        }
        if (71...77).contains(code) || code == 85 || code == 86 {
            return zh ? "有雪" : "snow"
        }
        if code == 45 || code == 48 {
            return zh ? "有雾" : "fog"
        }
        if (51...67).contains(code) || (80...82).contains(code) {
            return zh ? "有雨" : "rain"
        }
        return nil
    }

    private func applyRouteWeather(
        _ results: [RouteWeatherResult],
        generation: Int
    ) {
        guard navigating, routeWeatherGeneration == generation else { return }
        guard !results.isEmpty else {
            // 全部查询失败时 5 分钟后再试，不记成已提醒。
            routeWeatherLastCheck = Date().addingTimeInterval(-1500)
            return
        }
        let adverse = results.filter {
            routeWeatherSeverity($0.code) != nil
        }
        if adverse.isEmpty {
            let parts = results.map { result in
                "\(result.name) \(Int(result.temperature.rounded()))°"
            }
            let prefix = zh ? "沿途：" : "Along route: "
            weatherText = prefix + parts.joined(separator: " · ")
            return
        }
        let adverseParts = adverse.prefix(2).map { result in
            let severity = routeWeatherSeverity(result.code) ?? ""
            return zh
                ? "\(result.name)\(severity)"
                : "\(severity) in \(result.name)"
        }
        var text = zh
            ? "经过\(adverseParts.joined(separator: "、"))，请慢行"
            : "Slow down: \(adverseParts.joined(separator: ", "))"
        let destinationResult = results.first(where: { $0.isDestination })
        let destinationAdverse = adverse.contains(where: { $0.isDestination })
        if let destinationResult = destinationResult, !destinationAdverse {
            let temperature = Int(destinationResult.temperature.rounded())
            text += zh
                ? " · 目的地 \(temperature)°C"
                : " · Destination \(temperature)°C"
        }
        weatherText = text
        let newAdverse = adverse.filter {
            !routeWeatherAlertedCities.contains($0.name)
        }
        for result in adverse {
            routeWeatherAlertedCities.insert(result.name)
        }
        guard !newAdverse.isEmpty else { return }
        let newParts = newAdverse.prefix(2).map { result in
            let severity = routeWeatherSeverity(result.code) ?? ""
            return zh
                ? "\(result.name)\(severity)"
                : "\(severity) in \(result.name)"
        }
        let speech = zh
            ? "前方经过\(newParts.joined(separator: "、"))，请慢行"
            : "Bad weather ahead: \(newParts.joined(separator: ", ")). Slow down."
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in
            guard let self = self,
                  self.navigating,
                  self.routeWeatherGeneration == generation else { return }
            self.speak(speech)
        }
    }
    // MARK: - 电子狗（测速摄像头 / 红绿灯 / 限速 / 超速）
    // 数据来自 OpenStreetMap 公开数据（Overpass），免费、无密钥，
    // 但国内覆盖不全、可能过期，不能和高德电子狗比完整。
    // 只报路线前方 1000 米内、离路线不超过 60 米的摄像头，
    // 身后、旁边路、停车场、服务区都不报；500 米和 200 米
    // 各提醒一次。步行导航不启用。
    private func parseSpeedLimit(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let digits = trimmed.prefix {
            $0.isNumber || $0 == "."
        }
        guard let value = Double(digits), value > 0 else {
            return nil
        }
        let kmh = trimmed.lowercased().contains("mph")
            ? value * 1.60934
            : value
        guard kmh >= 5, kmh <= 130 else { return nil }
        return kmh.rounded()
    }

    private func clearCameraDisplay() {
        cameraText = ""
        speedLimitText = ""
        cameraAlertIsLight = false
        isOverspeeding = false
    }

    private func fetchCamerasIfNeeded(_ raw: CLLocation) {
        let movedFar: Bool
        if let center = cameraFetchCenter {
            movedFar = raw.distance(from: center) > 3000
        } else {
            movedFar = true
        }
        let stale = Date().timeIntervalSince(cameraFetchAt) > 180
        guard movedFar || stale else { return }
        cameraFetchAt = Date()
        cameraFetchCenter = raw
        let query = "[out:json][timeout:15];("
            + "node[\"highway\"=\"speed_camera\"];"
            + "node[\"highway\"=\"traffic_signals\"];"
            + "node[\"amenity\"=\"parking\"];"
            + "node[\"highway\"=\"services\"];"
            + ")(around:10000,\(raw.coordinate.latitude),"
            + "\(raw.coordinate.longitude));out body 300;"
        guard let url = URL(string: NCVault.s(0)) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = ("data=" + query).data(using: .utf8)
        request.timeoutInterval = 20
        URLSession.shared.dataTask(with: request) {
            [weak self] data, _, _ in
            guard let self = self,
                  let data = data,
                  let object = try? JSONSerialization.jsonObject(
                      with: data
                  ) as? [String: Any],
                  let elements = object["elements"]
                      as? [[String: Any]] else {
                return
            }
            var seen: Set<String> = []
            var list: [(Double, Double, String)] = []
            for element in elements {
                guard let latitude = element["lat"] as? Double,
                      let longitude = element["lon"] as? Double
                else {
                    continue
                }
                let tags = element["tags"] as? [String: Any]
                let highway = tags?["highway"] as? String
                let amenity = tags?["amenity"] as? String
                let kind: String
                if highway == "traffic_signals" {
                    kind = "light"
                } else if amenity == "parking" {
                    kind = "parking"
                } else if highway == "services" {
                    kind = "services"
                } else if let limit = self.parseSpeedLimit(
                    tags?["maxspeed"] as? String ?? ""
                ) {
                    kind = String(Int(limit))
                } else {
                    kind = ""
                }
                let key = "\(latitude),\(longitude),\(kind)"
                guard !seen.contains(key) else { continue }
                seen.insert(key)
                list.append((latitude, longitude, kind))
            }
            DispatchQueue.main.async {
                guard self.navigating else { return }
                self.cameras = list
                self.cameraPoints = list
            }
        }.resume()
    }

    private func updateGPSText(_ raw: CLLocation) {
        if raw.horizontalAccuracy < 0 {
            gpsText = zh ? "手机卫星信号弱" : "GPS weak"
        } else if raw.horizontalAccuracy <= 10 {
            gpsText = zh ? "卫星信号强" : "GPS strong"
        } else if raw.horizontalAccuracy <= 30 {
            gpsText = zh ? "卫星信号中" : "GPS medium"
        } else {
            gpsText = zh ? "手机卫星信号弱" : "GPS weak"
        }
    }

    // 摄像头 500 米、200 米各语音提醒一次；
    // 刚查到时已经很近，就只报实际距离那一次，
    // 不补报 500 米。导航和巡航共用。
    private func announceCameraIfNeeded(
        key: String,
        ahead: Double,
        limit: Double?
    ) {
        let stage: Int?
        if ahead <= 220 {
            stage = 200
        } else if ahead <= 550 {
            stage = 500
        } else {
            stage = nil
        }
        guard let stage = stage else { return }
        let stageKey = key + "-\(stage)"
        guard !cameraAlerted.contains(stageKey) else {
            return
        }
        cameraAlerted.insert(stageKey)
        if stage == 200 {
            cameraAlerted.insert(key + "-500")
        }
        let distanceText = stage == 200
            ? 200
            : max(50, Int(ahead / 10) * 10)
        var speech = zh
            ? "前方\(distanceText)米测速摄像头"
            : "Speed camera \(distanceText) meters ahead"
        if let limit = limit {
            speech += zh
                ? "，限速\(Int(limit))"
                : ", limit \(Int(limit))"
        }
        speech += zh ? "，请减速" : ". Slow down."
        speak(speech)
    }

    // 电子狗横幅：优先测速摄像头，没有才显示红绿灯，
    // 超速变红并语音提醒。导航和巡航共用。
    private func updateCameraBanner(
        nearestCamera: (ahead: Double, limit: Double?)?,
        nearestLight: Double?
    ) {
        if let camera = nearestCamera {
            cameraAlertIsLight = false
            let distance = Int(camera.ahead.rounded())
            if let limit = camera.limit {
                speedLimitText = String(Int(limit))
                isOverspeeding = currentSpeedKmh > limit
                cameraText = zh
                    ? "前方 \(distance) 米测速摄像头 · 限速 \(Int(limit))"
                    : "Speed camera \(distance) m ahead · limit \(Int(limit))"
                if currentSpeedKmh > limit + 10,
                   Date().timeIntervalSince(lastOverspeed) > 30 {
                    lastOverspeed = Date()
                    speak(zh
                        ? "您已超速，限速\(Int(limit))，请减速"
                        : "You are speeding. Limit \(Int(limit)). Slow down.")
                }
            } else {
                speedLimitText = ""
                isOverspeeding = false
                cameraText = zh
                    ? "前方 \(distance) 米测速摄像头"
                    : "Speed camera \(distance) m ahead"
            }
        } else if let light = nearestLight {
            cameraAlertIsLight = true
            speedLimitText = ""
            isOverspeeding = false
            let distance = Int(light.rounded())
            cameraText = zh
                ? "前方 \(distance) 米红绿灯"
                : "Traffic light \(distance) m ahead"
        } else {
            clearCameraDisplay()
        }
    }

    private func checkCameras(_ raw: CLLocation) {
        updateGPSText(raw)
        // 电子狗只在驾车导航用，步行不报摄像头。
        guard transport == 0 else {
            clearCameraDisplay()
            if !cameraPoints.isEmpty {
                cameraPoints = []
                cameras = []
            }
            return
        }
        fetchCamerasIfNeeded(raw)
        // 还没匹配上路线（刚开始导航或正在重规划）先不报，
        // 避免把身后和旁边路的摄像头误报成前方。
        guard !routeCoordinates.isEmpty,
              routeTravelledDistance >= 0,
              routeMatchedDistance <= 120 else {
            clearCameraDisplay()
            return
        }
        // 只看路线前方 1200 米这一段的路线点。
        let windowStart = routeCumulative.firstIndex {
            $0 >= routeTravelledDistance - 50
        } ?? routeCoordinates.count - 1
        let windowEnd = routeCumulative.firstIndex {
            $0 > routeTravelledDistance + 1200
        } ?? routeCoordinates.count - 1
        guard windowStart <= windowEnd else {
            clearCameraDisplay()
            return
        }
        var nearestCamera: (ahead: Double, limit: Double?)?
        var nearestLight: Double?
        for camera in cameras {
            let kind = camera.2
            guard kind != "parking", kind != "services" else {
                continue
            }
            let rawPoint = CLLocation(
                latitude: camera.0,
                longitude: camera.1
            )
            let straightDistance = raw.distance(from: rawPoint)
            let key = "\(camera.0),\(camera.1)"
            if straightDistance > 2000 {
                cameraAlerted = cameraAlerted.filter {
                    !$0.hasPrefix(key + "-")
                }
                continue
            }
            guard straightDistance < 1400 else { continue }
            let mapCoordinate = gcj02Coordinate(rawPoint.coordinate)
            let mapPoint = CLLocation(
                latitude: mapCoordinate.latitude,
                longitude: mapCoordinate.longitude
            )
            var bestIndex = windowStart
            var bestLateral = Double.greatestFiniteMagnitude
            for index in windowStart...windowEnd {
                let routePoint = CLLocation(
                    latitude: routeCoordinates[index].latitude,
                    longitude: routeCoordinates[index].longitude
                )
                let lateral = mapPoint.distance(from: routePoint)
                if lateral < bestLateral {
                    bestLateral = lateral
                    bestIndex = index
                }
            }
            let ahead = routeCumulative[bestIndex]
                - routeTravelledDistance
            if ahead < -200 {
                cameraAlerted = cameraAlerted.filter {
                    !$0.hasPrefix(key + "-")
                }
                continue
            }
            let isLight = kind == "light"
            let lateralLimit = isLight ? 80.0 : 60.0
            guard ahead > 20,
                  ahead <= 1000,
                  bestLateral <= lateralLimit else {
                continue
            }
            if isLight {
                if nearestLight == nil || ahead < nearestLight! {
                    nearestLight = ahead
                }
                continue
            }
            let limit = parseSpeedLimit(kind)
            if nearestCamera == nil
                || ahead < nearestCamera!.ahead {
                nearestCamera = (ahead, limit)
            }
            announceCameraIfNeeded(
                key: key,
                ahead: ahead,
                limit: limit
            )
        }
        updateCameraBanner(
            nearestCamera: nearestCamera,
            nearestLight: nearestLight
        )
    }

    // 巡航电子狗：没有路线，按行驶方向判断前方。
    // 摄像头在前方 1000 米内、偏离行驶方向的横向
    // 距离不超过 80 米才报；身后和旁边路不报。
    // 没有路线数据，弯道和平行路可能不如导航准确。
    private func checkCruiseCameras(_ raw: CLLocation) {
        updateGPSText(raw)
        fetchCamerasIfNeeded(raw)
        // 行驶方向优先用 GPS course，静止或低速时
        // course 不可靠，退回指南针方向。
        let course = raw.course >= 0
            && currentSpeedKmh >= 5
            ? raw.course
            : headingDegrees
        var nearestCamera: (ahead: Double, limit: Double?)?
        var nearestLight: Double?
        for camera in cameras {
            let kind = camera.2
            guard kind != "parking", kind != "services" else {
                continue
            }
            let point = CLLocation(
                latitude: camera.0,
                longitude: camera.1
            )
            let distance = raw.distance(from: point)
            let key = "\(camera.0),\(camera.1)"
            if distance > 2000 {
                cameraAlerted = cameraAlerted.filter {
                    !$0.hasPrefix(key + "-")
                }
                continue
            }
            guard distance >= 20, distance <= 1100 else {
                continue
            }
            let bearing = bearingDegrees(
                from: raw.coordinate,
                to: point.coordinate
            )
            var difference = abs(bearing - course)
            if difference > 180 {
                difference = 360 - difference
            }
            guard difference <= 45 else { continue }
            let radians = difference * Double.pi / 180
            let ahead = distance * cos(radians)
            let lateral = distance * sin(radians)
            let isLight = kind == "light"
            let lateralLimit = isLight ? 100.0 : 80.0
            guard ahead > 20,
                  ahead <= 1000,
                  lateral <= lateralLimit else {
                continue
            }
            if isLight {
                if nearestLight == nil || ahead < nearestLight! {
                    nearestLight = ahead
                }
                continue
            }
            let limit = parseSpeedLimit(kind)
            if nearestCamera == nil
                || ahead < nearestCamera!.ahead {
                nearestCamera = (ahead, limit)
            }
            announceCameraIfNeeded(
                key: key,
                ahead: ahead,
                limit: limit
            )
        }
        updateCameraBanner(
            nearestCamera: nearestCamera,
            nearestLight: nearestLight
        )
    }

    private func bearingDegrees(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) -> Double {
        let startLatitude = start.latitude * Double.pi / 180
        let endLatitude = end.latitude * Double.pi / 180
        let longitudeDifference =
            (end.longitude - start.longitude) * Double.pi / 180
        let y = sin(longitudeDifference) * cos(endLatitude)
        let x = cos(startLatitude) * sin(endLatitude)
            - sin(startLatitude)
            * cos(endLatitude)
            * cos(longitudeDifference)
        let bearing = atan2(y, x) * 180 / Double.pi
        return bearing < 0 ? bearing + 360 : bearing
    }
    private func navigationFemaleVoice() -> AVSpeechSynthesisVoice? {
        let cantonese = zh && voiceLanguage == "cantonese"
        let language = !zh
            ? "en-US"
            : (cantonese ? "zh-HK" : "zh-CN")
        // 普通话女声优先 Lilian（黎瀲），北梦试听后选定，
        // 比婷婷自然柔和。Lilian 需在系统设置里下载，
        // 没下载的手机退回 Yu-shu（Siri 女声）；
        // 婷婷不好听，放最后兜底。
        // 粤语女声优先 Sin-ji，没下载退回粤语 Siri 女声，
        // 再退回任意粤语女声；粤语声音同样要在系统
        // 设置里下载，代码不能替用户下载。
        // 同名多个版本时下面按 quality 取最高，
        // 下载了 Premium 就用 Premium。
        let preferredNames: [String]
        if !zh {
            preferredNames = ["Samantha", "siri_female"]
        } else if cantonese {
            preferredNames = [
                "Sin-ji",
                "Sinji",
                "siri_female"
            ]
        } else {
            preferredNames = [
                "Lilian",
                "黎瀲",
                "Yu-shu",
                "siri_female",
                "Tian-Tian",
                "Ting-Ting",
                "Tingting",
                "婷婷"
            ]
        }
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .filter { voice in
                if cantonese {
                    // 不同系统版本粤语语言标记可能是
                    // zh-HK 或 yue-HK，两种都认。
                    return voice.language == "zh-HK"
                        || voice.language.hasPrefix("yue")
                }
                return voice.language == language
            }

        func normalized(_ text: String) -> String {
            text.lowercased()
                .replacingOccurrences(of: "-", with: "")
                .replacingOccurrences(of: "_", with: "")
                .replacingOccurrences(of: " ", with: "")
        }

        for name in preferredNames {
            let key = normalized(name)
            let matched = voices.filter { voice in
                normalized(voice.name) == key
                    || normalized(voice.identifier).contains(key)
            }
            if let best = matched.max(by: {
                $0.quality.rawValue < $1.quality.rawValue
            }) {
                return best
            }
        }

        // 兜底取普通女声，避开 Eddy/Flo/Rocko 这类趣味音色。
        let noveltyNames = ["Eddy", "Flo", "Rocko", "Grandma", "Grandpa"]
        let femaleVoices = voices.filter { voice in
            voice.gender == .female
                && !noveltyNames.contains(voice.name)
        }
        if let bestFemale = femaleVoices.max(by: {
            $0.quality.rawValue < $1.quality.rawValue
        }) {
            return bestFemale
        }

        return AVSpeechSynthesisVoice(language: language)
    }

    private func speak(_ text: String) {
        let text = gaodeMode ? instruction : text
        // Only stay quiet while a quake countdown is actually
        // running. A stale quake.island text left over after a
        // simulation must not mute navigation forever.
        let quakeActive = !(UserDefaults.standard.string(forKey: "quake.island") ?? "").isEmpty
            && UserDefaults.standard.double(forKey: "quake.end") > Date().timeIntervalSince1970 - 60
        guard voiceOn, !text.isEmpty, !quakeActive else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = navigationFemaleVoice()
        utterance.pitchMultiplier = 1.05
        utterance.rate = 0.5
        utterance.volume = 1
        synthesizer.speak(utterance)
    }
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        headingDegrees = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard navigating, let rawLocation = locations.last, rawLocation.horizontalAccuracy >= 0, rawLocation.horizontalAccuracy <= 65 else { return }
        lastRawLocation = rawLocation
        let location = gcj02Location(rawLocation)
        currentSpeedKmh = location.speed >= 0 ? location.speed * 3.6 : 0
        if cruising {
            if let last = lastCruiseLocation {
                let step = last.distance(from: rawLocation)
                // 静止时 GPS 抖动不累计里程。
                if step >= 5, step <= 1000,
                   currentSpeedKmh >= 3 {
                    cruiseDistance += step
                }
            }
            lastCruiseLocation = rawLocation
            if let startedAt = cruiseStartedAt {
                cruiseElapsed = max(
                    0,
                    Int(Date().timeIntervalSince(startedAt))
                )
            }
            checkCruiseCameras(rawLocation)
            pushNavIsland()
            return
        }
        guard let destination = destination else { return }
        checkCameras(rawLocation)
        if currentSpeedKmh > tripMaxSpeedKmh && currentSpeedKmh <= 250 { tripMaxSpeedKmh = currentSpeedKmh }
        if tripStartName.isEmpty {
            tripStartName = zh ? "出发地" : "Start"
            CLGeocoder().reverseGeocodeLocation(location) { [weak self] placemarks, _ in
                guard let self = self, let pm = placemarks?.first else { return }
                let parts = [pm.locality, pm.subLocality, pm.name].compactMap { $0 }.filter { !$0.isEmpty }
                var seen: [String] = []
                for part in parts where !seen.contains(part) { seen.append(part) }
                if !seen.isEmpty { self.tripStartName = seen.joined() }
            }
        }
        if let last = tripPoints.last {
            let prev = CLLocation(latitude: last[0], longitude: last[1])
            let step = prev.distance(from: location)
            if step >= 10 && step <= 1000 { tripPoints.append([location.coordinate.latitude, location.coordinate.longitude]); tripDistance += step }
        } else {
            tripPoints.append([location.coordinate.latitude, location.coordinate.longitude])
        }
        if tripPoints.count > 3000 { tripPoints.removeFirst(tripPoints.count - 3000) }
        if awaitingStartFix {
            if Date().timeIntervalSince(location.timestamp) < 10 {
                awaitingStartFix = false
                instruction = zh ? "正在规划路线…" : "Planning route…"
                calculate(from: location, announce: true)
            }
            return
        }
        let destinationLocation = CLLocation(latitude: destination.latitude, longitude: destination.longitude)
        if location.distance(from: destinationLocation) < 30 {
            let parkingSaved =
                saveParkingRecordFromNavigation(force: true)
            saveTripRecord()
            arrived = true
            navigating = false
            nextTurnCoordinate = nil
            currentRoadName = ""
            alternateRoutes = []
            instruction = zh ? "已到达目的地" : "You have arrived"
            distanceToTurn = 0
            remainingDistance = 0
            remainingTime = 0
            currentSpeedKmh = 0
            trafficBarLevels = []
            trafficBarSegmentEnds = []
            trafficBarGeneration += 1
            cameraText = ""
            speedLimitText = ""
            cameraAlertIsLight = false
            isOverspeeding = false
            routeTravelledDistance = -1
            clearLaneGuidance()
            manager.stopUpdatingLocation()
            manager.stopUpdatingHeading()
            if parkingSaved {
                speak(
                    instruction
                        + (zh
                            ? "，停车位置已保存，可在停车找车里步行找车"
                            : ". Parking spot saved. Use Find my car to walk back.")
                )
            } else {
                speak(instruction)
            }
            pushNavIsland(force: true)
            return
        }
        guard let route = route, !routeCoordinates.isEmpty else { return }
        checkRouteWeatherIfNeeded()
        var nearestIndex = 0
        var nearestDistance = Double.greatestFiniteMagnitude
        for i in routeCoordinates.indices {
            let point = CLLocation(latitude: routeCoordinates[i].latitude, longitude: routeCoordinates[i].longitude)
            let distance = location.distance(from: point)
            if distance < nearestDistance { nearestDistance = distance; nearestIndex = i }
        }
        let total = routeCumulative.last ?? route.distance
        routeTravelledDistance = routeCumulative[nearestIndex]
        routeMatchedDistance = nearestDistance
        remainingDistance = max(0, total - routeCumulative[nearestIndex])
        remainingTime = route.distance > 0 ? route.expectedTravelTime * min(1, remainingDistance / route.distance) : 0
        trimTrafficBar(travelled: routeCumulative[nearestIndex])
        checkTrafficBarIfNeeded()
        while stepIndex + 1 < steps.count, let end = stepEnd(steps[stepIndex]), location.distance(from: end) < 35 {
            stepIndex += 1
            instruction = steps[stepIndex].instructions
            updateNextTurnInfo()
            speak(instruction)
        }
        if stepIndex < steps.count, let end = stepEnd(steps[stepIndex]) {
            distanceToTurn = location.distance(from: end)
        } else {
            distanceToTurn = remainingDistance
        }
        checkAdvanceAnnouncement(
            distance: distanceToTurn,
            routeMatched: nearestDistance <= 80
        )
        if nearestDistance > 80 && Date().timeIntervalSince(lastReroute) > 20 {
            lastReroute = Date()
            speak(zh ? "已偏离路线，正在重新规划" : "Off route. Rerouting.")
            laneLoadNeeded = transport == 0
            calculate(from: location, announce: false)
        }
        updateLaneGuidance(from: rawLocation)
        pushNavIsland()
    }
}
// 导航路况显示条：右侧竖条，上面是目的地、下面箭头是当前位置，
// 绿通畅、黄缓慢、红拥堵，和高德导航右侧路况条一样的位置。
struct NavTrafficBarView: View {
    let levels: [Int]
    let zh: Bool
    let compact: Bool

    private func color(for level: Int) -> Color {
        if level >= 2 {
            return Color(red: 0.95, green: 0.20, blue: 0.20)
        }
        if level == 1 {
            return Color(red: 1.0, green: 0.75, blue: 0.10)
        }
        return Color(red: 0.05, green: 0.85, blue: 0.35)
    }

    var body: some View {
        let barHeight: CGFloat = compact ? 84 : 210
        let segmentHeight = levels.isEmpty
            ? barHeight
            : barHeight / CGFloat(levels.count)
        VStack(spacing: compact ? 4 : 6) {
            Text(zh ? "路况" : "Traffic")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    Capsule().fill(Color.black.opacity(0.55))
                )
            VStack(spacing: 0) {
                ForEach(
                    Array(levels.reversed().enumerated()),
                    id: \.offset
                ) { _, level in
                    Rectangle()
                        .fill(color(for: level))
                        .frame(
                            width: compact ? 14 : 18,
                            height: segmentHeight
                        )
                }
            }
            .frame(
                width: compact ? 14 : 18,
                height: barHeight
            )
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(
                        Color.white.opacity(0.85),
                        lineWidth: 2
                    )
            )
            .shadow(
                color: Color.black.opacity(0.20),
                radius: 5,
                x: 0,
                y: 2
            )
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(
                        width: compact ? 24 : 28,
                        height: compact ? 24 : 28
                    )
                    .shadow(
                        color: Color.black.opacity(0.25),
                        radius: 4,
                        x: 0,
                        y: 2
                    )
                Image(systemName: "location.north.fill")
                    .font(
                        .system(
                            size: compact ? 13 : 15,
                            weight: .bold
                        )
                    )
                    .foregroundColor(
                        Color(red: 0.10, green: 0.45, blue: 1.0)
                    )
            }
        }
        .accessibilityLabel(zh ? "路况显示条" : "Traffic bar")
    }
}

// 导航电子狗横幅：测速摄像头 / 红绿灯 + 限速圆牌，
// 超速时整条变红。图标用系统图标，不用 emoji。
struct NavElectronicDogView: View {
    let text: String
    let limitText: String
    let isLight: Bool
    let overspeeding: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(
                systemName: isLight
                    ? compatSymbol(
                        "trafficlight.fill",
                        "exclamationmark.circle.fill"
                    )
                    : "video.fill"
            )
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(overspeeding ? .white : .yellow)
            Text(text)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(overspeeding ? .white : .yellow)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            if !limitText.isEmpty {
                Text(limitText)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(.black)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white))
                    .overlay(
                        Circle().stroke(Color.red, lineWidth: 5)
                    )
            }
        }
        .padding(.horizontal, overspeeding ? 10 : 0)
        .padding(.vertical, overspeeding ? 5 : 0)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    overspeeding
                        ? Color.red.opacity(0.92)
                        : Color.clear
                )
        )
    }
}


struct GaodeOptionRow: View {
    let title: String
    let selected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
                    .opacity(selected ? 1 : 0)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selected ? Color.blue.opacity(0.15) : Color.gray.opacity(0.12))
            )
        }
    }
}


struct PlateSettingsView: View {
    let zh: Bool
    @Binding var plateText: String
    @Environment(\.presentationMode) private var presentationMode
    @State private var newEnergy = UserDefaults.standard.bool(forKey: "mapPlateNewEnergy")
    @State private var avoid = UserDefaults.standard.object(forKey: "mapPlateAvoid") == nil
        || UserDefaults.standard.bool(forKey: "mapPlateAvoid")
    @State private var tailRemind = UserDefaults.standard.bool(forKey: "mapPlateTailRemind")
    @State private var tolls = UserDefaults.standard.stringArray(forKey: "mapTollRecords") ?? []
    @State private var tollAmount = ""
    @State private var showProvince = false
    @State private var powerType = UserDefaults.standard.string(forKey: "mapPlatePower") ?? "汽油"
    @State private var plateFocused = false
    private var mapNightDark: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour >= 19 || hour < 6
    }
    private var tailText: String {
        let digits = plateText.filter { $0.isNumber }
        guard let last = digits.last else {
            return zh ? "填车牌后显示尾号" : "Enter plate"
        }
        return zh ? "你的尾号是 \(last)，限行日请留意当地规则" : "Tail \(last)"
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(zh ? "车辆限行设置" : "Plate settings")
                    .font(.title2.weight(.bold))
                Spacer()
                Button(zh ? "完成" : "Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .font(.headline)
            }
            Text(zh ? "车牌号（只存本机）" : "Plate (on device)")
                .font(.subheadline)
                .foregroundColor(.gray)
            HStack(spacing: 6) {
                ForEach(0..<8, id: \.self) { index in
                    let chars = Array(plateText)
                    Button {
                        if index == 0 {
                            showProvince.toggle()
                        } else {
                            plateFocused = true
                        }
                    } label: {
                        Text(index < chars.count ? String(chars[index]) : (index == 7 ? "新能源" : ""))
                            .font(index == 7 && chars.count < 8 ? .caption2 : .title3.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(RoundedRectangle(cornerRadius: 10).fill(index == 0 ? Color.blue : Color.gray.opacity(0.12)))
                            .foregroundColor(index == 0 ? .white : .primary)
                    }
                }
            }
            if showProvince {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 9), spacing: 6) {
                    ForEach(Array("京津沪渝冀晋辽吉黑苏浙皖闽赣鲁豫鄂湘粤琼川贵云陕甘青桂蒙藏宁新"), id: \.self) { province in
                        Button(String(province)) {
                            var chars = Array(plateText)
                            if chars.isEmpty {
                                plateText = String(province)
                            } else {
                                chars[0] = province
                                plateText = String(chars)
                            }
                            UserDefaults.standard.set(plateText, forKey: "mapPlate")
                            showProvince = false
                        }
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                    }
                }
            }
            FocusTextField(
                placeholder: zh ? "输入后面号码，如 A12345" : "Plate",
                text: $plateText,
                focused: $plateFocused
            )
            .frame(height: 1)
            .opacity(0.01)
                .onChange(of: plateText) { value in
                    UserDefaults.standard.set(value, forKey: "mapPlate")
                }
            Text(zh ? "动力类型" : "Power")
                .font(.subheadline)
                .foregroundColor(.gray)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                ForEach(["汽油", "柴油", "油电混动", "纯电动", "插混/增程"], id: \.self) { type in
                    Button(type) {
                        powerType = type
                        UserDefaults.standard.set(type, forKey: "mapPlatePower")
                        let isNew = type == "纯电动" || type == "插混/增程"
                        newEnergy = isNew
                        UserDefaults.standard.set(isNew, forKey: "mapPlateNewEnergy")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(powerType == type ? Color.blue : Color.gray.opacity(0.12)))
                    .foregroundColor(powerType == type ? .white : .primary)
                }
            }
            HStack(spacing: 10) {
                Button(zh ? "燃油车" : "Fuel") {
                    newEnergy = false
                    UserDefaults.standard.set(false, forKey: "mapPlateNewEnergy")
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(newEnergy ? Color.gray.opacity(0.15) : Color.blue))
                .foregroundColor(newEnergy ? .primary : .white)
                Button(zh ? "新能源" : "New energy") {
                    newEnergy = true
                    UserDefaults.standard.set(true, forKey: "mapPlateNewEnergy")
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(newEnergy ? Color.green : Color.gray.opacity(0.15)))
                .foregroundColor(newEnergy ? .white : .primary)
            }
            Toggle(zh ? "避开限行" : "Avoid restrictions", isOn: $avoid)
                .font(.headline)
                .onChange(of: avoid) { value in
                    UserDefaults.standard.set(value, forKey: "mapPlateAvoid")
                }
            Toggle(zh ? "尾号限行提醒" : "Tail reminder", isOn: $tailRemind)
                .font(.headline)
                .onChange(of: tailRemind) { value in
                    UserDefaults.standard.set(value, forKey: "mapPlateTailRemind")
                }
            if tailRemind {
                Text(tailText)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.orange)
            }
            Divider()
            Text(zh ? "通行费记录" : "Toll records")
                .font(.headline)
            HStack(spacing: 8) {
                TextField(zh ? "金额 元" : "Amount", text: $tollAmount)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.decimalPad)
                Button(zh ? "记一笔" : "Add") {
                    let amount = tollAmount.trimmingCharacters(in: .whitespaces)
                    if !amount.isEmpty {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd HH:mm"
                        tolls.insert(formatter.string(from: Date()) + "  " + amount + (zh ? " 元" : ""), at: 0)
                        UserDefaults.standard.set(tolls, forKey: "mapTollRecords")
                        tollAmount = ""
                    }
                }
                .font(.headline)
            }
            ForEach(tolls.prefix(10), id: \.self) { item in
                Text(item)
                    .font(.subheadline)
            }
            if !tolls.isEmpty {
                Button(zh ? "清空记录" : "Clear") {
                    tolls = []
                    UserDefaults.standard.set(tolls, forKey: "mapTollRecords")
                }
                .foregroundColor(.red)
            }
            Text(zh ? "开着时，高德路线自动避开限行路段" : "Gaode routes avoid restricted roads")
                .font(.caption)
                .foregroundColor(.gray)
            Spacer()
        }
        .padding(20)
    }
}

struct MapTapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    @Binding var 标记: MapPin?
    var moveID: Int
    var onMark: (CLLocationCoordinate2D) -> Void
    var onClear: (CLLocationCoordinate2D) -> Void
    var onMove: () -> Void
    var mapMode: Int
    var route: MKRoute?
    var trackSegments: [[CLLocationCoordinate2D]]
    var tripPreview: [CLLocationCoordinate2D] = []
    var navigating: Bool
    var navHeading: Double = 0
    var recenterID: Int
    var overviewID: Int
    var cameraPoints: [(Double, Double, String)] = []
    var shelterPoints: [MapSearchResult] = []
    // 路口方向引导箭头和道路名称，导航中才传。
    var turnCoordinate: CLLocationCoordinate2D?
    var turnKind = 0
    var turnDistance = 0.0
    var roadName = ""
    var alternateRoutes: [MKRoute] = []
    var gaodeLine: [CLLocationCoordinate2D] = []
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView(frame: .zero); map.delegate = context.coordinator; context.coordinator.mapView = map; map.showsUserLocation = true; map.setRegion(region, animated: false)
        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.longPressed(_:))); longPress.minimumPressDuration = 0.5; map.addGestureRecognizer(longPress)
        let singleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.singleTapped(_:))); singleTap.numberOfTapsRequired = 1; map.addGestureRecognizer(singleTap)
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.userMovedMap(_:))); pan.delegate = context.coordinator; map.addGestureRecognizer(pan)
        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.userMovedMap(_:))); pinch.delegate = context.coordinator; map.addGestureRecognizer(pinch)
        return map
    }
    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.refreshSnapArrow(map)
        let hour = Calendar.current.component(.hour, from: Date())
        let isNight = hour >= 19 || hour < 6
        // 地图和导航都按时间：白天浅色，晚上（19点到早上6点）深色。
        map.overrideUserInterfaceStyle = isNight ? .dark : .light
        map.mapType = mapMode == 3 ? .hybrid : (mapMode == 2 ? .mutedStandard : .standard)
        map.showsTraffic = mapMode == 1 || navigating
        let alternatePoints = alternateRoutes.reduce(0) {
            $0 + $1.polyline.pointCount
        }
        let overlayKey = "\(route?.polyline.pointCount ?? 0)-\(trackSegments.count)-\(tripPreview.count)-\(navigating)-\(alternateRoutes.count)-\(alternatePoints)-\(gaodeLine.count)"
        if context.coordinator.lastOverlayKey == overlayKey && !map.overlays.isEmpty {
            // 路线没变不重画，防闪烁卡顿
        } else {
        context.coordinator.lastOverlayKey = overlayKey
        map.removeOverlays(map.overlays)
        for segment in trackSegments {
            map.addOverlay(TrackCasingPolyline(coordinates: segment, count: segment.count))
            if segment.count > 1 {
                let step = max(1, segment.count / 300)
                for i in stride(from: step, to: segment.count, by: step) {
                    var pair = [segment[i - step], segment[i]]
                    let line = TrackPolyline(coordinates: &pair, count: 2)
                    let start = CLLocation(latitude: pair[0].latitude, longitude: pair[0].longitude)
                    let end = CLLocation(latitude: pair[1].latitude, longitude: pair[1].longitude)
                    let distance = start.distance(from: end)
                    line.speedColor = distance > 25 ? .systemRed : (distance > 10 ? .systemOrange : .systemGreen)
                    map.addOverlay(line)
                }
            }
        }
        if tripPreview.count > 1 {
            map.addOverlay(TrackCasingPolyline(coordinates: tripPreview, count: tripPreview.count))
            map.addOverlay(NavigationRoutePolyline(coordinates: tripPreview, count: tripPreview.count))
        }
        if gaodeLine.count > 1 {
            map.addOverlay(
                GaodeRoutePolyline(coordinates: gaodeLine, count: gaodeLine.count),
                level: .aboveRoads
            )
        }
        if let route = route {
            let count = route.polyline.pointCount
            var coordinates = [CLLocationCoordinate2D](
                repeating: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                count: count
            )
            route.polyline.getCoordinates(&coordinates, range: NSRange(location: 0, length: count))
            // 备选路线淡绿画在主路线下面，和高德一样。
            if navigating {
                for alternate in alternateRoutes {
                    let altCount = alternate.polyline.pointCount
                    var altCoordinates = [CLLocationCoordinate2D](
                        repeating: CLLocationCoordinate2D(
                            latitude: 0,
                            longitude: 0
                        ),
                        count: altCount
                    )
                    alternate.polyline.getCoordinates(
                        &altCoordinates,
                        range: NSRange(location: 0, length: altCount)
                    )
                    map.addOverlay(
                        AlternateRoutePolyline(
                            coordinates: altCoordinates,
                            count: altCount
                        ),
                        level: .aboveRoads
                    )
                }
            }
            map.addOverlay(RouteCasingPolyline(coordinates: coordinates, count: count), level: .aboveRoads)
            let mainLine = NavigationRoutePolyline(
                coordinates: coordinates,
                count: count
            )
            // 导航中绿线加白色箭头，预览保持蓝线。
            mainLine.showChevrons = navigating
            map.addOverlay(mainLine, level: .aboveRoads)
        }
        }
        if context.coordinator.lastMoveID != moveID { context.coordinator.lastMoveID = moveID; context.coordinator.suppressHeadingUntil = Date().addingTimeInterval(1.2); let span = region.span.latitudeDelta > 0 ? region.span : MKCoordinateSpan(latitudeDelta: min(map.region.span.latitudeDelta, 0.03), longitudeDelta: min(map.region.span.longitudeDelta, 0.03)); map.setRegion(MKCoordinateRegion(center: region.center, span: span), animated: true) }
        if context.coordinator.lastRecenterID != recenterID {
            context.coordinator.lastRecenterID = recenterID
            context.coordinator.previewToken += 1
            context.coordinator.suppressHeadingUntil = .distantPast
            context.coordinator.lastUserMove = .distantPast
            if navigating {
                let center = context.coordinator.headingManager.location.map { gcj02Coordinate($0.coordinate) } ?? map.userLocation.coordinate
                if center.latitude.isFinite && center.longitude.isFinite && abs(center.latitude) <= 90 && abs(center.longitude) <= 180 && (center.latitude != 0 || center.longitude != 0) { let heading = navHeading.isFinite ? (navHeading.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) : 0; map.setCamera(MKMapCamera(lookingAtCenter: center, fromDistance: 900, pitch: 45, heading: heading), animated: false) }
                map.setUserTrackingMode(.none, animated: false)
            } else {
                // 点定位回自己位置时保持手机方向，
                // 不能用 setRegion 把地图转回正北，
                // 不然箭头看起来反了，要转手机才恢复。
                let center = context.coordinator.headingManager.location.map { gcj02Coordinate($0.coordinate) } ?? map.userLocation.coordinate
                if center.latitude.isFinite && center.longitude.isFinite && abs(center.latitude) <= 90 && abs(center.longitude) <= 180 && (center.latitude != 0 || center.longitude != 0) {
                    let heading = navHeading.isFinite ? (navHeading.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) : 0
                    let cam = map.camera
                    map.setCamera(MKMapCamera(lookingAtCenter: center, fromDistance: cam.altitude > 0 ? cam.altitude : 1200, pitch: cam.pitch, heading: heading), animated: true)
                    if let view = map.view(for: map.userLocation) {
                        view.transform = .identity
                    }
                }
            }
        }
        if context.coordinator.lastOverviewID != overviewID {
            context.coordinator.lastOverviewID = overviewID
            if navigating, route != nil || !gaodeLine.isEmpty {
                // 手动预览期间暂停方向拉回定位，不然预览会被立刻冲掉。
                context.coordinator.previewToken += 1
                context.coordinator.suppressHeadingUntil =
                    Date().addingTimeInterval(2.8)
                map.setUserTrackingMode(.none, animated: false)
                let rect: MKMapRect
                if !gaodeLine.isEmpty {
                    rect = MKPolyline(coordinates: gaodeLine, count: gaodeLine.count).boundingMapRect
                } else if let route = route {
                    rect = route.polyline.boundingMapRect
                } else {
                    rect = map.visibleMapRect
                }
                map.setVisibleMapRect(
                    rect,
                    edgePadding: UIEdgeInsets(
                        top: 190, left: 45, bottom: 230, right: 45
                    ),
                    animated: true
                )
            }
        }
        if context.coordinator.lastNavigating != navigating {
            context.coordinator.lastNavigating = navigating
            map.showsUserLocation = false
            map.showsUserLocation = true
            context.coordinator.didStartPreview = false
            if navigating {
                map.setUserTrackingMode(.none, animated: false)
            } else {
                context.coordinator.previewToken += 1
                context.coordinator.suppressHeadingUntil = .distantPast
                map.setUserTrackingMode(.none, animated: true)
            }
        }
        // 开始导航时路线是异步算出来的，navigating 先变 true、route 后到，
        // 所以全路线预览要等 route 真正出现时才做，只做一次。
        // 重新规划不重复预览。预览期间暂停方向更新拉回定位，
        // 2.5 秒后自动回到自己的定位，和高德一样。
        if navigating, route != nil || !gaodeLine.isEmpty,
           !context.coordinator.didStartPreview {
            context.coordinator.didStartPreview = true
            context.coordinator.previewToken += 1
            let token = context.coordinator.previewToken
            context.coordinator.suppressHeadingUntil =
                Date().addingTimeInterval(2.8)
            map.setUserTrackingMode(.none, animated: false)
            let startRect: MKMapRect
            if !gaodeLine.isEmpty {
                startRect = MKPolyline(coordinates: gaodeLine, count: gaodeLine.count).boundingMapRect
            } else if let route = route {
                startRect = route.polyline.boundingMapRect
            } else {
                startRect = map.visibleMapRect
            }
            map.setVisibleMapRect(
                startRect,
                edgePadding: UIEdgeInsets(
                    top: 190, left: 45, bottom: 230, right: 45
                ),
                animated: true
            )
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                [weak map, weak coordinator = context.coordinator] in
                guard let map, let coordinator,
                      coordinator.parent.navigating else {
                    return
                }
                let center = coordinator.headingManager.location.map { gcj02Coordinate($0.coordinate) } ?? map.userLocation.coordinate
                guard center.latitude.isFinite,
                      center.longitude.isFinite,
                      abs(center.latitude) <= 85,
                      abs(center.longitude) <= 180,
                      center.latitude != 0 || center.longitude != 0 else {
                    return
                }
                coordinator.suppressHeadingUntil = .distantPast
                let heading = coordinator.parent.navHeading
                map.setCamera(
                    MKMapCamera(
                        lookingAtCenter: center,
                        fromDistance: 600,
                        pitch: 60,
                        heading: heading.isFinite ? (heading.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) : 0
                    ),
                    animated: true
                )
            }
        }
        if false && abs(context.coordinator.lastHeading - navHeading) > 2 {
            context.coordinator.lastHeading = navHeading
            let center = map.userLocation.coordinate
            if center.latitude.isFinite && center.longitude.isFinite && (center.latitude != 0 || center.longitude != 0) && navHeading.isFinite {
                if navigating {
                    map.setCamera(MKMapCamera(lookingAtCenter: center, fromDistance: 900, pitch: 45, heading: navHeading), animated: false)
                } else {
                    let cam = map.camera
                    cam.heading = navHeading
                    map.setCamera(cam, animated: false)
                }
            }
        }
        let old = map.annotations.filter {
            !($0 is MKUserLocation)
                && $0.title != "snaparrow"
                && $0.title != "turnarrow"
                && $0.title != "roadname"
        }
        let wanted = (标记 != nil ? 1 : 0)
            + (navigating ? cameraPoints.count : 0)
            + shelterPoints.count
        let oldShelterKeys = Set(
            old.filter {
                $0 is ShelterAnnotation
            }.map {
                String(
                    format: "%.6f,%.6f",
                    $0.coordinate.latitude,
                    $0.coordinate.longitude
                )
            }
        )
        let newShelterKeys = Set(
            shelterPoints.map {
                String(
                    format: "%.6f,%.6f",
                    $0.latitude,
                    $0.longitude
                )
            }
        )
        let pinChanged = 标记 != nil && !old.contains {
            abs(
                $0.coordinate.latitude
                    - 标记!.coordinate.latitude
            ) < 0.000001
                && abs(
                    $0.coordinate.longitude
                        - 标记!.coordinate.longitude
                ) < 0.000001
        }
        if old.count != wanted
            || pinChanged
            || oldShelterKeys != newShelterKeys {
            map.removeAnnotations(old)
            if let 标记 = 标记 {
                let annotation = MKPointAnnotation()
                annotation.coordinate = 标记.coordinate
                annotation.title = "标记"
                map.addAnnotation(annotation)
            }
            for shelter in shelterPoints {
                let annotation = ShelterAnnotation()
                annotation.coordinate = CLLocationCoordinate2D(
                    latitude: shelter.latitude,
                    longitude: shelter.longitude
                )
                annotation.title = shelter.name
                annotation.subtitle = shelter.subtitle
                map.addAnnotation(annotation)
            }
            if navigating {
                for point in cameraPoints {
                    let annotation = MKPointAnnotation()
                    annotation.coordinate = gcj02Coordinate(
                        CLLocationCoordinate2D(
                            latitude: point.0,
                            longitude: point.1
                        )
                    )
                    annotation.title =
                        (point.2 == "light"
                            || point.2 == "parking"
                            || point.2 == "services")
                        ? point.2
                        : "camera"
                    map.addAnnotation(annotation)
                }
            }
        }
        updateTurnAnnotations(map, context: context)
    }
    // 路口方向引导大箭头 + 道路名称标签。
    // 距转弯 1000 米内才显示，太远不挤地图。
    private func updateTurnAnnotations(
        _ map: MKMapView,
        context: Context
    ) {
        let coordinator = context.coordinator
        let showTurn = navigating
            && turnCoordinate != nil
            && turnDistance > 0
            && turnDistance < 1000
        if showTurn, let coordinate = turnCoordinate {
            if coordinator.turnAnnotation == nil
                || coordinator.lastTurnKind != turnKind {
                if let old = coordinator.turnAnnotation {
                    map.removeAnnotation(old)
                }
                let annotation = MKPointAnnotation()
                annotation.title = "turnarrow"
                annotation.subtitle = String(turnKind)
                annotation.coordinate = coordinate
                coordinator.turnAnnotation = annotation
                coordinator.lastTurnKind = turnKind
                map.addAnnotation(annotation)
            } else {
                coordinator.turnAnnotation?.coordinate = coordinate
            }
        } else if let old = coordinator.turnAnnotation {
            map.removeAnnotation(old)
            coordinator.turnAnnotation = nil
            coordinator.lastTurnKind = -1
        }
        let showRoad = showTurn && !roadName.isEmpty
        if showRoad, let coordinate = turnCoordinate {
            if coordinator.roadAnnotation == nil
                || coordinator.lastRoadName != roadName {
                if let old = coordinator.roadAnnotation {
                    map.removeAnnotation(old)
                }
                let annotation = MKPointAnnotation()
                annotation.title = "roadname"
                annotation.subtitle = roadName
                annotation.coordinate = coordinate
                coordinator.roadAnnotation = annotation
                coordinator.lastRoadName = roadName
                map.addAnnotation(annotation)
            } else {
                coordinator.roadAnnotation?.coordinate = coordinate
            }
        } else if let old = coordinator.roadAnnotation {
            map.removeAnnotation(old)
            coordinator.roadAnnotation = nil
            coordinator.lastRoadName = ""
        }
    }
    class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate, CLLocationManagerDelegate {
        let headingManager = CLLocationManager()
        var headingCancellable: AnyCancellable?
        weak var mapView: MKMapView?
        var didStartPreview = false
        var previewToken = 0
        var parent: MapTapView; var snapAnnotation: MKPointAnnotation?; var turnAnnotation: MKPointAnnotation?; var roadAnnotation: MKPointAnnotation?; var lastTurnKind = -1; var lastRoadName = ""; var lastUserMove = Date.distantPast; var smoothedHeading: Double?; var lastMoveID = 0; var lastNavigating = false; var lastHeading = -1.0; var lastRecenterID = 0; var lastOverviewID = 0; var lastOverlayKey = ""; var suppressHeadingUntil = Date.distantPast; init(_ parent: MapTapView) { self.parent = parent; super.init(); headingManager.delegate = self; headingManager.requestWhenInUseAuthorization(); headingCancellable = CM7.shared.$heading
                .receive(on: DispatchQueue.main)
                .sink { [weak self] heading in
                    self?.applyHeading(heading)
                }; headingManager.desiredAccuracy = kCLLocationAccuracyBest; headingManager.distanceFilter = kCLDistanceFilterNone; headingManager.startUpdatingLocation() }
        func applyHeading(_ heading: Double) {
            guard let map = mapView else { return }
            guard heading >= 0 else { return }
            if Date().timeIntervalSince(lastUserMove) < 5 || Date() < suppressHeadingUntil { return }
            if let current = smoothedHeading {
                var diff = heading - current
                while diff > 180 { diff -= 360 }
                while diff < -180 { diff += 360 }
                if abs(diff) < 0.3 { return }
                smoothedHeading = current + diff * 0.35
            } else {
                smoothedHeading = heading
            }
            let smoothHeading = smoothedHeading ?? heading
            lastHeading = smoothHeading
            if parent.navigating {
                let center = headingManager.location.map { gcj02Coordinate($0.coordinate) } ?? map.userLocation.coordinate
                let safeHeading = smoothHeading.isFinite ? (smoothHeading.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) : 0
                if center.latitude.isFinite && center.longitude.isFinite && abs(center.latitude) <= 90 && abs(center.longitude) <= 180 && (center.latitude != 0 || center.longitude != 0) {
                    map.setCamera(MKMapCamera(lookingAtCenter: center, fromDistance: 900, pitch: 45, heading: safeHeading), animated: false)
                    refreshSnapArrow(map)
                }
            } else {
                let cam = map.camera
                cam.heading = smoothHeading.isFinite ? (smoothHeading.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) : 0
                map.setCamera(cam, animated: false)
                if let view = map.view(for: map.userLocation) {
                    view.transform = .identity
                }
            }
        }

        func refreshSnapArrow(_ map: MKMapView) {
            let raw = map.userLocation.coordinate
            guard raw.latitude != 0 || raw.longitude != 0 else { return }
            let userCoordinate = raw
            if parent.navigating,
               let snapped = snappedCoordinate(userCoordinate) {
                map.showsUserLocation = false
                if snapAnnotation == nil {
                    let a = MKPointAnnotation()
                    a.title = "snaparrow"
                    snapAnnotation = a
                    map.addAnnotation(a)
                }
                snapAnnotation?.coordinate = snapped
                if let a = snapAnnotation,
                   let view = map.view(for: a) {
                    view.transform = .identity
                }
            } else if !parent.navigating {
                if let a = snapAnnotation {
                    map.removeAnnotation(a)
                    snapAnnotation = nil
                }
                map.showsUserLocation = true
            }
        }
        func snappedCoordinate(_ user: CLLocationCoordinate2D) -> CLLocationCoordinate2D? {
            guard parent.navigating else { return nil }
            var coords: [CLLocationCoordinate2D] = []
            if !parent.gaodeLine.isEmpty {
                coords = parent.gaodeLine
            } else if let route = parent.route {
                let count = route.polyline.pointCount
                guard count > 1 else { return nil }
                coords = [CLLocationCoordinate2D](repeating: CLLocationCoordinate2D(latitude: 0, longitude: 0), count: count)
                route.polyline.getCoordinates(&coords, range: NSRange(location: 0, length: count))
            }
            let count = coords.count
            guard count > 1 else { return nil }
            let userPoint = MKMapPoint(user)
            var bestPoint = MKMapPoint(coords[0])
            var bestDistance = Double.greatestFiniteMagnitude
            for i in 0..<(count - 1) {
                let a = MKMapPoint(coords[i])
                let b = MKMapPoint(coords[i + 1])
                let dx = b.x - a.x
                let dy = b.y - a.y
                let length2 = dx * dx + dy * dy
                var t = length2 > 0 ? ((userPoint.x - a.x) * dx + (userPoint.y - a.y) * dy) / length2 : 0
                t = max(0, min(1, t))
                let px = a.x + t * dx
                let py = a.y + t * dy
                let d = (userPoint.x - px) * (userPoint.x - px) + (userPoint.y - py) * (userPoint.y - py)
                if d < bestDistance {
                    bestDistance = d
                    bestPoint = MKMapPoint(x: px, y: py)
                }
            }
            let meters = bestDistance.squareRoot() * MKMetersPerMapPointAtLatitude(user.latitude)
            return meters < 80 ? bestPoint.coordinate : nil
        }
        func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
            guard let map = mapView, let loc = locations.last else { return }
            // 原始 GPS 是 WGS-84，路线是 GCJ-02，内地差几百米，
            // 不先转换就超过 80 米吸路范围，箭头永远吸不到路线上。
            let userCoordinate = gcj02Coordinate(loc.coordinate)
            if parent.navigating,
               let snapped = snappedCoordinate(userCoordinate) {
                map.showsUserLocation = false
                if snapAnnotation == nil {
                    let a = MKPointAnnotation()
                    a.title = "snaparrow"
                    snapAnnotation = a
                    map.addAnnotation(a)
                }
                snapAnnotation?.coordinate = snapped
            } else {
                if let a = snapAnnotation {
                    map.removeAnnotation(a)
                    snapAnnotation = nil
                }
                map.showsUserLocation = true
            }
        }
        @objc func longPressed(_ gesture: UILongPressGestureRecognizer) { if gesture.state != .ended { return }; guard let map = gesture.view as? MKMapView else { return }; parent.onMark(map.convert(gesture.location(in: map), toCoordinateFrom: map)) }
        @objc func singleTapped(_ gesture: UITapGestureRecognizer) { if !parent.navigating, let map = gesture.view as? MKMapView { parent.onClear(map.convert(gesture.location(in: map), toCoordinateFrom: map)) } }
        @objc func userMovedMap(_ gesture: UIGestureRecognizer) { lastUserMove = Date(); if gesture.state == .began, parent.navigating, let map = gesture.view as? MKMapView { map.setUserTrackingMode(.none, animated: false) } }
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool { true }
        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) { parent.onMove() }
        func mapView(
            _ mapView: MKMapView,
            rendererFor overlay: MKOverlay
        ) -> MKOverlayRenderer {
            // 导航主路线：绿线加白色方向箭头。
            if let line = overlay as? NavigationRoutePolyline,
               line.showChevrons {
                return RouteChevronRenderer(polyline: line)
            }
            let renderer = MKPolylineRenderer(overlay: overlay)
            if overlay is TrackCasingPolyline {
                renderer.strokeColor =
                    UIColor.white.withAlphaComponent(0.92)
                renderer.lineWidth = 9
            } else if let track = overlay as? TrackPolyline {
                renderer.strokeColor = track.speedColor
                renderer.lineWidth = 5
            } else if overlay is GaodeRoutePolyline {
                renderer.strokeColor = UIColor(
                    red: 0.05,
                    green: 0.72,
                    blue: 0.28,
                    alpha: 1
                )
                renderer.lineWidth = 10
            } else if overlay is AlternateRoutePolyline {
                renderer.strokeColor = UIColor(
                    red: 0.45,
                    green: 0.80,
                    blue: 0.58,
                    alpha: 0.75
                )
                renderer.lineWidth = 8
            } else if overlay is RouteCasingPolyline {
                renderer.strokeColor = .white
                renderer.lineWidth = 14
            } else if overlay is NavigationRoutePolyline {
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 10
            } else {
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 5
            }
            renderer.lineCap = .round
            renderer.lineJoin = .round
            return renderer
        }
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation || annotation.title == "snaparrow" {
                let id = "navarrow"; var v = mapView.dequeueReusableAnnotationView(withIdentifier: id)
                if v == nil { v = MKAnnotationView(annotation: annotation, reuseIdentifier: id); v?.frame = CGRect(x: 0, y: 0, width: 44, height: 44); v?.layer.cornerRadius = 22; v?.backgroundColor = .systemBlue; v?.layer.borderWidth = 3; v?.layer.borderColor = UIColor.white.cgColor; let iv = UIImageView(frame: CGRect(x: 9, y: 9, width: 26, height: 26)); iv.image = UIImage(systemName: "location.north.fill"); iv.tintColor = .white; iv.contentMode = .scaleAspectFit; v?.addSubview(iv) }
                v?.annotation = annotation; v?.displayPriority = .required
                v?.transform = .identity
                return v
            }
            if annotation.title == "turnarrow" {
                let id = "turnarrow"
                var view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: id
                )
                if view == nil {
                    view = MKAnnotationView(
                        annotation: annotation,
                        reuseIdentifier: id
                    )
                    view?.frame = CGRect(
                        x: 0, y: 0, width: 54, height: 54
                    )
                    view?.layer.cornerRadius = 27
                    view?.backgroundColor = .white
                    view?.layer.borderWidth = 3.5
                    view?.layer.borderColor =
                        UIColor.systemBlue.cgColor
                    view?.layer.shadowColor =
                        UIColor.black.cgColor
                    view?.layer.shadowOpacity = 0.25
                    view?.layer.shadowRadius = 4
                    view?.layer.shadowOffset =
                        CGSize(width: 0, height: 2)
                    let icon = UIImageView(
                        frame: CGRect(
                            x: 11, y: 11, width: 32, height: 32
                        )
                    )
                    icon.tag = 11
                    icon.tintColor = .systemBlue
                    icon.contentMode = .scaleAspectFit
                    view?.addSubview(icon)
                }
                view?.annotation = annotation
                let symbol: String
                switch annotation.subtitle {
                case "1":
                    symbol = "arrow.turn.up.left"
                case "2":
                    symbol = "arrow.turn.up.right"
                case "3":
                    symbol = "arrow.uturn.up"
                default:
                    symbol = "arrow.up"
                }
                let config = UIImage.SymbolConfiguration(
                    pointSize: 28,
                    weight: .heavy
                )
                (view?.viewWithTag(11) as? UIImageView)?.image =
                    UIImage(
                        systemName: symbol,
                        withConfiguration: config
                    )
                view?.displayPriority = .required
                return view
            }
            if annotation.title == "roadname" {
                let id = "roadname"
                var view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: id
                )
                if view == nil {
                    view = MKAnnotationView(
                        annotation: annotation,
                        reuseIdentifier: id
                    )
                    let label = UILabel()
                    label.tag = 12
                    label.font = .systemFont(
                        ofSize: 15,
                        weight: .semibold
                    )
                    label.textColor = .black
                    label.textAlignment = .center
                    label.backgroundColor =
                        UIColor.white.withAlphaComponent(0.92)
                    label.layer.cornerRadius = 8
                    label.layer.masksToBounds = true
                    label.layer.borderWidth = 1
                    label.layer.borderColor =
                        UIColor.systemGreen.cgColor
                    view?.addSubview(label)
                }
                view?.annotation = annotation
                if let label = view?.viewWithTag(12) as? UILabel {
                    label.text = annotation.subtitle ?? ""
                    label.sizeToFit()
                    let width = label.frame.width + 16
                    let height = label.frame.height + 8
                    label.frame = CGRect(
                        x: 0, y: 0, width: width, height: height
                    )
                    view?.frame = CGRect(
                        x: 0, y: 0, width: width, height: height
                    )
                }
                // 路名标签放在引导箭头下方，不挡箭头。
                view?.centerOffset = CGPoint(x: 0, y: 44)
                view?.displayPriority = .required
                return view
            }
            if annotation is ShelterAnnotation {
                let id = "shelter"
                var view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: id
                )
                if view == nil {
                    view = MKAnnotationView(
                        annotation: annotation,
                        reuseIdentifier: id
                    )
                    view?.frame = CGRect(
                        x: 0,
                        y: 0,
                        width: 38,
                        height: 38
                    )
                    view?.layer.cornerRadius = 19
                    view?.backgroundColor = .systemGreen
                    view?.layer.borderWidth = 2.5
                    view?.layer.borderColor =
                        UIColor.white.cgColor
                    let icon = UIImageView(
                        frame: CGRect(
                            x: 7,
                            y: 7,
                            width: 24,
                            height: 24
                        )
                    )
                    icon.image = UIImage(
                        systemName: "house.fill"
                    )
                    icon.tintColor = .white
                    icon.contentMode = .scaleAspectFit
                    view?.addSubview(icon)
                }
                view?.annotation = annotation
                view?.canShowCallout = true
                view?.displayPriority = .required
                return view
            }
            if annotation.title == "light" || annotation.title == "camera" || annotation.title == "parking" || annotation.title == "services" {
                let id = "camlight"; var v = mapView.dequeueReusableAnnotationView(withIdentifier: id)
                if v == nil { v = MKAnnotationView(annotation: annotation, reuseIdentifier: id); v?.frame = CGRect(x: 0, y: 0, width: 34, height: 34); v?.layer.cornerRadius = 17; v?.layer.borderWidth = 2.5; v?.layer.borderColor = UIColor.white.cgColor; let iv = UIImageView(frame: CGRect(x: 6, y: 6, width: 22, height: 22)); iv.tintColor = .white; iv.contentMode = .scaleAspectFit; iv.tag = 7; v?.addSubview(iv) }
                v?.annotation = annotation; v?.backgroundColor = annotation.title == "light" ? .systemGreen : (annotation.title == "parking" ? .systemBlue : (annotation.title == "services" ? .systemOrange : .systemRed))
                (v?.viewWithTag(7) as? UIImageView)?.image = UIImage(systemName: annotation.title == "light" ? compatSymbol("trafficlight.fill", "exclamationmark.circle.fill") : (annotation.title == "parking" ? "p.square.fill" : (annotation.title == "services" ? "fuelpump.fill" : "video.fill")))
                v?.displayPriority = .required; return v
            }
            let id = "标记"; var view = mapView.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView
            if view == nil { view = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id) }
            view?.annotation = annotation; view?.markerTintColor = .systemRed; view?.glyphImage = UIImage(systemName: "mappin", withConfiguration: UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)); view?.displayPriority = .required; return view
        }
    }
}
struct ActivityView: UIViewControllerRepresentable { var items: [Any]; func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }; func updateUIViewController(_ vc: UIActivityViewController, context: Context) {} }
final class MapDictationManager: NSObject, ObservableObject {
    static let shared = MapDictationManager()
    @Published var listening = false
    @Published var starting = false
    @Published var transcript = ""
    @Published var errorText = ""
    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var onText: ((String) -> Void)?
    private var onFinish: (() -> Void)?
    private var zh = true
    private var generation = 0
    func start(zh: Bool, onText: @escaping (String) -> Void, onFinish: @escaping () -> Void) {
        stop(finish: false)
        self.zh = zh
        self.onText = onText
        self.onFinish = onFinish
        transcript = ""
        errorText = ""
        starting = true
        generation += 1
        let gen = generation
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                guard let self = self, self.generation == gen else { return }
                if status != .authorized {
                    self.starting = false
                    self.errorText = zh ? "没有语音识别权限，请到设置里允许后重试。" : "Speech recognition is not allowed. Allow it in Settings and try again."
                    return
                }
                AVAudioSession.sharedInstance().requestRecordPermission { allowed in
                    DispatchQueue.main.async {
                        guard self.generation == gen else { return }
                        if !allowed {
                            self.starting = false
                            self.errorText = zh ? "没有麦克风权限，请到设置里允许后重试。" : "Microphone is not allowed. Allow it in Settings and try again."
                            return
                        }
                        self.beginListening(gen: gen)
                    }
                }
            }
        }
    }
    private func beginListening(gen: Int) {
        let locale = Locale(identifier: zh ? "zh-CN" : "en-US")
        recognizer = SFSpeechRecognizer(locale: locale)
        guard let recognizer = recognizer, recognizer.isAvailable else {
            starting = false
            errorText = zh ? "听写暂时不可用，请稍后再试。" : "Dictation is unavailable right now."
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            req.taskHint = .search
            request = req
            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                req.append(buffer)
            }
            audioEngine.prepare()
            try audioEngine.start()
            listening = true
            starting = false
            task = recognizer.recognitionTask(with: req) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self, self.generation == gen, self.listening else { return }
                    if let result = result {
                        let text = result.bestTranscription.formattedString
                        self.transcript = text
                        self.onText?(text)
                        if result.isFinal {
                            self.stop(finish: true)
                        }
                    }
                    if error != nil {
                        if self.transcript.isEmpty {
                            self.listening = false
                            self.starting = false
                            self.cleanupAudio()
                            self.errorText = self.zh ? "没有听清，请再说一次。" : "I did not hear that. Please try again."
                        } else {
                            self.stop(finish: true)
                        }
                    }
                }
            }
        } catch {
            starting = false
            listening = false
            cleanupAudio()
            errorText = zh ? "听写打开失败，请再试一次。" : "Dictation failed to start. Please try again."
        }
    }
    func stop(finish: Bool) {
        let wasActive = listening || starting
        generation += 1
        listening = false
        starting = false
        cleanupAudio()
        if finish && wasActive {
            let callback = onFinish
            onFinish = nil
            callback?()
        }
    }
    func clearError() {
        errorText = ""
        transcript = ""
    }
    private func cleanupAudio() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        request = nil
        task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
struct MapSearchResult: Identifiable { let id = UUID(); let name: String; let subtitle: String; let latitude: Double; let longitude: Double }
struct MapCompassSpeedBadge: View {
    let zh: Bool
    @State private var heading: Double = CM7.shared.heading
    @State private var speedKmh: Double = CM7.shared.speedKmh

    private var directionText: String {
        let names = zh
            ? ["北", "东北", "东", "东南", "南", "西南", "西", "西北"]
            : ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((heading + 22.5) / 45) % 8
        return names[index]
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 0) {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.blue)
                    .rotationEffect(.degrees(-heading))
                Text(directionText)
                    .font(.caption)
                    .foregroundColor(.black)
            }
            .frame(width: 72, height: 72)
            .materialBackground(in: Circle())
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3)
            VStack(spacing: 0) {
                Text("\(Int(speedKmh.rounded()))")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                Text("km/h")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.black)
            }
            .frame(width: 72, height: 72)
            .materialBackground(in: Circle())
            .overlay(Circle().stroke(Color.blue, lineWidth: 3))
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3)
        }
        .onReceive(CM7.shared.$heading) { heading = $0 }
        .onReceive(CM7.shared.$speedKmh) { speedKmh = $0 }
    }
}
struct NavCompassDial: View {
    let zh: Bool
    let compact: Bool
    @State private var heading: Double = CM7.shared.heading

    private var directionText: String {
        let names = zh
            ? ["北", "东北", "东", "东南", "南", "西南", "西", "西北"]
            : ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((heading + 22.5) / 45) % 8
        return names[index]
    }

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "location.north.fill")
                .font(.system(size: compact ? 20 : 24, weight: .bold))
                .foregroundColor(.blue)
                .rotationEffect(.degrees(-heading))
            Text(directionText)
                .font(.caption)
                .foregroundColor(.black)
        }
        .frame(width: compact ? 56 : 76, height: compact ? 56 : 76)
        .materialBackground(in: Circle())
        .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3)
        .onReceive(CM7.shared.$heading) { heading = $0 }
    }
}
// HUD 速度：全屏黑底大字，左右镜像后
// 放在挡风玻璃下反射看。单独成视图并观察
// 指南针和导航管理器，速度才会实时刷新；
// 原来写在地图页里，地图页不观察指南针，
// 打开后速度会停在打开那一刻的数值。
private struct HUDSpeedView: View {
    let zh: Bool
    let onClose: () -> Void
    @ObservedObject private var compass = CM7.shared
    @ObservedObject private var navManager = MN7.shared

    private var mileSpeed: Bool {
        UserDefaults.standard.bool(forKey: "compass.mileSpeed")
    }

    private var speedValue: Int {
        let value = mileSpeed
            ? compass.speedKmh * 0.621371
            : compass.speedKmh
        return Int(max(0, value).rounded())
    }

    private var directionText: String {
        let names = zh
            ? ["北", "东北", "东", "东南", "南", "西南", "西", "西北"]
            : ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        var heading = compass.heading
            .truncatingRemainder(dividingBy: 360)
        if heading < 0 {
            heading += 360
        }
        let index = Int((heading + 22.5) / 45) % 8
        return "\(names[index]) \(Int(heading.rounded()))°"
    }

    private var detailText: String {
        if navManager.navigating
            && !navManager.instruction.isEmpty {
            return navManager.instruction
        }
        return directionText
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("\(speedValue)")
                    .font(.system(size: 150, weight: .bold))
                    .foregroundColor(.green)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(mileSpeed ? "mph" : "km/h")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.green)
                Text(detailText)
                    .font(.title)
                    .foregroundColor(.green)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                Button(zh ? "关闭 HUD" : "Close HUD") {
                    onClose()
                }
                .foregroundColor(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(Color.gray.opacity(0.4))
                )
                .accessibilityLabel(
                    zh ? "关闭 HUD 速度" : "Close HUD speed"
                )
            }
            .padding(.horizontal, 24)
            // 镜像显示，反射到挡风玻璃上才是正的。
            .scaleEffect(x: -1, y: 1)
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}
struct MP7: View {
    @ObservedObject var lang: LanguageManager
    private var zh: Bool { lang.lang == .zh }
    @State private var region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 39.9042, longitude: 116.4074), span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08))
    @State private var 标记: MapPin? = nil
    @State private var query = ""
    @State private var searchDebounce: DispatchWorkItem?
    @State private var message = ""
    @State private var pinPlace = ""
    @State private var quakeInfo = ""
    @State private var searchHistory: [String] = UserDefaults.standard.stringArray(forKey: "mapSearchHistory") ?? []
    @State private var showHistory = false
    @State private var moveID = 0
    @State private var mapMode = min(3, max(0, UserDefaults.standard.integer(forKey: "mapMode")))
    @State private var showModes = false
    @State private var route: MKRoute? = nil
    @State private var routeText = ""
    @State private var gaodeRouteInfo = ""
    @State private var gaodeOptions: [(String, [CLLocationCoordinate2D])] = []
    @State private var gaodeStepText: [String] = []
    @State private var gaodeChoice = -1
    @State private var plateText = UserDefaults.standard.string(forKey: "mapPlate") ?? ""
    @State private var showPlateSettings = false
    @State private var plateCardFocused = false
    @State private var showProvinceCard = false
    @State private var routeOptions: [MKRoute] = []
    @State private var routeChoice = 0
    @State private var routeDestination: CLLocationCoordinate2D? = nil
    @State private var favorites: [String] = UserDefaults.standard.stringArray(forKey: "mapFavorites") ?? []
    @State private var showShare = false
    @ObservedObject private var trackRecorder = MT7.shared
    @State private var tripRecords: [String] = UserDefaults.standard.stringArray(forKey: "mapTripRecords") ?? []
    @State private var tripPreview: [CLLocationCoordinate2D] = []
    @ObservedObject private var navManager = MN7.shared
    @ObservedObject private var dictation = MapDictationManager.shared
    @State private var dictationTarget = 0
    @State private var showNavigation = false
    @State private var navTransport = 0
    @State private var navRecenterID = 0
    @State private var navOverviewID = 0
    @State private var showNavPanel = false
    @State private var sheetLevel = 0
    @State private var sheetDragHeight: CGFloat? = nil
    @State private var sheetDragStartHeight: CGFloat = 104
    @State private var searchFocused = false
    // Search mode is separate from keyboard focus: dismissing the
    // keyboard must not close the search panel/results.
    @State private var searchActive = false
    private let compass = CM7.shared
    @State private var homePlace = UserDefaults.standard.string(forKey: "mapHomePlace") ?? ""
    @State private var workPlace = UserDefaults.standard.string(forKey: "mapWorkPlace") ?? ""
    @State private var pinnedPlaces: [String] = UserDefaults.standard.stringArray(forKey: "mapPinnedPlaces") ?? []
    @State private var showAddPlace = false
    @State private var addMode = 0
    @State private var homeDriveText = ""
    @State private var workDriveText = ""
    @State private var addQuery = ""
    @State private var addResults: [MapSearchResult] = []
    @State private var addFocused = false
    @State private var schoolPlace = UserDefaults.standard.string(forKey: "mapSchoolPlace") ?? ""
    @State private var selectedAddResult: MapSearchResult? = nil
    @State private var detailLabel = ""
    @State private var detailType = 0
    @State private var addToContactCard = true
    @State private var searchResults: [MapSearchResult] = []
    @State private var selectedPlace: MapSearchResult? = nil
    @State private var showAddToPlace = false
    @State private var addToSelection = 0
    @State private var myGuide: [String] = UserDefaults.standard.stringArray(forKey: "mapMyGuide") ?? []
    @State private var commonGuide: [String] = UserDefaults.standard.stringArray(forKey: "mapCommonGuide") ?? []
    @State private var customGuides: [String] = UserDefaults.standard.stringArray(forKey: "mapCustomGuides") ?? []
    @State private var addToSelections: Set<Int> = []
    @State private var markedNamed = false
    @State private var showNameDialog = false
    @State private var showPlaceMore = false
    @State private var nameText = ""
    @State private var nameAction = 0
    @State private var trackRenameIndex = -1
    @State private var showTrackCamera = false; @State private var showGPXImport = false; @State private var followPoints: [CLLocationCoordinate2D] = []; @State private var shareImage: UIImage? = nil
    @State private var showParking = false
    @State private var showShelter = false
    @State private var shelterResults: [MapSearchResult] = []
    @State private var shelterLoading = false
    @State private var shelterMessage = ""
    @State private var shelterGeneration = 0
    @State private var showParkingCamera = false
    @State private var parkingLatitude = UserDefaults.standard.double(forKey: "mapParkingLatitude")
    @State private var parkingLongitude = UserDefaults.standard.double(forKey: "mapParkingLongitude")
    @State private var parkingFloor = UserDefaults.standard.string(forKey: "mapParkingFloor") ?? ""
    @State private var parkingNote = UserDefaults.standard.string(forKey: "mapParkingNote") ?? ""
    @State private var parkingPhotoName = UserDefaults.standard.string(forKey: "mapParkingPhoto") ?? ""
    @State private var parkingSavedAtValue = UserDefaults.standard.double(forKey: "mapParkingSavedAt")
    @State private var parkingName = UserDefaults.standard.string(forKey: "mapParkingName") ?? ""
    @State private var showGuideDetail = false
    @State private var unpinTarget = 0
    @State private var guideDragHeight: CGFloat? = nil
    @State private var guideDragStartHeight: CGFloat = 560
    @State private var guideSheetHeight: CGFloat = 560
    @State private var guideDragWidth: CGFloat? = nil
    @State private var guideDragStartWidth: CGFloat = 410
    @State private var guideSheetWidth: CGFloat = 410
    @State private var guideDetailKey = ""
    @State private var showNewGuide = false
    @State private var newGuideName = ""
    @State private var guideSortByName = false
    @State private var showGuideAdd = false
    @State private var guideAddQuery = ""
    @State private var guideAddResults: [MapSearchResult] = []
    @State private var deleteGuideIndex = -1
    @State private var showDeleteGuide = false
    @State private var nameFocused = false
    @State private var newGuideFocused = false
    @State private var lastViewed = UserDefaults.standard.string(forKey: "mapLastViewed") ?? ""
    @State private var placeNote = ""
    @State private var placeDriveText = ""
    @State private var placeWalkText = ""
    @State private var toastText = ""
    @State private var showHUD = false
    @State private var arrivalRemind = UserDefaults.standard.bool(forKey: "mapArrivalRemind")
    @State private var arrivalReminded = false
    @State private var markedDetail = false
    @State private var movePinMode = false
    @State private var sheetDragOffset = CGSize.zero
    private var mapModeIconName: String { ["map.fill", "car.fill", "tram.fill", "globe"][min(3, max(0, mapMode))] }
    private var trackRecordingLine: String {
        let minutes = trackRecorder.elapsed / 60
        let seconds = String(format: "%02d", trackRecorder.elapsed % 60)
        let kilometres = String(format: "%.2f", trackRecorder.distance / 1000)
        var average = 0
        if trackRecorder.elapsed > 0 {
            let speed = trackRecorder.distance
                / Double(trackRecorder.elapsed) * 3.6
            average = Int(speed.rounded())
        }
        let pace = trackRecorder.paceSecondsPerKm
        let paceValue: String
        if pace > 0 {
            let paceMinutes = Int(pace) / 60
            let paceSeconds = Int(pace) % 60
            paceValue = String(
                format: "%d'%02d\"",
                paceMinutes,
                paceSeconds
            )
        } else {
            paceValue = "--"
        }
        if zh {
            return "记录中 \(minutes):\(seconds) \(kilometres)公里 "
                + "平均\(average)km/h 配速\(paceValue)/公里 起点"
        }
        return "Recording \(minutes):\(seconds) \(kilometres) km "
            + "avg \(average) km/h pace \(paceValue)/km start"
    }
    private var trackAltitudePressureStepsLine: String {
        let altitudeText: String
        if let altitude = trackRecorder.altitudeM {
            altitudeText = "\(Int(altitude.rounded()))"
        } else {
            altitudeText = "--"
        }
        let pressureText: String
        if trackRecorder.pressureHpa > 0 {
            pressureText = String(
                format: "%.1f",
                trackRecorder.pressureHpa
            )
        } else {
            pressureText = "--"
        }
        let climb = Int(
            trackRecorder.elevationGain.rounded()
        )
        let calories = Int(
            trackRecorder.estimatedCalories.rounded()
        )
        if zh {
            return "海拔 \(altitudeText)米 · 气压 \(pressureText)hPa"
                + " · 步数 \(trackRecorder.steps)"
                + " · 爬升 \(climb)米"
                + " · 预估热量 \(calories)千卡"
        }
        return "Altitude \(altitudeText) m · "
            + "Pressure \(pressureText) hPa · "
            + "Steps \(trackRecorder.steps) · "
            + "Climb \(climb) m · "
            + "Est. \(calories) kcal"
    }
    private var trackCoordinateLine: String {
        guard let rawCoordinate = trackRecorder.coordinate else {
            return zh ? "经纬度 --" : "Coordinates --"
        }
        let coordinate = gcj02Coordinate(rawCoordinate)
        let latitude = String(
            format: "%.5f",
            abs(coordinate.latitude)
        )
        let longitude = String(
            format: "%.5f",
            abs(coordinate.longitude)
        )
        if zh {
            let latitudeName = coordinate.latitude >= 0
                ? "北纬"
                : "南纬"
            let longitudeName = coordinate.longitude >= 0
                ? "东经"
                : "西经"
            return "经纬度 \(latitudeName)\(latitude) "
                + "\(longitudeName)\(longitude)"
        }
        let latitudeName = coordinate.latitude >= 0 ? "N" : "S"
        let longitudeName = coordinate.longitude >= 0 ? "E" : "W"
        return "Coordinates \(latitudeName) \(latitude) "
            + "\(longitudeName) \(longitude)"
    }
    private let locationManager = CLLocationManager()
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    private var navCompact: Bool { verticalSizeClass == .compact }
    // 导航语音选择：普通话 / 粤语，整块可点，
    // 选中的蓝底白字。开始导航前和导航面板里共用。
    private func navVoiceLanguageButton(
        _ value: String,
        _ title: String,
        dark: Bool
    ) -> some View {
        let selected = navManager.voiceLanguage == value
        return Button {
            navManager.setVoiceLanguage(value)
        } label: {
            Text(title)
                .font(.headline)
                .foregroundColor(
                    selected
                        ? .white
                        : (dark ? Color.white.opacity(0.75) : .blue)
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, navCompact ? 8 : 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            selected
                                ? Color.blue
                                : (dark
                                    ? Color.white.opacity(0.10)
                                    : Color.blue.opacity(0.12))
                        )
                )
        }
        .accessibilityLabel(title)
    }
    private func navVoiceLanguageSelector(
        dark: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(zh ? "导航语音" : "Navigation voice")
                .font(.subheadline)
                .foregroundColor(
                    dark ? Color.white.opacity(0.75) : .gray
                )
            HStack(spacing: 12) {
                navVoiceLanguageButton(
                    "mandarin",
                    zh ? "普通话" : "Mandarin",
                    dark: dark
                )
                navVoiceLanguageButton(
                    "cantonese",
                    zh ? "粤语" : "Cantonese",
                    dark: dark
                )
            }
        }
    }
    private var mapLandscape: Bool { verticalSizeClass == .compact }
    // 竖屏指南针和速度图标紧贴左上天气胶囊下面；
    // 天气没显示时回到顶部，不留一大截空白。
    // 横屏天气在右上，图标位置保持不变。
    // 轨迹记录中竖屏绿色记录卡在顶部，
    // 图标移到记录卡下面，避免挡住记录文字。
    private var mapBadgeTopPadding: CGFloat {
        if mapLandscape {
            return 64
        }
        if trackRecorder.recording {
            return 148
        }
        if compass.weatherText.isEmpty || navManager.arrived {
            return 10
        }
        return 72
    }
    // 横屏高度矮，图标不能再往下移；
    // 记录卡左边让开指南针和速度图标，
    // 导航中图标不显示，记录卡恢复满宽。
    private var trackCardLeadingPadding: CGFloat {
        if mapLandscape && !navManager.navigating {
            return 100
        }
        return 12
    }
    // 功能卡驾车巡航入口：关搜索和面板，
    // 开始巡航并把地图拉回当前位置车头向上。
    private func startDrivingCruise() {
        dictation.stop(finish: false)
        searchFocused = false
        searchActive = false
        sheetLevel = 0
        sheetDragHeight = nil
        selectedPlace = nil
        markedDetail = false
        showHistory = false
        showShelter = false
        showNavigation = false
        showNavPanel = false
        navManager.startCruise(zh: zh)
        navRecenterID += 1
    }
    private var cruiseDistanceValueText: String {
        let distance = navManager.cruiseDistance
        if distance < 1000 {
            return "\(Int(distance))"
        }
        if distance < 10000 {
            return String(format: "%.1f", distance / 1000)
        }
        return "\(Int((distance / 1000).rounded()))"
    }
    private var cruiseDistanceLabelText: String {
        if navManager.cruiseDistance < 1000 {
            return zh ? "已巡航米" : "Cruised m"
        }
        return zh ? "已巡航公里" : "Cruised km"
    }
    private var navBottomTimeValueText: String {
        if navManager.cruising {
            return navManager.cruiseTimeText
        }
        if navManager.remainingTime >= 3600 {
            return String(
                format: "%d:%02d",
                Int(navManager.remainingTime / 3600),
                Int(
                    navManager.remainingTime
                        .truncatingRemainder(dividingBy: 3600)
                        / 60
                )
            )
        }
        return "\(max(0, Int(ceil(navManager.remainingTime / 60))))"
    }
    private var navBottomTimeLabelText: String {
        if navManager.cruising {
            return zh ? "巡航时间" : "Cruise time"
        }
        if navManager.remainingTime >= 3600 {
            return zh ? "小时" : "Hours"
        }
        return zh ? "分钟" : "Minutes"
    }
    private var navBottomDistanceValueText: String {
        if navManager.cruising {
            return cruiseAverageSpeedText
        }
        if navManager.remainingDistance < 1000 {
            return "\(Int(navManager.remainingDistance))"
        }
        if navManager.remainingDistance < 10000 {
            return String(
                format: "%.1f",
                navManager.remainingDistance / 1000
            )
        }
        return "\(Int((navManager.remainingDistance / 1000).rounded()))"
    }
    private var navBottomDistanceLabelText: String {
        if navManager.cruising {
            return zh ? "平均 km/h" : "Avg km/h"
        }
        if navManager.remainingDistance < 1000 {
            return zh ? "米" : "Meters"
        }
        return zh ? "公里" : "Kilometers"
    }
    private var navPanelTitleText: String {
        if navManager.cruising {
            return zh ? "驾车巡航" : "Driving cruise"
        }
        if navManager.destinationName.isEmpty {
            return zh ? "目的地" : "Destination"
        }
        return navManager.destinationName
    }
    private var navEndButtonText: String {
        if navManager.cruising {
            return zh ? "结束巡航" : "End cruise"
        }
        if navManager.arrived {
            return zh ? "完成" : "Done"
        }
        return zh ? "结束路线" : "End route"
    }
    private var cruiseAverageSpeedText: String {
        guard navManager.cruiseElapsed > 0 else {
            return "0"
        }
        let average = navManager.cruiseDistance
            / Double(navManager.cruiseElapsed) * 3.6
        return "\(Int(average.rounded()))"
    }
    var body: some View {
        AnyView(mapContent)
    }

    private var mapContent: some View {
        ZStack(alignment: .top) {
            MapTapView(
                region: $region,
                标记: $标记,
                moveID: moveID,
                onMark: { coordinate in
                    showHistory = false
                    movePinMode = false
                    markPin(coordinate, openDetail: true)
                },
                onClear: { coordinate in
                    if movePinMode {
                        movePinMode = false
                        markPin(coordinate, openDetail: true)
                    } else if selectedPlace == nil {
                        showHistory = false
                        sheetLevel = 0
                        clearPin()
                    }
                },
                onMove: {
                    if showHistory {
                        showHistory = false
                    }
                },
                mapMode: mapMode,
                route: navManager.cruising
                    ? nil
                    : (navTransport == 0 && gaodeChoice >= 0 && gaodeChoice < gaodeOptions.count
                        ? nil
                        : (navManager.route ?? route)),
                trackSegments: trackRecorder.recording
                    ? trackRecorder.segments.map { segment in
                        segment.map { gcj02Coordinate($0) }
                    }
                    : [],
                tripPreview: tripPreview,
                navigating: navManager.navigating,
                navHeading: navManager.navigating
                    ? (navManager.headingDegrees / 5).rounded() * 5
                    : (compass.heading / 5).rounded() * 5,
                recenterID: navRecenterID,
                overviewID: navOverviewID,
                cameraPoints: navManager.cameraPoints,
                shelterPoints: showShelter
                    && !navManager.navigating
                    ? shelterResults
                    : [],
                turnCoordinate: navManager.navigating
                    ? navManager.nextTurnCoordinate
                    : nil,
                turnKind: navManager.nextTurnKind,
                turnDistance: navManager.distanceToTurn,
                roadName: navManager.currentRoadName,
                alternateRoutes: [],
                gaodeLine: navTransport == 0 && gaodeChoice >= 0 && gaodeChoice < gaodeOptions.count
                    ? gaodeOptions[gaodeChoice].1
                    : []
            )
            .onChange(of: trackRecorder.elapsed) { _ in
                checkFollowDeviation()
            }
            .onChange(of: navManager.parkingSavedAt) { value in
                if value > 0 {
                    refreshParkingState()
                    showToast(
                        zh
                            ? "停车位置已保存，点停车找车可步行找车"
                            : "Parking spot saved. Tap Find my car to walk back."
                    )
                }
            }
            .onChange(of: navManager.remainingDistance) { distance in
                if arrivalRemind
                    && navManager.navigating
                    && distance > 0
                    && distance < 500
                    && !arrivalReminded {
                    arrivalReminded = true
                    showToast(
                        zh
                            ? "快到了，还有500米"
                            : "Almost there, 500 m"
                    )
                }
                if !navManager.navigating {
                    arrivalReminded = false
                }
            }
            .ignoresSafeArea()
            if trackRecorder.recording {
                VStack {
                    VStack(spacing: 2) {
                        Text(trackRecordingLine)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(trackAltitudePressureStepsLine)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(trackCoordinateLine)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(Color.green.opacity(0.9))
                    )
                    .foregroundColor(.white)
                    Spacer()
                }
                .padding(.top, 60)
                .padding(.leading, trackCardLeadingPadding)
                .padding(.trailing, 12)
            }
            if !quakeInfo.isEmpty && !navManager.navigating && route == nil && !showNavigation && sheetLevel == 0 && !searchActive && selectedPlace == nil { VStack { Spacer(); Text(quakeInfo).foregroundColor(.white).font(.system(size:18,weight:.bold)).frame(maxWidth:.infinity,alignment:.leading).padding().background(RoundedRectangle(cornerRadius:24).fill(LinearGradient(colors:[Color(red:0.78,green:0.04,blue:0.06),Color(red:0.45,green:0.01,blue:0.03)],startPoint:.topLeading,endPoint:.bottomTrailing))).padding(.horizontal,16).padding(.bottom,120) } }
            if !navManager.navigating {
                VStack {
                    HStack {
                        MapCompassSpeedBadge(zh: zh)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, mapBadgeTopPadding)
                .padding(.leading, 16)
                .allowsHitTesting(false)
            }
            mapPanel
            if !compass.weatherText.isEmpty
                && !navManager.navigating
                && !navManager.arrived {
                HStack(spacing: 6) {
                    Image(systemName: compass.weatherIcon).foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(weatherDisplayText).font(.headline).foregroundColor(.primary)
                        if compass.aqi >= 0 { Text("AQI \(Int(compass.aqi.rounded()))").font(.caption2).foregroundColor(.gray) }
                    }
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                .environment(\.colorScheme, Calendar.current.component(.hour, from: Date()) >= 19 || Calendar.current.component(.hour, from: Date()) < 6 ? .dark : .light)
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .topTrailing : .topLeading)
                .padding(.top, 10).padding(.horizontal, 12).padding(.trailing, mapLandscape ? 72 : 0)
                .allowsHitTesting(false)
            }
            Group {
                if selectedPlace != nil
                    || navManager.navigating
                    || navManager.arrived {
                    EmptyView()
                } else if mapLandscape {
                    HStack(spacing: 0) {
                        Button { showModes = true } label: { Image(systemName: mapModeIconName).font(.system(size: 24, weight: .semibold)).foregroundColor(.primary).frame(width: 58, height: 54) }
                        .accessibilityLabel(zh ? "地图模式" : "Map mode")
                        Divider().frame(height: 34)
                        Button { locateMe() } label: { Image(systemName: "location.north.fill").font(.system(size: 23, weight: .semibold)).foregroundColor(.blue).frame(width: 58, height: 54) }
                        .accessibilityLabel(zh ? "定位到我" : "Locate me")
                    }
                } else {
                    VStack(spacing: 0) {
                        Button { showModes = true } label: { Image(systemName: mapModeIconName).font(.system(size: 24, weight: .semibold)).foregroundColor(.primary).frame(width: 54, height: 56) }
                        .accessibilityLabel(zh ? "地图模式" : "Map mode")
                        Divider().frame(width: 34)
                        Button { locateMe() } label: { Image(systemName: "location.north.fill").font(.system(size: 23, weight: .semibold)).foregroundColor(.blue).frame(width: 54, height: 56) }
                        .accessibilityLabel(zh ? "定位到我" : "Locate me")
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 27).fill(Color(UIColor.secondarySystemBackground).opacity(0.95)))
            .environment(\.colorScheme, Calendar.current.component(.hour, from: Date()) >= 19 || Calendar.current.component(.hour, from: Date()) < 6 ? .dark : .light)
            .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, mapLandscape ? 84 : 12)
            .padding(
                .bottom,
                mapLandscape
                    ? 12
                    : (sheetDragHeight
                        ?? (searchActive
                            ? 616
                            : [260, 440, 584][sheetLevel]))
            )
            mapPlaceDetail
            if showShelter
                && !navManager.navigating
                && !navManager.arrived {
                shelterPanel
            }
            if showAddToPlace, let item = selectedPlace, !navManager.navigating && !navManager.arrived {
                addToPlacePanel(item)
            }
            mapGuideDetail
            if showGuideAdd && !navManager.navigating && !navManager.arrived {
                guideAddPanel
            }
            if showNewGuide && !navManager.navigating && !navManager.arrived {
                newGuidePanel
            }
            mapDialogs
            if !toastText.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "star.fill").foregroundColor(.black)
                    Text(toastText).font(.system(size:20, weight:.bold)).foregroundColor(.black)
                }
                .padding(.horizontal, 18).padding(.vertical, 13)
                .background(Capsule().fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                .materialBackground(in: Capsule())
                .shadow(color: Color.black.opacity(0.16), radius: 14, x: 0, y: 5)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 8)
                .transition(.opacity)
            }
            mapAddPlace
            mapModesDictation
            mapNavPanel
            mapRoutePanel
        }
        .compatAnimation(.easeInOut(duration: 0.25), value: showModes)
        .compatAnimation(.easeInOut(duration: 0.25), value: showNavigation)
        .compatAnimation(.easeInOut(duration: 0.25), value: navManager.navigating)
        .compatAnimation(.easeInOut(duration: 0.25), value: showNavPanel)
        .compatAnimation(.easeInOut(duration: 0.25), value: dictation.listening)
        .onDisappear { dictation.stop(finish: false) }
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.Name("shelterSearch")
            )
        ) { _ in
            UserDefaults.standard.removeObject(
                forKey: "shelter.pending"
            )
            startShelterSearch()
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("quakeLocate"))) { _ in sheetLevel = 0; sheetDragHeight = nil; searchFocused = false; searchActive = false; selectedPlace = nil; markedDetail = false; showHistory = false; let la = UserDefaults.standard.double(forKey: "quake.mapLat"); let lo = UserDefaults.standard.double(forKey: "quake.mapLon"); if la != 0 && lo != 0 { let c = CLLocationCoordinate2D(latitude: la, longitude: lo); markPin(c); quakeInfo = UserDefaults.standard.string(forKey: "quake.mapInfo") ?? ""; region = MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 2.0, longitudeDelta: 2.0)); moveID += 1; sheetLevel = 0; sheetDragHeight = nil; searchFocused = false; searchActive = false; selectedPlace = nil; markedDetail = false; showHistory = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { region = MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 2.0, longitudeDelta: 2.0)); moveID += 1 } } }.onAppear {
            syncFavoritesFromCommon()
            loadTripRecords()
            locationManager.requestWhenInUseAuthorization()
            locationManager.desiredAccuracy =
                kCLLocationAccuracyBest
            locationManager.startUpdatingLocation()
            locateMe()
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.0
            ) {
                refreshSavedDriveTimes()
            }
            if UserDefaults.standard.bool(
                forKey: "shelter.pending"
            ) {
                UserDefaults.standard.removeObject(
                    forKey: "shelter.pending"
                )
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.4
                ) {
                    startShelterSearch()
                }
            }
        }
        .fileImporter(
            isPresented: $showGPXImport,
            allowedContentTypes: [.data]
        ) { result in
            if case .success(let url) = result {
                importGPX(url)
            }
        }
        .sheet(item: $shareImage) { image in
            ActivityView(items: [image])
        }
        .background(
            Color.clear
                .fullScreenCover(isPresented: $showTrackCamera) {
                    TrackCamera(
                        done: { image in
                            saveTrackPhoto(image)
                        },
                        cancel: {
                            showTrackCamera = false
                        }
                    )
                }
        )
        .sheet(isPresented: $showParking) {
            parkingPanel
        }
        .sheet(isPresented: $showShare) { ActivityView(items: [navManager.navigating || navManager.arrived ? String(format: zh ? "预计到达时间：%@，目的地：%@" : "Estimated arrival: %@, destination: %@", DateFormatter.localizedString(from: Date().addingTimeInterval(navManager.remainingTime), dateStyle: .none, timeStyle: .short) + "                地震波已到达", navManager.destinationName) : (message.isEmpty ? query : message)]) }
        .fullScreenCover(isPresented: $showHUD) {
            HUDSpeedView(zh: zh) {
                showHUD = false
            }
        }
    }

    private var mapNight: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour >= 19 || hour < 6
    }
    private var detailTextColor: Color { mapNight ? .white : .black }
    private var detailCardColor: Color {
        mapNight ? Color.white.opacity(0.12) : Color.white.opacity(0.72)
    }
    private var detailBackgroundColor: Color {
        mapNight
            ? Color(red: 0.12, green: 0.12, blue: 0.14).opacity(0.95)
            : Color(UIColor.secondarySystemBackground).opacity(0.92)
    }

    private var mapPlaceDetail: AnyView {
        AnyView(Group {
            if let item = selectedPlace, !navManager.navigating && !navManager.arrived {
                ZStack(alignment: .bottom) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 14) {
                            ZStack(alignment: .top) {
                                VStack(spacing: 2) {
                                    Text(markedDetail ? (zh ? "已标记位置" : "Marked location") : item.name).font(.system(size:20, weight:.bold)).foregroundColor(detailTextColor).lineLimit(2).multilineTextAlignment(.center).padding(.horizontal, 56)
                                    if !item.subtitle.isEmpty { Text(item.subtitle).font(.subheadline).foregroundColor(.gray).lineLimit(1).padding(.horizontal, 56) }
                                }
                                HStack {
                                    sharePlaceButton(item)
                                    .accessibilityLabel(zh ? "共享" : "Share")
                                    Spacer()
                                    closePlaceButton
                                }
                                .offset(y: -12)
                            }
                            HStack(spacing: 12) {
                                drivePlaceButton
                                if markedDetail {
                                    moveMarkedPlaceButton
                                } else {
                                    walkPlaceButton
                                }
                            }
                            placeMetricRow(item)
                            placeNoteSection(item)
                            placeGuidesSection(item)
                            placeDetailsSection(item)
                            Spacer().frame(height: 66)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 18).padding(.top, 24).padding(.bottom, 18)
                    }
                    detailBottomBar(item)
                }
                .background(RoundedRectangle(cornerRadius: 36).fill(detailBackgroundColor))
                .overlay(Capsule().fill(Color.gray.opacity(0.45)).frame(width: 52, height: 5).padding(.top, 8), alignment: .top)
                .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
                .frame(width: mapLandscape ? (guideDragWidth ?? guideSheetWidth) : nil, alignment: .leading)
                    .frame(maxWidth: mapLandscape ? nil : .infinity, maxHeight: mapLandscape ? .infinity : (guideDragHeight ?? guideSheetHeight), alignment: .bottom)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .bottom)
                .padding(.horizontal, 8).padding(.top, mapLandscape ? 8 : 0).padding(.bottom, 8)
                .transition(.move(edge: mapLandscape ? .leading : .bottom).combined(with: .opacity))
                .simultaneousGesture(DragGesture(minimumDistance: 20).onEnded { value in if value.translation.height > 60 { selectedPlace = nil; markedDetail = false } })
            }
        })
    }

    private var mapGuideDetail: AnyView {
        AnyView(Group {
            if showGuideDetail && !navManager.navigating && !navManager.arrived {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.10).ignoresSafeArea().onTapGesture { showGuideDetail = false }
                    guideDetailContent
                    .background(RoundedRectangle(cornerRadius: 36).fill(detailBackgroundColor))
                    .overlay(Capsule().fill(Color.gray.opacity(0.45)).frame(width: 52, height: 5).padding(.top, 8), alignment: .top)
                    .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
                    .simultaneousGesture(DragGesture(minimumDistance: 6)
                        .onChanged { value in
                            if mapLandscape {
                                if guideDragWidth == nil { guideDragStartWidth = guideSheetWidth }
                                guideDragWidth = min(560, max(86, guideDragStartWidth + value.translation.width))
                                return
                            }
                            if guideDragHeight == nil { guideDragStartHeight = guideSheetHeight }
                            guideDragHeight = min(800, max(86, guideDragStartHeight - value.translation.height))
                        }
                        .onEnded { value in
                            if mapLandscape {
                                let predictedW = min(560, max(86, guideDragStartWidth + value.predictedEndTranslation.width))
                                let widths: [CGFloat] = [86, 340, 520]
                                var nearestW = 0
                                for i in widths.indices where abs(widths[i] - predictedW) < abs(widths[nearestW] - predictedW) { nearestW = i }
                                withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) { guideSheetWidth = widths[nearestW]; guideDragWidth = nil }
                                return
                            }
                            let predicted = min(800, max(86, guideDragStartHeight - value.predictedEndTranslation.height))
                            let heights: [CGFloat] = [86, 430, 760]
                            var nearest = 0
                            for i in heights.indices where abs(heights[i] - predicted) < abs(heights[nearest] - predicted) { nearest = i }
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) { guideSheetHeight = heights[nearest]; guideDragHeight = nil }
                        })
                    .frame(maxWidth: mapLandscape ? 410 : .infinity, maxHeight: mapLandscape ? .infinity : 650, alignment: .bottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .bottom)
                    .padding(.horizontal, 8).padding(.top, mapLandscape ? 8 : 0).padding(.bottom, 8)
                }
                .transition(.move(edge: mapLandscape ? .leading : .bottom).combined(with: .opacity))
            }
        })
    }

    private var mapDialogs: AnyView {
        AnyView(Group {
            if showNameDialog {
                ZStack {
                    Color.black.opacity(0.35).ignoresSafeArea().onTapGesture { showNameDialog = false; nameFocused = false }
                    VStack(spacing: 16) {
                        Text(nameAction == 3 ? (zh ? "命名此指南" : "Name this guide") : (zh ? "命名此位置" : "Name this place")).font(.headline).foregroundColor(.black)
                        FocusTextField(
                            placeholder: zh ? "名称" : "Name",
                            text: $nameText,
                            focused: $nameFocused,
                            onCommit: { confirmNameDialog() }
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 22)
                            .padding(.horizontal, 16).padding(.vertical, 13)
                            .background(Capsule().fill(Color.gray.opacity(0.16)))
                        HStack(spacing: 14) {
                            Button { showNameDialog = false; nameFocused = false } label: { Text(zh ? "取消" : "Cancel").font(.headline).foregroundColor(.black).frame(maxWidth: .infinity).padding(.vertical, 14).background(Capsule().fill(Color.gray.opacity(0.22))) }
                            Button { confirmNameDialog() } label: { Text(zh ? "保存" : "Save").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(Capsule().fill(Color.blue)) }
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: 360)
                    .background(RoundedRectangle(cornerRadius: 30).fill(Color(UIColor.secondarySystemBackground).opacity(0.97)))
                    .shadow(color: Color.black.opacity(0.22), radius: 24, x: 0, y: 10)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 120)
                }
            }
            if showDeleteGuide {
                ZStack {
                    Color.black.opacity(0.35).ignoresSafeArea().onTapGesture { showDeleteGuide = false }
                    VStack(spacing: 18) {
                        Text(zh ? "确定要删除指南“\(customGuideName(deleteGuideIndex))”吗？" : "Delete guide “\(customGuideName(deleteGuideIndex))”?").font(.headline).foregroundColor(.black).multilineTextAlignment(.center)
                        HStack(spacing: 14) {
                            Button { showDeleteGuide = false } label: { Text(zh ? "取消" : "Cancel").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(Capsule().fill(Color.blue)) }
                            Button { if customGuides.indices.contains(deleteGuideIndex) { customGuides.remove(at: deleteGuideIndex); UserDefaults.standard.set(customGuides, forKey: "mapCustomGuides") }; showDeleteGuide = false; showGuideDetail = false; showToast(zh ? "指南已删除" : "Guide deleted") } label: { Text(zh ? "删除" : "Delete").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 14).background(Capsule().fill(Color.gray.opacity(0.18))) }
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: 360)
                    .background(RoundedRectangle(cornerRadius: 30).fill(Color(UIColor.secondarySystemBackground).opacity(0.97)))
                    .shadow(color: Color.black.opacity(0.22), radius: 24, x: 0, y: 10)
                    .padding(.horizontal, 28)
                }
            }
        })
    }

    private var mapModesDictation: AnyView {
        AnyView(Group {
            if showModes && !navManager.navigating && !navManager.arrived {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.18).ignoresSafeArea().onTapGesture { showModes = false }
                    VStack(spacing: 20) {
                        ZStack {
                            Text(zh ? "地图模式" : "Map Mode").font(.system(size:20, weight:.bold)).foregroundColor(.primary)
                            HStack {
                                Spacer()
                                Button { showModes = false } label: { Image(systemName: "xmark").font(.headline).foregroundColor(.black).frame(width: 44, height: 44).background(Circle().fill(Color.white)).shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3) }
                                .accessibilityLabel(zh ? "关闭" : "Close")
                            }
                        }
                        HStack(alignment: .top, spacing: 10) {
                            ForEach(0..<4, id: \.self) { i in
                                Button { mapMode = i; UserDefaults.standard.set(i, forKey: "mapMode"); showModes = false } label: {
                                    VStack(spacing: 9) {
                                        mapModeThumbnail(i)
                                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(mapMode == i ? Color.blue : Color.gray.opacity(0.25), lineWidth: mapMode == i ? 3 : 1))
                                        Text([zh ? "探索" : "Explore", zh ? "驾车" : "Driving", zh ? "公共交通" : "Transit", zh ? "卫星" : "Satellite"][i]).font(.subheadline).foregroundColor(.primary).lineLimit(1)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Text(zh ? "高德地图\n和其他数据提供商" : "Gaode Map\nand other data providers").font(.caption).foregroundColor(.gray).multilineTextAlignment(.center)
                    }
                    .padding(mapLandscape ? 14 : 20)
                    .background(RoundedRectangle(cornerRadius: 34).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                    .environment(\.colorScheme, Calendar.current.component(.hour, from: Date()) >= 19 || Calendar.current.component(.hour, from: Date()) < 6 ? .dark : .light)
                    .materialBackground(in: RoundedRectangle(cornerRadius: 34))
                    .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 8)
                    .frame(maxWidth: mapLandscape ? 560 : nil)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 12).padding(.bottom, 12)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            if (dictation.listening || dictation.starting || !dictation.errorText.isEmpty) && !navManager.navigating && !navManager.arrived {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.12).ignoresSafeArea().onTapGesture { dictation.stop(finish: false); dictation.clearError() }
                    VStack(alignment: .leading, spacing: mapLandscape ? 6 : 14) {
                        HStack {
                            Button { dictation.stop(finish: false); dictation.clearError() } label: { Image(systemName: "xmark").font(.headline).foregroundColor(detailTextColor).frame(width: mapLandscape ? 36 : 44, height: mapLandscape ? 36 : 44).background(Circle().fill(Color.gray.opacity(0.12))) }
                            .accessibilityLabel(zh ? "取消听写" : "Cancel dictation")
                            Spacer()
                        }
                        Image(systemName: "mic.fill").font(.system(size: mapLandscape ? 28 : 54, weight: .semibold)).foregroundColor(.blue).frame(maxWidth: .infinity, alignment: .center)
                        Text(zh ? "听写" : "Dictation").font(mapLandscape ? .headline : .title2).foregroundColor(detailTextColor)
                        Text(dictation.errorText.isEmpty ? (dictation.starting ? (zh ? "正在打开听写…" : "Starting dictation…") : (zh ? "正在听，说出地点名称。" : "Listening. Say a place name.")) : dictation.errorText).font(mapLandscape ? .subheadline : .headline).foregroundColor(.gray)
                        Text(dictation.transcript.isEmpty ? (zh ? "例如：广州" : "For example: Guangzhou") : dictation.transcript).font(.system(size:20, weight:.bold)).foregroundColor(dictation.transcript.isEmpty ? .gray : detailTextColor).frame(maxWidth: .infinity, alignment: .leading).padding(mapLandscape ? 10 : 16).background(RoundedRectangle(cornerRadius: 24).fill(Color.gray.opacity(0.10)))
                        Text(zh ? "需要时，“听写”会将语音输入发送给 Apple 以处理你的请求。" : "When needed, dictation sends your voice input to Apple to process your request.").font(mapLandscape ? .caption2 : .caption).foregroundColor(.gray)
                        Button {
                            if dictation.errorText.isEmpty { dictation.stop(finish: true) } else { dictation.clearError() }
                        } label: {
                            Text(dictation.errorText.isEmpty ? (dictationTarget == 0 ? (zh ? "完成搜索" : "Done and search") : (zh ? "完成" : "Done")) : (zh ? "知道了" : "OK")).font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, mapLandscape ? 10 : 16).background(RoundedRectangle(cornerRadius: 28).fill(Color.blue))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(mapLandscape ? 16 : 20)
                    .background(RoundedRectangle(cornerRadius: 36).fill(detailBackgroundColor))
                    .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 8)
                    .frame(maxWidth: mapLandscape ? 400 : .infinity, alignment: .leading)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .bottom)
                    .padding(.horizontal, 8).padding(.top, mapLandscape ? 8 : 0).padding(.bottom, 8)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        })
    }
    private var mapPanel: AnyView {
        AnyView(Group {
            if !navManager.navigating && !navManager.arrived && selectedPlace == nil {
            VStack(spacing: 12) {
                VStack(spacing: 14) {
                    VStack(spacing: 10) {
                        Capsule().fill(Color.gray.opacity(0.45)).frame(width: 52, height: 5).frame(maxWidth: .infinity, alignment: .center)
                        SearchBar(
                            zh: zh,
                            query: $query,
                            focused: $searchFocused,
                            active: searchActive,
                            micActive: dictation.listening
                                && dictationTarget == 0,
                            onSearch: {
                                search()
                                searchFocused = false
                                searchActive = false
                                sheetLevel = 1
                            },
                            onMic: {
                                if dictation.listening
                                    && dictationTarget == 0 {
                                    dictation.stop(finish: true)
                                } else {
                                    startDictation(target: 0)
                                }
                            },
                            onClose: {
                                dictation.stop(finish: false)
                                query = ""
                                searchResults = []
                                searchFocused = false
                                searchActive = false
                                sheetLevel = 1
                            }
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .background(Capsule().fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                        .materialBackground(in: Capsule())
                        .overlay(Capsule().stroke(Color.gray.opacity(0.35), lineWidth: 1))
                    }
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 4)
                        .onChanged { value in
                            if mapLandscape { return }
                        }
                        .onEnded { value in
                            if mapLandscape {
                                withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) {
                                    if value.translation.width > 45 || value.translation.height < -35 { sheetLevel = 2 }
                                    else if value.translation.width < -45 || value.translation.height > 45 { sheetLevel = max(0, sheetLevel - 1); searchFocused = false; searchActive = false }
                                }
                                return
                            }
                            let startH: CGFloat = searchActive ? 600 : [104, 420, 560][min(2, max(0, sheetLevel))]
                            let predicted = min(720, max(104, startH - value.predictedEndTranslation.height))
                            let heights: [CGFloat] = [104, 420, 560]
                            var nearest = 0
                            for i in heights.indices where abs(heights[i] - predicted) < abs(heights[nearest] - predicted) { nearest = i }
                            sheetLevel = nearest
                            if true {
                                sheetDragHeight = nil
                                if nearest == 0 { searchFocused = false; searchActive = false }
                            }
                        })
                    if sheetLevel > 0 || searchActive || (sheetDragHeight ?? 0) > 130 {
                        ScrollView(showsIndicators: mapLandscape) {
                            VStack(alignment: .leading, spacing: 18) {
                                if searchActive {
                                    if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        if searchResults.isEmpty {
                                            Text(zh ? "正在搜索…" : "Searching…").foregroundColor(.gray)
                                        } else {
                                            VStack(spacing: 0) {
                                                ForEach(searchResults) { item in
                                                    Button { openPlace(item) } label: {
                                                        HStack(spacing: 14) {
                                                            PlaceIcon(name: item.name)
                                                            VStack(alignment: .leading, spacing: 3) {
                                                                Text(item.name).font(.headline).foregroundColor(.primary).lineLimit(1)
                                                                Text(markedDetail ? (zh ? "距离：\(placeDistanceText(encodePlace(item)))" : "Distance: \(placeDistanceText(encodePlace(item)))") : item.subtitle).font(.subheadline).foregroundColor(.gray).lineLimit(1)
                                                            }
                                                            Spacer()
                                                        }
                                                        .padding(.vertical, 11)
                                                    }
                                                    if item.id != searchResults.last?.id { Divider().padding(.leading, 56) }
                                                }
                                            }
                                            .padding(.horizontal, 14).padding(.vertical, 6)
                                            .background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                                        }
                                    } else {
                                    HStack { Text(zh ? "最近搜索" : "Recent searches").font(.system(size:20, weight:.bold)); Spacer(); if !searchHistory.isEmpty { Button(zh ? "清空" : "Clear") { searchHistory = []; UserDefaults.standard.removeObject(forKey: "mapSearchHistory") }.foregroundColor(.red) } }
                                    if searchHistory.isEmpty {
                                        Text(zh ? "暂无记录" : "No history").foregroundColor(.gray)
                                    } else {
                                        VStack(spacing: 0) {
                                            ForEach(Array(searchHistory.enumerated()), id: \.offset) { _, item in
                                                recentSearchRow(item)
                                            }
                                        }
                                        .padding(.horizontal, 14).padding(.vertical, 6)
                                        .background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                                    }
                                    Text(zh ? "搜索附近" : "Search nearby").font(.system(size:20, weight:.bold))
                                    NearbyList(zh: zh) { query = $0; searchFocused = false; searchActive = false; sheetLevel = 1; search() }
                                    }
                                } else {
                                    if 标记 != nil {
                                        markedCard()
                                    }
                                    if let viewed = decodePlace(lastViewed) { siriRow(viewed) }
                                    Text(zh ? "地点" : "Places").font(.system(size:20, weight:.bold))
                                    ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(alignment: .top, spacing: 18) {
                                        Button { tapSavedPlace(isHome: true) } label: {
                                            VStack(spacing: 8) {
                                                Image(systemName: "house.fill").font(.system(size: 40)).foregroundColor(homePlace.isEmpty ? .blue : .white).frame(width: 92, height: 92).background(Circle().fill(homePlace.isEmpty ? Color.blue.opacity(0.14) : Color(red: 0.05, green: 0.65, blue: 0.85)))
                                                Text(zh ? "家" : "Home").font(.headline).foregroundColor(.primary).lineLimit(1).frame(width: 92)
                                                Text(homePlace.isEmpty ? (zh ? "添加" : "Add") : (homeDriveText.isEmpty ? placeDistanceText(homePlace) : homeDriveText)).font(.caption).foregroundColor(homePlace.isEmpty ? .blue : .gray).lineLimit(1)
                                            }
                                        }
                                        .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in if homePlace.isEmpty { openAddPlace(mode: 1) } else { unpinTarget = 1 } })
                                        Button { tapSavedPlace(isHome: false) } label: {
                                            VStack(spacing: 8) {
                                                Image(systemName: "briefcase.fill").font(.system(size: 38)).foregroundColor(workPlace.isEmpty ? .blue : .white).frame(width: 92, height: 92).background(Circle().fill(workPlace.isEmpty ? Color.blue.opacity(0.14) : Color(red: 0.64, green: 0.42, blue: 0.25)))
                                                Text(zh ? "工作" : "Work").font(.headline).foregroundColor(.primary).lineLimit(1).frame(width: 92)
                                                Text(workPlace.isEmpty ? (zh ? "添加" : "Add") : (workDriveText.isEmpty ? placeDistanceText(workPlace) : workDriveText)).font(.caption).foregroundColor(workPlace.isEmpty ? .blue : .gray).lineLimit(1)
                                            }
                                        }
                                        .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in if workPlace.isEmpty { openAddPlace(mode: 2) } else { unpinTarget = 2 } })
                                        if !schoolPlace.isEmpty {
                                            Button { tapPinnedPlace(schoolPlace) } label: {
                                                VStack(spacing: 8) {
                                                    Image(systemName: "graduationcap.fill").font(.system(size: 36)).foregroundColor(.white).frame(width: 82, height: 82).background(Circle().fill(Color(red: 0.64, green: 0.42, blue: 0.25)))
                                                    Text(savedPlaceName(schoolPlace)).font(.headline).foregroundColor(.primary).lineLimit(1).frame(width: 92)
                                                    Text(placeDistanceText(schoolPlace)).font(.caption).foregroundColor(.gray)
                                                }
                                            }
                                            .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in schoolPlace = ""; UserDefaults.standard.removeObject(forKey: "mapSchoolPlace") })
                                        }
                                        ForEach(Array(pinnedPlaces.enumerated()), id: \.offset) { _, item in
                                            Button { tapPinnedPlace(item) } label: {
                                                VStack(spacing: 8) {
                                                    Image(systemName: "mappin.circle.fill").font(.system(size: 42)).foregroundColor(.red).frame(width: 82, height: 82).background(Circle().fill(Color.red.opacity(0.12)))
                                                    Text(savedPlaceName(item)).font(.headline).foregroundColor(.primary).lineLimit(1).frame(width: 92)
                                                    Text(placeDistanceText(item)).font(.caption).foregroundColor(.gray)
                                                }
                                            }
                                            .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in pinnedPlaces.removeAll { $0 == item }; UserDefaults.standard.set(pinnedPlaces, forKey: "mapPinnedPlaces"); showToast(zh ? "已取消置顶" : "Unpinned") })
                                        }
                                        Button { openAddPlace(mode: 0) } label: {
                                            VStack(spacing: 8) {
                                                Image(systemName: "plus").font(.system(size: 36, weight: .semibold)).foregroundColor(.blue).frame(width: 82, height: 82).background(Circle().fill(Color.blue.opacity(0.10)))
                                                Text(zh ? "添加" : "Add").font(.headline).foregroundColor(.primary)
                                                Text(zh ? "添加置顶" : "Pin a place").font(.caption).foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 2)
                                    }
                                    .frame(height: 132)
                                    mapFunctionCard
                                    HStack {
                                        Text(zh ? "轨迹记录" : "Track records")
                                            .font(.system(size: 20, weight: .bold))
                                        Spacer()
                                    }
                                    Text(trackStatsText()).font(.caption).foregroundColor(.gray)
                                    if trackRecorder.recording {
                                        VStack(alignment: .leading, spacing: 6) {
                                        HStack(spacing: 14) {
                                            Label(
                                                zh
                                                    ? "步数 \(trackRecorder.steps)"
                                                    : "Steps \(trackRecorder.steps)",
                                                systemImage: "figure.walk"
                                            )
                                            .foregroundColor(.green)
                                            Label(
                                                zh
                                                    ? "走了 \(Int(trackRecorder.distance.rounded())) 米"
                                                    : "Walked \(Int(trackRecorder.distance.rounded())) m",
                                                systemImage: "arrow.left.and.right"
                                            )
                                            .foregroundColor(.blue)
                                        }
                                        HStack(spacing: 14) {
                                            Label(
                                                trackPaceText,
                                                systemImage: "timer"
                                            )
                                            .foregroundColor(.orange)
                                            Label(
                                                trackCaloriesText,
                                                systemImage: "flame.fill"
                                            )
                                            .foregroundColor(.pink)
                                        }
                                        Button {
                                            openCamera($showTrackCamera)
                                        } label: {
                                            Label(
                                                zh
                                                    ? "拍照打点 · 已拍 \(trackRecorder.photoPoints.count) 张"
                                                    : "Photo · \(trackRecorder.photoPoints.count) taken",
                                                systemImage: "camera.fill"
                                            )
                                            .foregroundColor(.blue)
                                        }
                                        }
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                    }
                HStack(spacing: 14) { Button(zh ? "导入GPX跟线" : "Import GPX") { showGPXImport = true }.font(.caption.weight(.semibold)); Button(zh ? "热力图" : "Heatmap") { showHeatmap() }.font(.caption.weight(.semibold)); Button(zh ? "分享轨迹图" : "Share track") { shareTrackImage() }.font(.caption.weight(.semibold)) }
                                    ForEach(Array(trackRecorder.history.prefix(10).enumerated()), id: \.offset) { pair in
                                        trackHistoryRow(pair.offset, pair.element)
                                    }
                                    Text(zh ? "导航记录" : "Navigation records").font(.system(size:20, weight:.bold))
                                        .onAppear {
                                            tripRecords = UserDefaults.standard.stringArray(forKey: "mapTripRecords") ?? []
                                        }
                                    if tripRecords.isEmpty {
                                        Text(zh ? "导航结束后，走过的路线会自动记在这里" : "After navigation, your navigation route is saved here").foregroundColor(.gray)
                                    } else {
                                        VStack(spacing: 12) {
                                            ForEach(Array(tripRecords.prefix(10).enumerated()), id: \.offset) { pair in tripRow(pair) }
                                        }
                                    }
                                    HStack { Text(zh ? "最近搜索" : "Recent searches").font(.system(size:20, weight:.bold)); Spacer(); if !searchHistory.isEmpty { Button(zh ? "清空" : "Clear") { searchHistory = []; UserDefaults.standard.removeObject(forKey: "mapSearchHistory") }.foregroundColor(.red) } }
                                    if searchHistory.isEmpty {
                                        Text(zh ? "暂无记录，搜索后会显示在这里" : "No history yet").foregroundColor(.gray)
                                    } else {
                                        RecentSearchList(items: Array(searchHistory.prefix(sheetLevel == 2 ? 6 : 3)), tap: { item in query = item; search() }, del: { item in searchHistory.removeAll { $0 == item }; UserDefaults.standard.set(searchHistory, forKey: "mapSearchHistory") }, share: { item in message = item; showShare = true })
                                    }
                                    if sheetLevel == 2 {
                                        HStack {
                                            Text(zh ? "你的指南" : "Your guides")
                                                .font(.system(size: 20, weight: .bold))
                                            Spacer()
                                        }
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 14) {
                                                guideCard(key: "common", icon: "star.fill", iconColor: .orange, bg: Color.yellow.opacity(0.20))
                                                guideCard(key: "my", icon: "book.closed.fill", iconColor: .gray, bg: Color(UIColor.secondarySystemBackground).opacity(0.92))
                                                ForEach(customGuides.indices, id: \.self) { i in
                                                    guideCard(key: "custom:\(i)", icon: "book.closed.fill", iconColor: .gray, bg: Color(UIColor.secondarySystemBackground).opacity(0.92))
                                                }
                                            }
                                            .padding(.vertical, 2)
                                        }
                                        if !favorites.isEmpty { FavoritesList(favorites: favorites, zh: zh, onTap: { item in query = item; sheetLevel = 1; search() }, onDelete: { item in favorites.removeAll { $0 == item }; UserDefaults.standard.set(favorites, forKey: "mapFavorites"); setGuidePlaces("common", guidePlaces("common").filter { savedPlaceName($0) != item }); showToast(zh ? "已删除" : "Deleted") }) }
                                        Button { shareMyLocation() } label: { Label(zh ? "共享我的位置" : "Share my location", systemImage: "square.and.arrow.up").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue.opacity(0.12))) }
                                        Button { markMyLocation() } label: { Label(zh ? "标记我的位置" : "Mark my location", systemImage: "mappin.and.ellipse").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue.opacity(0.12))) }
                                        Button { clearPin(); sheetLevel = 0 } label: { Label(zh ? "清除标记" : "Clear mark", systemImage: "exclamationmark.bubble").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue.opacity(0.12))) }
                                        Button { message = pinPlace.isEmpty ? query : pinPlace; showShare = true } label: { Label(zh ? "报告问题" : "Report an issue", systemImage: "exclamationmark.bubble").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15).background(RoundedRectangle(cornerRadius: 24).fill(Color.blue.opacity(0.12))) }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 28)
                        }
                        .frame(maxHeight: .infinity)
                        .clipped()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(mapLandscape ? 14 : 16)
                .frame(maxWidth: mapLandscape ? 390 : .infinity, alignment: .leading)
                .frame(height: mapLandscape ? (sheetLevel == 0 && !searchActive ? 104 : nil) : (sheetDragHeight ?? (searchActive ? 600 : (sheetLevel == 2 ? 560 : (sheetLevel == 1 ? 420 : 104)))), alignment: .top)
                .frame(maxHeight: mapLandscape && (sheetLevel > 0 || searchActive) ? .infinity : nil, alignment: .top)
                .background(RoundedRectangle(cornerRadius: 36).fill(
                    Calendar.current.component(.hour, from: Date()) >= 19
                        || Calendar.current.component(.hour, from: Date()) < 6
                        ? Color(red: 0.11, green: 0.11, blue: 0.12)
                        : Color(red: 0.96, green: 0.98, blue: 0.99)
                ))
                .environment(\.colorScheme,
                    Calendar.current.component(.hour, from: Date()) >= 19
                        || Calendar.current.component(.hour, from: Date()) < 6
                        ? .dark : .light)
                .clipShape(RoundedRectangle(cornerRadius: 36))
                .shadow(color: Color.black.opacity(0.14), radius: 18, x: 0, y: 6)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? (sheetLevel == 0 && !searchActive ? .bottomLeading : .leading) : .bottom)
            }
            .padding(.horizontal, 12).padding(.top, mapLandscape ? 8 : 10).padding(.bottom, mapLandscape ? 8 : 12)
            .onChange(of: searchFocused) { focused in
                if focused {
                    searchActive = true
                    sheetLevel = 2
                    showHistory = true
                }
            }
            .onChange(of: query) { _ in if searchActive { searchLive() } }
            .actionSheet(isPresented: Binding(get: { unpinTarget != 0 }, set: { if !$0 { unpinTarget = 0 } })) {
                ActionSheet(
                    title: Text(zh ? "置顶地点" : "Pinned place"),
                    buttons: [
                        .default(Text(zh ? "编辑详细信息" : "Edit details")) {
                            let t = unpinTarget
                            unpinTarget = 0
                            openAddPlace(mode: t)
                        },
                        .destructive(Text(zh ? "取消置顶" : "Unpin")) {
                            if unpinTarget == 1 {
                                homePlace = ""
                                homeDriveText = ""
                                UserDefaults.standard.removeObject(forKey: "mapHomePlace")
                            } else if unpinTarget == 2 {
                                workPlace = ""
                                workDriveText = ""
                                UserDefaults.standard.removeObject(forKey: "mapWorkPlace")
                            }
                            unpinTarget = 0
                            showToast(zh ? "已取消置顶" : "Unpinned")
                        },
                        .cancel(Text(zh ? "取消" : "Cancel")) { unpinTarget = 0 }
                    ]
                )
            }
            }
        })
    }
    private var mapAddPlace: AnyView {
        AnyView(Group {
            if showAddPlace && !navManager.navigating && !navManager.arrived {
                VStack(alignment: .leading, spacing: 16) {
                    ZStack {
                        Text(zh ? (addMode == 1 ? "设置家庭地址" : (addMode == 2 ? "设置工作地址" : "添加置顶")) : (addMode == 1 ? "Set home address" : (addMode == 2 ? "Set work address" : "Pin a Place"))).font(.headline).foregroundColor(.black)
                        HStack {
                            Spacer()
                            Button { dictation.stop(finish: false); showAddPlace = false; addFocused = false } label: { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: 52, height: 52).background(Circle().fill(Color.blue)) }
                            .accessibilityLabel(zh ? "完成" : "Done")
                        }
                    }
                    HStack(spacing: 10) {
                        SearchIcon()
                        FocusTextField(
                            placeholder: zh ? "搜索地点" : "Search places",
                            text: $addQuery,
                            focused: $addFocused,
                            autocapitalizationNone: true,
                            onCommit: searchAddPlaces
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 22)
                        Button { if dictation.listening && dictationTarget == 1 { dictation.stop(finish: true) } else { startDictation(target: 1) } } label: { Image(systemName: "mic.fill").font(.headline).foregroundColor(dictation.listening && dictationTarget == 1 ? .white : .gray).frame(width: 34, height: 34).background(Circle().fill(dictation.listening && dictationTarget == 1 ? Color.blue : Color.clear)) }
                        .accessibilityLabel(zh ? "听写搜索" : "Dictate search")
                        if !addQuery.isEmpty {
                            Button { addQuery = ""; addResults = [] } label: { Image(systemName: "xmark.circle.fill").foregroundColor(.gray) }
                            .accessibilityLabel(zh ? "清除" : "Clear")
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 13)
                    .background(Capsule().fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                    .overlay(Capsule().stroke(Color.gray.opacity(0.18), lineWidth: 1))
                    .onChange(of: addQuery) { _ in searchAddPlaces() }
                    if addQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(zh ? (addMode > 0 ? "Siri 建议" : "建议") : (addMode > 0 ? "Siri Suggestions" : "Suggestions")).font(.subheadline).foregroundColor(.gray)
                        HStack(spacing: 14) {
                            Image(systemName: "tram.fill").foregroundColor(.white).frame(width: 44, height: 44).background(Circle().fill(Color.blue))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(zh ? "附近的公共交通" : "Nearby transit").font(.headline).foregroundColor(.primary)
                                Text(zh ? "所有附近出行方式选项" : "All nearby travel options").font(.subheadline).foregroundColor(.gray)
                            }
                            Spacer()
                            Button { addQuery = zh ? "公共交通" : "transit"; searchAddPlaces() } label: { Image(systemName: "标记").font(.title3).foregroundColor(.blue).frame(width: 44, height: 44) }
                            .accessibilityLabel(zh ? "搜索附近公共交通" : "Search nearby transit")
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                    } else if addResults.isEmpty {
                        Text(zh ? "正在搜索…" : "Searching…").foregroundColor(.gray).padding(.top, 8)
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 0) {
                                ForEach(addResults) { item in
                                    Button { selectedAddResult = item; detailLabel = addMode == 1 ? (zh ? "家" : "Home") : (addMode == 2 ? (zh ? "工作" : "Work") : item.name); detailType = addMode; addToContactCard = true } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: "mappin.circle.fill").font(.system(size: 38)).foregroundColor(.red)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(item.name).font(.headline).foregroundColor(.primary).lineLimit(1)
                                            if !item.subtitle.isEmpty { Text(item.subtitle).font(.subheadline).foregroundColor(.gray).lineLimit(2) }
                                        }
                                        Spacer()
                                        Image(systemName: isPinned(item) ? "标记.fill" : "标记").font(.title3).foregroundColor(.blue).frame(width: 48, height: 48)
                                    }
                                    .padding(.vertical, 12).frame(maxWidth: .infinity).contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                    if item.id != addResults.last?.id { Divider().padding(.leading, 52) }
                                }
                            }
                            .padding(.horizontal, 14).padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.94)))
                        }
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(RoundedRectangle(cornerRadius: 36).fill(Color(red: 0.96, green: 0.97, blue: 0.98).opacity(0.98)))
                .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
                .frame(maxWidth: mapLandscape ? 400 : .infinity, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .center)
                .padding(.horizontal, 8).padding(.top, mapLandscape ? 8 : 54).padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            if let item = selectedAddResult, !navManager.navigating && !navManager.arrived {
                ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: mapLandscape ? 12 : 18) {
                    ZStack {
                        Text(zh ? "详细信息" : "Details").font(.headline).foregroundColor(.black)
                        HStack {
                            Button { selectedAddResult = nil } label: { Image(systemName: "xmark").font(.headline).foregroundColor(.black).frame(width: 52, height: 52).background(Circle().fill(Color.white)).shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3) }
                            .accessibilityLabel(zh ? "取消" : "Cancel")
                            Spacer()
                            Button { confirmPlaceDetail(item) } label: { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: 52, height: 52).background(Circle().fill(Color.blue)) }
                            .accessibilityLabel(zh ? "完成" : "Done")
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(zh ? "标签" : "Label").font(.subheadline).foregroundColor(.gray)
                        HStack(spacing: 12) {
                            Image(systemName: detailType == 1 ? "house.fill" : (detailType == 2 ? "briefcase.fill" : (detailType == 3 ? "graduationcap.fill" : "mappin.circle.fill"))).font(.system(size: 34)).foregroundColor(detailType == 1 ? Color(red: 0.05, green: 0.65, blue: 0.85) : (detailType == 0 ? .red : Color(red: 0.64, green: 0.42, blue: 0.25)))
                            TextField(zh ? "标签" : "Label", text: $detailLabel).font(.headline)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 26).fill(Color(UIColor.secondarySystemBackground).opacity(0.94)))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(zh ? "地址" : "Address").font(.subheadline).foregroundColor(.gray)
                        Text(item.subtitle.isEmpty ? item.name : item.subtitle).font(.headline).foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(16)
                            .background(RoundedRectangle(cornerRadius: 26).fill(Color(UIColor.secondarySystemBackground).opacity(0.94)))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(zh ? "类型" : "Type").font(.subheadline).foregroundColor(.gray)
                        VStack(spacing: 0) {
                            ForEach(0..<4, id: \.self) { i in
                                Button { detailType = i } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: ["mappin.circle.fill", "house.fill", "briefcase.fill", "graduationcap.fill"][i]).font(.system(size: 32)).foregroundColor([Color.red, Color(red: 0.05, green: 0.65, blue: 0.85), Color(red: 0.64, green: 0.42, blue: 0.25), Color(red: 0.64, green: 0.42, blue: 0.25)][i])
                                        Text([zh ? "地点" : "Place", zh ? "我的家" : "My home", zh ? "我的工作地点" : "My work", zh ? "我的学校" : "My school"][i]).font(.headline).foregroundColor(.primary)
                                        Spacer()
                                        if detailType == i { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.blue) }
                                    }
                                    .padding(.vertical, 13)
                                }
                                if i < 3 { Divider().padding(.leading, 46) }
                            }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 26).fill(Color(UIColor.secondarySystemBackground).opacity(0.94)))
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(18)
                .background(RoundedRectangle(cornerRadius: 36).fill(Color(red: 0.96, green: 0.97, blue: 0.98).opacity(0.99)))
                .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
                .frame(maxWidth: mapLandscape ? 400 : .infinity, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .center)
                .padding(.horizontal, 8).padding(.top, mapLandscape ? 8 : 54).padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        })
    }
    private var mapNavPanel: AnyView {
        AnyView(Group {
            if navManager.navigating || navManager.arrived {
                VStack(spacing: navCompact ? 6 : 12) {
                    HStack(spacing: navCompact ? 12 : 18) {
                        if navManager.cruising {
                            Image(systemName: "car.fill")
                                .font(.system(size: navCompact ? 34 : 44, weight: .bold))
                                .foregroundColor(.orange)
                                .frame(width: navCompact ? 48 : 64, height: navCompact ? 48 : 64)
                        } else if navManager.arrived {
                            Image(systemName: "checkmark.circle.fill").font(.system(size: navCompact ? 36 : 48, weight: .bold)).foregroundColor(.green)
                        } else if navManager.instruction.contains("出发") {
                            ZStack {
                                Circle().stroke(Color.white, lineWidth: 4).frame(width: navCompact ? 44 : 58, height: navCompact ? 44 : 58)
                                Circle().fill(Color.white).frame(width: navCompact ? 11 : 14, height: navCompact ? 11 : 14).offset(x: navCompact ? -8 : -10)
                                Image(systemName: "arrow.right").font(.system(size: navCompact ? 23 : 30, weight: .bold)).foregroundColor(.white).offset(x: navCompact ? 12 : 16)
                            }
                            .frame(width: navCompact ? 48 : 64, height: navCompact ? 48 : 64)
                        } else {
                            Image(systemName: navManager.instruction.contains("掉头") ? "arrow.uturn.up" : (navManager.instruction.contains("左") ? "arrow.turn.up.left" : (navManager.instruction.contains("右") ? "arrow.turn.up.right" : "arrow.up"))).font(.system(size: navCompact ? 34 : 46, weight: .bold)).foregroundColor(.white).frame(width: navCompact ? 48 : 64, height: navCompact ? 48 : 64)
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(navManager.instruction)
                                .font(.system(size: navCompact ? 18 : 22, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(3)
                                .minimumScaleFactor(0.55)
                                .allowsTightening(true)
                                .fixedSize(horizontal: false, vertical: true)
                            if !navManager.cameraText.isEmpty {
                                NavElectronicDogView(
                                    text: navManager.cameraText,
                                    limitText: navManager.speedLimitText,
                                    isLight: navManager.cameraAlertIsLight,
                                    overspeeding: navManager.isOverspeeding
                                )
                            }
                            if !navManager.weatherText.isEmpty { Text(navManager.weatherText).font(.system(size:16, weight:.bold)).foregroundColor(Color(red: 0.55, green: 0.80, blue: 1.0)).lineLimit(2).minimumScaleFactor(0.7) }
                            if !navManager.arrived && navManager.distanceToTurn > 0 {
                                Text(navManager.distanceToTurn < 1000 ? (zh ? "前方 \(Int(navManager.distanceToTurn)) 米" : "In \(Int(navManager.distanceToTurn)) m") : String(format: zh ? "前方 %.1f 公里" : "In %.1f km", navManager.distanceToTurn / 1000)).font(.subheadline).foregroundColor(Color.white.opacity(0.75))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                        if !navManager.gpsText.isEmpty { Text(navManager.gpsText).font(.system(size:14, weight:.bold)).foregroundColor(navManager.gpsText.contains("弱") ? .red : .green).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.trailing).frame(width: 64, alignment: .trailing) }
                    }
                    .padding(.horizontal, navCompact ? 16 : 22).padding(.vertical, navCompact ? 10 : 20)
                    .background(RoundedRectangle(cornerRadius: navCompact ? 24 : 32).fill(Color.black.opacity(0.92)))
                    .shadow(color: Color.black.opacity(0.28), radius: 18, x: 0, y: 8)
                    if navManager.navigating,
                       let laneManeuver = navManager.laneManeuver {
                        LaneGuidanceView(maneuver: laneManeuver)
                    }
                    HStack {
                        Button { navRecenterID += 1 } label: {
                            NavCompassDial(zh: zh, compact: navCompact)
                        }
                        .accessibilityLabel(zh ? "方向" : "Direction")
                        Spacer()
                            VStack(spacing: 0) {
                                Text("\(Int(navManager.currentSpeedKmh.rounded()))").font(.system(size: navCompact ? 26 : 36, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                                Text("km/h").font(.caption2).foregroundColor(Color.white.opacity(0.75))
                            }
                            .frame(width: navCompact ? 68 : 92, height: navCompact ? 68 : 92)
                            .background(Circle().fill(Color(red: 0.16, green: 0.25, blue: 0.36).opacity(0.88)))
                            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                    }
                    // 竖屏路况条在竖排里；横屏高度不够，
                    // 改到下面悬浮显示，不然顶部指令条和
                    // 底部到达条会被挤出屏幕显示不全。
                    if !navCompact,
                       navManager.navigating,
                       !showNavPanel,
                       !navManager.trafficBarLevels.isEmpty {
                        HStack {
                            Spacer()
                            NavTrafficBarView(
                                levels: navManager.trafficBarLevels,
                                zh: zh,
                                compact: navCompact
                            )
                            .frame(
                                width: 54,
                                alignment: .center
                            )
                        }
                    }
                    Spacer()
                    if !showNavPanel {
                    HStack(alignment: .bottom) {
                        VStack(spacing: navCompact ? 6 : 10) {
                            Button { navRecenterID += 1 } label: { Image(systemName: "location.north.fill").font(.system(size: navCompact ? 22 : 30, weight: .bold)).foregroundColor(Color(red: 0.35, green: 0.85, blue: 1)).frame(width: navCompact ? 48 : 64, height: navCompact ? 48 : 64).background(Circle().fill(Color(red: 0.16, green: 0.25, blue: 0.36).opacity(0.88))).overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1)) }
                            .accessibilityLabel(zh ? "定位到我" : "Locate me")
                        }
                        Spacer()
                        VStack(spacing: navCompact ? 6 : 10) {
                            if !navManager.cruising {
                            Button { navOverviewID += 1 } label: { Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: navCompact ? 44 : 54, height: navCompact ? 44 : 54).background(Circle().fill(Color(red: 0.16, green: 0.25, blue: 0.36).opacity(0.88))) }
                            .accessibilityLabel(zh ? "路线预览" : "Route overview")
                            }
                            Button { navManager.toggleVoice() } label: { Image(systemName: navManager.voiceOn ? "speaker.wave.2.fill" : "speaker.slash.fill").font(.title3).foregroundColor(.white).frame(width: navCompact ? 44 : 54, height: navCompact ? 44 : 54).background(Circle().fill(Color(red: 0.16, green: 0.25, blue: 0.36).opacity(0.88))) }
                            .accessibilityLabel(zh ? "语音播报" : "Voice guidance")
                        }
                    }
                    }
                    VStack(spacing: navCompact ? 8 : 14) {
                    HStack(spacing: 0) {
                        VStack(spacing: navCompact ? 2 : 4) {
                            if navManager.cruising {
                                Text(cruiseDistanceValueText).font(.system(size: navCompact ? 25 : 34, weight: .semibold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                            } else {
                                Text(Date().addingTimeInterval(navManager.remainingTime), style: .time).font(.system(size: navCompact ? 25 : 34, weight: .semibold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                            }
                            Text(navManager.cruising ? cruiseDistanceLabelText : (zh ? "到达" : "Arrival")).font(navCompact ? .caption : .subheadline).foregroundColor(Color.white.opacity(0.65))
                        }
                        .frame(maxWidth: .infinity)
                        VStack(spacing: navCompact ? 2 : 4) {
                            Text(navBottomTimeValueText).font(.system(size: navCompact ? 25 : 34, weight: .semibold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                            Text(navBottomTimeLabelText).font(navCompact ? .caption : .subheadline).foregroundColor(Color.white.opacity(0.65))
                        }
                        .frame(maxWidth: .infinity)
                        VStack(spacing: navCompact ? 2 : 4) {
                            Text(navBottomDistanceValueText).font(.system(size: navCompact ? 25 : 34, weight: .semibold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                            Text(navBottomDistanceLabelText).font(navCompact ? .caption : .subheadline).foregroundColor(Color.white.opacity(0.65))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(.easeInOut(duration: 0.25)) { showNavPanel.toggle() } }
                    .gesture(DragGesture().onEnded { value in withAnimation(.easeInOut(duration: 0.25)) { if value.translation.height < -30 { showNavPanel = true } else if value.translation.height > 30 { showNavPanel = false } } })
                    if showNavPanel {
                        HStack(spacing: 14) {
                            Image(systemName: navManager.cruising ? "car.fill" : "mappin.circle.fill").font(.system(size: navCompact ? 26 : 34)).foregroundColor(navManager.cruising ? .orange : .red)
                            Text(navPanelTitleText).font(.headline).foregroundColor(.white).lineLimit(1)
                            Spacer()
                        }
                        .padding(.horizontal, 16).padding(.vertical, navCompact ? 9 : 14)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.10)))
                        VStack(spacing: 0) {
                            if !navManager.cruising {
                            Button { showShare = true } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "person.crop.circle.badge.plus").font(.title2).foregroundColor(.green).frame(width: 34)
                                    Text(zh ? "共享到达时间" : "Share ETA").font(.headline).foregroundColor(.white)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundColor(Color.white.opacity(0.55))
                                }
                                .padding(.vertical, navCompact ? 9 : 15)
                            }
                            Divider().background(Color.white.opacity(0.18))
                            }
                            Button { navManager.toggleVoice() } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: navManager.voiceOn ? "speaker.wave.2.fill" : "speaker.slash.fill").font(.title2).foregroundColor(Color.white.opacity(0.75)).frame(width: 34)
                                    Text(zh ? "语音控制" : "Voice controls").font(.headline).foregroundColor(.white)
                                    Spacer()
                                    Text(navManager.voiceOn ? (zh ? "开" : "On") : (zh ? "关" : "Off")).font(.headline).foregroundColor(navManager.voiceOn ? Color(red: 0.35, green: 0.85, blue: 1) : Color.white.opacity(0.55))
                                }
                                .padding(.vertical, navCompact ? 9 : 15)
                            }
                            Divider().background(Color.white.opacity(0.18))
                            navVoiceLanguageSelector(dark: true)
                                .padding(.vertical, navCompact ? 9 : 15)
                        }
                        .padding(.horizontal, 16)
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.08)))
                        Button {
                            if navManager.cruising {
                                navManager.stop()
                                showNavPanel = false
                            } else {
                                navManager.stop(); route = nil; routeOptions = []; routeDestination = nil; clearPin(); selectedPlace = nil; markedDetail = false; showNavigation = false; showNavPanel = false
                            }
                        } label: {
                            Text(navEndButtonText).font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, navCompact ? 11 : 17).background(RoundedRectangle(cornerRadius: 28).fill(Color(red: 1, green: 0.32, blue: 0.36)))
                        }
                    }
                    }
                    .padding(.horizontal, showNavPanel ? 18 : 0).padding(.vertical, navCompact ? 12 : 22)
                    .background(RoundedRectangle(cornerRadius: showNavPanel ? 36 : 44).fill(Color(red: 0.16, green: 0.25, blue: 0.36).opacity(0.92)))
                    .shadow(color: Color.black.opacity(0.25), radius: 18, x: 0, y: 8)
                }
                .overlay(
                    Group {
                        if navCompact,
                           navManager.navigating,
                           !showNavPanel,
                           !navManager.trafficBarLevels.isEmpty {
                            NavTrafficBarView(
                                levels: navManager.trafficBarLevels,
                                zh: zh,
                                compact: true
                            )
                            .frame(
                                width: 44,
                                alignment: .center
                            )
                            .padding(.trailing, 78)
                            .offset(y: 24)
                        }
                    }
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: .trailing
                    )
                    .allowsHitTesting(false)
                )
                .padding(.horizontal, navCompact ? 10 : 14).padding(.top, navCompact ? 6 : 10).padding(.bottom, navCompact ? 6 : 12)
                .transition(.opacity)
            }
        })
    }
    private var mapRoutePanel: AnyView {
        AnyView(Group {
            if showNavigation && !navManager.navigating && !navManager.arrived {
                VStack(spacing: 16) {
                    if navManager.navigating || navManager.arrived {
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: navManager.arrived ? "checkmark.circle.fill" : "arrow.turn.up.right").font(.system(size: 34, weight: .bold)).foregroundColor(navManager.arrived ? .green : .blue)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(navManager.instruction).font(.system(size:20, weight:.bold)).foregroundColor(.black)
                                if !navManager.arrived {
                                    Text(String(format: zh ? "前方 %@ · 还剩 %@ · 约 %d 分钟" : "In %@ · %@ left · about %d min", navManager.distanceToTurn < 1000 ? "\(Int(navManager.distanceToTurn)) \(zh ? "米" : "m")" : String(format: "%.1f %@", navManager.distanceToTurn / 1000, zh ? "公里" : "km"), navManager.remainingDistance < 1000 ? "\(Int(navManager.remainingDistance)) \(zh ? "米" : "m")" : String(format: "%.1f %@", navManager.remainingDistance / 1000, zh ? "公里" : "km"), max(1, Int((navManager.remainingTime / 60).rounded())))).font(.subheadline).foregroundColor(.gray)
                                }
                                if !navManager.destinationName.isEmpty { Text(navManager.destinationName).font(.caption).foregroundColor(.gray).lineLimit(1) }
                            }
                            Spacer()
                            VStack(spacing: 10) {
                                Button { navManager.toggleVoice() } label: { Image(systemName: navManager.voiceOn ? "speaker.wave.2.fill" : "speaker.slash.fill").font(.title3).foregroundColor(.blue).frame(width: 44, height: 44).background(Circle().fill(Color.blue.opacity(0.12))) }
                                .accessibilityLabel(zh ? "语音播报" : "Voice guidance")
                                VStack(spacing: 0) {
                                    Text("\(Int(navManager.currentSpeedKmh.rounded()))").font(.system(size: 25, weight: .bold)).foregroundColor(.black).lineLimit(1).minimumScaleFactor(0.7)
                                    Text("km/h").font(.caption2).foregroundColor(.gray)
                                }
                                .frame(width: 64, height: 64)
                                .background(Circle().fill(Color.white))
                                .overlay(Circle().stroke(Color.blue, lineWidth: 3))
                                .accessibilityLabel(zh ? "当前速度 \(Int(navManager.currentSpeedKmh.rounded())) 公里每小时" : "Current speed \(Int(navManager.currentSpeedKmh.rounded())) kilometers per hour")
                            }
                        }
                        Button { navManager.stop(); route = nil; routeOptions = []; routeDestination = nil; clearPin(); selectedPlace = nil; markedDetail = false; showNavigation = false } label: { Text(navManager.arrived ? (zh ? "完成" : "Done") : (zh ? "结束导航" : "End navigation")).font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 15).background(RoundedRectangle(cornerRadius: 27).fill(navManager.arrived ? Color.green : Color.red)) }
                    } else {
                        ZStack {
                            Text(zh ? "导航" : "Navigation").font(.system(size:20, weight:.bold)).foregroundColor(.black)
                            HStack {
                                Spacer()
                                Button { showNavigation = false; route = nil; routeOptions = []; routeDestination = nil } label: { Image(systemName: "xmark").font(.headline).foregroundColor(.black).frame(width: 44, height: 44).background(Circle().fill(Color.white)).shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3) }
                            }
                        }
                        Text(pinPlace.isEmpty ? message : pinPlace).font(.subheadline).foregroundColor(.gray).lineLimit(2)
                        HStack(spacing: 12) {
                            Button { navTransport = 0 } label: { Label(zh ? "驾车" : "Driving", systemImage: "car.fill").font(.headline).foregroundColor(navTransport == 0 ? .white : .blue).frame(maxWidth: .infinity).padding(.vertical, 14).background(RoundedRectangle(cornerRadius: 24).fill(navTransport == 0 ? Color.blue : Color.blue.opacity(0.12))) }
                            Button { navTransport = 1 } label: { Label(zh ? "步行" : "Walking", systemImage: "figure.walk").font(.headline).foregroundColor(navTransport == 1 ? .white : .blue).frame(maxWidth: .infinity).padding(.vertical, 14).background(RoundedRectangle(cornerRadius: 24).fill(navTransport == 1 ? Color.blue : Color.blue.opacity(0.12))) }
                        }
                        navVoiceLanguageSelector(dark: false)
                        if !navManager.errorText.isEmpty { Text(navManager.errorText).font(.subheadline).foregroundColor(.red) }
                        Button {
                            if let 标记 = 标记 {
                                showNavPanel = false
                                // 预览里选好的驾车路线带进导航；步行或换了目的地则重新规划。
                                var selectedRoute: MKRoute? = nil
                                if navTransport == 0,
                                   let routeDestination,
                                   abs(routeDestination.latitude - 标记.coordinate.latitude) < 0.000001,
                                   abs(routeDestination.longitude - 标记.coordinate.longitude) < 0.000001 {
                                    selectedRoute = route
                                }
                                navManager.start(
                                    destination: 标记.coordinate,
                                    name: pinPlace.isEmpty ? query : pinPlace,
                                    transport: navTransport,
                                    zh: zh,
                                    preselectedRoute: selectedRoute
                                )
                                if gaodeChoice >= 0, gaodeChoice < gaodeStepText.count, !gaodeStepText[gaodeChoice].isEmpty {
                                    navManager.instruction = gaodeStepText[gaodeChoice]
                                    navManager.gaodeMode = true
                                }
                                showNavigation = !navManager.navigating && !navManager.errorText.isEmpty
                            }
                        } label: {
                            Text(zh ? "开始导航" : "Start navigation")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .fill(Color.blue)
                                )
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(mapLandscape ? 16 : 20)
                .background(RoundedRectangle(cornerRadius: 34).fill(Color(UIColor.secondarySystemBackground).opacity(0.97)))
                .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 8)
                .frame(maxWidth: mapLandscape ? 430 : .infinity, alignment: .leading)
                .padding(.horizontal, 12).padding(.bottom, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .bottomLeading : .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        })
    }

    // 功能卡圆圈大小：五个并排，竖屏和横屏
    // 面板宽度不同，按可用宽度算，最大 92
    // （和家/工作一样），窄屏自动缩小，
    // 五个都露出来不用左右滑。
    private var mapFunctionCircleSize: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let panelWidth = mapLandscape
            ? min(390, screenWidth - 24)
            : screenWidth - 24
        let contentWidth = panelWidth
            - (mapLandscape ? 28 : 32)
        let available = contentWidth - 24 - 48
        return min(92, max(52, available / 5))
    }

    private func toggleTrackRecording() {
        let startingTrack = !trackRecorder.recording
        trackRecorder.toggle()
        if startingTrack && trackRecorder.recording {
            searchFocused = false
            searchActive = false
            sheetDragHeight = nil
            sheetLevel = 0
        }
    }

    private func mapFunctionButton(
        icon: String,
        title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        let size = mapFunctionCircleSize
        // 五个标题统一字号：按相邻标题间距算，
        // 六个字的「地震后避难所」和左右四个字
        // 的标题一样大，不再被标题框单独缩小。
        // 中文标题允许伸进圆圈之间的空隙，但相邻
        // 标题之间至少留 8 点空隙，不能挨在一起；
        // 英文长标题仍自动缩小塞进圆圈宽度。
        let titleFontSize = zh
            ? min(13.5, (size + 4) / 5)
            : 17
        return Button {
            action()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: size * 0.44))
                    .foregroundColor(color)
                    .frame(width: size, height: size)
                    .background(
                        Circle()
                            .fill(color.opacity(0.14))
                    )
                Text(title)
                    .font(
                        .system(
                            size: titleFontSize,
                            weight: .semibold
                        )
                    )
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(zh ? 1 : 0.45)
                    .fixedSize(
                        horizontal: zh,
                        vertical: false
                    )
                    .frame(width: size)
            }
            .contentShape(Rectangle())
        }
        .accessibilityLabel(title)
    }

    private var mapFunctionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(zh ? "功能" : "Features")
                .font(.system(size: 20, weight: .bold))
            HStack(alignment: .top, spacing: 12) {
                mapFunctionButton(
                    icon: trackRecorder.recording
                        ? "stop.fill"
                        : "figure.walk",
                    title: trackRecorder.recording
                        ? (zh ? "停止轨迹" : "Stop track")
                        : (zh ? "开始轨迹" : "Start track"),
                    color: trackRecorder.recording
                        ? .red
                        : .green
                ) {
                    toggleTrackRecording()
                }
                mapFunctionButton(
                    icon: "house.fill",
                    title: zh
                        ? "地震后避难所"
                        : "Earthquake shelters",
                    color: .green
                ) {
                    startShelterSearch()
                }
                mapFunctionButton(
                    icon: compatSymbol(
                        "parkingsign.circle.fill",
                        "p.circle.fill"
                    ),
                    title: zh ? "停车找车" : "Find my car",
                    color: .blue
                ) {
                    refreshParkingState()
                    showParking = true
                }
                mapFunctionButton(
                    icon: "car.fill",
                    title: zh ? "驾车巡航" : "Driving cruise",
                    color: .orange
                ) {
                    startDrivingCruise()
                }
                mapFunctionButton(
                    icon: compatSymbol(
                        "gauge.with.dots.needle.33percent",
                        "gauge"
                    ),
                    title: zh ? "HUD速度" : "HUD speed",
                    color: .purple
                ) {
                    showHUD = true
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(UIColor.secondarySystemBackground).opacity(0.92))
            )
        }
    }

    private var shelterPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(
                    zh ? "地震后避难所" : "Earthquake shelters",
                    systemImage: "house.fill"
                )
                .font(.title3.weight(.bold))
                .foregroundColor(.green)
                Spacer()
                Button {
                    startShelterSearch()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.headline)
                }
                .accessibilityLabel(zh ? "重新搜索" : "Search again")
                Button(zh ? "关闭" : "Close") {
                    showShelter = false
                }
            }
            Text(
                zh
                    ? "附近应急避难场所和开阔地点，点地点看详情，点绿色按钮步行导航过去。请以当地政府公布的避难场所和现场标识为准。"
                    : "Nearby shelters and open places. Follow official local guidance and on-site signs."
            )
            .font(.caption)
            .foregroundColor(.gray)
            if shelterLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(
                        zh
                            ? "正在搜索附近避难所…"
                            : "Searching nearby shelters…"
                    )
                    .foregroundColor(.gray)
                }
                .padding(.vertical, 18)
            } else if shelterResults.isEmpty {
                Text(
                    shelterMessage.isEmpty
                        ? (zh
                            ? "附近没搜到避难所，点右上角重新搜索。"
                            : "No shelters found nearby.")
                        : shelterMessage
                )
                .foregroundColor(.gray)
                .padding(.vertical, 18)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(shelterResults) { item in
                            shelterRow(item)
                        }
                    }
                }
                .frame(maxHeight: 320)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(Color(UIColor.secondarySystemBackground).opacity(0.97))
        )
        .shadow(
            color: Color.black.opacity(0.18),
            radius: 18,
            x: 0,
            y: 6
        )
        .padding(.horizontal, 12)
        .padding(.bottom, mapLandscape ? 12 : 118)
        .frame(
            maxWidth: mapLandscape ? 430 : .infinity,
            alignment: .leading
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: mapLandscape ? .bottomLeading : .bottom
        )
    }

    private func shelterRow(
        _ item: MapSearchResult
    ) -> some View {
        HStack(spacing: 12) {
            Button {
                showShelter = false
                openPlace(item)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "house.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(Color.green))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.name)
                            .font(.headline)
                            .foregroundColor(.black)
                            .lineLimit(1)
                        if !item.subtitle.isEmpty {
                            Text(item.subtitle)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button {
                navigateToShelter(item)
            } label: {
                Image(systemName: "figure.walk")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.green))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                zh ? "步行导航到避难所" : "Walk to shelter"
            )
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.green.opacity(0.08))
        )
    }

    private func startShelterSearch() {
        if navManager.navigating {
            showToast(
                zh
                    ? "导航中先结束导航再找避难所"
                    : "End navigation before searching shelters"
            )
            return
        }
        locationManager.requestWhenInUseAuthorization()
        locationManager.desiredAccuracy =
            kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
        showShelter = true
        shelterLoading = true
        shelterMessage = ""
        sheetLevel = 0
        sheetDragHeight = nil
        searchFocused = false
        searchActive = false
        selectedPlace = nil
        markedDetail = false
        showHistory = false
        shelterGeneration += 1
        let generation = shelterGeneration
        let center: CLLocationCoordinate2D
        if let location = locationManager.location {
            center = gcj02Coordinate(location.coordinate)
        } else {
            center = region.center
        }
        moveID += 1
        region = MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: 0.08,
                longitudeDelta: 0.08
            )
        )
        let queries = zh
            ? [
                "应急避难场所",
                "避难所",
                "地震避难所",
                "公园",
                "体育馆",
                "学校操场",
                "广场"
            ]
            : [
                "emergency shelter",
                "earthquake shelter",
                "park",
                "stadium",
                "school field",
                "plaza"
            ]
        let searchRegion = MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: 0.18,
                longitudeDelta: 0.18
            )
        )
        let group = DispatchGroup()
        var collected: [MapSearchResult] = []
        let lock = NSLock()
        for query in queries {
            group.enter()
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = query
            request.region = searchRegion
            MKLocalSearch(request: request).start {
                response,
                _ in
                defer { group.leave() }
                let items = (response?.mapItems ?? [])
                    .prefix(10)
                    .map { mapItem -> MapSearchResult in
                        let coordinate =
                            mapItem.placemark.coordinate
                        let name = mapItem.name ?? query
                        let distance = CLLocation(
                            latitude: center.latitude,
                            longitude: center.longitude
                        ).distance(
                            from: CLLocation(
                                latitude: coordinate.latitude,
                                longitude: coordinate.longitude
                            )
                        )
                        let distanceText: String
                        if distance < 1000 {
                            distanceText = zh
                                ? "\(Int(distance.rounded())) 米"
                                : "\(Int(distance.rounded())) m"
                        } else {
                            distanceText = String(
                                format: zh
                                    ? "%.1f 公里"
                                    : "%.1f km",
                                distance / 1000
                            )
                        }
                        let kind: String
                        if name.contains("避难")
                            || query.contains("避难")
                            || query.contains("shelter") {
                            kind = zh
                                ? "避难场所"
                                : "Shelter"
                        } else {
                            kind = zh
                                ? "开阔地点"
                                : "Open place"
                        }
                        var parts = [kind, distanceText]
                        if let title = mapItem.placemark.title,
                           !title.isEmpty {
                            parts.append(title)
                        }
                        return MapSearchResult(
                            name: name,
                            subtitle: parts.joined(
                                separator: " · "
                            ),
                            latitude: coordinate.latitude,
                            longitude: coordinate.longitude
                        )
                    }
                lock.lock()
                collected.append(contentsOf: items)
                lock.unlock()
            }
        }
        group.notify(queue: .main) {
            guard generation == shelterGeneration else {
                return
            }
            var seen = Set<String>()
            var unique: [MapSearchResult] = []
            for item in collected {
                let key = String(
                    format: "%.5f,%.5f,%@",
                    item.latitude,
                    item.longitude,
                    item.name
                )
                if seen.insert(key).inserted {
                    unique.append(item)
                }
            }
            let sorted = unique.sorted { first, second in
                let firstDistance = CLLocation(
                    latitude: center.latitude,
                    longitude: center.longitude
                ).distance(
                    from: CLLocation(
                        latitude: first.latitude,
                        longitude: first.longitude
                    )
                )
                let secondDistance = CLLocation(
                    latitude: center.latitude,
                    longitude: center.longitude
                ).distance(
                    from: CLLocation(
                        latitude: second.latitude,
                        longitude: second.longitude
                    )
                )
                let firstShelter =
                    first.subtitle.contains("避难场所")
                    || first.subtitle.contains("Shelter")
                let secondShelter =
                    second.subtitle.contains("避难场所")
                    || second.subtitle.contains("Shelter")
                if firstShelter != secondShelter {
                    return firstShelter
                }
                return firstDistance < secondDistance
            }
            shelterResults = Array(sorted.prefix(20))
            shelterLoading = false
            if shelterResults.isEmpty {
                shelterMessage = zh
                    ? "附近没搜到避难所，请到空旷安全处，并看当地政府公布的避难场所。"
                    : "No shelters found nearby. Move to a safe open area and follow official local guidance."
            }
        }
    }

    private func navigateToShelter(
        _ item: MapSearchResult
    ) {
        let destination = CLLocationCoordinate2D(
            latitude: item.latitude,
            longitude: item.longitude
        )
        showShelter = false
        sheetLevel = 0
        sheetDragHeight = nil
        searchFocused = false
        searchActive = false
        selectedPlace = nil
        markedDetail = false
        markPin(destination)
        navManager.start(
            destination: destination,
            name: item.name,
            transport: 1,
            zh: zh
        )
        showNavigation =
            !navManager.navigating
            && !navManager.errorText.isEmpty
    }

    private var parkingPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Label(
                        zh ? "停车找车" : "Find my car",
                        systemImage: compatSymbol("parkingsign.circle.fill", "p.circle.fill")
                    )
                    .font(.title2.weight(.bold))
                    Spacer()
                    Button(zh ? "关闭" : "Close") {
                        showParking = false
                    }
                }
                if parkingLatitude != 0 || parkingLongitude != 0 {
                    Text(
                        zh ? "车停在这里" : "Your car is parked here"
                    )
                    .font(.headline)
                    Text(parkingDistanceText)
                        .foregroundColor(.gray)
                    if !parkingSavedText.isEmpty {
                        Text(parkingSavedText)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Text(parkingCoordinateText)
                        .font(.subheadline.weight(.semibold))
                } else {
                    Text(
                        zh
                            ? "还没有保存停车位置，停车后点下面保存。"
                            : "No parking spot saved yet."
                    )
                    .foregroundColor(.gray)
                }
                if let image = parkingPhoto {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipped()
                        .cornerRadius(18)
                }
                TextField(
                    zh ? "楼层，例如 B2" : "Floor, e.g. B2",
                    text: $parkingFloor
                )
                .textFieldStyle(.roundedBorder)
                TextField(
                    zh ? "备注，例如 A区 18号" : "Note, e.g. Zone A 18",
                    text: $parkingNote
                )
                .textFieldStyle(.roundedBorder)
                Button {
                    saveParkingSpot()
                } label: {
                    Label(
                        zh ? "保存当前停车位置" : "Save parking spot here",
                        systemImage: compatSymbol("parkingsign.circle.fill", "p.circle.fill")
                    )
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.blue)
                    )
                }
                Button {
                    openCamera($showParkingCamera)
                } label: {
                    Label(
                        zh ? "拍停车照片" : "Take parking photo",
                        systemImage: "camera.fill"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.blue.opacity(0.12))
                    )
                }
                if parkingLatitude != 0 || parkingLongitude != 0 {
                    Button {
                        navigateToParking()
                    } label: {
                        Label(
                            zh ? "步行导航找车" : "Walk to my car",
                            systemImage: "figure.walk"
                        )
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.green)
                        )
                    }
                    Button {
                        clearParkingSpot()
                    } label: {
                        Label(
                            zh ? "删除停车记录" : "Delete parking record",
                            systemImage: "trash"
                        )
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.red.opacity(0.12))
                        )
                    }
                }
            }
            .padding(20)
        }
        .fullScreenCover(isPresented: $showParkingCamera) {
            TrackCamera(
                done: { image in
                    saveParkingPhoto(image)
                },
                cancel: {
                    showParkingCamera = false
                }
            )
        }
        .onChange(of: parkingFloor) { value in
            UserDefaults.standard.set(
                value,
                forKey: "mapParkingFloor"
            )
        }
        .onChange(of: parkingNote) { value in
            UserDefaults.standard.set(
                value,
                forKey: "mapParkingNote"
            )
        }
    }

    private var parkingSavedText: String {
        guard parkingSavedAtValue > 0 else {
            return ""
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(
            identifier: zh ? "zh_CN" : "en_US"
        )
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        let time = formatter.string(
            from: Date(
                timeIntervalSince1970: parkingSavedAtValue
            )
        )
        let saved = zh
            ? "保存时间：\(time)"
            : "Saved: \(time)"
        if parkingName.isEmpty {
            return saved
        }
        return saved + " · " + parkingName
    }

    // 停车记录存的是原始 GPS，显示时和地图、指南针一样
    // 内地转 GCJ-02、港澳台和国外 WGS-84，标清北纬东经，
    // 不然只有一串数字，看不出车停在哪里。
    private var parkingCoordinateText: String {
        let rawCoordinate = CLLocationCoordinate2D(
            latitude: parkingLatitude,
            longitude: parkingLongitude
        )
        let coordinate = gcj02Coordinate(rawCoordinate)
        let latitude = String(
            format: "%.6f",
            abs(coordinate.latitude)
        )
        let longitude = String(
            format: "%.6f",
            abs(coordinate.longitude)
        )
        if zh {
            let latitudeName = coordinate.latitude >= 0
                ? "北纬"
                : "南纬"
            let longitudeName = coordinate.longitude >= 0
                ? "东经"
                : "西经"
            return "停车经纬度："
                + "\(latitudeName)\(latitude)° "
                + "\(longitudeName)\(longitude)°"
        }
        let latitudeName = coordinate.latitude >= 0
            ? "N"
            : "S"
        let longitudeName = coordinate.longitude >= 0
            ? "E"
            : "W"
        return "Parked coordinates: "
            + "\(latitudeName) \(latitude)° "
            + "\(longitudeName) \(longitude)°"
    }

    private func refreshParkingState() {
        let defaults = UserDefaults.standard
        parkingLatitude = defaults.double(
            forKey: "mapParkingLatitude"
        )
        parkingLongitude = defaults.double(
            forKey: "mapParkingLongitude"
        )
        parkingFloor = defaults.string(
            forKey: "mapParkingFloor"
        ) ?? ""
        parkingNote = defaults.string(
            forKey: "mapParkingNote"
        ) ?? ""
        parkingPhotoName = defaults.string(
            forKey: "mapParkingPhoto"
        ) ?? ""
        parkingSavedAtValue = defaults.double(
            forKey: "mapParkingSavedAt"
        )
        parkingName = defaults.string(
            forKey: "mapParkingName"
        ) ?? ""
    }

    private var parkingPhoto: UIImage? {
        guard !parkingPhotoName.isEmpty,
              let directory = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
              ).first else {
            return nil
        }
        return UIImage(
            contentsOfFile: directory
                .appendingPathComponent(parkingPhotoName)
                .path
        )
    }

    private var parkingDistanceText: String {
        guard let location = locationManager.location else {
            return zh ? "距离未知" : "Distance unknown"
        }
        let parked = CLLocation(
            latitude: parkingLatitude,
            longitude: parkingLongitude
        )
        let distance = location.distance(from: parked)
        if distance < 1000 {
            return zh
                ? "距离 \(Int(distance.rounded())) 米"
                : "\(Int(distance.rounded())) m away"
        }
        return String(
            format: zh ? "距离 %.1f 公里" : "%.1f km away",
            distance / 1000
        )
    }

    private func saveParkingSpot() {
        guard let location = locationManager.location else {
            showToast(
                zh
                    ? "还没拿到你的位置"
                    : "Location not available yet"
            )
            return
        }
        parkingLatitude = location.coordinate.latitude
        parkingLongitude = location.coordinate.longitude
        let defaults = UserDefaults.standard
        defaults.set(parkingLatitude, forKey: "mapParkingLatitude")
        defaults.set(parkingLongitude, forKey: "mapParkingLongitude")
        defaults.set(parkingFloor, forKey: "mapParkingFloor")
        defaults.set(parkingNote, forKey: "mapParkingNote")
        parkingSavedAtValue = Date().timeIntervalSince1970
        defaults.set(
            parkingSavedAtValue,
            forKey: "mapParkingSavedAt"
        )
        parkingName = ""
        defaults.removeObject(forKey: "mapParkingName")
        showToast(zh ? "停车位置已保存" : "Parking spot saved")
    }

    private func saveParkingPhoto(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8),
           let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
           ).first {
            let name = "parking-photo.jpg"
            try? data.write(
                to: directory.appendingPathComponent(name)
            )
            parkingPhotoName = name
            UserDefaults.standard.set(
                name,
                forKey: "mapParkingPhoto"
            )
        }
        showParkingCamera = false
        saveImageToAlbum(image)
        showToast(zh ? "停车照片已保存" : "Parking photo saved")
    }

    private func navigateToParking() {
        guard parkingLatitude != 0 || parkingLongitude != 0 else {
            return
        }
        let raw = CLLocationCoordinate2D(
            latitude: parkingLatitude,
            longitude: parkingLongitude
        )
        let destination = gcj02Coordinate(raw)
        showParking = false
        sheetLevel = 0
        sheetDragHeight = nil
        searchFocused = false
        searchActive = false
        selectedPlace = nil
        markedDetail = false
        markPin(destination)
        navManager.start(
            destination: destination,
            name: zh ? "停车位置" : "Parked car",
            transport: 1,
            zh: zh
        )
        showNavigation =
            !navManager.navigating
            && !navManager.errorText.isEmpty
    }

    private func clearParkingSpot() {
        parkingLatitude = 0
        parkingLongitude = 0
        parkingFloor = ""
        parkingNote = ""
        if !parkingPhotoName.isEmpty,
           let directory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
           ).first {
            try? FileManager.default.removeItem(
                at: directory.appendingPathComponent(
                    parkingPhotoName
                )
            )
        }
        parkingPhotoName = ""
        parkingSavedAtValue = 0
        parkingName = ""
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "mapParkingSavedAt")
        defaults.removeObject(forKey: "mapParkingName")
        defaults.removeObject(forKey: "mapParkingLatitude")
        defaults.removeObject(forKey: "mapParkingLongitude")
        defaults.removeObject(forKey: "mapParkingFloor")
        defaults.removeObject(forKey: "mapParkingNote")
        defaults.removeObject(forKey: "mapParkingPhoto")
        showToast(zh ? "停车记录已删除" : "Parking record deleted")
    }

    private func openCamera(_ presenting: Binding<Bool>) {
        // 先查相机权限再打开：没权限时系统相机是黑屏/打不开，
        // 以前直接打开，用户只看到拍照不了，也不知道原因。
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            presenting.wrappedValue = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        presenting.wrappedValue = true
                    } else {
                        showToast(
                            zh
                                ? "相机权限没开，去设置里打开"
                                : "Camera permission is off"
                        )
                    }
                }
            }
        default:
            showToast(
                zh
                    ? "相机权限没开，去设置里打开"
                    : "Camera permission is off"
            )
        }
    }

    private func saveImageToAlbum(_ image: UIImage) {
        // 以前照片只写进软件自己的文件夹，从没存进相册，
        // 也没有相册权限说明，所以相册里找不到。
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    showToast(
                        zh
                            ? "相册权限没开，照片没存进相册"
                            : "Photo permission is off"
                    )
                }
                return
            }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, _ in
                DispatchQueue.main.async {
                    showToast(
                        success
                            ? (zh ? "照片已保存到相册" : "Photo saved to album")
                            : (zh ? "照片保存相册失败" : "Could not save to album")
                    )
                }
            }
        }
    }

    private func saveTrackPhoto(_ image: UIImage) {
        // 还没有轨迹点时也要计数：以前只在有 endPoint 时才 append，
        // 原地刚开始记录就拍照，照片存了但张数还是 0。
        let photoPoint = trackRecorder.endPoint ?? [
            0,
            0,
            Date().timeIntervalSince1970,
            0,
            trackRecorder.pressureHpa
        ]
        trackRecorder.photoPoints.append(photoPoint)
        if let data = image.jpegData(compressionQuality: 0.8),
           let directory = FileManager.default.urls(
               for: .documentDirectory,
               in: .userDomainMask
           ).first {
            let name = "track-photo-\(Int(Date().timeIntervalSince1970)).jpg"
            try? data.write(
                to: directory.appendingPathComponent(name)
            )
        }
        showTrackCamera = false
        saveImageToAlbum(image)
        showToast(
            zh
                ? "已拍照打点，共 \(trackRecorder.photoPoints.count) 张"
                : "Photo added, \(trackRecorder.photoPoints.count) total"
        )
    }

    @ViewBuilder func mapModeThumbnail(_ mode: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18).fill(mode == 3 ? Color(red: 0.23, green: 0.34, blue: 0.19) : Color(red: 0.93, green: 0.91, blue: 0.84))
            if mode == 0 {
                Circle().fill(Color(red: 0.62, green: 0.86, blue: 0.55)).frame(width: 58, height: 58).offset(x: 24, y: -22)
                Path { path in path.move(to: CGPoint(x: 8, y: 74)); path.addLine(to: CGPoint(x: 58, y: 0)) }.stroke(Color(red: 0.42, green: 0.44, blue: 0.46), style: StrokeStyle(lineWidth: 15, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 8, y: 74)); path.addLine(to: CGPoint(x: 58, y: 0)) }.stroke(Color.white, style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                RoundedRectangle(cornerRadius: 4).fill(Color.white).frame(width: 18, height: 12).offset(x: -22, y: -18)
                RoundedRectangle(cornerRadius: 4).fill(Color.white).frame(width: 15, height: 11).offset(x: 18, y: 22)
                Circle().fill(Color.orange).frame(width: 7, height: 7).offset(x: -25, y: 18)
                Circle().fill(Color.red).frame(width: 7, height: 7).offset(x: 25, y: -2)
            } else if mode == 1 {
                Path { path in path.move(to: CGPoint(x: 12, y: 0)); path.addCurve(to: CGPoint(x: 62, y: 74), control1: CGPoint(x: 24, y: 28), control2: CGPoint(x: 42, y: 42)) }.stroke(Color.red, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 4, y: 0)); path.addCurve(to: CGPoint(x: 48, y: 74), control1: CGPoint(x: 14, y: 28), control2: CGPoint(x: 30, y: 42)) }.stroke(Color.yellow, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                RoundedRectangle(cornerRadius: 4).fill(Color.white).frame(width: 18, height: 12).offset(x: 22, y: -20)
                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 25)).foregroundColor(.yellow).shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 1)
            } else if mode == 2 {
                Path { path in path.move(to: CGPoint(x: 0, y: 52)); path.addLine(to: CGPoint(x: 74, y: 18)) }.stroke(Color.red, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 0, y: 59)); path.addLine(to: CGPoint(x: 74, y: 25)) }.stroke(Color.yellow, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 0, y: 66)); path.addLine(to: CGPoint(x: 74, y: 32)) }.stroke(Color.blue, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 4, y: 74)); path.addCurve(to: CGPoint(x: 70, y: 34), control1: CGPoint(x: 30, y: 48), control2: CGPoint(x: 48, y: 62)) }.stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 52, y: 0)); path.addLine(to: CGPoint(x: 66, y: 74)) }.stroke(Color.orange, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            } else {
                Path { path in path.move(to: CGPoint(x: 14, y: 0)); path.addLine(to: CGPoint(x: 58, y: 74)) }.stroke(Color(red: 0.48, green: 0.49, blue: 0.47), style: StrokeStyle(lineWidth: 19, lineCap: .round))
                Path { path in path.move(to: CGPoint(x: 14, y: 0)); path.addLine(to: CGPoint(x: 58, y: 74)) }.stroke(Color.white, style: StrokeStyle(lineWidth: 2, dash: [6, 6]))
                Circle().fill(Color(red: 0.12, green: 0.30, blue: 0.13)).frame(width: 30, height: 30).offset(x: -24, y: -20)
                Circle().fill(Color(red: 0.16, green: 0.38, blue: 0.16)).frame(width: 36, height: 36).offset(x: 25, y: 24)
                RoundedRectangle(cornerRadius: 3).fill(Color(red: 0.78, green: 0.72, blue: 0.62)).frame(width: 24, height: 15).rotationEffect(.degrees(28)).offset(x: 20, y: -22)
                RoundedRectangle(cornerRadius: 3).fill(Color(red: 0.85, green: 0.82, blue: 0.74)).frame(width: 20, height: 13).rotationEffect(.degrees(28)).offset(x: -20, y: 24)
            }
        }
        .frame(width: 72, height: 72)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    func startDictation(target: Int) {
        dictationTarget = target
        if target == 0 { searchFocused = false; searchActive = true; sheetLevel = 2 } else { addFocused = false }
        dictation.start(zh: zh, onText: { text in
            if target == 0 { query = text } else { addQuery = text }
        }, onFinish: {
            if target == 0 { searchFocused = false; searchActive = false; sheetLevel = 1; search() }
        })
    }
    func savedPlaceName(_ value: String) -> String { value.split(separator: "|").last.map(String.init) ?? value }
    func tapSavedPlace(isHome: Bool) {
        let value = isHome ? homePlace : workPlace
        let parts = value.split(separator: "|")
        if parts.count >= 2, let lat = Double(parts[0]), let lon = Double(parts[1]) {
            let c = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            sheetLevel = 0; sheetDragHeight = nil; searchFocused = false; searchActive = false; selectedPlace = nil; markedDetail = false; markPin(c); moveID += 1; region = MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)); return
        }
        openAddPlace(mode: isHome ? 1 : 2)
    }
    func openAddPlace(mode: Int) {
        addMode = mode; showAddPlace = true; addQuery = ""; addResults = []
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { addFocused = true }
    }
    func refreshSavedDriveTimes() {
        for isHome in [true, false] {
            let value = isHome ? homePlace : workPlace
            let parts = value.split(separator: "|")
            guard parts.count >= 2, let lat = Double(parts[0]), let lon = Double(parts[1]), let loc = locationManager.location else { continue }
            let req = MKDirections.Request(); req.source = MKMapItem(placemark: MKPlacemark(coordinate: loc.coordinate)); req.destination = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon))); req.transportType = .automobile
            MKDirections(request: req).calculateETA { resp, _ in
                guard let resp = resp else { return }
                let mins = Int((resp.expectedTravelTime / 60).rounded())
                let text = zh ? (mins >= 60 ? "\(mins / 60) 小时\(mins % 60) 分钟" : "\(mins) 分钟") : (mins >= 60 ? "\(mins / 60)h \(mins % 60)m" : "\(mins) min")
                DispatchQueue.main.async { if isHome { homeDriveText = text } else { workDriveText = text } }
            }
        }
    }
    func markMyLocation() {
        guard let loc = locationManager.location else { message = zh ? "还没拿到你的位置" : "Location not available yet"; sheetLevel = 1; return }
        sheetLevel = 1; markPin(loc.coordinate); locateMe()
    }
    func loadTripRecords() {
        let saved = UserDefaults.standard.stringArray(
            forKey: "mapTripRecords"
        ) ?? []
        // 清掉旧版本停止轨迹时误写入导航记录的轨迹条目，只留导航记录。
        let cleaned = saved.filter {
            !$0.hasPrefix("起点：轨迹|终点：轨迹|")
        }
        if cleaned.count != saved.count {
            UserDefaults.standard.set(cleaned, forKey: "mapTripRecords")
        }
        tripRecords = cleaned
    }
    func tripRecordParts(_ record: String) -> [String] { record.split(separator: "|", maxSplits: 8).map(String.init) }
    func tripRecordStart(_ record: String) -> String {
        let parts = tripRecordParts(record)
        if parts.count >= 7 && !parts[4].isEmpty {
            return parts[4]
        }
        // 轨迹停止写入的记录格式是“起点：轨迹|终点：轨迹|…”，去掉前缀只留名字。
        if let first = parts.first, first.hasPrefix("起点：") {
            return String(first.dropFirst(3))
        }
        return zh ? "出发地" : "Start"
    }
    func tripRecordMaxSpeed(_ record: String) -> Int { let parts = tripRecordParts(record); return parts.count >= 7 ? (Int(parts[5]) ?? 0) : 0 }
    func tripRecordPointsText(_ record: String) -> String {
        let parts = tripRecordParts(record)
        // 导航保存的记录共 7 段，轨迹点在第 7 段（下标 6）。
        // 原来写 parts[8]，点记录查看路线时会越界闪退。
        if parts.count >= 7 {
            return parts[6]
        }
        return ""
    }
    func tripDurationText(_ seconds: Int) -> String { String(format: "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60) }
    @ViewBuilder func tripRow(_ pair: (offset: Int, element: String)) -> some View {
        let parts = tripRecordParts(pair.element)
        // distKm 是巡航里程（实际开过）；plannedKm 是导航里程（规划全长，旧记录没有）。
        let distKm = (Double(parts.count > 2 ? parts[2] : "0") ?? 0) / 1000
        let plannedKm = (Double(parts.count > 7 ? parts[7] : "0") ?? 0) / 1000
        let dur = Int(parts.count > 3 ? parts[3] : "0") ?? 0
        let avgSpeed = dur > 0 ? Int((distKm / (Double(dur) / 3600)).rounded()) : 0
        let fuelCost = distKm / 100 * 6 * 7.5
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 0) {
                    Circle().fill(Color.green).frame(width: 13, height: 13)
                    Rectangle().fill(Color.blue).frame(width: 2, height: 26)
                    Circle().fill(Color.red).frame(width: 13, height: 13)
                }.padding(.top, 4)
                VStack(alignment: .leading, spacing: 12) {
                    Text((zh ? "起点：" : "Start: ") + tripRecordStart(pair.element))
                        .font(.title3)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text((zh ? "终点：" : "End: ") + tripRecordTitle(pair.element))
                        .font(.title3)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
                Button { tripRecords.remove(at: pair.offset); UserDefaults.standard.set(tripRecords, forKey: "mapTripRecords") } label: { Image(systemName: "trash").foregroundColor(.white.opacity(0.7)).frame(width: 36, height: 36) }
            }
            HStack(alignment: .top, spacing: 6) {
                tripStat(plannedKm > 0 ? String(format: "%.1f", plannedKm) : "—", plannedKm > 0 ? "km" : "", zh ? "导航里程" : "Route km")
                tripStat(String(format: "%.1f", distKm), "km", zh ? "巡航里程" : "Driven km")
                tripStat(tripDurationText(dur), "", zh ? "驾驶时长" : "Duration")
            }
            HStack(alignment: .top, spacing: 6) {
                tripStat("\(avgSpeed)", "km/h", zh ? "平均速度" : "Avg speed")
                tripStat("\(tripRecordMaxSpeed(pair.element))", "km/h", zh ? "最快速度" : "Max speed")
                tripStat(String(format: "%.2f", fuelCost), zh ? "元" : "CNY", zh ? "预估油费" : "Fuel est.")
            }
            Text(tripRecordSubtitle(pair.element)).font(.caption).foregroundColor(.white.opacity(0.55))
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [Color(red: 0.12, green: 0.12, blue: 0.14), Color(red: 0.27, green: 0.27, blue: 0.31)], startPoint: .topLeading, endPoint: .bottomTrailing)))
        .contentShape(Rectangle())
        .onTapGesture { viewTripRecord(pair.element) }
    }
    func tripStat(_ value: String, _ unit: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value).font(.system(size: 19, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                if !unit.isEmpty { Text(unit).font(.caption).foregroundColor(.white.opacity(0.6)) }
            }
            Text(label).font(.caption).foregroundColor(.white.opacity(0.6)).lineLimit(1).minimumScaleFactor(0.8)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    func tripRecordTitle(_ record: String) -> String {
        let parts = tripRecordParts(record)
        guard parts.count > 1 && !parts[1].isEmpty else {
            return zh ? "导航轨迹" : "Navigation"
        }
        // 轨迹记录的终点段带“终点：”前缀，去掉避免和行首标签重复。
        if parts[1].hasPrefix("终点：") {
            return String(parts[1].dropFirst(3))
        }
        return parts[1]
    }
    func tripRecordSubtitle(_ record: String) -> String {
        let parts = tripRecordParts(record)
        guard parts.count >= 4, let ts = Double(parts[0]), let dist = Double(parts[2]), let dur = Int(parts[3]) else { return "" }
        let f = DateFormatter(); f.locale = Locale(identifier: zh ? "zh_CN" : "en_US"); f.dateFormat = zh ? "M月d日 HH:mm" : "MMM d HH:mm"
        _ = dist; _ = dur
        return f.string(from: Date(timeIntervalSince1970: ts))
    }
    func viewTripRecord(_ record: String) {
        let coords = tripRecordPointsText(record).split(separator: ";").compactMap { pair -> CLLocationCoordinate2D? in
            let xy = pair.split(separator: ",")
            guard xy.count == 2, let lat = Double(xy[0]), let lon = Double(xy[1]) else { return nil }
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        guard let first = coords.first else { return }
        tripPreview = coords
        var minLat = first.latitude, maxLat = first.latitude, minLon = first.longitude, maxLon = first.longitude
        for c in coords { minLat = min(minLat, c.latitude); maxLat = max(maxLat, c.latitude); minLon = min(minLon, c.longitude); maxLon = max(maxLon, c.longitude) }
        region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2), span: MKCoordinateSpan(latitudeDelta: max(0.004, (maxLat - minLat) * 1.5), longitudeDelta: max(0.004, (maxLon - minLon) * 1.5)))
        moveID += 1
        sheetLevel = 0
        showToast(tripRecordSubtitle(record))
    }
    private func placeMetricRow(_ item: MapSearchResult) -> some View {
        let distanceTitle: String = zh ? "距离" : "Distance"
        let latitudeTitle: String = zh ? "纬度" : "Latitude"
        let longitudeTitle: String = zh ? "经度" : "Longitude"
        let distanceValue: String = placeDistanceText(encodePlace(item))
        let latitudeValue: String = String(format: "%.4f", item.latitude)
        let longitudeValue: String = String(format: "%.4f", item.longitude)
        return HStack(spacing: 10) {
            placeMetricCard(title: distanceTitle, value: distanceValue)
            placeMetricCard(title: latitudeTitle, value: latitudeValue)
            placeMetricCard(title: longitudeTitle, value: longitudeValue)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 24).fill(detailCardColor))
    }
    @ViewBuilder
    private func placeNoteSection(_ item: MapSearchResult) -> some View {
        if !markedDetail || markedNamed {
            VStack(alignment: .leading, spacing: 6) {
                Text(zh ? "添加备注" : "Add a note").font(.headline).foregroundColor(detailTextColor)
                TextField(zh ? "只有你可以看到此处所写内容。" : "Only you can see what you write here.", text: $placeNote).foregroundColor(detailTextColor)
                    .onChange(of: placeNote) { _ in savePlaceNote(item) }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 24).fill(detailCardColor))
        }
    }
    @ViewBuilder
    private func placeGuidesSection(_ item: MapSearchResult) -> some View {
        let guides: [String] = guidesContaining(item)
        if !guides.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(zh ? "在你的指南中" : "In your guides").font(.headline).foregroundColor(detailTextColor)
                ForEach(guides, id: \.self) { key in guideContainingRow(key) }
            }
        }
    }
    private func placeDetailsSection(_ item: MapSearchResult) -> some View {
        let locationValue: String = item.subtitle.isEmpty ? item.name : item.subtitle
        let coordinateValue: String = String(format: "%.6f, %.6f", item.latitude, item.longitude)
        return VStack(alignment: .leading, spacing: 10) {
            Text(zh ? "详细信息" : "Details").font(.headline).foregroundColor(detailTextColor)
            HStack {
                Text(zh ? "位置" : "Location").foregroundColor(.gray)
                Spacer()
                Text(locationValue).foregroundColor(detailTextColor).lineLimit(2).multilineTextAlignment(.trailing)
            }
            HStack {
                Text(zh ? "坐标" : "Coordinates").foregroundColor(.gray)
                Spacer()
                Text(coordinateValue).foregroundColor(detailTextColor)
            }
            moreFromRow
            reportPlaceButton(item)
            pinPlaceButton(item)
            if markedDetail { removeMarkedPlaceButton }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 24).fill(detailCardColor))
    }
    private func sharePlaceButton(_ item: MapSearchResult) -> some View {
        Button {
            message = item.name + "\n" + item.subtitle + "\n" + String(format: "%.6f, %.6f", item.latitude, item.longitude)
            showShare = true
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.headline).foregroundColor(detailTextColor)
                .frame(width: 48, height: 48)
                .glassCircleBackground()
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
        }
    }
    private var drivePlaceButton: some View {
        let title: String = placeDriveText.isEmpty ? (zh ? "驾车" : "Drive") : placeDriveText
        return Button {
            navTransport = 0
            showNavigation = true
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "car.fill").font(.headline)
                Text(title).font(.system(size: 20, weight: .bold)).lineLimit(1)
            }
            .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 26).fill(Color.blue))
        }
    }
    private var walkPlaceButton: some View {
        let title: String = placeWalkText.isEmpty ? (zh ? "步行" : "Walk") : placeWalkText
        return Button {
            navTransport = 1
            showNavigation = true
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "figure.walk").font(.headline)
                Text(title).font(.system(size: 20, weight: .bold)).lineLimit(1)
            }
            .foregroundColor(.blue).frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 26).fill(Color.blue.opacity(0.12)))
        }
    }
    private func pinPlaceButton(_ item: MapSearchResult) -> some View {
        let pinned: Bool = isPinned(item)
        let title: String = pinned ? (zh ? "取消置顶" : "Unpin") : (zh ? "置顶" : "Pin")
        let symbol: String = pinned ? "标记.slash.fill" : "标记.fill"
        let tint: Color = pinned ? .red : .blue
        let background: Color = pinned ? Color.orange.opacity(0.12) : Color.blue.opacity(0.12)
        return Button {
            if pinned {
                removePinnedPlace(item)
                showToast(zh ? "已取消置顶" : "Unpinned")
            } else {
                addPinnedPlace(item)
                showToast(zh ? "已置顶" : "Pinned")
            }
        } label: {
            HStack {
                Image(systemName: symbol).foregroundColor(tint)
                Spacer()
                Text(title).foregroundColor(tint)
                Spacer()
            }
            .font(.headline).frame(maxWidth: .infinity)
            .padding(.vertical, 13).padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 22).fill(background))
        }
    }
    private var removeMarkedPlaceButton: some View {
        Button {
            clearPin()
            selectedPlace = nil
            markedDetail = false
            sheetLevel = 0
            showToast(zh ? "已移除标记" : "Pin removed")
        } label: {
            HStack {
                Image(systemName: "trash.fill").foregroundColor(.red)
                Spacer()
                Text(zh ? "移除" : "Remove").foregroundColor(.red)
                Spacer()
            }
            .font(.headline).frame(maxWidth: .infinity)
            .padding(.vertical, 13).padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 22).fill(Color.red.opacity(0.10)))
        }
    }
    private func detailBottomBar(_ item: MapSearchResult) -> some View {
        let plus: Bool = markedDetail && !markedNamed
        let starred: Bool = commonGuide.contains(encodePlace(item))
        return DetailBottomBar(zh: zh, plus: plus, starred: starred, add: {
            if markedDetail && !markedNamed {
                nameText = item.name
                nameAction = 0
                showNameDialog = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { nameFocused = true }
            } else {
                openAddToPlace(0)
            }
        }, star: {
            if markedDetail && !markedNamed && !commonGuide.contains(encodePlace(item)) {
                nameText = item.name
                nameAction = 1
                showNameDialog = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { nameFocused = true }
            } else {
                toggleCommonGuide(item)
            }
        }, more: {
            showPlaceMore = true
        })
        .actionSheet(isPresented: $showPlaceMore) {
            ActionSheet(
                title: Text(item.name),
                buttons: [
                    .default(Text(zh ? "驾车" : "Drive")) { navTransport = 0; showNavigation = true },
                    .default(Text(zh ? "添加到指南" : "Add to guide")) { openAddToPlace(0) },
                    .default(Text(zh ? "常用" : "Favorites")) { toggleCommonGuide(item) },
                    .default(Text(zh ? "置顶" : "Pin")) { isPinned(item) ? removePinnedPlace(item) : addPinnedPlace(item) },
                    .default(Text(zh ? "共享" : "Share")) { message = item.name + "\n" + item.subtitle; showShare = true },
                    .default(Text(zh ? "报告问题" : "Report")) { message = item.name + "\n" + item.subtitle; showShare = true },
                    .destructive(Text(zh ? "从地点删除" : "Remove")) {
                        searchHistory.removeAll { $0 == item.name }
                        UserDefaults.standard.set(searchHistory, forKey: "mapSearchHistory")
                        selectedPlace = nil
                    },
                    .cancel(Text(zh ? "取消" : "Cancel"))
                ]
            )
        }
    }
    private func reportPlaceButton(_ item: MapSearchResult) -> some View {
        let title: String = markedDetail ? (zh ? "报告信息缺失" : "Report missing info") : (zh ? "报告问题" : "Report an issue")
        return Button {
            message = item.name + "\n" + item.subtitle
            showShare = true
        } label: {
            HStack {
                Image(systemName: "exclamationmark.bubble.fill").foregroundColor(.blue)
                Spacer()
                Text(title).foregroundColor(.blue)
                Spacer()
            }
            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 13).padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 22).fill(Color.blue.opacity(0.12)))
        }
    }
    private var moreFromRow: some View {
        HStack(spacing: 0) {
            Text(zh ? "更多请见" : "More from ").font(.subheadline).foregroundColor(.gray)
            Text(zh ? "高德地图" : "AutoNavi").font(.subheadline).foregroundColor(.blue)
        }
    }

    private func toggleAddSelection(_ selection: Int) {
        if addToSelections.contains(selection) {
            addToSelections.remove(selection)
        } else {
            addToSelections.insert(selection)
        }
    }
    private func addSelectionCheck(_ selection: Int) -> some View {
        let selected: Bool = addToSelections.contains(selection)
        let symbol: String = selected ? "checkmark.circle.fill" : "circle"
        let tint: Color = selected ? .blue : .gray
        return Image(systemName: symbol)
            .font(.title3)
            .foregroundColor(tint)
    }
    private func addPlaceGuideIcon(
        symbol: String,
        size: CGFloat,
        tint: Color,
        backgroundColor: Color
    ) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size))
            .foregroundColor(tint)
            .frame(width: 52, height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(backgroundColor)
            )
    }
    private func addPlaceGuideRow(
        selection: Int,
        title: String,
        count: Int,
        symbol: String,
        iconSize: CGFloat,
        tint: Color,
        backgroundColor: Color
    ) -> some View {
        let countText: String = zh ? "\(count) 个地点" : "\(count) places"
        return Button {
            toggleAddSelection(selection)
        } label: {
            HStack(spacing: 14) {
                addPlaceGuideIcon(
                    symbol: symbol,
                    size: iconSize,
                    tint: tint,
                    backgroundColor: backgroundColor
                )
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.black)
                    Text(countText)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Spacer()
                addSelectionCheck(selection)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(UIColor.secondarySystemBackground).opacity(0.94))
            )
        }
    }
    private var addPlacePlacesRow: some View {
        let title: String = zh ? "地点" : "Places"
        return Button {
            toggleAddSelection(0)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(.purple)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                addSelectionCheck(0)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(UIColor.secondarySystemBackground).opacity(0.94))
            )
        }
    }
    private var addPlaceMyPlacesRow: some View {
        let title: String = zh ? "我的地点" : "My places"
        return addPlaceGuideRow(
            selection: 1,
            title: title,
            count: myGuide.count,
            symbol: "book.closed.fill",
            iconSize: 34,
            tint: .gray,
            backgroundColor: Color.gray.opacity(0.12)
        )
    }
    private var addPlaceFavoritesRow: some View {
        let title: String = zh ? "常用" : "Favorites"
        return addPlaceGuideRow(
            selection: 2,
            title: title,
            count: commonGuide.count,
            symbol: "star.fill",
            iconSize: 36,
            tint: .orange,
            backgroundColor: Color.yellow.opacity(0.20)
        )
    }
    private func addPlaceCustomGuideRow(_ index: Int) -> some View {
        let selection: Int = 10 + index
        let title: String = customGuideName(index)
        let count: Int = customGuidePlaces(index).count
        return addPlaceGuideRow(
            selection: selection,
            title: title,
            count: count,
            symbol: "book.closed.fill",
            iconSize: 34,
            tint: .gray,
            backgroundColor: Color.gray.opacity(0.12)
        )
    }
    private var addPlaceCloseButton: some View {
        Button {
            showAddToPlace = false
        } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundColor(.black)
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color.white))
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
        }
    }
    private func confirmAddToPlace(_ item: MapSearchResult) {
        if markedDetail && !markedNamed {
            nameText = item.name
            nameAction = 2
            showNameDialog = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                nameFocused = true
            }
        } else {
            applyAddSelections(item)
            showAddToPlace = false
        }
    }
    private func addPlaceConfirmButton(_ item: MapSearchResult) -> some View {
        Button {
            confirmAddToPlace(item)
        } label: {
            Image(systemName: "checkmark")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color.blue))
        }
    }
    private func addPlaceHeader(_ item: MapSearchResult) -> some View {
        let title: String = zh ? "添加到地点" : "Add to Places"
        return ZStack {
            VStack(spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.black)
                Text(item.name)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            HStack {
                addPlaceCloseButton
                Spacer()
                addPlaceConfirmButton(item)
            }
        }
    }
    private var addPlaceGuideList: some View {
        let guidesTitle: String = zh ? "指南" : "Guides"
        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                addPlacePlacesRow
                Text(guidesTitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                addPlaceMyPlacesRow
                addPlaceFavoritesRow
                ForEach(customGuides.indices, id: \.self) { index in
                    addPlaceCustomGuideRow(index)
                }
            }
        }
    }
    private var addPlaceNewGuideButton: some View {
        Button {
            newGuideName = ""
            showNewGuide = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                newGuideFocused = true
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .frame(width: 56, height: 56)
                .materialBackground(in: Circle())
                .materialBackground(in: Circle())
                .shadow(color: Color.black.opacity(0.16), radius: 14, x: 0, y: 5)
        }
        .padding(.trailing, mapLandscape ? 0 : 26)
        .padding(.bottom, 30)
        .frame(maxWidth: mapLandscape ? 410 : .infinity, alignment: .bottomTrailing)
        .padding(.horizontal, 8)
    }
    private func addToPlacePanel(_ item: MapSearchResult) -> some View {
        ZStack(alignment: .bottomTrailing) {
            Color.black.opacity(0.16)
                .ignoresSafeArea()
                .onTapGesture { showAddToPlace = false }
            VStack(alignment: .leading, spacing: 16) {
                addPlaceHeader(item)
                addPlaceGuideList
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 36)
                    .fill(Color(red: 0.96, green: 0.97, blue: 0.98).opacity(0.98))
            )
            .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
            .frame(maxWidth: mapLandscape ? 410 : .infinity, maxHeight: .infinity, alignment: .bottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: mapLandscape ? .leading : .bottom)
            .padding(.horizontal, 8)
            .padding(.top, mapLandscape ? 8 : 0)
            .padding(.bottom, 8)
            addPlaceNewGuideButton
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var guideDetailCollapsed: Bool {
        if mapLandscape {
            return (guideDragWidth ?? guideSheetWidth) < 150
        }
        return (guideDragHeight ?? guideSheetHeight) < 150
    }
    private func shareCurrentGuide() {
        let title: String = guideDisplayName(guideDetailKey)
        let names: String = guidePlaces(guideDetailKey)
            .map { savedPlaceName($0) }
            .joined(separator: "\n")
        message = title + "\n" + names
        showShare = true
    }
    private func guideCircleButton(
        symbol: String,
        size: CGFloat,
        shadow: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundColor(detailTextColor)
                .frame(width: size, height: size)
                .glassCircleBackground()
                .shadow(
                    color: shadow ? Color.black.opacity(0.10) : Color.clear,
                    radius: shadow ? 8 : 0,
                    x: 0,
                    y: shadow ? 3 : 0
                )
        }
    }
    private var guideDetailCountText: String {
        let count: Int = guidePlaces(guideDetailKey).count
        return zh ? "\(count) 个地点" : "\(count) places"
    }
    private var guideDetailCollapsedHeader: some View {
        HStack(spacing: 12) {
            guideCircleButton(symbol: "square.and.arrow.up", size: 44, shadow: false) {
                shareCurrentGuide()
            }
            Spacer()
            VStack(spacing: 1) {
                Text(guideDisplayName(guideDetailKey))
                    .font(.headline)
                    .foregroundColor(detailTextColor)
                Text(guideDetailCountText)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            guideCircleButton(symbol: "xmark", size: 44, shadow: false) {
                showGuideDetail = false
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
    private var guideDetailLargeIcon: some View {
        let isCommon: Bool = guideDetailKey == "common"
        let symbol: String = isCommon ? "star.fill" : "book.closed.fill"
        let tint: Color = isCommon ? .orange : .gray
        let backgroundColor: Color = isCommon
            ? Color.yellow.opacity(0.22)
            : Color.gray.opacity(0.12)
        return Image(systemName: symbol)
            .font(.system(size: 64))
            .foregroundColor(tint)
            .frame(width: 104, height: 104)
            .background(
                RoundedRectangle(cornerRadius: 26)
                    .fill(backgroundColor)
            )
    }
    private var guideDetailHeader: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 8) {
                guideDetailLargeIcon
                Text(guideDisplayName(guideDetailKey))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(detailTextColor)
                Text(guideDetailCountText)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            HStack {
                guideCircleButton(symbol: "square.and.arrow.up", size: 48, shadow: true) {
                    shareCurrentGuide()
                }
                Spacer()
                guideCircleButton(symbol: "xmark", size: 48, shadow: true) {
                    showGuideDetail = false
                }
            }
            .offset(y: -12)
        }
    }
    private var guideDetailSortedPlaces: [String] {
        let places: [String] = guidePlaces(guideDetailKey)
        if guideSortByName {
            return places.sorted { savedPlaceName($0) < savedPlaceName($1) }
        }
        return places
    }
    private func guideDetailPlaceRow(_ saved: String) -> some View {
        let name: String = savedPlaceName(saved)
        let distance: String = placeDistanceText(saved)
        return HStack(spacing: 12) {
            Button {
                if let item = decodePlace(saved) {
                    showGuideDetail = false
                    openPlace(item)
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name)
                            .font(.headline)
                            .foregroundColor(.black)
                            .lineLimit(1)
                        Text(distance)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
            }
            Button {
                let remaining: [String] = guidePlaces(guideDetailKey)
                    .filter { $0 != saved }
                setGuidePlaces(guideDetailKey, remaining)
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
                    .frame(width: 40, height: 40)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(detailCardColor)
        )
    }
    private var guideDetailBody: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                guideDetailHeader
                if guidePlaces(guideDetailKey).isEmpty {
                    Text(zh ? "轻点“+”按钮将地点添加到此指南。" : "Tap + to add places to this guide.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.top, 30)
                } else {
                    ForEach(guideDetailSortedPlaces, id: \.self) { saved in
                        guideDetailPlaceRow(saved)
                    }
                }
                Spacer().frame(height: 74)
            }
            .padding(.horizontal, 18)
            .padding(.top, 24)
            .padding(.bottom, 18)
        }
    }
    private func openGuideAdd() {
        guideAddQuery = ""
        guideAddResults = []
        showGuideAdd = true
    }
    private var guideDetailEmptyAddButton: some View {
        HStack {
            Spacer()
            Button {
                openGuideAdd()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 56, height: 56)
                    .materialBackground(in: Circle())
                    .materialBackground(in: Circle())
                    .shadow(color: Color.black.opacity(0.16), radius: 14, x: 0, y: 5)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }
    private func toggleGuideSort() {
        guideSortByName.toggle()
        let title: String
        if guideSortByName {
            title = zh ? "按名称排序" : "Sorted by name"
        } else {
            title = zh ? "按添加顺序" : "Sorted by added"
        }
        showToast(title)
    }
    private func renameCurrentGuide() {
        if guideDetailKey.hasPrefix("custom:") {
            nameText = guideDisplayName(guideDetailKey)
            nameAction = 3
            showNameDialog = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                nameFocused = true
            }
        } else {
            showToast(zh ? "这个指南不能改名" : "This guide cannot be renamed")
        }
    }
    private func guideDetailToolButton(
        symbol: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundColor(detailTextColor)
                .frame(width: 36, height: 36)
        }
    }
    private var guideDetailBottomBar: some View {
        HStack(spacing: 18) {
            guideDetailToolButton(symbol: "plus.square") {
                openGuideAdd()
            }
            guideDetailToolButton(symbol: "arrow.up.arrow.down") {
                toggleGuideSort()
            }
            guideDetailToolButton(symbol: "pencil") {
                renameCurrentGuide()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 2)
        .glassCapsuleBackground()
        .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 5)
        .padding(.bottom, 14)
    }

    private var guideAddTitle: String {
        zh ? "保存到我的指南" : "Save to guide"
    }

    private var guideAddSearchTitle: String {
        zh ? "搜索地点" : "Search places"
    }

    private func guideAddCircleButton(
        symbol: String,
        foreground: Color,
        background: Color,
        shadow: Bool
    ) -> some View {
        Button {
            showGuideAdd = false
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(foreground)
                .frame(width: 52, height: 52)
                .background(Circle().fill(background))
                .shadow(
                    color: shadow ? Color.black.opacity(0.10) : Color.clear,
                    radius: shadow ? 8 : 0,
                    x: 0,
                    y: shadow ? 3 : 0
                )
        }
    }

    private var guideAddHeader: some View {
        ZStack {
            Text(guideAddTitle)
                .font(.headline)
                .foregroundColor(.black)
            HStack {
                guideAddCircleButton(
                    symbol: "xmark",
                    foreground: .black,
                    background: .white,
                    shadow: true
                )
                Spacer()
                guideAddCircleButton(
                    symbol: "checkmark",
                    foreground: .white,
                    background: .blue,
                    shadow: false
                )
            }
        }
    }

    private var guideAddSearchField: some View {
        HStack(spacing: 10) {
            SearchIcon()
            TextField(
                guideAddSearchTitle,
                text: $guideAddQuery,
                onCommit: { guideSearch() }
            )
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .onChange(of: guideAddQuery) { _ in
                guideSearch()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(Capsule().fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
    }

    private func guideAddHistoryRow(_ name: String) -> some View {
        Button {
            guideAddQuery = name
            guideSearch()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 28))
                    .foregroundColor(.gray)
                Text(name)
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                Image(systemName: "plus")
                    .foregroundColor(.blue)
            }
            .padding(.vertical, 12)
        }
    }

    private var guideAddHistoryNames: [String] {
        Array(searchHistory.prefix(6))
    }

    private var guideAddHistoryList: some View {
        let names = guideAddHistoryNames
        return VStack(spacing: 0) {
            ForEach(names, id: \.self) { name in
                guideAddHistoryRow(name)
                if name != names.last {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
    }

    private func guideAddSavedValue(_ item: MapSearchResult) -> String {
        encodePlace(item)
    }

    private func guideAddIsSaved(_ item: MapSearchResult) -> Bool {
        let saved = guideAddSavedValue(item)
        let places = guidePlaces(guideDetailKey)
        return places.contains(saved)
    }

    private func addPlaceToGuide(_ item: MapSearchResult) {
        let saved = guideAddSavedValue(item)
        let places = guidePlaces(guideDetailKey)
        guard !places.contains(saved) else {
            return
        }
        setGuidePlaces(guideDetailKey, [saved] + places)
        showToast(zh ? "已添加到指南" : "Added to guide")
    }

    private func guideAddResultText(_ item: MapSearchResult) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.name)
                .font(.headline)
                .foregroundColor(.black)
                .lineLimit(1)
            if !item.subtitle.isEmpty {
                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
        }
    }

    private func guideAddResultButton(_ item: MapSearchResult) -> some View {
        let saved = guideAddIsSaved(item)
        let symbol = saved ? "checkmark.circle.fill" : "plus"
        return Button {
            addPlaceToGuide(item)
        } label: {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
        }
    }

    private func guideAddResultRow(_ item: MapSearchResult) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 30))
                .foregroundColor(.red)
            guideAddResultText(item)
            Spacer()
            guideAddResultButton(item)
        }
        .padding(.vertical, 10)
    }

    private var guideAddResultsList: some View {
        let results = guideAddResults
        let lastID = results.last?.id
        return VStack(spacing: 0) {
            ForEach(results) { item in
                guideAddResultRow(item)
                if item.id != lastID {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
    }

    @ViewBuilder
    private var guideAddListContent: some View {
        if guideAddQuery.isEmpty {
            guideAddHistoryList
        } else {
            guideAddResultsList
        }
    }

    private var guideAddScrollList: some View {
        ScrollView(showsIndicators: false) {
            guideAddListContent
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(UIColor.secondarySystemBackground).opacity(0.92))
                )
        }
    }

    private var guideAddCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            guideAddHeader
            guideAddSearchField
            guideAddScrollList
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 36)
                .fill(Color(red: 0.96, green: 0.97, blue: 0.98).opacity(0.98))
        )
        .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
        .frame(
            maxWidth: mapLandscape ? 410 : .infinity,
            maxHeight: .infinity,
            alignment: .bottom
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: mapLandscape ? .leading : .bottom
        )
        .padding(.horizontal, 8)
        .padding(.top, mapLandscape ? 8 : 0)
        .padding(.bottom, 8)
    }

    private var guideAddPanel: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.16)
                .ignoresSafeArea()
                .onTapGesture {
                    showGuideAdd = false
                }
            guideAddCard
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }


    private var trimmedNewGuideName: String {
        newGuideName.trimmingCharacters(in: .whitespaces)
    }

    private var newGuidePlaceCountText: String {
        let count = selectedPlace == nil ? 0 : 1
        return zh ? "\(count) 个地点" : "\(count) places"
    }

    private func closeNewGuide() {
        showNewGuide = false
        newGuideFocused = false
    }

    private func createNewGuide() {
        let name = trimmedNewGuideName
        if !name.isEmpty {
            let places = selectedPlace.map { [encodePlace($0)] } ?? []
            let index = customGuides.count
            saveCustomGuide(index, name: name, places: places)
            addToSelections.insert(10 + customGuides.count - 1)
            showToast(zh ? "指南已创建" : "Guide created")
        }
        closeNewGuide()
    }

    private var newGuideCloseButton: some View {
        Button {
            showNewGuide = false
        } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundColor(.black)
                .frame(width: 52, height: 52)
                .background(Circle().fill(Color.white))
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
        }
    }

    private var newGuideConfirmButton: some View {
        let background = trimmedNewGuideName.isEmpty
            ? Color.gray.opacity(0.4)
            : Color.blue
        return Button {
            createNewGuide()
        } label: {
            Image(systemName: "checkmark")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(Circle().fill(background))
        }
    }

    private var newGuideHeader: some View {
        ZStack {
            Text(zh ? "新指南" : "New guide")
                .font(.headline)
                .foregroundColor(.black)
            HStack {
                newGuideCloseButton
                Spacer()
                newGuideConfirmButton
            }
        }
    }

    private var newGuideNameField: some View {
        HStack(spacing: 14) {
            Image(systemName: "camera.fill")
                .font(.system(size: 30))
                .foregroundColor(.gray)
                .frame(width: 56, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.12))
                )
            VStack(alignment: .leading, spacing: 2) {
                FocusTextField(
                    placeholder: zh ? "列表" : "List",
                    text: $newGuideName,
                    focused: $newGuideFocused,
                    headline: true
                )
                .frame(maxWidth: .infinity)
                .frame(height: 22)
                Text(newGuidePlaceCountText)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }

    private func newGuidePlaceText(_ item: MapSearchResult) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.name)
                .font(.headline)
                .foregroundColor(.black)
            if !item.subtitle.isEmpty {
                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private var newGuideSelectedPlace: some View {
        if let item = selectedPlace {
            Text(zh ? "在此指南中" : "In this guide")
                .font(.subheadline)
                .foregroundColor(.gray)
            HStack(spacing: 12) {
                newGuidePlaceText(item)
                Spacer()
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 10)
            Divider()
        }
    }

    private var newGuideCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            newGuideHeader
            newGuideNameField
            newGuideSelectedPlace
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 36)
                .fill(Color(red: 0.96, green: 0.97, blue: 0.98).opacity(0.98))
        )
        .shadow(color: Color.black.opacity(0.16), radius: 20, x: 0, y: 8)
        .frame(
            maxWidth: mapLandscape ? 410 : .infinity,
            maxHeight: .infinity,
            alignment: .bottom
        )
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: mapLandscape ? .leading : .bottom
        )
        .padding(.horizontal, 8)
        .padding(.top, mapLandscape ? 8 : 0)
        .padding(.bottom, 8)
    }

    private var newGuidePanel: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.16)
                .ignoresSafeArea()
                .onTapGesture {
                    showNewGuide = false
                }
            newGuideCard
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var guideDetailContent: some View {
        ZStack(alignment: .bottom) {
            if guideDetailCollapsed {
                guideDetailCollapsedHeader
            } else {
                guideDetailBody
            }
            if !guideDetailCollapsed {
                guideDetailBottomBar
            }
        }
    }
    private func guideIcon(for key: String) -> some View {
        let isCommon: Bool = key == "common"
        let symbol: String = isCommon ? "star.fill" : "book.closed.fill"
        let tint: Color = isCommon ? .orange : .gray
        let backgroundColor: Color = isCommon ? Color.yellow.opacity(0.22) : Color.gray.opacity(0.12)
        return Image(systemName: symbol)
            .font(.system(size: 30)).foregroundColor(tint)
            .frame(width: 52, height: 52)
            .background(RoundedRectangle(cornerRadius: 14).fill(backgroundColor))
    }
    private func guideContainingRow(_ key: String) -> some View {
        let countText: String = zh ? "\(guidePlaces(key).count) 个地点" : "\(guidePlaces(key).count) places"
        return Button {
            guideDetailKey = key
            guideSortByName = false
            guideSheetHeight = 560
            guideDragHeight = nil
            guideSheetWidth = 410
            guideDragWidth = nil
            showGuideDetail = true
        } label: {
            HStack(spacing: 14) {
                guideIcon(for: key)
                VStack(alignment: .leading, spacing: 2) {
                    Text(guideDisplayName(key)).font(.headline).foregroundColor(.black)
                    Text(countText).font(.subheadline).foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.80)))
        }
    }
    private func placeMetricCard(title: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(title).font(.caption).foregroundColor(.gray)
            Text(value).font(.headline).foregroundColor(detailTextColor).lineLimit(1)
        }.frame(maxWidth: .infinity)
    }
    private var moveMarkedPlaceButton: some View {
        Button {
            selectedPlace = nil
            markedDetail = false
            movePinMode = true
            sheetLevel = 0
            showToast(zh ? "点地图移动标记" : "Tap the map to move the 标记")
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "mappin.and.ellipse").font(.headline)
                Text(zh ? "移动" : "Move").font(.system(size: 20, weight: .bold))
            }
            .foregroundColor(.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 26).fill(Color.blue.opacity(0.12)))
        }
    }
    private var closePlaceButton: some View {
        Button {
            selectedPlace = nil
            markedDetail = false
        } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundColor(detailTextColor)
                .frame(width: 48, height: 48)
                .glassCircleBackground()
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
        }
        .accessibilityLabel(zh ? "关闭" : "Close")
    }
    var weatherDisplayText: String { let parts = compass.weatherText.split(separator: " "); guard let last = parts.last else { return compass.weatherText }; return String(last) }
    var elevationGainText: String { (zh ? "路线爬升 " : "Route gain ") + "\(Int(trackRecorder.elevationGain.rounded())) 米" }
    var trackPaceText: String {
        let pace = trackRecorder.paceSecondsPerKm
        guard pace > 0 else {
            return zh ? "配速 --" : "Pace --"
        }
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        let value = String(format: "%d'%02d\"", minutes, seconds)
        return zh ? "配速 \(value)/公里" : "Pace \(value)/km"
    }
    var trackCaloriesText: String {
        let value = Int(trackRecorder.estimatedCalories.rounded())
        return zh ? "预估热量 \(value) 千卡" : "Est. \(value) kcal"
    }
    var trackStartEndText: String { guard let sp = trackRecorder.startPoint, let ep = trackRecorder.endPoint else { return "" }; let a = gcj02Coordinate(CLLocationCoordinate2D(latitude: sp[0], longitude: sp[1])); let b = gcj02Coordinate(CLLocationCoordinate2D(latitude: ep[0], longitude: ep[1])); return String(format: "起点 北纬%.5f 东经%.5f · 终点 北纬%.5f 东经%.5f", a.latitude, a.longitude, b.latitude, b.longitude) }
    var trackAltitudeText: String { let ep = trackRecorder.endPoint ?? []; return String(format: "海拔 %d 米 · 最高 %d 米 · 最低 %d 米", Int((ep.count > 3 ? ep[3] : 0).rounded()), Int((trackRecorder.altitudes.max() ?? 0).rounded()), Int((trackRecorder.altitudes.min() ?? 0).rounded())) }
    var trackPressureText: String { String(format: "气压 %.1f hPa · 最高 %.1f · 最低 %.1f", trackRecorder.pressureHpa > 0 ? trackRecorder.pressureHpa : (trackRecorder.pressures.last ?? 0), trackRecorder.pressures.max() ?? 0, trackRecorder.pressures.min() ?? 0) }
    @ViewBuilder func markedCard() -> some View {
                                        VStack(alignment: .leading, spacing: 10) {
                                            Text(zh ? "已标记位置" : "Marked place").font(.system(size:20, weight:.bold))
                                            Text(message).font(.subheadline).foregroundColor(.gray)
                                            PinActions(zh: zh, route: { makeRoute() }, nav: { showNavigation = true }, save: { saveFavorite() }, share: { showShare = true }, nearby: { query = zh ? "餐厅" : "restaurant"; search() })
                                            if !routeText.isEmpty { Text(routeText).font(.headline).foregroundColor(.blue) }
                                            if !plateText.isEmpty {
                                                Text((zh ? "已添加车牌：" : "Plate: ") + plateText)
                                                    .font(.subheadline.weight(.bold))
                                                    .foregroundColor(.blue)
                                            }
                                            Text(zh ? "车牌号（只存本机）" : "Plate").font(.subheadline).foregroundColor(.gray)
                                            HStack(spacing: 6) {
                                                ForEach(0..<8, id: \.self) { index in
                                                    let chars = Array(plateText)
                                                    Button {
                                                        if index == 0 {
                                                            showProvinceCard.toggle()
                                                        } else {
                                                            plateCardFocused = true
                                                        }
                                                    } label: {
                                                        Text(index < chars.count ? String(chars[index]) : (index == 7 ? "新能源" : ""))
                                                            .font(index == 7 && chars.count < 8 ? .caption2 : .headline.weight(.bold))
                                                            .frame(maxWidth: .infinity)
                                                            .frame(height: 42)
                                                            .background(RoundedRectangle(cornerRadius: 10).fill(index == 0 ? Color.blue : Color.gray.opacity(0.12)))
                                                            .foregroundColor(index == 0 ? .white : .primary)
                                                    }
                                                }
                                            }
                                            FocusTextField(
                                                placeholder: "",
                                                text: $plateText,
                                                focused: $plateCardFocused
                                            )
                                            .frame(height: 1)
                                            .opacity(0.01)
                                            .onChange(of: plateText) { value in
                                                UserDefaults.standard.set(value, forKey: "mapPlate")
                                            }
                                            if showProvinceCard {
                                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 8) {
                                                    ForEach(Array("京津沪渝冀晋辽吉黑苏浙皖闽赣鲁豫鄂湘粤琼川贵云陕甘青桂蒙藏宁新"), id: \.self) { province in
                                                        Button(String(province)) {
                                                            var chars = Array(plateText)
                                                            if chars.isEmpty {
                                                                plateText = String(province)
                                                            } else {
                                                                chars[0] = province
                                                                plateText = String(chars)
                                                            }
                                                            showProvinceCard = false
                                                            plateCardFocused = true
                                                        }
                                                        .font(.headline)
                                                    }
                                                }
                                            }
                                            HStack(spacing: 16) {
                                                Spacer()
                                                Button(zh ? "确定" : "OK") {
                                                    UserDefaults.standard.set(plateText, forKey: "mapPlate")
                                                    makeRoute()
                                                }
                                                .font(.subheadline.weight(.bold))
                                                Button(zh ? "限行设置" : "Settings") {
                                                    showPlateSettings = true
                                                }
                                                .font(.subheadline.weight(.bold))
                                            }
                                            if !gaodeOptions.isEmpty {
                                                Text(zh ? "高德路线参考（点选看路线）" : "Gaode routes")
                                                    .font(.subheadline.weight(.bold))
                                                ForEach(gaodeOptions.indices, id: \.self) { idx in
                                                    GaodeOptionRow(
                                                        title: gaodeOptions[idx].0,
                                                        selected: gaodeChoice == idx
                                                    ) {
                                                        gaodeChoice = idx
                                                        routeChoice = -1
                                                        route = nil
                                                        recordGaodeToll(title: gaodeOptions[idx].0)
                                                    }
                                                }
                                            }
                                            if routeOptions.count > 1 {
                                                Text(zh ? "苹果路线（点选看路线）" : "Apple routes")
                                                    .font(.subheadline.weight(.bold))
                                                ForEach(Array(routeOptions.enumerated()), id: \.offset) { idx, r in
                                                    RouteOptionRow(idx: idx, r: r, selected: gaodeChoice < 0 && routeChoice == idx) {
                                                        gaodeChoice = -1
                                                        routeChoice = idx
                                                        route = r
                                                        routeText = routeSummary(r)
                                                        zoomToRoute(r)
                                                    }
                                                }
                                            }
                                            PinBottom(zh: zh, locate: { locateMe() }, copy: { copyPin() })
                                        }
                                        .padding(16)
                                        .background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
                                        .sheet(isPresented: $showPlateSettings) {
                                            PlateSettingsView(zh: zh, plateText: $plateText)
                                        }
    }
    func formatTrackSplits() -> String { let labels: [String] = trackRecorder.splits.enumerated().map { index, value in String(format: "第%d公里 %d:%02d", index + 1, Int(value / 60), Int(value) % 60) }; return "分段 " + labels.joined(separator: " · ") }
    var arrivalReminderTitle: String { if zh { return arrivalRemind ? "到达提醒 ✓" : "到达提醒" } else { return arrivalRemind ? "Arrival ✓" : "Arrival" } }
    @ViewBuilder func siriRow(_ viewed: MapSearchResult) -> some View {
        Text(zh ? "Siri 建议" : "Siri Suggestions").font(.system(size:20, weight:.bold))
        HStack(spacing: 12) {
            Button { openPlace(viewed) } label: {
                HStack(spacing: 12) {
                    Image(systemName: "mappin.circle.fill").font(.system(size: 34)).foregroundColor(.red)
                    VStack(alignment: .leading, spacing: 2) { Text(viewed.name).font(.headline).foregroundColor(.primary); Text(zh ? "最近查看" : "Recently viewed").font(.subheadline).foregroundColor(.gray) }
                    Spacer()
                }
            }
            Menu { Button { message = viewed.name + "\n" + String(format: "%.6f, %.6f", viewed.latitude, viewed.longitude); showShare = true } label: { Label(zh ? "共享" : "Share", systemImage: "square.and.arrow.up") }; Button { lastViewed = ""; UserDefaults.standard.removeObject(forKey: "mapLastViewed") } label: { Label(zh ? "清除" : "Clear", systemImage: "minus.circle").foregroundColor(.red) } } label: { Image(systemName: "ellipsis").foregroundColor(.gray).frame(width: 40, height: 40) }
        }
        .padding(14).background(RoundedRectangle(cornerRadius: 24).fill(Color(UIColor.secondarySystemBackground).opacity(0.92)))
    }
    @ViewBuilder func recentSearchRow(_ item: String) -> some View {
        HStack(spacing: 12) {
            SearchIcon().frame(width: 34, height: 34).background(Circle().fill(Color.gray.opacity(0.12)))
            Button { query = item; searchFocused = false; searchActive = false; sheetLevel = 1; search() } label: { Text(item).font(.headline).foregroundColor(.primary); Spacer() }
            Button { lastViewed = ""; UserDefaults.standard.removeObject(forKey: "mapLastViewed"); showToast(zh ? "已删除" : "Removed") } label: { Image(systemName: "ellipsis").foregroundColor(.gray).frame(width: 40, height: 40) }
        }
        .padding(.vertical, 8)
        if item != searchHistory.last { Divider().padding(.leading, 46) }
    }
    @ViewBuilder func trackHistoryRow(_ index: Int, _ element: String) -> some View {
        let parts: [String] = element.split(separator: "|", maxSplits: 9).map(String.init)
        let histTitle: String = parts.first ?? ""
        let histDetail: String = trackHistoryText(parts)
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(histTitle)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(histDetail)
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Menu {
                Button { sheetLevel = 0; viewHistoryTrack(index) } label: { Label(zh ? "查看" : "View", systemImage: "map") }
                Button {
                    navigateToTrackStart(index)
                } label: {
                    Label(
                        zh ? "返回起点导航" : "Navigate to start",
                        systemImage: "location.north.fill"
                    )
                }
                Button { nameText = histTitle; trackRenameIndex = index; nameAction = 4; showNameDialog = true } label: { Label(zh ? "改名" : "Rename", systemImage: "pencil") }
                Button { message = trackRecorder.gpx(index); showShare = true } label: { Label(zh ? "分享 GPX" : "Share GPX", systemImage: "square.and.arrow.up") }
                Button { trackRecorder.deleteHistory(index) } label: { Label(zh ? "删除" : "Delete", systemImage: "trash").foregroundColor(.red) }
            } label: { Image(systemName: "ellipsis").foregroundColor(.gray).frame(width: 40, height: 40) }
        }.padding(14).background(RoundedRectangle(cornerRadius: 20).fill(LinearGradient(colors: [Color(red: 0, green: 0.35, blue: 0.24), Color(red: 0, green: 0.67, blue: 0.43)], startPoint: .topLeading, endPoint: .bottomTrailing)))
    }
    func trackHistoryText(_ parts: [String]) -> String {
        guard parts.count > 8 else {
            return trackHistoryDetail("")
        }
        let line1: String
        let line2: String
        let walkedMeters = Int(((Double(parts[2]) ?? 0) * 1000).rounded())
        if zh {
            line1 = parts[2] + " 公里 · 最快 " + parts[4]
                + " km/h · 爬升 " + parts[5] + " 米"
            line2 = "走了 \(walkedMeters) 米 · 步数 " + parts[6]
                + " · 拍照 " + parts[7] + " 张"
        } else {
            line1 = parts[2] + " km · Max " + parts[4]
                + " km/h · Climb " + parts[5] + " m"
            line2 = "Walked \(walkedMeters) m · Steps " + parts[6]
                + " · Photos " + parts[7]
        }
        let historyKm = Double(parts[2]) ?? 0
        let historyElapsed = Double(parts[3]) ?? 0
        let historyPace = historyKm >= 0.01 && historyElapsed > 0
            ? historyElapsed / historyKm
            : 0
        let paceText: String
        if historyPace > 0 {
            let minutes = Int(historyPace) / 60
            let seconds = Int(historyPace) % 60
            let value = String(format: "%d'%02d\"", minutes, seconds)
            paceText = zh ? "配速 \(value)/公里" : "Pace \(value)/km"
        } else {
            paceText = zh ? "配速 --" : "Pace --"
        }
        let calories = Int((historyKm * 62).rounded())
        let paceLine = zh
            ? paceText + " · 预估热量 \(calories) 千卡"
            : paceText + " · Est. \(calories) kcal"
        return line1 + " · " + line2 + "\n" + paceLine
            + "\n" + trackHistoryDetail(parts[8])
    }
    func trackHistoryDetail(_ pts: String) -> String {
        let rows = pts.split(separator: ";").compactMap { row -> [Double]? in
            let values = row.split(separator: ",")
                .compactMap { Double($0) }
            guard values.count >= 2,
                  (-90...90).contains(values[0]),
                  (-180...180).contains(values[1]),
                  !(values[0] == 0 && values[1] == 0) else {
                return nil
            }
            return values
        }
        guard let first = rows.first, let last = rows.last else {
            if zh {
                return "起点：无定位数据\n终点：无定位数据"
                    + "\n海拔：无数据\n气压：无数据"
            }
            return "Start: No location data\nEnd: No location data"
                + "\nAltitude: No data\nPressure: No data"
        }
        let altitudes = rows.compactMap {
            $0.count > 3 ? $0[3] : nil
        }
        let pressures = rows.compactMap {
            $0.count > 4 && $0[4] > 0 ? $0[4] : nil
        }
        let startAltitude = altitudeText(first)
        let endAltitude = altitudeText(last)
        let highestAltitude = altitudeValueText(altitudes.max())
        let lowestAltitude = altitudeValueText(altitudes.min())
        let startPressure = pressureText(first)
        let endPressure = pressureText(last)
        let highestPressure = pressureValueText(pressures.max())
        let lowestPressure = pressureValueText(pressures.min())
        if zh {
            let startLine = "起点：" + coordinateText(first)
            let endLine = "终点：" + coordinateText(last)
            let altitudeLine = "海拔：起点 " + startAltitude
                + " · 终点 " + endAltitude
                + " · 最高 " + highestAltitude
                + " · 最低 " + lowestAltitude
            let pressureLine = "气压：起点 " + startPressure
                + " · 终点 " + endPressure
                + " · 最高 " + highestPressure
                + " · 最低 " + lowestPressure
            return startLine + "\n" + endLine
                + "\n" + altitudeLine + "\n" + pressureLine
        }
        let startLine = "Start: " + coordinateText(first)
        let endLine = "End: " + coordinateText(last)
        let altitudeLine = "Altitude: Start " + startAltitude
            + " · End " + endAltitude
            + " · Highest " + highestAltitude
            + " · Lowest " + lowestAltitude
        let pressureLine = "Pressure: Start " + startPressure
            + " · End " + endPressure
            + " · Highest " + highestPressure
            + " · Lowest " + lowestPressure
        return startLine + "\n" + endLine
            + "\n" + altitudeLine + "\n" + pressureLine
    }
    func coordinateText(_ point: [Double]) -> String {
        let latitude = abs(point[0])
        let longitude = abs(point[1])
        if zh {
            let latitudeName = point[0] >= 0 ? "北纬" : "南纬"
            let longitudeName = point[1] >= 0 ? "东经" : "西经"
            return String(
                format: "%@%.5f° %@%.5f°",
                latitudeName,
                latitude,
                longitudeName,
                longitude
            )
        }
        let latitudeName = point[0] >= 0 ? "N" : "S"
        let longitudeName = point[1] >= 0 ? "E" : "W"
        return String(
            format: "%.5f°%@, %.5f°%@",
            latitude,
            latitudeName,
            longitude,
            longitudeName
        )
    }
    func altitudeText(_ point: [Double]) -> String {
        guard point.count > 3 else {
            return zh ? "无数据" : "No data"
        }
        return altitudeValueText(point[3])
    }
    func altitudeValueText(_ value: Double?) -> String {
        guard let value else {
            return zh ? "无数据" : "No data"
        }
        return String(
            format: zh ? "%d 米" : "%d m",
            Int(value.rounded())
        )
    }
    func pressureText(_ point: [Double]) -> String {
        guard point.count > 4, point[4] > 0 else {
            return zh ? "无数据" : "No data"
        }
        return pressureValueText(point[4])
    }
    func pressureValueText(_ value: Double?) -> String {
        guard let value, value > 0 else {
            return zh ? "无数据" : "No data"
        }
        return String(format: "%.1f hPa", value)
    }
    func navigateToTrackStart(_ index: Int) {
        guard trackRecorder.history.indices.contains(index) else { return }
        let parts = trackRecorder.history[index]
            .split(separator: "|", maxSplits: 9)
            .map(String.init)
        guard parts.count >= 9 else { return }
        var start: CLLocationCoordinate2D?
        for point in parts[8].split(separator: ";") {
            let values = point.split(separator: ",").compactMap { Double($0) }
            if values.count >= 2, values[0] != 0 {
                start = gcj02Coordinate(
                    CLLocationCoordinate2D(latitude: values[0], longitude: values[1])
                )
                break
            }
        }
        guard let start else {
            showToast(zh ? "这条轨迹没有起点坐标" : "No start coordinate in this track")
            return
        }
        sheetLevel = 0
        showNavPanel = false
        navManager.start(
            destination: start,
            name: zh ? "轨迹起点" : "Track start",
            transport: navTransport,
            zh: zh
        )
        showNavigation = !navManager.navigating && !navManager.errorText.isEmpty
    }
    func viewHistoryTrack(_ index: Int) { guard trackRecorder.history.indices.contains(index) else { return }; let parts = trackRecorder.history[index].split(separator: "|", maxSplits: 9).map(String.init); guard parts.count >= 9 else { return }; tripPreview = parts[8].split(separator: ";").compactMap { pt in let v = pt.split(separator: ",").compactMap { Double($0) }; return v.count >= 2 && v[0] != 0 ? gcj02Coordinate(CLLocationCoordinate2D(latitude: v[0], longitude: v[1])) : nil }; if let first = tripPreview.first { region = MKCoordinateRegion(center: first, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)); moveID += 1 } }
    func trackStatsText() -> String { let cal = Calendar.current; var total = 0.0; var week = 0.0; var month = 0.0; var year = 0.0; var longest = 0.0; var days = Set<String>(); let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd HH:mm"; for hist in trackRecorder.history { let parts = hist.split(separator: "|", maxSplits: 8).map(String.init); guard parts.count > 2, let km = Double(parts[2]) else { continue }; total += km; longest = max(longest, km); if let d = df.date(from: parts[1]) { days.insert(String(parts[1].prefix(10))); if cal.isDate(d, equalTo: Date(), toGranularity: .weekOfYear) { week += km }; if cal.isDate(d, equalTo: Date(), toGranularity: .month) { month += km }; if cal.isDate(d, equalTo: Date(), toGranularity: .year) { year += km } } }; let bestSplit = trackRecorder.splits.min() ?? 0; return "总里程 \(String(format: "%.1f", total)) 公里 · 本周 \(String(format: "%.1f", week)) · 本月 \(String(format: "%.1f", month)) · 今年 \(String(format: "%.1f", year)) · 记录天数 \(days.count) · 最长 \(String(format: "%.2f", longest)) 公里" + (bestSplit > 0 ? " · 最快1公里 \(Int(bestSplit / 60)):\(String(format: "%02d", Int(bestSplit) % 60))" : "") }
    func showHeatmap() { var pts: [CLLocationCoordinate2D] = []; for hist in trackRecorder.history { let parts = hist.split(separator: "|", maxSplits: 8).map(String.init); if parts.count > 8 { for p in parts[8].split(separator: ";") { let vals = p.split(separator: ",").compactMap { Double($0) }; if vals.count > 1 && vals[0] != 0 { pts.append(gcj02Coordinate(CLLocationCoordinate2D(latitude: vals[0], longitude: vals[1]))) } } } }; tripPreview = pts; showToast("热力图：全部轨迹已显示") }
    func shareTrackImage() { let size = CGSize(width: 800, height: 500); let img = UIGraphicsImageRenderer(size: size).image { ctx in UIColor(red: 0, green: 0.45, blue: 0.32, alpha: 1).setFill(); ctx.fill(CGRect(origin: .zero, size: size)); let text = "GeoPulse 行动轨迹\n\(String(format: "%.2f", trackRecorder.distance / 1000)) 公里 · 平均 \(trackRecorder.elapsed > 0 ? Int(trackRecorder.distance / Double(trackRecorder.elapsed) * 3.6) : 0) km/hist\n步数 \(trackRecorder.steps) · 爬升 \(Int(trackRecorder.elevationGain.rounded())) 米"; text.draw(at: CGPoint(x: 50, y: 180), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 42), .foregroundColor: UIColor.white]) }; shareImage = img }
    func importGPX(_ url: URL) { let ok = url.startAccessingSecurityScopedResource(); defer { if ok { url.stopAccessingSecurityScopedResource() } }; guard let text = try? String(contentsOf: url) else { showToast("GPX 读取失败"); return }; var pts: [CLLocationCoordinate2D] = []; for m in text.components(separatedBy: "lat=\"").dropFirst() { let lat = Double(m.components(separatedBy: "\"").first ?? ""); let lonPart = m.components(separatedBy: "lon=\"").dropFirst().first ?? ""; let lon = Double(lonPart.components(separatedBy: "\"").first ?? ""); if let lat = lat, let lon = lon { pts.append(CLLocationCoordinate2D(latitude: lat, longitude: lon)) } }; if pts.count > 1 { followPoints = pts; tripPreview = pts.map { gcj02Coordinate($0) }; showToast("已导入GPX，跟线走，偏离50米提醒") } else { showToast("GPX 里没有轨迹点") } }
    func checkFollowDeviation() { guard trackRecorder.recording, followPoints.count > 1, let loc = locationManager.location else { return }; let nearest = followPoints.map { loc.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude)) }.min() ?? 0; if nearest > 50 { showToast("偏离轨迹 \(Int(nearest)) 米"); let u = AVSpeechUtterance(string: "已偏离轨迹"); u.voice = AVSpeechSynthesisVoice(language: "zh-CN"); AVSpeechSynthesizer().speak(u) } }
    func viewTrack() {
        tripPreview = trackRecorder.points.filter { $0[0] != 0 }.map { gcj02Coordinate(CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1])) }
        let pts = trackRecorder.points.filter { $0[0] != 0 }.map { [gcj02Coordinate(CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1])).latitude, gcj02Coordinate(CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1])).longitude, $0[2]] }
        guard let first = pts.first else { return }
        var minLat = first[0], maxLat = first[0], minLon = first[1], maxLon = first[1]
        for pt in pts { minLat = min(minLat, pt[0]); maxLat = max(maxLat, pt[0]); minLon = min(minLon, pt[1]); maxLon = max(maxLon, pt[1]) }
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let span = MKCoordinateSpan(latitudeDelta: max(0.004, (maxLat - minLat) * 1.5), longitudeDelta: max(0.004, (maxLon - minLon) * 1.5))
        region = MKCoordinateRegion(center: center, span: span)
        moveID += 1
        sheetLevel = 0
    }
    func shareMyLocation() {
        guard let loc = locationManager.location else { message = zh ? "还没拿到你的位置" : "Location not available yet"; sheetLevel = 1; return }
        message = String(format: "%.6f, %.6f", loc.coordinate.latitude, loc.coordinate.longitude); showShare = true
    }
    func placeDistanceText(_ value: String) -> String {
        let parts = value.split(separator: "|")
        guard parts.count >= 2, let lat = Double(parts[0]), let lon = Double(parts[1]), let loc = locationManager.location else { return zh ? "已保存" : "Saved" }
        let km = loc.distance(from: CLLocation(latitude: lat, longitude: lon)) / 1000
        if km < 1 { return zh ? "就在附近" : "Nearby" }
        return String(format: zh ? "%.0f 公里" : "%.0f km", km)
    }
    func confirmPlaceDetail(_ item: MapSearchResult) {
        let name = detailLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? item.name : detailLabel.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved = "\(item.latitude)|\(item.longitude)|\(name)"
        if detailType == 1 {
            homePlace = saved; UserDefaults.standard.set(saved, forKey: "mapHomePlace"); message = zh ? "家地址已保存" : "Home saved"
        } else if detailType == 2 {
            workPlace = saved; UserDefaults.standard.set(saved, forKey: "mapWorkPlace"); message = zh ? "工作地址已保存" : "Work saved"
        } else if detailType == 3 {
            schoolPlace = saved; UserDefaults.standard.set(saved, forKey: "mapSchoolPlace"); message = zh ? "学校地址已保存" : "School saved"
        } else {
            if !pinnedPlaces.contains(saved) { pinnedPlaces.append(saved); UserDefaults.standard.set(pinnedPlaces, forKey: "mapPinnedPlaces") }
            message = zh ? "已添加置顶" : "Pinned"
        }
        if !favorites.contains(name) { favorites.insert(name, at: 0); UserDefaults.standard.set(favorites, forKey: "mapFavorites") }
        selectedAddResult = nil; showAddPlace = false; addFocused = false; sheetLevel = 1; refreshSavedDriveTimes()
    }
    func isPinned(_ item: MapSearchResult) -> Bool { pinnedPlaces.contains { savedPlaceName($0) == item.name } }
    func addPinnedPlace(_ item: MapSearchResult) {
        let saved = "\(item.latitude)|\(item.longitude)|\(item.name)"
        if !pinnedPlaces.contains(saved) { pinnedPlaces.append(saved); UserDefaults.standard.set(pinnedPlaces, forKey: "mapPinnedPlaces") }
        if !favorites.contains(item.name) { favorites.insert(item.name, at: 0); UserDefaults.standard.set(favorites, forKey: "mapFavorites") }
    }
    func removePinnedPlace(_ item: MapSearchResult) {
        pinnedPlaces.removeAll { savedPlaceName($0) == item.name }
        UserDefaults.standard.set(pinnedPlaces, forKey: "mapPinnedPlaces")
    }
    func tapPinnedPlace(_ value: String) {
        let parts = value.split(separator: "|")
        guard parts.count >= 2, let lat = Double(parts[0]), let lon = Double(parts[1]) else { return }
        let c = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        sheetLevel = 0; sheetDragHeight = nil; searchFocused = false; searchActive = false; selectedPlace = nil; markedDetail = false; markPin(c); moveID += 1; region = MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08))
    }
    func encodePlace(_ item: MapSearchResult) -> String { "\(item.latitude)|\(item.longitude)|\(item.name)" }
    func decodePlace(_ value: String) -> MapSearchResult? {
        let parts = value.split(separator: "|", maxSplits: 2)
        guard parts.count >= 3, let lat = Double(parts[0]), let lon = Double(parts[1]) else { return nil }
        return MapSearchResult(name: String(parts[2]), subtitle: "", latitude: lat, longitude: lon)
    }
    func replayTrack() { let pts = trackRecorder.segments.flatMap { $0 }; guard pts.count > 1 else { showToast(zh ? "暂无轨迹" : "No track"); return }; sheetLevel = 0; tripPreview = []; for i in pts.indices { DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.2) { tripPreview = Array(pts.prefix(i + 1)).map { gcj02Coordinate($0) } } } }
    func showToast(_ text: String) {
        toastText = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { if toastText == text { toastText = "" } }
    }
    func openPlace(_ item: MapSearchResult, moveMap: Bool = true) {
        quakeInfo = ""
        markedDetail = false
        selectedPlace = item
        searchFocused = false; searchActive = false; sheetLevel = 1
        标记 = MapPin(coordinate: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude))
        pinPlace = item.name
        message = item.name + "\n" + String(format: "%.6f, %.6f", item.latitude, item.longitude)
        if moveMap { moveID += 1; region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude), span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)) }
        lastViewed = encodePlace(item); UserDefaults.standard.set(lastViewed, forKey: "mapLastViewed")
        let notes = UserDefaults.standard.dictionary(forKey: "mapPlaceNotes") as? [String: String] ?? [:]
        placeNote = notes[encodePlace(item)] ?? ""
        placeDriveText = zh ? "驾车…" : "Driving…"; placeWalkText = zh ? "步行…" : "Walking…"
        guard let loc = locationManager.location else { placeDriveText = zh ? "驾车" : "Drive"; placeWalkText = zh ? "步行" : "Walk"; return }
        for transport in [MKDirectionsTransportType.automobile, MKDirectionsTransportType.walking] {
            let req = MKDirections.Request()
            req.source = MKMapItem(placemark: MKPlacemark(coordinate: loc.coordinate))
            req.destination = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude)))
            req.transportType = transport
            MKDirections(request: req).calculate { resp, _ in
                DispatchQueue.main.async {
                    guard selectedPlace?.name == item.name else { return }
                    if let r = resp?.routes.first {
                        let mins = max(1, Int((r.expectedTravelTime / 60).rounded()))
                        let text = mins >= 60 ? String(format: zh ? "%d小时 %d分钟" : "%dh %dm", mins / 60, mins % 60) : String(format: zh ? "%d分钟" : "%d min", mins)
                        if transport == .automobile { placeDriveText = text } else { placeWalkText = text }
                    } else if transport == .automobile { placeDriveText = zh ? "驾车" : "Drive" } else { placeWalkText = zh ? "步行" : "Walk" }
                }
            }
        }
    }
    func savePlaceNote(_ item: MapSearchResult) {
        var notes = UserDefaults.standard.dictionary(forKey: "mapPlaceNotes") as? [String: String] ?? [:]
        notes[encodePlace(item)] = placeNote
        UserDefaults.standard.set(notes, forKey: "mapPlaceNotes")
    }
    @ViewBuilder func guideCard(key: String, icon: String, iconColor: Color, bg: Color) -> some View {
        ZStack(alignment: .topTrailing) {
            Button { guideDetailKey = key; guideSortByName = false; guideSheetHeight = 560; guideDragHeight = nil; guideSheetWidth = 410; guideDragWidth = nil; showGuideDetail = true } label: {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack {
                        if icon == "star.fill" {
                            Image(systemName: "star.fill").font(.system(size: 92)).foregroundColor(.orange).offset(x: 7, y: 5).rotationEffect(.degrees(-8))
                            Image(systemName: "star.fill").font(.system(size: 92)).foregroundColor(.yellow).rotationEffect(.degrees(-8))
                        } else {
                            HStack(spacing: 5) {
                                RoundedRectangle(cornerRadius: 28).fill(Color.gray.opacity(0.55)).frame(width: 48, height: 88)
                                RoundedRectangle(cornerRadius: 28).fill(Color.gray.opacity(0.55)).frame(width: 48, height: 88)
                            }
                        }
                    }.frame(height: 105)
                    Spacer()
                    Text(guideDisplayName(key)).font(.headline).foregroundColor(.black).lineLimit(1)
                    Text(zh ? "\(guidePlaces(key).count) 个地点" : "\(guidePlaces(key).count) places").font(.subheadline).foregroundColor(.gray)
                }
                .padding(16).frame(width: 168, height: 205, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 26).fill(bg))
            }
            Button { message = guideDisplayName(key) + "\n" + guidePlaces(key).map { savedPlaceName($0) }.joined(separator: "\n"); showShare = true } label: { Image(systemName: "ellipsis").font(.system(size:20, weight:.bold)).foregroundColor(.white).frame(width: 30, height: 30).background(Circle().fill(Color.gray.opacity(0.75))) }
            .padding(10)
        }
    }
    func addToGuide(_ selection: Int, _ item: MapSearchResult) {
        let saved = encodePlace(item)
        if selection == 0 {
            addPinnedPlace(item); showToast(zh ? "已添加到地点" : "Added to Places")
        } else if selection == 1 {
            if !myGuide.contains(saved) { myGuide.insert(saved, at: 0); UserDefaults.standard.set(myGuide, forKey: "mapMyGuide") }
            showToast(zh ? "已添加到“我的地点”指南" : "Added to My places")
        } else {
            if !commonGuide.contains(saved) { commonGuide.insert(saved, at: 0); UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide") }
            showToast(zh ? "已添加到“常用”指南" : "Added to Favorites")
        }
        if !favorites.contains(item.name) { favorites.insert(item.name, at: 0); UserDefaults.standard.set(favorites, forKey: "mapFavorites") }
    }
    func customGuideName(_ i: Int) -> String { guard customGuides.indices.contains(i) else { return "" }; return String(customGuides[i].split(separator: "\u{1}", maxSplits: 1).first ?? "") }
    func customGuidePlaces(_ i: Int) -> [String] {
        guard customGuides.indices.contains(i) else { return [] }
        let parts = customGuides[i].split(separator: "\u{1}", maxSplits: 1)
        guard parts.count > 1, !parts[1].isEmpty else { return [] }
        return parts[1].split(separator: "\u{2}").map(String.init)
    }
    func saveCustomGuide(_ i: Int, name: String, places: [String]) {
        let value = name + "\u{1}" + places.joined(separator: "\u{2}")
        if customGuides.indices.contains(i) { customGuides[i] = value } else { customGuides.append(value) }
        UserDefaults.standard.set(customGuides, forKey: "mapCustomGuides")
    }
    func guideDisplayName(_ key: String) -> String {
        if key == "common" { return zh ? "常用" : "Favorites" }
        if key == "my" { return zh ? "我的地点" : "My places" }
        if key.hasPrefix("custom:"), let i = Int(key.dropFirst(7)) { return customGuideName(i) }
        return key
    }
    func guidePlaces(_ key: String) -> [String] {
        if key == "common" { return commonGuide }
        if key == "my" { return myGuide }
        if key.hasPrefix("custom:"), let i = Int(key.dropFirst(7)) { return customGuidePlaces(i) }
        return []
    }
    func syncFavoritesFromCommon() {
        favorites = commonGuide.compactMap { let parts = $0.split(separator: "|", maxSplits: 2); return parts.count >= 3 ? String(parts[2]) : nil }
        UserDefaults.standard.set(favorites, forKey: "mapFavorites")
    }
    func setGuidePlaces(_ key: String, _ places: [String]) {
        if key == "common" { commonGuide = places; UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide"); syncFavoritesFromCommon() }
        else if key == "my" { myGuide = places; UserDefaults.standard.set(myGuide, forKey: "mapMyGuide") }
        else if key.hasPrefix("custom:"), let i = Int(key.dropFirst(7)) { saveCustomGuide(i, name: customGuideName(i), places: places) }
    }
    func guidesContaining(_ item: MapSearchResult) -> [String] {
        let saved = encodePlace(item); var keys: [String] = []
        if commonGuide.contains(saved) { keys.append("common") }
        if myGuide.contains(saved) { keys.append("my") }
        for i in customGuides.indices where customGuidePlaces(i).contains(saved) { keys.append("custom:\(i)") }
        return keys
    }
    func openAddToPlace(_ selection: Int) { addToSelection = selection; addToSelections = [selection]; showAddToPlace = true }
    func applyAddSelections(_ item: MapSearchResult) {
        let saved = encodePlace(item)
        for sel in addToSelections.sorted() {
            if sel == 0 { addPinnedPlace(item) }
            else if sel == 1 { if !myGuide.contains(saved) { myGuide.insert(saved, at: 0); UserDefaults.standard.set(myGuide, forKey: "mapMyGuide") } }
            else if sel == 2 { if !commonGuide.contains(saved) { commonGuide.insert(saved, at: 0); UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide") } }
            else if sel >= 10 { let i = sel - 10; var places = customGuidePlaces(i); if !places.contains(saved) { places.insert(saved, at: 0); saveCustomGuide(i, name: customGuideName(i), places: places) } }
        }
        if !favorites.contains(item.name) { favorites.insert(item.name, at: 0); UserDefaults.standard.set(favorites, forKey: "mapFavorites") }
        showToast(zh ? "已添加到地点" : "Added to Places")
    }
    func renameSelectedPlace(_ newName: String) {
        guard let item = selectedPlace, !newName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let renamed = MapSearchResult(name: newName.trimmingCharacters(in: .whitespaces), subtitle: item.subtitle, latitude: item.latitude, longitude: item.longitude)
        selectedPlace = renamed; pinPlace = renamed.name; markedNamed = true
        lastViewed = encodePlace(renamed); UserDefaults.standard.set(lastViewed, forKey: "mapLastViewed")
    }
    func confirmNameDialog() {
        let name = nameText.trimmingCharacters(in: .whitespaces)
        showNameDialog = false; nameFocused = false
        if nameAction == 4 { if !name.isEmpty { trackRecorder.renameHistory(trackRenameIndex, name); showToast(zh ? "轨迹已改名" : "Track renamed") }; return }
        if nameAction == 3 {
            if guideDetailKey.hasPrefix("custom:"), let i = Int(guideDetailKey.dropFirst(7)), !name.isEmpty { saveCustomGuide(i, name: name, places: customGuidePlaces(i)); showToast(zh ? "指南已改名" : "Guide renamed") }
            return
        }
        guard let item = selectedPlace else { return }
        if !name.isEmpty { renameSelectedPlace(name) }
        let current = selectedPlace ?? item
        if nameAction == 1 {
            let saved = encodePlace(current)
            if !commonGuide.contains(saved) { commonGuide.insert(saved, at: 0); UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide") }
            if !favorites.contains(current.name) { favorites.insert(current.name, at: 0); UserDefaults.standard.set(favorites, forKey: "mapFavorites") }
            showToast(zh ? "已添加到“常用”指南" : "Added to Favorites")
        } else if nameAction == 2 {
            applyAddSelections(current); showAddToPlace = false
        }
    }
    func searchRegion() -> MKCoordinateRegion {
        let center = locationManager.location.map {
            gcj02Coordinate($0.coordinate)
        } ?? region.center
        return MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: max(region.span.latitudeDelta, 0.5),
                longitudeDelta: max(region.span.longitudeDelta, 0.5)
            )
        )
    }
    func guideSearch() {
        let text = guideAddQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { guideAddResults = []; return }
        let req = MKLocalSearch.Request(); req.naturalLanguageQuery = text; req.region = searchRegion()
        MKLocalSearch(request: req).start { resp, _ in
            DispatchQueue.main.async {
                guard text == guideAddQuery.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                guideAddResults = (resp?.mapItems ?? []).prefix(15).map { mi in
                    let c = mi.placemark.coordinate
                    return MapSearchResult(name: mi.name ?? text, subtitle: mi.placemark.title ?? "", latitude: c.latitude, longitude: c.longitude)
                }
            }
        }
    }
    func toggleCommonGuide(_ item: MapSearchResult) {
        let saved = encodePlace(item)
        if commonGuide.contains(saved) {
            commonGuide.removeAll { $0 == saved }; UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide"); syncFavoritesFromCommon()
            showToast(zh ? "已从“常用”指南移除" : "Removed from Favorites")
        } else {
            commonGuide.insert(saved, at: 0); UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide"); syncFavoritesFromCommon()
            showToast(zh ? "已添加到“常用”指南" : "Added to Favorites")
        }
    }
    // Gaode POI search: matches the names drawn on the map
    // (restaurants, housing estates, parks). Falls back to
    // Apple search when Gaode returns nothing or quota ends.
    func gaodeSearch(_ text: String, done: @escaping ([MapSearchResult]) -> Void) {
        let key = NCVault.s(16237)
        let base = NCVault.s(16238)
        guard !key.isEmpty, !base.isEmpty else { done([]); return }
        var parts = ["key=" + key, "keywords=" + text, "offset=15", "page=1", "extensions=base"]
        if let loc = locationManager.location {
            let c = gcj02Coordinate(loc.coordinate)
            parts.append("location=\(c.longitude),\(c.latitude)")
            parts.append("sortrule=distance")
        }
        let joined = parts.joined(separator: "&")
        guard let encoded = joined.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: base + "?" + encoded) else { done([]); return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            var results: [MapSearchResult] = []
            if let data = data,
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let pois = obj["pois"] as? [[String: Any]] {
                for poi in pois {
                    guard let name = poi["name"] as? String,
                          let locText = poi["location"] as? String else { continue }
                    let pair = locText.split(separator: ",")
                    guard pair.count == 2,
                          let lon = Double(pair[0]),
                          let lat = Double(pair[1]) else { continue }
                    var subtitleParts: [String] = []
                    if let loc = self.locationManager.location {
                        let km = loc.distance(from: CLLocation(latitude: lat, longitude: lon)) / 1000
                        subtitleParts.append(km < 1 ? String(format: "%.0f 米", km * 1000) : String(format: "%.0f 公里", km))
                    }
                    if let address = poi["address"] as? String, !address.isEmpty {
                        subtitleParts.append(address)
                    }
                    results.append(MapSearchResult(
                        name: name,
                        subtitle: subtitleParts.joined(separator: " · "),
                        latitude: lat,
                        longitude: lon
                    ))
                }
            }
            DispatchQueue.main.async { done(results) }
        }.resume()
    }
    func searchLive() {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { searchResults = []; return }
        if zh {
            // Debounce typing so each keystroke does not burn
            // Gaode quota; only search when typing pauses.
            searchDebounce?.cancel()
            let work = DispatchWorkItem {
                guard text == query.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                gaodeSearch(text) { results in
                    guard text == query.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                    if !results.isEmpty {
                        searchResults = results
                    } else {
                        appleSearchLive(text)
                    }
                }
            }
            searchDebounce = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45, execute: work)
            return
        }
        appleSearchLive(text)
    }
    func appleSearchLive(_ text: String) {
        let req = MKLocalSearch.Request(); req.naturalLanguageQuery = text; req.region = searchRegion()
        MKLocalSearch(request: req).start { resp, _ in
            // Nothing nearby: retry with a nationwide region so
            // places in other cities can still be found.
            if (resp?.mapItems ?? []).isEmpty {
                let wide = MKLocalSearch.Request()
                wide.naturalLanguageQuery = text
                wide.region = MKCoordinateRegion(
                    center: searchRegion().center,
                    span: MKCoordinateSpan(latitudeDelta: 30, longitudeDelta: 30)
                )
                MKLocalSearch(request: wide).start { wideResp, _ in
                    DispatchQueue.main.async {
                        guard text == query.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                        searchResults = (wideResp?.mapItems ?? []).prefix(12).map { item in
                            let c = item.placemark.coordinate
                            return MapSearchResult(name: item.name ?? text, subtitle: item.placemark.title ?? "", latitude: c.latitude, longitude: c.longitude)
                        }
                    }
                }
                return
            }
            DispatchQueue.main.async {
                guard text == query.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                searchResults = (resp?.mapItems ?? []).prefix(12).map { item in
                    let c = item.placemark.coordinate
                    var parts: [String] = []
                    if let loc = locationManager.location {
                        let km = loc.distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude)) / 1000
                        parts.append(km < 1 ? String(format: zh ? "%.0f 米" : "%.0f m", km * 1000) : String(format: zh ? "%.0f 公里" : "%.0f km", km))
                    }
                    if let title = item.placemark.title, !title.isEmpty { parts.append(title) }
                    return MapSearchResult(name: item.name ?? text, subtitle: parts.joined(separator: " · "), latitude: c.latitude, longitude: c.longitude)
                }
            }
        }
    }
    func searchAddPlaces() {
        let text = addQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { addResults = []; return }
        let req = MKLocalSearch.Request(); req.naturalLanguageQuery = text; req.region = searchRegion()
        MKLocalSearch(request: req).start { resp, _ in
            DispatchQueue.main.async {
                guard text == addQuery.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
                addResults = (resp?.mapItems ?? []).prefix(20).map { item in
                    let c = item.placemark.coordinate
                    var parts: [String] = []
                    if let loc = locationManager.location {
                        let km = loc.distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude)) / 1000
                        parts.append(km < 1 ? String(format: zh ? "%.0f 米" : "%.0f m", km * 1000) : String(format: zh ? "%.0f 公里" : "%.0f km", km))
                    }
                    if let title = item.placemark.title, !title.isEmpty { parts.append(title) }
                    return MapSearchResult(name: item.name ?? text, subtitle: parts.joined(separator: " · "), latitude: c.latitude, longitude: c.longitude)
                }
            }
        }
    }
    func zoomToRoute(_ r: MKRoute) { let rect = r.polyline.boundingMapRect; let nw = MKMapPoint(x: rect.minX, y: rect.minY).coordinate; let se = MKMapPoint(x: rect.maxX, y: rect.maxY).coordinate; region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: (nw.latitude + se.latitude) / 2, longitude: (nw.longitude + se.longitude) / 2), span: MKCoordinateSpan(latitudeDelta: max(0.01, abs(nw.latitude - se.latitude) * 1.45), longitudeDelta: max(0.01, abs(se.longitude - nw.longitude) * 1.35))); moveID += 1 }
    // Gaode route preferences: compare avoid-congestion,
    // avoid-tolls and no-highway against the default route,
    // with tolls and traffic-light count. Navigation itself
    // stays Apple; this is planning information.
    func fetchGaodeRouteInfo(from origin: CLLocationCoordinate2D, to dest: CLLocationCoordinate2D) {
        guard zh else { return }
        let key = NCVault.s(16237)
        let base = NCVault.s(16239)
        guard !key.isEmpty, !base.isEmpty else { return }
        var strategies: [(String, Int)] = [
            ("推荐", 10), ("避开拥堵", 12), ("避开收费", 14), ("不走高速", 13)
        ]
        let avoidPlate = UserDefaults.standard.object(forKey: "mapPlateAvoid") == nil
            || UserDefaults.standard.bool(forKey: "mapPlateAvoid")
        let plate = avoidPlate ? plateText : ""
            .replacingOccurrences(of: "·", with: "")
            .replacingOccurrences(of: " ", with: "")
            .uppercased()
        if plate.count >= 6 {
            strategies.append(("避开限行", 12))
        }
        var lines: [(String, [CLLocationCoordinate2D])] = []
        var stepTexts: [String] = []
        var pending = strategies.count
        for (name, strategy) in strategies {
            var query = "key=\(key)&origin=\(origin.longitude),\(origin.latitude)&destination=\(dest.longitude),\(dest.latitude)&strategy=\(strategy)&extensions=all"
            if name == "避开限行", plate.count >= 6 {
                let province = String(plate.prefix(1))
                let number = String(plate.dropFirst())
                query += "&province=\(province)&number=\(number)"
            }
            let encodedQuery = query.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed
            ) ?? query
            guard let url = URL(string: base + "?" + encodedQuery) else {
                pending -= 1
                continue
            }
            URLSession.shared.dataTask(with: url) { data, _, _ in
                var line = ""
                var firstStep = ""
                var coords: [CLLocationCoordinate2D] = []
                if let data = data,
                   let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let route = obj["route"] as? [String: Any],
                   let paths = route["paths"] as? [[String: Any]],
                   let path = paths.first {
                    let distance = Double(path["distance"] as? String ?? "") ?? 0
                    let duration = Double(path["duration"] as? String ?? "") ?? 0
                    let tolls = Double(path["tolls"] as? String ?? "") ?? 0
                    var lights = Int(path["traffic_lights"] as? String ?? "") ?? 0
                    var congested = 0.0
                    if let steps = path["steps"] as? [[String: Any]] {
                        for step in steps {
                            lights += Int(step["traffic_lights"] as? String ?? "") ?? 0
                            if firstStep.isEmpty { firstStep = step["instruction"] as? String ?? "" }
                            if let polyline = step["polyline"] as? String {
                                for pair in polyline.split(separator: ";") {
                                    let xy = pair.split(separator: ",")
                                    if xy.count == 2,
                                       let lon = Double(xy[0]),
                                       let lat = Double(xy[1]) {
                                        coords.append(CLLocationCoordinate2D(latitude: lat, longitude: lon))
                                    }
                                }
                            }
                            if let tmcs = step["tmcs"] as? [[String: Any]] {
                                for tmc in tmcs {
                                    let status = tmc["status"] as? String ?? ""
                                    if status == "3" || status == "4" {
                                        congested += Double(tmc["distance"] as? String ?? "") ?? 0
                                    }
                                }
                            }
                        }
                    }
                    line = String(
                        format: "%@ %.1f公里 %d分钟 收费%.0f元 红绿灯%d个",
                        name, distance / 1000, Int(duration / 60), tolls, lights
                    )
                    if congested > 100 {
                        line += String(format: " 拥堵%.1f公里", congested / 1000)
                    }
                }
                DispatchQueue.main.async {
                    if !line.isEmpty { lines.append((line, coords)); stepTexts.append(firstStep) }
                    pending -= 1
                    if pending == 0 && !lines.isEmpty {
                        gaodeOptions = lines
                        gaodeStepText = stepTexts
                        gaodeChoice = 0
                    }
                }
            }.resume()
        }
    }
    func makeRoute() {
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
        guard let routePin = 标记, let loc = locationManager.location else {
            routeText = zh ? "先标记地点" : "Mark a place first"
            return
        }
        let destination = routePin.coordinate
        let request = MKDirections.Request()
        // 起点和导航一样先转 GCJ-02，预览路线才能原样带进导航。
        request.source = MKMapItem(
            placemark: MKPlacemark(coordinate: gcj02Coordinate(loc.coordinate))
        )
        request.destination = MKMapItem(
            placemark: MKPlacemark(coordinate: destination)
        )
        request.transportType = .automobile
        request.requestsAlternateRoutes = true
        MKDirections(request: request).calculate { resp, _ in
            DispatchQueue.main.async {
                // 回调回来时标记已换成别处，旧路线不能再用。
                // 外层 guard 已证明标记非空，编译器会把闭包里的标记收窄成
                // 非可选 MapPin，直接 guard let 会报错，先显式转回可选类型。
                let latestPin: MapPin? = 标记
                guard let currentPin = latestPin,
                      abs(currentPin.coordinate.latitude - destination.latitude) < 0.000001,
                      abs(currentPin.coordinate.longitude - destination.longitude) < 0.000001 else {
                    return
                }
                if let routes = resp?.routes, let first = routes.first {
                    routeOptions = routes
                    routeChoice = 0
                    route = first
                    routeDestination = destination
                    routeText = String(
                        format: zh ? "距离 %.1f 公里 · 开车约 %d 分钟" : "%.1f km · %d min drive",
                        first.distance / 1000,
                        Int(first.expectedTravelTime / 60)
                    )
                    zoomToRoute(first)
                    sheetLevel = 0
                    showToast(routeText)
                    fetchGaodeRouteInfo(
                        from: gcj02Coordinate(loc.coordinate),
                        to: destination
                    )
                } else {
                    routeText = zh ? "没找到路线" : "No route"
                }
            }
        }
    }
    func saveFavorite() {
        let name = pinPlace.isEmpty ? query : pinPlace
        if name.isEmpty { showToast(zh ? "先标记地点再收藏" : "Mark a place first"); return }
        let saved = 标记.map { "\($0.coordinate.latitude)|\($0.coordinate.longitude)|\(name)" }
        if favorites.contains(name) {
            favorites.removeAll { $0 == name }
            if let saved = saved { commonGuide.removeAll { $0 == saved }; UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide") }
            UserDefaults.standard.set(favorites, forKey: "mapFavorites")
            showToast(zh ? "已取消收藏" : "Removed from favorites")
        } else {
            favorites.insert(name, at: 0)
            if let saved = saved, !commonGuide.contains(saved) { commonGuide.insert(saved, at: 0); UserDefaults.standard.set(commonGuide, forKey: "mapCommonGuide") }
            UserDefaults.standard.set(favorites, forKey: "mapFavorites")
            showToast(zh ? "已收藏到常用指南" : "Saved to Favorites guide")
        }
    }
    func markPin(_ c: CLLocationCoordinate2D, openDetail: Bool = false) {
        quakeInfo = ""
        if openDetail { markedNamed = false }
        标记 = MapPin(coordinate: c); pinPlace = zh ? "正在查找位置…" : "Finding place…"
        message = String(format: "%.6f, %.6f", c.latitude, c.longitude)
        CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: c.latitude, longitude: c.longitude)) { places, _ in
            DispatchQueue.main.async {
                if let p = places?.first {
                    let parts = [p.country, p.administrativeArea, p.locality, p.subLocality, p.name].compactMap { $0 }
                    var unique: [String] = []; for part in parts where !unique.contains(part) { unique.append(part) }
                    pinPlace = unique.joined(separator: zh ? "" : ", ")
                } else { pinPlace = zh ? "未知位置" : "Unknown place" }
                message = pinPlace + "\n" + String(format: "%.6f, %.6f", c.latitude, c.longitude)
                if openDetail {
                    let item = MapSearchResult(name: zh ? "已标记位置" : "Marked location", subtitle: pinPlace, latitude: c.latitude, longitude: c.longitude)
                    openPlace(item, moveMap: false); markedDetail = true; sheetLevel = 0
                }
            }
        }
        if openDetail {
            let item = MapSearchResult(name: zh ? "已标记位置" : "Marked location", subtitle: String(format: "%.6f, %.6f", c.latitude, c.longitude), latitude: c.latitude, longitude: c.longitude)
            openPlace(item, moveMap: false); markedDetail = true; sheetLevel = 0
        }
    }
    func recordGaodeToll(title: String) {
        // Title contains the Gaode toll estimate, e.g. "收费62元".
        // Record it once per selection so the toll list fills itself.
        let pattern = "收费([0-9]+)元"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
        let range = NSRange(title.startIndex..., in: title)
        guard let match = regex.firstMatch(in: title, range: range),
              let amountRange = Range(match.range(at: 1), in: title) else { return }
        let amount = String(title[amountRange])
        if amount == "0" { return }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        let entry = formatter.string(from: Date()) + "  " + amount + " 元"
        var records = UserDefaults.standard.stringArray(forKey: "mapTollRecords") ?? []
        if records.first == entry { return }
        records.insert(entry, at: 0)
        UserDefaults.standard.set(Array(records.prefix(100)), forKey: "mapTollRecords")
    }
    func clearPin() { 标记 = nil; pinPlace = ""; message = ""; quakeInfo = ""; route = nil; routeOptions = []; routeDestination = nil; gaodeOptions = []; gaodeChoice = -1; gaodeRouteInfo = "" }
    func locateMe() {
        if UserDefaults.standard.double(forKey: "quake.mapLat") != 0 { let c = CLLocationCoordinate2D(latitude: UserDefaults.standard.double(forKey: "quake.mapLat"), longitude: UserDefaults.standard.double(forKey: "quake.mapLon")); UserDefaults.standard.set(0.0, forKey: "quake.mapLat"); sheetLevel = 0; sheetDragHeight = nil; searchFocused = false; searchActive = false; selectedPlace = nil; markedDetail = false; showHistory = false; markPin(c); quakeInfo = UserDefaults.standard.string(forKey: "quake.mapInfo") ?? ""; moveID += 1; region = MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 2.0, longitudeDelta: 2.0)); return }
        if locationManager.location != nil {
            navRecenterID += 1
        }
    }
    func copyPin() {
        let c = 标记?.coordinate ?? region.center
        UIPasteboard.general.string = String(format: "%.6f, %.6f", c.latitude, c.longitude)
        message = (zh ? "已复制 " : "Copied ") + String(format: "%.6f, %.6f", c.latitude, c.longitude)
    }
    func search() {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return }; showHistory = false; searchHistory.removeAll { $0 == text }; searchHistory.insert(text, at: 0); if searchHistory.count > 20 { searchHistory = Array(searchHistory.prefix(20)) }; UserDefaults.standard.set(searchHistory, forKey: "mapSearchHistory")
        let parts = text.replacingOccurrences(of: "，", with: ",").split(separator: ",")
        if parts.count == 2, let lat = Double(parts[0].trimmingCharacters(in: .whitespaces)), let lon = Double(parts[1].trimmingCharacters(in: .whitespaces)), abs(lat) <= 90, abs(lon) <= 180 {
            let c = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            openPlace(MapSearchResult(name: text, subtitle: String(format: "%.6f, %.6f", c.latitude, c.longitude), latitude: c.latitude, longitude: c.longitude))
            return
        }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.region = searchRegion()
        MKLocalSearch(request: request).start { response, _ in
            DispatchQueue.main.async {
                if let item = response?.mapItems.first {
                    let c = item.placemark.coordinate
                    var parts: [String] = []
                    if let loc = locationManager.location {
                        let km = loc.distance(from: CLLocation(latitude: c.latitude, longitude: c.longitude)) / 1000
                        parts.append(km < 1 ? String(format: zh ? "%.0f 米" : "%.0f m", km * 1000) : String(format: zh ? "%.0f 公里" : "%.0f km", km))
                    }
                    if let title = item.placemark.title, !title.isEmpty { parts.append(title) }
                    openPlace(MapSearchResult(name: item.name ?? text, subtitle: parts.joined(separator: " · "), latitude: c.latitude, longitude: c.longitude))
                } else {
                    message = zh ? "没找到" : "Not found"
                }
            }
        }
    }
}
// MARK: - App 入口

extension UIImage: Identifiable { public var id: ObjectIdentifier { ObjectIdentifier(self) } }
struct TrackChart: View { let values: [Double]; let color: Color; let title: String
    var body: some View { VStack(alignment: .leading, spacing: 2) { Text(title).font(.caption).foregroundColor(Color.white.opacity(0.85)); GeometryReader { g in Path { p in guard values.count > 1, let lo = values.min(), let hi = values.max(), hi > lo else { return }; for i in values.indices { let x = g.size.width * CGFloat(i) / CGFloat(values.count - 1); let y = g.size.height * (1 - CGFloat((values[i] - lo) / (hi - lo))); if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) } } }.stroke(color, lineWidth: 2) }.frame(height: 44) } } }
struct TrackCamera: UIViewControllerRepresentable {
    let done: (UIImage) -> Void
    let cancel: () -> Void

    func makeUIViewController(
        context: Context
    ) -> UIImagePickerController {
        let controller = UIImagePickerController()
        controller.sourceType =
            UIImagePickerController.isSourceTypeAvailable(.camera)
            ? .camera
            : .photoLibrary
        controller.delegate = context.coordinator
        controller.allowsEditing = false
        controller.modalPresentationStyle = .fullScreen
        return controller
    }

    func updateUIViewController(
        _ controller: UIImagePickerController,
        context: Context
    ) {}

    func makeCoordinator() -> Coord {
        Coord(done: done, cancel: cancel)
    }

    final class Coord: NSObject,
        UIImagePickerControllerDelegate,
        UINavigationControllerDelegate {
        let done: (UIImage) -> Void
        let cancel: () -> Void

        init(
            done: @escaping (UIImage) -> Void,
            cancel: @escaping () -> Void
        ) {
            self.done = done
            self.cancel = cancel
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [
                UIImagePickerController.InfoKey: Any
            ]
        ) {
            if let image = info[.originalImage] as? UIImage {
                done(image)
            } else {
                cancel()
            }
        }

        func imagePickerControllerDidCancel(
            _ picker: UIImagePickerController
        ) {
            cancel()
        }
    }
}
