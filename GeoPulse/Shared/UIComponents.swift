// UIComponents.swift
// Extracted from GeoPulse.swift: lines 7306-7958
// Module: 仪表盘、图表、通用视图修饰器与工具

import SwiftUI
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

final class LocationDelegate: NSObject, CLLocationManagerDelegate {
    let onUpdate: (CLLocation) -> Void
    init(onUpdate: @escaping (CLLocation) -> Void) { self.onUpdate = onUpdate }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        onUpdate(loc)
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }
}


struct NeedleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}
func pingFraction(ms: Double) -> Double {
    let ticks: [Double] = [0, 5, 10, 20, 50, 100, 200, 500, 1000, 1500, 2000]
    if ms <= 0 { return 0 }
    for i in 1..<ticks.count {
        if ms <= ticks[i] {
            let t = (ms - ticks[i - 1]) / (ticks[i] - ticks[i - 1])
            return (Double(i - 1) + t) / Double(ticks.count - 1)
        }
    }
    return 1
}
func gaugeFraction(mbps: Double, mbPerSec: Bool) -> Double {
    let ticks: [Double] = mbPerSec ? [0, 1, 2, 3, 5, 10, 25, 50, 80, 120, 500, 1250]
                                   : [0, 5, 20, 100, 200, 500, 1000, 2000, 5000, 10000]
    let v = mbPerSec ? mbps / 8 : mbps
    if v <= 0 { return 0 }
    for i in 1..<ticks.count {
        if v <= ticks[i] {
            let t = (v - ticks[i - 1]) / (ticks[i] - ticks[i - 1])
            return (Double(i - 1) + t) / Double(ticks.count - 1)
        }
    }
    return 1
}
struct GaugeView: View {
    let value: Double
    let unit: String
    let fraction: Double
    let title: String
    let color: Color
    var tickLabels: [Int] {
        if unit == "ms" { return [0, 5, 10, 20, 50, 100, 200, 500, 1000, 1500, 2000] }
        return unit == "MB/s" ? [0, 1, 2, 3, 5, 10, 25, 50, 80, 120, 500, 1250]
                              : [0, 5, 20, 100, 200, 500, 1000, 2000, 5000, 10000]
    }
    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: 0.75)
                .stroke(Color(red: 0.82, green: 0.88, blue: 0.97),
                        style: StrokeStyle(lineWidth: 24, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: 0.75 * max(0.003, min(1, fraction)))
                .stroke(
                    LinearGradient(colors: [color.opacity(0.5), color],
                                   startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 24, lineCap: .round)
                )
                .rotationEffect(.degrees(135))
                .compatAnimation(.easeOut(duration: 0.3), value: fraction)

            ForEach(tickLabels.indices, id: \.self) { idx in
                let tick = tickLabels[idx]
                let frac = Double(idx) / Double(tickLabels.count - 1)
                let angle = (-135 + 270 * frac) * Double.pi / 180
                Text(String(tick))
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(Color.secondary)
                    .offset(x: 92 * sin(angle), y: -92 * cos(angle))
            }

            NeedleShape()
                .fill(Color(red: 0.13, green: 0.15, blue: 0.22))
                .frame(width: 26, height: 190)
                .rotationEffect(.degrees(-135 + 270 * max(0, min(1, fraction))))
                .compatAnimation(.easeOut(duration: 0.3), value: fraction)
            Circle()
                .fill(Color(red: 0.13, green: 0.15, blue: 0.22))
                .frame(width: 30, height: 30)
            VStack(spacing: 2) {
                Text(formatSpeed(value))
                    .font(.system(size: 38, weight: .bold, design: .rounded).monospacedDigit())
                Text(unit)
                    .font(.headline)
                    .foregroundColor(Color.secondary)
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.black)
                    .padding(.top, 4)
            }
            .offset(y: 88)
        }
        .frame(width: 250, height: 250).allowsHitTesting(false)
    }
}

