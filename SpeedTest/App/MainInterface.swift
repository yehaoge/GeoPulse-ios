// MainInterface.swift
// Extracted from GeoPulse.swift: lines 12318-13078
// Module: 主界面与页面组合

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

struct SP7: View {
    @ObservedObject var lang: LanguageManager
    @ObservedObject var engine: ST7
    @ObservedObject var info: NI7
    @Binding var unitRaw: String
    @Binding var nodeRaw: String
    @Binding var showIPQuery: Bool
    @Binding var showNodePicker: Bool
    @Binding var nodeGroupChina: Bool
    @Binding var nodePickerLevel: Int
    private var unit: SpeedUnit { SpeedUnit(rawValue: unitRaw) ?? .mbps }
    private var node: SpeedNode { SpeedNode(rawValue: nodeRaw) ?? .chinaAuto }
    private func t(_ k: K) -> String { lang.t(k) }
    // 紧凑分段切换（比系统 segmented 小一号）
    private func compactSegmented(options: [(String, String)],
                                  selection: Binding<String>) -> some View {
        HStack(spacing: 2) {
            ForEach(options.indices, id: \.self) { i in
                let opt = options[i]
                Button {
                    selection.wrappedValue = opt.0
                } label: {
                    Text(opt.1)
                        .font(.caption.weight(selection.wrappedValue == opt.0 ? .semibold : .regular))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 7).fill(selection.wrappedValue == opt.0
                                    ? Color.white.opacity(0.75) : Color.clear))
                        .foregroundColor(Color.primary)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .frame(width: 132)
        .liquidGlass(corner: 9)
    }
    var body: some View {
        Group {
            ScrollView {
                VStack(spacing: 10) {
                    HStack {
                        Text(lang.lang == .zh ? "网络测速" : "Speed Test").font(.system(size:28, weight:.bold)).foregroundColor(.white)
                        Spacer()
                        Button { info.refresh() } label: {
                            ZStack {
                                RefreshCircleBackground().frame(width: 44, height: 44).allowsHitTesting(false)
                                Image(systemName: "arrow.clockwise").font(.system(size: 20, weight: .bold)).foregroundColor(.black).rotationEffect(.degrees(info.isRefreshing ? 360 : 0)).animation(info.isRefreshing ? .linear(duration: 0.8).repeatForever(autoreverses: false) : .default, value: info.isRefreshing)
                            }.frame(width: 44, height: 44).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    gaugeSection
                    startButton
                    infoCard
                    metricsRow
                    if let detail = engine.errorDetail {
                        Text("\(t(.testFailed)) (\(detail))")
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                    historySection
                }
                .padding(.horizontal)
                .padding(.top, 2)
                .padding(.bottom)
            }
            .background(
                ZStack {
                    LinearGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0), Color(red: 0.0, green: 0.28, blue: 0.85), Color(red: 0.45, green: 0.70, blue: 1.0)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Circle().fill(RadialGradient(colors: [Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.55), Color(red: 0.45, green: 0.70, blue: 1.0).opacity(0.0)], center: .center, startRadius: 0, endRadius: 260)).frame(width: 520, height: 520).offset(x: 220, y: -420)
                    Circle().fill(RadialGradient(colors: [Color(red: 0.60, green: 0.82, blue: 1.0).opacity(0.50), Color(red: 0.60, green: 0.82, blue: 1.0).opacity(0.0)], center: .center, startRadius: 0, endRadius: 280)).frame(width: 560, height: 560).offset(x: -240, y: 480)
                    Circle().fill(RadialGradient(colors: [Color.white.opacity(0.65), Color.white.opacity(0.0)], center: .center, startRadius: 0, endRadius: 210)).frame(width: 420, height: 420).offset(x: -180, y: -80)
                }.ignoresSafeArea().allowsHitTesting(false)
            )
            .navigationBarHidden(true)
        }
        .environment(\.locale, lang.locale)
        .onAppear { info.refresh(); DispatchQueue.main.asyncAfter(deadline: .now() + 2) { info.refresh() } }
        .onChange(of: info.countryCode) { code in
            if code == "CN" { nodeRaw = SpeedNode.chinaAuto.rawValue }
            else if !code.isEmpty { nodeRaw = SpeedNode.cloudflare.rawValue }
        }
        .overlay {
            if showNodePicker {
                ZStack {
                    VStack(spacing: 0) {
                        if nodePickerLevel == 0 {
                            Button {
                                nodeGroupChina = true
                                nodePickerLevel = 1
                            } label: {
                                HStack {
                                    Text(lang.lang == .zh ? "国内节点" : "China Nodes")
                                        .font(.body.weight(.bold))
                                        .foregroundColor(Color.black)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                            }
                            Divider().padding(.leading, 16)
                            Button {
                                nodeGroupChina = false
                                nodePickerLevel = 1
                            } label: {
                                HStack {
                                    Text(lang.lang == .zh ? "全球节点" : "Global Nodes")
                                        .font(.body.weight(.bold))
                                        .foregroundColor(Color.black)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                            }
                        } else {
                            Button {
                                nodePickerLevel = 0
                            } label: {
                                HStack {
                                    Text(nodeGroupChina
                                         ? (lang.lang == .zh ? "国内节点" : "China Nodes")
                                         : (lang.lang == .zh ? "全球节点" : "Global Nodes"))
                                        .font(.body.weight(.bold))
                                        .foregroundColor(Color.black)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(Color.secondary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            Divider()
                            ScrollView {
                                VStack(spacing: 0) {
                                    ForEach(SpeedNode.allCases.filter { $0.isChina == nodeGroupChina }) { n in
                                        Button {
                                            nodeRaw = n.rawValue
                                            showNodePicker = false
                                        } label: {
                                            HStack {
                                                Text(t(n.labelKey))
                                                    .font(.body.weight(.semibold))
                                                    .foregroundColor(Color.black)
                                                Spacer()
                                                if node == n {
                                                    Image(systemName: "checkmark")
                                                        .foregroundColor(.blue)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                        }
                                        Divider().padding(.leading, 16)
                                    }
                                }
                            }
                            .frame(height: 340)
                        }
                    }
                    .frame(width: 300, height: nodePickerLevel == 0 ? 164 : (nodeGroupChina ? 424 : 474), alignment: .top)
                    .background(RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial))
                    
                    .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
                    .transition(.identity)
                    .animation(nil, value: nodePickerLevel)
                    .animation(nil, value: showNodePicker)
                }
            }
        }
    }
    // 网络信息卡片
    private var infoCard: some View {
        VStack(spacing: 10) {
            infoRow("wifi", t(.connection), t(info.connection.key))
            infoRow("network", t(.cellularTech), info.cellularTech)
            infoRow("house", t(.localIP), info.localIP)
            infoRow("network", t(.subnetMask), info.subnetMask)
            infoRow("globe", t(.publicIP), info.publicIP)
            infoRow("network", t(.publicIPv6), info.ipv6)
            infoRow("mappin.and.ellipse", t(.regionNode), "\(info.region) / \(info.node)")
            Button {
                showIPQuery = true
            } label: {
                HStack(spacing: 4) {
                    infoRow("location", t(.ipPhoneQuery), lang.lang == .zh ? info.location : info.locationEn)
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundColor(Color.secondary.opacity(0.6))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fullScreenCover(isPresented: $showIPQuery) { IQ7(lang: lang, initialIP: info.publicIP == "—" ? "" : info.publicIP) }
            infoRow("antenna.radiowaves.left.and.right", t(.isp), lang.lang == .zh ? info.isp : info.ispEn)
        }
        .padding()
        .liquidGlass(corner: 16)
    }
    private func infoRow(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack {
            Image(systemName: icon).frame(width: 24).foregroundColor(.blue)
            Text(label).font(.system(size:20, weight:.bold)).foregroundColor(.black)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .font(.subheadline)
    }
    // 仪表盘
    private var gaugeSection: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 10)
            if engine.phase == .ping {
                GaugeView(value: engine.ping, unit: "ms",
                          fraction: pingFraction(ms: engine.ping),
                          title: t(engine.phase.titleKey), color: engine.phase.color)
            } else {
                // 对数刻度：0–5000 Mbps（弧度按 Mbps 算，数字按所选单位显示）
                let frac = gaugeFraction(mbps: engine.liveSpeed, mbPerSec: unit == .mbps ? false : true)
                GaugeView(value: unit.convert(engine.liveSpeed), unit: unit.label,
                          fraction: frac,
                          title: t(engine.phase.titleKey), color: engine.phase.color)
            }
            if engine.isRunning {
                ProgressView(value: engine.progress)
                    .tint(engine.phase.color)
                    .padding(.horizontal, 40)
            }
            compactSegmented(options: SpeedUnit.allCases.map { ($0.rawValue, $0.label) },
                             selection: $unitRaw)
            Button {
                if showNodePicker {
                    showNodePicker = false
                } else {
                    nodeGroupChina = node.isChina
                    nodePickerLevel = 0
                    showNodePicker = true
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "server.rack")
                    Text(t(node.labelKey))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.primary)
                .frame(minWidth: 220)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(Capsule().fill(LinearGradient(colors: [Color.white.opacity(0.50), Color.white.opacity(0.28), Color(red: 0.55, green: 0.75, blue: 1.0).opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing)))
                .overlay(Capsule().stroke(LinearGradient(colors: [Color.white.opacity(0.85), Color(red: 0.75, green: 0.88, blue: 1.0).opacity(0.45), Color.white.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 3).allowsHitTesting(false))
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(engine.isRunning)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .liquidGlass(corner: 16)
    }
    // 四项指标
    private var metricsRow: some View {
        HStack(spacing: 10) {
            metric(t(.download), unit.convert(engine.download), unit.label, "arrow.down.circle.fill", .blue)
            metric(t(.upload), unit.convert(engine.upload), unit.label, "arrow.up.circle.fill", .green)
            metric(t(.latency), engine.ping, "ms", "bolt.fill", .orange, alwaysShow: engine.phase != .idle)
            metric(t(.jitter), engine.jitter, "ms", "waveform.path", .pink, alwaysShow: engine.phase != .idle)
            metric(t(.loss), engine.loss, "%", "wifi.exclamationmark", .red, alwaysShow: engine.phase != .idle)
        }
    }
    private func metric(_ title: String, _ value: Double, _ unit: String,
                        _ icon: String, _ color: Color, alwaysShow: Bool = false) -> some View {
        MetricTapBounce {
            VStack(spacing: 4) {
                Image(systemName: icon).foregroundColor(color)
                Text(value > 0 || alwaysShow ? formatSpeed(value) : "—")
                    .font(.headline).monospacedDigit().foregroundColor(.primary)
                Text(unit).font(.system(size: 13)).foregroundColor(Color.white)
                Text(title).font(.system(size: 15)).foregroundColor(Color.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .liquidGlass(corner: 14)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
    }
    // 开始按钮
    private var startButton: some View {
        Button {
            if engine.isRunning {
                engine.stop()
            } else {
                info.refresh()
                Task { await engine.start(ip: info.publicIP, node: node) }
            }
        } label: {
            Text(engine.isRunning ? t(.stop) : (engine.phase == .done ? t(.again) : t(.start)))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: engine.isRunning ? [Color.red.opacity(0.75), Color.red] : [Color(red: 0.35, green: 0.65, blue: 1.0), Color(red: 0.0, green: 0.35, blue: 0.95)], startPoint: .top, endPoint: .bottom)))
                .contentShape(RoundedRectangle(cornerRadius: 28))
                .shadow(color: Color.blue.opacity(0.25), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
    // 历史记录
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(t(.history)).font(.headline)
                Spacer()
                if !engine.history.isEmpty {
                    Button(t(.clear), role: .destructive) { engine.clearHistory() }
                        .font(.subheadline)
                }
            }
            if engine.history.isEmpty {
                Text(t(.noHistory))
                    .font(.subheadline)
                    .foregroundColor(Color.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                if engine.history.count >= 2 {
                    let items = Array(engine.history.prefix(20).reversed())
                    TrendChart(download: items.map { unit.convert($0.download) },
                               upload: items.map { unit.convert($0.upload) },
                               downloadLabel: "\(t(.download)) (\(unit.label))",
                               uploadLabel: "\(t(.upload)) (\(unit.label))")
                        .frame(height: 170)
                }
                statsView
                ForEach(engine.history) { r in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(r.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened)
                                .locale(lang.locale)))
                            .font(.system(size:20, weight:.bold))
                        HStack(alignment: .top, spacing: 0) {
                            VStack(alignment: .center, spacing: 1) {
                                Label(formatSpeed(unit.convert(r.download)), systemImage: "arrow.down")
                                Text(unit.label).font(.system(size: 11, weight: .semibold)).offset(x: 12)
                            }
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            VStack(alignment: .center, spacing: 1) {
                                Label(formatSpeed(unit.convert(r.upload)), systemImage: "arrow.up")
                                Text(unit.label).font(.system(size: 11, weight: .semibold)).offset(x: 12)
                            }
                            .foregroundColor(Color(red: 0.0, green: 0.52, blue: 0.14))
                            .frame(maxWidth: .infinity)
                            VStack(alignment: .center, spacing: 1) {
                                Label(String(format: "%.0f", r.ping), systemImage: "bolt")
                                Text("ms").font(.system(size: 11, weight: .semibold)).offset(x: 12)
                            }
                            .foregroundColor(.orange)
                            .frame(maxWidth: .infinity)
                            VStack(alignment: .center, spacing: 1) {
                                Label(String(format: "%.1f", r.jitter), systemImage: "waveform.path")
                                Text("ms").font(.system(size: 11, weight: .semibold)).offset(x: 12)
                            }
                            .foregroundColor(.pink)
                            .frame(maxWidth: .infinity)
                            if let loss = r.loss {
                                VStack(alignment: .center, spacing: 1) {
                                    Label(String(format: "%.0f", loss), systemImage: "wifi.exclamationmark")
                                    Text("%").font(.system(size: 11, weight: .semibold)).offset(x: 12)
                                }
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                        .labelStyle(.titleAndIcon)
                        if let dn = r.downloadNode, let un = r.uploadNode {
                            Group {
                                Label(lang.lang == .zh ? "下载节点" : "Download node", systemImage: "arrow.down")
                                    .foregroundColor(Color(red: 0.0, green: 0.48, blue: 1.0))
                                Text(dn)
                                    .foregroundColor(Color(red: 0.0, green: 0.48, blue: 1.0))
                                Label(lang.lang == .zh ? "上传节点" : "Upload node", systemImage: "arrow.up")
                                    .foregroundColor(Color(red: 0.0, green: 0.43, blue: 0.16))
                                Text(un)
                                    .foregroundColor(Color(red: 0.0, green: 0.43, blue: 0.16))
                                if let ln = r.latencyNode {
                                    Label(lang.lang == .zh ? "延迟节点" : "Latency node", systemImage: "bolt")
                                        .foregroundColor(Color.orange)
                                    Text(ln)
                                        .foregroundColor(Color.orange)
                                }
                            }
                            .font(.system(size: 13, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        }
                        HStack(spacing: 16) {
                            Text("\(t(.ipPrefix))\(r.ip)")
                                .font(.system(size: 15))
                                .foregroundColor(Color.secondary)
                            Spacer()
                            if let mr = r.modeRaw, let m = SpeedNode(rawValue: mr) {
                                Text("\(lang.lang == .zh ? "模式" : "Mode")：\(t(m.labelKey))")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(Color(red: 0.24, green: 0.24, blue: 0.24))
                            }
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .liquidGlass(corner: 10)
                    .contextMenu {
                        Button(t(.deleteItem), role: .destructive) { engine.deleteResult(r) }
                    }
                }
            }
        }
        .padding()
        .liquidGlass(corner: 16)
    }
    // 历史对比：最高 / 最低 / 平均 + 稳定性
    private var statsView: some View {
        let downs = engine.history.map { $0.download }
        let ups = engine.history.map { $0.upload }
        let ratio = (downs.min() ?? 0) / max(downs.max() ?? 1, 0.001)
        let (stableKey, stableColor): (K, Color) =
            ratio >= 0.8 ? (.stableGood, Color(red: 0.0, green: 0.52, blue: 0.14)) :
            ratio >= 0.5 ? (.stableOk, .orange) : (.stableBad, .red)
        return VStack(spacing: 8) {
            statRow(t(.download), .blue, downs)
            statRow(t(.upload), Color(red: 0.0, green: 0.52, blue: 0.14), ups)
            HStack {
                Text(t(.stability)).foregroundColor(Color.secondary)
                Spacer()
                Text(t(stableKey)).fontWeight(.semibold).foregroundColor(stableColor)
            }
            .font(.subheadline)
        }
        .padding(10)
        .liquidGlass(corner: 10)
    }
    private func statRow(_ label: String, _ color: Color, _ values: [Double]) -> some View {
        HStack(spacing: 12) {
            Text(label).fontWeight(.semibold).foregroundColor(color)
            Spacer()
            Text("\(t(.statsMax)) \(formatSpeed(unit.convert(values.max() ?? 0)))")
            Text("\(t(.statsMin)) \(formatSpeed(unit.convert(values.min() ?? 0)))")
            Text("\(t(.statsAvg)) \(formatSpeed(unit.convert(values.reduce(0, +) / Double(max(values.count, 1)))))")
            Text(unit.label).foregroundColor(Color.secondary)
        }
        .font(.system(size: 15, weight: .semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }
}
struct ContentView: View {
    @StateObject private var engine = ST7()
    @StateObject private var info = NI7()
    @StateObject private var lang = LanguageManager()
    @ObservedObject private var navMgr = MN7.shared
    @State private var unitRaw = SpeedUnit.mbps.rawValue
    @AppStorage("speed.node") private var nodeRaw = SpeedNode.chinaAuto.rawValue
    @State private var showAbout = false
    @State private var showLanguage = false
    @State private var showLockScreen = false
    @State private var showNotify = false
    @State private var selectedTab = 0
    @AppStorage("feature.quakeNotify") private var quakeNotify = true
    @AppStorage("feature.lockScreen") private var lockScreen = true
    @AppStorage("feature.lockCompass") private var lockCompass = true
    @AppStorage("feature.lockLevel") private var lockLevel = true
    @AppStorage("feature.lockSpeed") private var lockSpeed = true
    @AppStorage("feature.lockAltitude") private var lockAltitude = true
    @AppStorage("feature.lockPressure") private var lockPressure = true
    @AppStorage("feature.lockCoords") private var lockCoords = false
    @AppStorage("feature.lockPlace") private var lockPlace = true
    @AppStorage("feature.lockWeather") private var lockWeather = true
    @AppStorage("feature.dynamicIsland") private var dynamicIsland = false
    @AppStorage("feature.islandCoords") private var islandCoords = false
    @AppStorage("feature.islandSpeed") private var islandSpeed = true
    @AppStorage("feature.smallIsland") private var smallIsland = false
    @AppStorage("feature.smallSpeed") private var smallSpeed = true
    @AppStorage("feature.smallMode") private var smallMode = 0
    @AppStorage("feature.islandLevel") private var islandLevel = false
    @AppStorage("feature.islandAltitude") private var islandAltitude = true
    @AppStorage("feature.islandPressure") private var islandPressure = true
    @AppStorage("feature.islandPlace") private var islandPlace = false
    @State private var islandError = ""
    @State private var islandStatus = ""
    @State private var showDisclaimer = false
    @State private var showLicense = false
    @State private var showIntro = false
    @AppStorage("autoCheckUpdate") private var autoCheckUpdate = true
    @State private var showIPQuery = false
    @State private var showNodePicker = false
    @State private var showCompass = false
    @State private var nodeGroupChina = true
    @State private var nodePickerLevel = 0
    @State private var updateURL = ""
    @State private var showUpdate = false
    @State private var updateVersion = ""
    @State private var updateNotes = ""
    @State private var showLatest = false
    private var unit: SpeedUnit { SpeedUnit(rawValue: unitRaw) ?? .mbps }
    private var node: SpeedNode { SpeedNode(rawValue: nodeRaw) ?? .chinaAuto }
    private func t(_ k: K) -> String { lang.t(k) }
    var body: some View {
        ZStack(alignment:.bottom) { TabView(selection: $selectedTab) {
            QP7(lang: lang).tag(0)
                .tabItem { Label(lang.lang == .zh ? "地震" : "Quake", systemImage: "exclamationmark.triangle.fill") }
            CV7(lang: lang, placeText: lang.lang == .zh ? info.place : info.placeEn).tag(1)
                .tabItem { Label(lang.lang == .zh ? "指南针" : "Compass", systemImage: "location.north.fill") }
            speedBody.tag(2)
                .tabItem { Label(lang.lang == .zh ? "测速" : "Speed", systemImage: "gauge.with.dots.needle.33percent") }
            MP7(zh: lang.lang == .zh).tag(3)
                .modifier(TabBarHidden(hidden: navMgr.navigating))
                .tabItem { Label(lang.lang == .zh ? "地图" : "Map", systemImage: "map.fill") }
            aboutSheet.tag(4)
                .tabItem { Label(lang.lang == .zh ? "设置" : "Settings", systemImage: "gearshape.fill") }
        }; if UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0 && !navMgr.navigating { HStack { ForEach([(0,"地震","exclamationmark.triangle.fill"),(1,"指南针","location.north.fill"),(2,"测速","gauge.with.dots.needle.33percent"),(3,"地图","map.fill"),(4,"设置","gearshape.fill")], id:\.0) { it in Button { selectedTab = it.0 } label: { VStack(spacing:2) { Image(systemName: it.2).font(.title3); Text(it.1).font(.caption2) }.foregroundColor(selectedTab == it.0 ? .blue : .gray).frame(maxWidth:.infinity) } } }.padding(.vertical,10).background(RoundedRectangle(cornerRadius:28).fill(Color.white.opacity(0.92)).shadow(color:.black.opacity(0.15), radius:12)).padding(.horizontal,16).padding(.bottom,12) } }
        .onChange(of: navMgr.navigating) { navigating in
            func hideTabBars(_ view: UIView) { for sub in view.subviews { if let bar = sub as? UITabBar { bar.isHidden = navigating || (UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0) }; hideTabBars(sub) } }
            DispatchQueue.main.async { UIApplication.shared.windows.forEach { hideTabBars($0) } }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("quakeShowMap"))) { _ in selectedTab = 3; DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { NotificationCenter.default.post(name: Notification.Name("quakeLocate"), object: nil) } }
        .onChange(of: selectedTab) { t in AppDelegate.mask = t == 3 ? .allButUpsideDown : .portrait; if #available(iOS 16.0, *) { UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.requestGeometryUpdate(.iOS(interfaceOrientations: AppDelegate.mask)) }; if t != 3 { UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation") } }
        .onAppear { if UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0 { UITabBar.appearance().isHidden = true }; if autoCheckUpdate { checkUpdate() } }
            .fullScreenCover(isPresented: $showLanguage) {
            ZStack { Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea()
            ScrollView(showsIndicators: true) {
            VStack(alignment: .leading, spacing: 16) {
                HStack { Button { showLanguage = false } label: { Image(systemName: "chevron.left").font(.system(size:20, weight:.bold)).foregroundColor(.black).frame(width: 44, height: 44).background(Circle().fill(Color.white)) }; Spacer() }
                Text(lang.lang == .zh ? "语言" : "Language").font(.system(size:20, weight:.bold))
                Button { lang.setting = .system } label: { HStack { Image(systemName: "globe").foregroundColor(.gray); VStack(alignment: .leading) { Text(t(.langSystem)).foregroundColor(.black); Text(lang.lang == .zh ? "中文" : "English").foregroundColor(.gray) }; Spacer(); if lang.setting == .system { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white)) }
                VStack(spacing: 0) {
                    Button { lang.setting = .zh } label: { HStack { Text("🇨🇳"); VStack(alignment: .leading) { Text("简体中文").foregroundColor(.black); Text("中文").foregroundColor(.gray) }; Spacer(); if lang.setting == .zh { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding() }
                    Divider()
                    Button { lang.setting = .en } label: { HStack { Text("🇺🇸"); VStack(alignment: .leading) { Text("English").foregroundColor(.black); Text(lang.lang == .zh ? "英文" : "English").foregroundColor(.gray) }; Spacer(); if lang.setting == .en { Image(systemName: "checkmark").foregroundColor(.blue) } }.padding() }
                }.background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Spacer()
            }.padding() }
            }
        }
            .sheet(isPresented: $showAbout) {
                aboutSheet
            }
        .alert(isPresented: $showLatest) {
            Alert(title: Text(lang.lang == .zh ? "当前已是最新版本" : "You are up to date"),
                  dismissButton: .default(Text(lang.lang == .zh ? "关闭" : "Close")))
        }
        .sheet(isPresented: $showUpdate) {
            UpdatePageView(zh: lang.lang == .zh, version: updateVersion, notes: updateNotes,
                           link: updateURL.isEmpty ? NCVault.s(16232) : updateURL)
        }
    }
    private func checkUpdate(manual: Bool = false) {
        guard let url = URL(string: NCVault.s(16233)) else { return }
        var req = URLRequest(url: url, timeoutInterval: 10)
        req.setValue("Netcompass", forHTTPHeaderField: "User-Agent")
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = obj["tag_name"] as? String else {
                if manual { DispatchQueue.main.async { showLatest = true } }
                return
            }
            let latest = tag.replacingOccurrences(of: "v", with: "")
            let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.1.3"
            let a = latest.split(separator: ".").map { Int($0) ?? 0 }
            let b = current.split(separator: ".").map { Int($0) ?? 0 }
            var newer = false
            for i in 0..<max(a.count, b.count) {
                let x = i < a.count ? a[i] : 0
                let y = i < b.count ? b[i] : 0
                if x != y { newer = x > y; break }
            }
            if newer {
                DispatchQueue.main.async {
                    updateVersion = latest
                    updateNotes = obj["body"] as? String ?? ""
                    updateURL = obj["html_url"] as? String ?? NCVault.s(16232)
                    showUpdate = true
                }
            } else if manual {
                DispatchQueue.main.async { showLatest = true }
            }
        }.resume()
    }
    private var speedBody: some View {
        SP7(lang: lang, engine: engine, info: info,
                      unitRaw: $unitRaw, nodeRaw: $nodeRaw,
                      showIPQuery: $showIPQuery, showNodePicker: $showNodePicker,
                      nodeGroupChina: $nodeGroupChina, nodePickerLevel: $nodePickerLevel)
    }
    private func ax7(_ i: Int, _ c: Int) -> String {
        let v = NCVault.s(i)
        var x = 0
        for (j, b) in v.utf8.enumerated() { x = (x + (j + 1) * Int(b)) % 1000003 }
        return x == c ? v : "about:blank"
    }
    // 关于页面（右上角 ⓘ 按钮）
    private var aboutSheet: some View {
        ScrollView(showsIndicators: true) {
        VStack(spacing: 16) {
            Spacer().frame(height: 8)
            ZStack {
                Text(lang.lang == .zh ? "设置" : "Settings").font(.headline)
            }
                    Text(lang.lang == .zh ? "通用" : "General").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Button { showLanguage = true } label: { HStack { HStack(spacing: 10) { ZStack { Circle().fill(Color.blue).frame(width: 36, height: 36); Image(systemName: "globe").foregroundColor(.white).font(.system(size: 20)) }; Text(lang.lang == .zh ? "语言" : "Language") }.foregroundColor(.primary); Spacer(); Text(lang.setting == .system ? t(.langSystem) : (lang.setting == .zh ? "中文" : "English")).foregroundColor(.gray); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        Button { showLockScreen = true } label: { HStack { HStack(spacing: 10) { ZStack { Circle().fill(Color(red: 0.45, green: 0.45, blue: 1)).frame(width: 36, height: 36); Image(systemName: "iphone").foregroundColor(.white).font(.system(size: 16)) }; Text(lang.lang == .zh ? "显示" : "Display") }.foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(lang.lang == .zh ? "开发者" : "Developer").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Link(destination: URL(string: ax7(16229, 47261))!) { HStack { Label(t(.authorQQ), systemImage: "paperplane").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Link(destination: URL(string: ax7(16230, 92343))!) { HStack { Label(t(.supportAuthor), systemImage: "heart").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Link(destination: URL(string: "mailto:" + ["17498","24662"].joined() + "@" + ["qq","com"].joined(separator: "."))!) { HStack { Label(lang.lang == .zh ? "联系邮件" : "Contact Email", systemImage: "envelope").foregroundColor(.blue); Spacer(); Text(["17498","24662"].joined() + "@" + ["qq","com"].joined(separator: ".")).foregroundColor(.gray) }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(t(.about)).foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(uiImage: UIImage(named: "AppIcon60x60") ?? UIImage()).resizable().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(t(.title)); Text((lang.lang == .zh ? "版本号：" : "Version: ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.1.9")).foregroundColor(.gray)
                            }
                        }
                        Divider()
                        Button { checkUpdate(manual: true) } label: { HStack { Text(lang.lang == .zh ? "检查更新" : "Check for Updates").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        HStack { Text(lang.lang == .zh ? "自动检查更新" : "Auto Check Updates"); Spacer(); Toggle("", isOn: $autoCheckUpdate).labelsHidden().tint(.black) }
                        Divider()
                        Link(destination: URL(string: NCVault.s(16234))!) { HStack { Text(lang.lang == .zh ? "项目与更新" : "Project & Updates").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        Button { showIntro = true } label: { HStack { Text(lang.lang == .zh ? "查看详细介绍" : "View Detailed Introduction").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        Button { showDisclaimer = true } label: { HStack { Text(lang.lang == .zh ? "查看完整免责声明" : "View Full Disclaimer").foregroundColor(.primary); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Button { showLicense = true } label: { HStack { Text(lang.lang == .zh ? "许可证" : "License").foregroundColor(.primary); Spacer(); Text("GPL-3.0").foregroundColor(.gray); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 110)
        }
        .background(Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea())
        .fullScreenCover(isPresented: $showLockScreen) { lockScreenSheet }
        .fullScreenCover(isPresented: $showDisclaimer) { disclaimerSheet }
        .fullScreenCover(isPresented: $showIntro) { introSheet }
        .fullScreenCover(isPresented: $showLicense) { NavigationView { ScrollView { Text(lang.lang == .zh ? "GeoPulse 使用 GNU 通用公共许可证第 3 版（GPL-3.0）。\n\n你可以自由使用、复制、修改和发布本软件，但修改后发布时必须公开源代码，并继续使用 GPL-3.0 许可证。\n\n本软件按原样提供，不提供任何担保。\n\n完整许可证文本见项目仓库的 LICENSE 文件。" : "GeoPulse is licensed under the GNU General Public License v3.0 (GPL-3.0).\n\nYou may use, copy, modify and distribute this software, but modified versions must be released with source code under GPL-3.0.\n\nThis software is provided as-is, without warranty.\n\nSee the LICENSE file in the project repository for the full text.").padding() }.navigationTitle(lang.lang == .zh ? "许可证" : "License") } .safeAreaInset(edge: .bottom) { VStack(spacing: 0) { Divider(); Button { showLicense = false } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 16).background(RoundedRectangle(cornerRadius: 28).fill(Color.red.opacity(0.12))) }.padding(.horizontal, 24).padding(.vertical, 16) }.background(Color.white) } }
    }
    private func toggleDynamicIsland(_ on: Bool) { CM7.shared.start()
        if #available(iOS 16.2, *) {
            #if canImport(ActivityKit)
            if on {
                if !ActivityAuthorizationInfo().areActivitiesEnabled { islandError = lang.lang == .zh ? "系统实时活动没开，去设置里打开 GeoPulse 的实时活动" : "Live Activities are off in Settings"; return }
                let attrs = CompassAttributes()
                let state = CompassAttributes.ContentState(heading: 0, direction: lang.lang == .zh ? "北" : "N", level: UserDefaults.standard.bool(forKey: "compass.tubeLevel") ? "管式" : "牛眼")
                Task { @MainActor in for a in Activity<CompassAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }; do { _ = try Activity<CompassAttributes>.request(attributes: attrs, content: .init(state: state, staleDate: Date().addingTimeInterval(3600))); islandStatus = lang.lang == .zh ? "已开启" : "On" } catch { islandError = error.localizedDescription } }
            } else {
                islandStatus = ""; Task { for a in Activity<CompassAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) } }
            }
            #endif
        }
    }
    private var lockScreenSheet: some View {
        ZStack { Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea()
            ScrollView(showsIndicators: true) { VStack(alignment: .leading, spacing: 16) {
                HStack { Button { showLockScreen = false } label: { Image(systemName: "chevron.left").font(.system(size:20, weight:.bold)).foregroundColor(.black).frame(width: 44, height: 44).background(Circle().fill(Color.white)) }; Spacer() }
                Text(lang.lang == .zh ? "显示" : "Display").font(.system(size:20, weight:.bold))
                VStack(alignment: .leading, spacing: 8) { HStack { Text(lang.lang == .zh ? "显示开关" : "Display"); Spacer(); Toggle("", isOn: Binding(get: { lockScreen }, set: { v in lockScreen = v; dynamicIsland = v; toggleDynamicIsland(v) })).labelsHidden().tint(.black) }; Text(lang.lang == .zh ? "支持灵动岛和锁屏实时活动" : "Supports Dynamic Island and Lock Screen Live Activity").foregroundColor(.gray) }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Text(lang.lang == .zh ? "灵动岛和锁屏显示" : "Lock Screen Content").foregroundColor(.gray)
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Text(lang.lang == .zh ? "海拔显示" : "Show Altitude"); Spacer(); Toggle("", isOn: Binding(get: { lockAltitude }, set: { lockAltitude = $0; CM7.shared.pushIsland() })).labelsHidden().tint(.black) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "气压显示" : "Show Pressure"); Spacer(); Toggle("", isOn: Binding(get: { lockPressure }, set: { lockPressure = $0; CM7.shared.pushIsland() })).labelsHidden().tint(.black) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "经纬度显示" : "Show Coordinates"); Spacer(); Toggle("", isOn: Binding(get: { lockCoords }, set: { lockCoords = $0; CM7.shared.pushIsland() })).labelsHidden().tint(.black) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "位置显示" : "Show Place"); Spacer(); Toggle("", isOn: Binding(get: { lockPlace }, set: { lockPlace = $0; CM7.shared.pushIsland() })).labelsHidden().tint(.black) }
                }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Text(lang.lang == .zh ? "小岛显示" : "Small Island").foregroundColor(.gray)
                VStack(alignment: .leading, spacing: 8) { Button { smallMode = 0 } label: { HStack { Text(lang.lang == .zh ? "指南针显示" : "Show Compass").foregroundColor(.black); Spacer(); if smallMode == 0 { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.black) } }.contentShape(Rectangle()) }; Divider(); Button { smallMode = 1 } label: { HStack { Text(lang.lang == .zh ? "速度显示" : "Show Speed").foregroundColor(.black); Spacer(); if smallMode == 1 { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.black) } }.contentShape(Rectangle()) }; Divider(); Button { smallMode = 2 } label: { HStack { Text(lang.lang == .zh ? "指南针 / 速度显示" : "Compass / Speed").foregroundColor(.black); Spacer(); if smallMode == 2 { Image(systemName: "checkmark").font(.system(size:20, weight:.bold)).foregroundColor(.black) } }.contentShape(Rectangle()) } }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
            }.padding(.horizontal).padding(.top, 8).padding(.bottom, 110)
            } }
        }
    // 详细介绍页面
    private var introSheet: some View {
        let sections: [(String, String)] = lang.lang == .zh ? [
            ("1. 软件性质", "GeoPulse（地脉）是第三方工具，本身不提供网络、地图、天气或地震监测服务。"),
            ("2. 数据来源", "测速节点、地图、天气、地震等数据来自第三方公开来源，仅供参考，准确性和及时性不作保证。软件将联网完成测速、查询、导航和地震信息获取。"),
            ("3. 地震预警", "地震预警受网络、定位、系统权限和数据源延迟影响，可能延迟、漏报或误报，不能代替官方预警和应急信息，请以官方发布为准。"),
            ("4. 导航安全", "导航与轨迹仅供参考。驾驶时请遵守交通法规，注意安全，不要操作手机。"),
            ("5. 版权与用途", "本项目使用 GPL-3.0 许可证，修改后发布必须公开源代码。请遵守当地法律法规，禁止违规使用。"),
            ("6. 隐私", "开发者不会主动收集用户数据；定位、IP 查询等信息仅在设备本地或请求过程中临时使用，紧急联系人只保存在本机。"),
            ("7. 免责", "本软件按“现状”提供，在法律允许范围内，开发者不对使用本软件带来的任何损失负责。"),
            ("8. 其他", "如内容涉及侵权，请联系我，核实后及时删除。")
        ] : [
            ("1. Nature of the App", "GeoPulse is a third-party tool and does not itself provide network, map, weather or earthquake monitoring services."),
            ("2. Data Sources", "Speed test nodes, map, weather, earthquake and other data come from third-party public sources and are for reference only; accuracy and timeliness are not guaranteed. The app connects to the network for speed tests, lookups, navigation and earthquake information."),
            ("3. Earthquake Alerts", "Earthquake alerts may be delayed, missed or false due to network, location, system permissions and data-source latency, and cannot replace official warnings or emergency information."),
            ("4. Navigation Safety", "Navigation and tracks are for reference only. Obey traffic laws, drive safely and do not operate your phone while driving."),
            ("5. Copyright & Use", "This project is licensed under GPL-3.0. Modified versions must be released with source code. Please comply with local laws and regulations; unlawful use is prohibited."),
            ("6. Privacy", "The developer does not actively collect user data. Location, IP lookup and related information are used only on the device or temporarily during requests. Emergency contacts are stored only on this device."),
            ("7. Disclaimer", "This app is provided \"as is\". To the extent permitted by law, the developer is not liable for any loss arising from its use."),
            ("8. Other", "If any content infringes your rights, please contact me and it will be removed promptly after verification.")
        ] : [
            ("Earthquake", "China Earthquake Networks Center and USGS data, selectable and custom alert distance, countdown, sound, vibration, Dynamic Island, lock-screen Live Activity and notifications, safety tips, emergency-contact SMS, records stored only on device."),
            ("Speed Test", "Up to 10000 Mbps (10 Gbps), download, upload, latency, jitter and packet loss tests, domestic and global nodes in 190 countries/regions and 14794 lines with fastest-route selection, 48 download and 48 upload connections, Mbps / MB/s switching, history and trend chart."),
            ("Compass", "Apple-style dial, sixteen-point direction, target-direction lock, bullseye/tube level, sunrise/sunset direction and times, current sun position, moonrise/moonset and phase, golden hour, true/magnetic north and declination, altitude, pressure, location accuracy, GPS coordinates, place (online first, offline available), tap to copy coordinates and place, GPS speed (km/mi switching), weather (NMC in China, Open-Meteo abroad, with humidity, wind and rainfall, air quality from China national monitoring stations, UV index and feels-like temperature from Open-Meteo)."),
            ("Map", "Apple-style map with place and coordinate search, voice dictation, Siri Suggestions, recent searches, pinned home/work places, marked locations, place details, Explore/Driving/Transit/Satellite modes, driving and walking route choices and navigation with automatic rerouting, voice guidance, overspeed alerts, night mode, parking and service-area icons, share ETA, speed-camera and traffic-light reminders, speed limit, traffic and destination weather with rain alerts, track recording, trip records, guides/favourites, compass and speed badges, landscape side panel, GCJ-02 coordinates in mainland China and WGS-84 in Hong Kong, Macau, Taiwan and abroad."),
            ("Lookup", "IP and phone number lookup with offline support and international country-code recognition."),
            ("More", "Earthquake / Compass / Speed / Map / Settings tabs, cobalt liquid-glass interface, Chinese/English switching, Dynamic Island display (expanded toggles for direction, level, speed, altitude, pressure, coordinates and place, coordinates and place off by default; compact compass, speed or compass/speed checkmark modes; automatic support detection), iOS 15 and above.")
        ]
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(uiImage: UIImage(named: "AppIcon60x60") ?? UIImage()).resizable().frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 18))
                    Text(lang.lang == .zh ? "详细介绍" : "Introduction").font(.system(size:20, weight:.bold))
                    ForEach(sections.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(sections[i].0).font(.headline)
                            Text(sections[i].1).foregroundColor(.gray)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            Button { showIntro = false } label: {
                Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.blue)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 28).fill(Color.blue.opacity(0.12)))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color.white.ignoresSafeArea())
    }
    // 免责声明页面
    private var disclaimerSheet: some View {
        let sections: [(String, String)] = lang.lang == .zh ? [
            ("1. 软件性质", "GeoPulse 是第三方网络测速工具，本身不提供网络服务。"),
            ("2. 测速节点", "测速节点取自公开第三方来源，软件将联网完成测速。"),
            ("3. 版权与用途", "本项目使用 GPL-3.0 许可证，修改后发布必须公开源代码。请遵守当地网络相关法律法规，禁止违规使用。"),
            ("4. 隐私", "开发者不会主动收集用户数据；定位、IP 查询等相关信息仅在设备本地或测速请求过程临时使用。"),
            ("5. 免责", "本软件按“现状”提供，在法律允许范围内，开发者不对使用本软件带来的任何损失负责。"),
            ("6. 其他", "如节点链接涉及侵权，请联系我，核实后及时删除。")
        ] : [
            ("1. Nature of the App", "GeoPulse is a third-party network speed test tool and does not itself provide network services."),
            ("2. Test Nodes", "Test nodes come from public third-party sources. The app connects to the network to perform speed tests."),
            ("3. Copyright & Use", "This project is licensed under GPL-3.0. Modified versions must be released with source code. Please comply with local network laws and regulations; unlawful use is prohibited."),
            ("4. Privacy", "The developer does not actively collect user data. Location, IP lookup and related information are used only on the device or temporarily during speed test requests."),
            ("5. Disclaimer", "This app is provided \"as is\". To the extent permitted by law, the developer is not liable for any loss arising from its use."),
            ("6. Other", "If any node link infringes your rights, please contact me and it will be removed promptly after verification.")
        ]
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "exclamationmark.shield").font(.largeTitle).foregroundColor(.red)
                    Text(lang.lang == .zh ? "免责声明" : "Disclaimer").font(.system(size:20, weight:.bold))
                    Text(lang.lang == .zh ? "使用 GeoPulse 前请阅读以下条款，点按“同意并继续”即表示接受。" : "Please read the following terms before using GeoPulse. Tapping \"Agree and Continue\" means you accept them.").foregroundColor(.gray)
                    ForEach(sections.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(sections[i].0).font(.headline)
                            Text(sections[i].1).foregroundColor(.gray)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            Button { showDisclaimer = false } label: {
                Text(lang.lang == .zh ? "同意并继续" : "Agree and Continue").font(.headline).foregroundColor(.red)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 28).fill(Color.red.opacity(0.12)))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color.white.ignoresSafeArea())
    }
}
// rebuild