func formatSpeed(_ v: Double) -> String {
    if v >= 100 { return String(format: "%.0f", v) }
    if v >= 10 { return String(format: "%.1f", v) }
    return String(format: "%.2f", v)
}

struct TrendChart: View {
    let download: [Double]
    let upload: [Double]
    let downloadLabel: String
    let uploadLabel: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let maxV = max(1, (download + upload).max() ?? 1) * 1.1
                ZStack {
                    ForEach(0..<4) { i in
                        Path { p in
                            let y = geo.size.height * CGFloat(i) / 3
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1.6)
                    }
                    line(download, size: geo.size, maxV: maxV, color: .blue)
                    line(upload, size: geo.size, maxV: maxV, color: Color(red: 0.0, green: 0.52, blue: 0.14))
                }
            }
            HStack(spacing: 16) {
                legend(downloadLabel, .blue)
                legend(uploadLabel, Color(red: 0.0, green: 0.52, blue: 0.14))
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(Color.secondary)
        }
    }
    private func legend(_ text: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(text)
        }
    }
    private func line(_ values: [Double], size: CGSize, maxV: Double, color: Color) -> some View {
        Path { p in
            for (i, v) in values.enumerated() {
                let x = size.width * CGFloat(i) / CGFloat(max(1, values.count - 1))
                let y = size.height * (1 - CGFloat(v / maxV))
                if i == 0 {
                    p.move(to: CGPoint(x: x, y: y))
                } else {
                    p.addLine(to: CGPoint(x: x, y: y))
                }
            }
        }
        .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
    }
}


struct FrostedSheetBackground: ViewModifier {
    var frosted: Bool = true
    func body(content: Content) -> some View {
        if frosted {


            let glacier = LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0),
                                                  Color(red: 0.0, green: 0.28, blue: 0.85),
                                                  Color(red: 0.45, green: 0.70, blue: 1.0)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
            if #available(iOS 16.4, *) {
                content.presentationBackground(glacier)
            } else {
                content.background(Rectangle().fill(glacier).ignoresSafeArea())
            }
        } else {
            content.background(Color.white.ignoresSafeArea())
        }
    }
}
private struct KeyboardDoneToolbar: ViewModifier {
    let title: String
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 15.0, *) {
            content.toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button {
                        UIApplication.shared.sendAction(
                            #selector(UIResponder.resignFirstResponder),
                            to: nil,
                            from: nil,
                            for: nil
                        )
                    } label: {
                        Text(title)
                            .foregroundColor(.black)
                            .font(.system(size: 20, weight: .bold))
                    }
                }
            }
        } else {
            content
        }
    }
}
struct IQ7: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.presentationMode) private var presentationMode
    @State private var input: String
    @State private var querying = false
    @State private var failed = false
    @State private var result: [(String, String)] = []
    @State private var phoneInput = ""
    @State private var phoneQuerying = false
    @State private var phoneFailed = false
    @State private var phoneResult: [(String, String)] = []
    init(lang: LanguageManager, initialIP: String) {
        self.lang = lang
        _input = State(initialValue: initialIP)
    }
    private func t(_ k: K) -> String { lang.t(k) }
    var body: some View {
        NavigationView {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85), Color(red: 0.45, green: 0.70, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(t(.ipSectionTitle)).font(.system(size:20, weight:.bold)).foregroundColor(.black)
                    HStack {
                        TextField(t(.ipInputHint), text: $input)
                            .keyboardType(.numbersAndPunctuation)
                            .disableAutocorrection(true)
                            .autocapitalization(.none)
                            .font(.system(.body, design: .monospaced))
                        Button { Task { await lookup() } } label: { Text(querying ? t(.querying) : t(.query)).foregroundColor(.black).font(.system(size:20, weight:.bold)).padding(.vertical, 12).padding(.leading, 24).contentShape(Rectangle()) }
                        .disabled(querying || input.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding()
                    .liquidGlassWhite(corner: 16)
                    if failed {
                        Text(t(.queryFailed)).foregroundColor(.red)
                    }
                    if !result.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(result.indices, id: \.self) { i in
                                HStack {
                                    Text(result[i].0).foregroundColor(Color.secondary)
                                    Spacer()
                                    Text(result[i].1)
                                        .multilineTextAlignment(.trailing)
                                        .compatTextSelection()
                                }
                            }
                        }
                        .padding()
                        .liquidGlassWhite(corner: 16)
                    }
                    Text(t(.phoneQueryTitle)).font(.system(size:20, weight:.bold)).foregroundColor(.black)
                    HStack {
                        TextField(t(.phoneInputHint), text: $phoneInput)
                            .keyboardType(.phonePad)
                            .disableAutocorrection(true)
                            .font(.system(.body, design: .monospaced))
                        Button { Task { await lq8() } } label: { Text(phoneQuerying ? t(.querying) : t(.query)).foregroundColor(.black).font(.system(size:20, weight:.bold)).padding(.vertical, 12).padding(.leading, 24).contentShape(Rectangle()) }
                        .disabled(phoneQuerying || phoneInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding()
                    .liquidGlassWhite(corner: 16)
                    if phoneFailed {
                        Text(t(.phoneFailed)).foregroundColor(.red)
                    }
                    if !phoneResult.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(phoneResult.indices, id: \.self) { i in
                                HStack {
                                    Text(phoneResult[i].0).foregroundColor(Color.secondary)
                                    Spacer()
                                    Text(phoneResult[i].1)
                                        .multilineTextAlignment(.trailing)
                                        .compatTextSelection()
                                }
                            }
                        }
                        .padding()
                        .liquidGlassWhite(corner: 16)
                    }
                }
                .padding()
            }
            Button { presentationMode.wrappedValue.dismiss() } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.system(size: 20, weight: .bold)).foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 56).contentShape(Rectangle()) }.background(RoundedRectangle(cornerRadius: 18).fill(Color.blue)).padding(.horizontal).padding(.bottom, 24)
            }
            .onAppear {
                Task { await Self.lp7() }
                Task { await IPR7.load() }
                if !input.isEmpty && result.isEmpty {
                    Task { await lookup() }
                }
            }
        }
        .navigationTitle(t(.ipQueryTitle))
        .navigationBarTitleDisplayMode(.inline)
        .navigationViewStyle(.stack)
        .modifier(KeyboardDoneToolbar(title: t(.done)))
        }
        .modifier(FrostedSheetBackground())
    }
    private func lookup() async {
        let ip = input.trimmingCharacters(in: .whitespaces)
        guard !ip.isEmpty,
              let encoded = ip.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: NCVault.f(16211, ["\(encoded)"])) else { return }
        querying = true
        failed = false
        defer { querying = false }

        // 在线接口优先：离线 ip2region 库会误标城市（如云浮标韶关），离线只作兜底。
        if lang.lang == .zh, let cnURL = URL(string: NCVault.f(16210, ["\(encoded)"])),
           let (cnData, _) = try? await URLSession.shared.compatData(from: cnURL),
           let cnObj = try? JSONSerialization.jsonObject(with: cnData) as? [String: Any],
           let d = cnObj["data"] as? [String: Any],
           let country = d["country"] as? String, !country.isEmpty {
            var rows: [(String, String)] = [("IP", ip)]
            let parts = [d["country"], d["province"], d["city"]]
                .compactMap { $0 as? String }
                .filter { !$0.isEmpty && $0 != "0" }
            rows.append((t(.ipLocation), parts.joined(separator: " · ")))
            if let isp = d["isp"] as? String, !isp.isEmpty, isp != "0" {
                rows.append((t(.isp), isp))
            } else if let (wData, _) = try? await URLSession.shared.compatData(from: url),
                      let wObj = try? JSONSerialization.jsonObject(with: wData) as? [String: Any],
                      let org = wObj["org"] as? String {
                let seg = org.split(separator: " ", maxSplits: 1)
                if seg.count == 2 {
                    rows.append((t(.isp), String(seg[1])))
                    rows.append((t(.asn), String(seg[0])))
                } else {
                    rows.append((t(.isp), org))
                }
            }
            result = rows
            return
        }
        if lang.lang == .zh, let off = await IPR7.lookup(ip), off.0 == "中国" {
            var rows: [(String, String)] = [("IP", ip)]
            let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
            rows.append((t(.ipLocation), parts.joined(separator: " · ")))
            if !off.3.isEmpty && off.3 != "0" {
                rows.append((t(.isp), off.3))
            }
            result = rows
            return
        }

        guard let (data, _) = try? await URLSession.shared.compatData(from: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              obj["ip"] != nil else {

            if let off = await IPR7.lookup(ip) {
                var rows: [(String, String)] = [("IP", ip)]
                let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
                rows.append((t(.ipLocation), parts.joined(separator: " · ")))
                if !off.3.isEmpty && off.3 != "0" {
                    rows.append((t(.isp), off.3))
                }
                result = rows
                return
            }
            failed = true
            result = []
            return
        }
        var rows: [(String, String)] = []
        if let v = obj["ip"] as? String { rows.append(("IP", v)) }
        let ccName = (obj["country"] as? String).flatMap {
            Locale(identifier: lang.lang == .zh ? "zh_CN" : "en_US").localizedString(forRegionCode: $0)
        }
        let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        if !parts.isEmpty { rows.append((t(.ipLocation), parts.joined(separator: " · "))) }
        if let org = obj["org"] as? String {
            let seg = org.split(separator: " ", maxSplits: 1)
            if seg.count == 2 {
                rows.append((t(.isp), String(seg[1])))
                rows.append((t(.asn), String(seg[0])))
            } else {
                rows.append((t(.isp), org))
            }
        }
        result = rows
    }

    private func lq8() async {
        let number = phoneInput.trimmingCharacters(in: .whitespaces)

        let cleaned = number.filter { $0.isNumber || $0 == "+" }
        var domesticNumber: String? = nil
        if cleaned.hasPrefix("+86") {
            domesticNumber = String(cleaned.dropFirst(3))
        } else if cleaned.hasPrefix("0086") {
            domesticNumber = String(cleaned.dropFirst(4))
        } else if !cleaned.hasPrefix("+") && !cleaned.hasPrefix("00") {
            domesticNumber = cleaned
        }

        if domesticNumber == nil && (cleaned.hasPrefix("+") || cleaned.hasPrefix("00")) {
            let digits = number.filter { $0.isNumber }
            let body = number.hasPrefix("00") ? String(digits.dropFirst(2)) : digits
            let codes: [(String, String, String)] = [
                ("852", "中国香港", "Hong Kong"), ("853", "中国澳门", "Macau"),
                ("886", "中国台湾", "Taiwan"), ("86", "中国", "China"),
                ("1", "美国 / 加拿大", "USA / Canada"), ("44", "英国", "United Kingdom"),
                ("81", "日本", "Japan"), ("82", "韩国", "South Korea"),
                ("65", "新加坡", "Singapore"), ("60", "马来西亚", "Malaysia"),
                ("66", "泰国", "Thailand"), ("84", "越南", "Vietnam"),
                ("63", "菲律宾", "Philippines"), ("62", "印度尼西亚", "Indonesia"),
                ("91", "印度", "India"), ("61", "澳大利亚", "Australia"),
                ("64", "新西兰", "New Zealand"), ("49", "德国", "Germany"),
                ("33", "法国", "France"), ("39", "意大利", "Italy"),
                ("34", "西班牙", "Spain"), ("31", "荷兰", "Netherlands"),
                ("41", "瑞士", "Switzerland"), ("46", "瑞典", "Sweden"),
                ("7", "俄罗斯", "Russia"), ("971", "阿联酋", "UAE"),
                ("966", "沙特阿拉伯", "Saudi Arabia"), ("90", "土耳其", "Turkey"),
                ("55", "巴西", "Brazil"), ("52", "墨西哥", "Mexico"),
            ]

            if body.hasPrefix("1"), body.count == 11,
               let usURL = URL(string: NCVault.f(16212, ["\(String(body.dropFirst()))"])),
               let (usData, _) = try? await URLSession.shared.compatData(from: usURL),
               let usObj = try? JSONSerialization.jsonObject(with: usData) as? [String: Any],
               let loc = usObj["location"] as? [String: Any] {
                var rows: [(String, String)] = [(t(.phoneNumber), number)]
                let parts = [loc["city"], loc["state"]]
                    .compactMap { $0 as? String }.filter { !$0.isEmpty }
                if !parts.isEmpty { rows.append((t(.phoneLocation), "美国 · " + parts.joined(separator: " · "))) }
                if let carrier = loc["carrier"] as? String, !carrier.isEmpty {
                    rows.append((t(.isp), carrier))
                }
                if rows.count > 1 {
                    phoneFailed = false
                    phoneResult = rows
                    return
                }
            }
            if let hit = codes.sorted(by: { $0.0.count > $1.0.count })
                .first(where: { body.hasPrefix($0.0) }) {
                phoneFailed = false
                phoneResult = [(t(.phoneNumber), number),
                               (t(.phoneLocation), lang.lang == .zh ? hit.1 : hit.2)]
                return
            }
            phoneFailed = true
            phoneResult = []
            return
        }
        guard let domesticNumber, domesticNumber.count >= 7,
              domesticNumber.allSatisfy({ $0.isNumber }),
              let url = URL(string: NCVault.f(16213, ["\(domesticNumber)"])) else {
            phoneFailed = true
            phoneResult = []
            return
        }
        phoneQuerying = true
        phoneFailed = false
        defer { phoneQuerying = false }
        var rows: [(String, String)] = [(t(.phoneNumber), number)]
        if let (data, _) = try? await URLSession.shared.compatData(from: url),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           (obj[NCVault.s(16214)] as? Int) == 0,
           let d = obj[NCVault.s(16215)] as? [String: Any] {
            let parts = [d["province"], d["city"]]
                .compactMap { $0 as? String }
                .filter { !$0.isEmpty }
            if !parts.isEmpty { rows.append((t(.phoneLocation), parts.joined(separator: " · "))) }
            if let sp = d["sp"] as? String, !sp.isEmpty {
                rows.append((t(.isp), sp))
            }
        }

        if rows.count == 1, let hit = await Self.op7(domesticNumber) {
            rows.append((t(.phoneLocation), hit.0))
            if !hit.1.isEmpty { rows.append((t(.isp), hit.1)) }
        }
        if rows.count == 1 {
            phoneFailed = true
            phoneResult = []
            return
        }
        if lang.lang != .zh {
            rows = rows.map { row in
                var v = row.1
                for (zh, en) in [("广东", "Guangdong"), ("云浮", "Yunfu"), ("移动", "China Mobile"),
                                 ("联通", "China Unicom"), ("电信", "China Telecom"), ("广电", "China Broadnet")] {
                    v = v.replacingOccurrences(of: zh, with: en)
                }
                return (row.0, v)
            }
        }
        phoneResult = rows
    }

    private static var phoneDataCache: Data?
    private static func lp7() async {
        if phoneDataCache != nil { return }
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("phone.dat")
        if let data = try? Data(contentsOf: file), data.count > 100000 {
            phoneDataCache = data
            return
        }
        guard let url = URL(string: NCVault.s(16216)),
              let (data, _) = try? await URLSession.shared.compatData(from: url),
              data.count > 100000 else { return }
        phoneDataCache = data
        try? data.write(to: file)
    }
    private static func op7(_ number: String) async -> (String, String)? {
        guard number.count >= 7, let prefix = Int(number.prefix(7)) else { return nil }
        await lp7()
        guard let data = phoneDataCache, data.count > 8 else { return nil }
        func u32(_ offset: Int) -> Int {
            Int(data[offset]) | Int(data[offset + 1]) << 8
                | Int(data[offset + 2]) << 16 | Int(data[offset + 3]) << 24
        }
        let indexOffset = u32(4)
        let count = (data.count - indexOffset) / 9
        var lo = 0
        var hi = count - 1
        while lo <= hi {
            let mid = (lo + hi) / 2
            let base = indexOffset + mid * 9
            let p = u32(base)
            if p == prefix {
                let recordOffset = u32(base + 4)
                let type = data[base + 8]
                var end = recordOffset
                while end < data.count && data[end] != 0 { end += 1 }
                let text = String(decoding: data[recordOffset..<end], as: UTF8.self)
                let fields = text.split(separator: "|").map(String.init)
                let place = fields.prefix(2).filter { !$0.isEmpty }.joined(separator: " · ")
                let carrier: String
                switch type {
                case 1, 6: carrier = "移动"
                case 2, 5: carrier = "联通"
                case 3, 4: carrier = "电信"
                case 7: carrier = "广电"
                default: carrier = ""
                }
                return (place, carrier)
            }
            if p < prefix { lo = mid + 1 } else { hi = mid - 1 }
        }
        return nil
    }
}

enum IPR7 {
    private static var cache: Data?
    static func load() async {
        if cache != nil { return }
        let file = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ip2region_v4.xdb")
        if let data = try? Data(contentsOf: file), data.count > 1000000 {
            cache = data
            return
        }
        guard let url = URL(string: NCVault.s(16217)),
              let (data, _) = try? await URLSession.shared.compatData(from: url),
              data.count > 1000000 else { return }
        cache = data
        try? data.write(to: file)
    }

    static func lookup(_ ip: String) async -> (String, String, String, String)? {
        let parts = ip.split(separator: ".").compactMap { UInt32($0) }
        guard parts.count == 4, parts.allSatisfy({ $0 <= 255 }) else { return nil }
        await load()
        guard let data = cache, data.count > 256 + 256 * 256 * 8 else { return nil }
        func u32(_ offset: Int) -> UInt32 {
            UInt32(data[offset]) | UInt32(data[offset + 1]) << 8
                | UInt32(data[offset + 2]) << 16 | UInt32(data[offset + 3]) << 24
        }
        let n = (parts[0] << 24) | (parts[1] << 16) | (parts[2] << 8) | parts[3]
        let idx = 256 + (Int(parts[0]) * 256 + Int(parts[1])) * 8
        let sPtr = Int(u32(idx))
        let ePtr = Int(u32(idx + 4))
        guard ePtr >= sPtr, ePtr + 14 <= data.count else { return nil }
        var lo = 0
        var hi = (ePtr - sPtr) / 14
        while lo <= hi {
            let mid = (lo + hi) / 2
            let off = sPtr + mid * 14
            let sip = u32(off)
            let eip = u32(off + 4)
            if n < sip {
                hi = mid - 1
            } else if n > eip {
                lo = mid + 1
            } else {
                let dlen = Int(data[off + 8]) | Int(data[off + 9]) << 8
                let dptr = Int(u32(off + 10))
                guard dptr + dlen <= data.count else { return nil }
                let text = String(decoding: data[dptr..<(dptr + dlen)], as: UTF8.self)
                let f = text.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
                guard f.count >= 4 else { return nil }
                return (f[0], f[1], f[2], f[3])
            }
        }
        return nil
    }
}


extension View {
    @ViewBuilder
    func liquidGlassWhite(corner: CGFloat = 16) -> some View {
        if #available(iOS 99, *) {
            self.background(RoundedRectangle(cornerRadius: corner).fill(.regularMaterial).overlay(RoundedRectangle(cornerRadius: corner).fill(Color.white.opacity(0.30))))
                .overlay(RoundedRectangle(cornerRadius: corner).stroke(Color.white.opacity(0.65), lineWidth: 1).allowsHitTesting(false))
        } else {
            self.liquidGlassLite(corner: corner)
        }
    }

    @ViewBuilder
    func liquidGlassLite(corner: CGFloat = 10) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: corner)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.50), Color.white.opacity(0.28), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.18)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(LinearGradient(colors: [Color.white.opacity(0.85), Color(red: 0.75, green: 0.88, blue: 1.0).opacity(0.45), Color.white.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 3).allowsHitTesting(false)
            )
    }
    @ViewBuilder
    func liquidGlass(corner: CGFloat = 16) -> some View {
        if #available(iOS 99, *) {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: corner).fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: corner)
                        .fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0.30), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.22)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(LinearGradient(colors: [Color.white.opacity(0.9), Color.white.opacity(0.25), Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.45)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5).allowsHitTesting(false)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
        } else {
            self.liquidGlassLite(corner: corner)
        }
    }
}

// MARK: - iOS 14 compatibility helpers
// Newer SF Symbols are blank on older systems, so fall back at runtime.
func compatSymbol(_ name: String, _ fallback: String) -> String {
    UIImage(systemName: name) == nil ? fallback : name
}

extension View {
    @ViewBuilder
    func compatAnimation<V: Equatable>(_ animation: Animation?, value: V) -> some View {
        if #available(iOS 15.0, *) {
            self.animation(animation, value: value)
        } else {
            self.animation(animation)
        }
    }

    @ViewBuilder
    func materialBackground<S: Shape>(in shape: S) -> some View {
        if #available(iOS 15.0, *) {
            self.background(.ultraThinMaterial, in: shape)
        } else {
            self.background(shape.fill(Color.white.opacity(0.82)))
        }
    }

    @ViewBuilder
    func glassCircleBackground() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: .circle)
        } else if #available(iOS 15.0, *) {
            self.background(.ultraThinMaterial, in: Circle())
        } else {
            self.background(Circle().fill(Color.white.opacity(0.82)))
        }
    }

    @ViewBuilder
    func glassCapsuleBackground() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: .capsule)
        } else if #available(iOS 15.0, *) {
            self.background(.ultraThinMaterial, in: Capsule())
        } else {
            self.background(Capsule().fill(Color.white.opacity(0.82)))
        }
    }

    @ViewBuilder
    func compatTextSelection() -> some View {
        if #available(iOS 15.0, *) {
            self.textSelection(.enabled)
        } else {
            self
        }
    }
}

extension URLSession {
    // URLSession async data APIs need iOS 15; this keeps the same
    // behaviour (including task cancellation) on iOS 14.
    func compatData(from url: URL) async throws -> (Data, URLResponse) {
        try await compatData(for: URLRequest(url: url))
    }

    func compatData(for request: URLRequest) async throws -> (Data, URLResponse) {
        let box = CompatDataTaskBox()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let task = dataTask(with: request) { data, response, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let data = data, let response = response {
                        continuation.resume(returning: (data, response))
                    } else {
                        continuation.resume(throwing: URLError(.badServerResponse))
                    }
                }
                box.set(task)
                task.resume()
            }
        } onCancel: {
            box.cancel()
        }
    }
}

private final class CompatDataTaskBox {
    private let lock = NSLock()
    private var task: URLSessionDataTask?
    private var cancelled = false

    func set(_ task: URLSessionDataTask) {
        lock.lock()
        self.task = task
        let shouldCancel = cancelled
        lock.unlock()
        if shouldCancel {
            task.cancel()
        }
    }

    func cancel() {
        lock.lock()
        cancelled = true
        let task = self.task
        lock.unlock()
        task?.cancel()
    }
}
