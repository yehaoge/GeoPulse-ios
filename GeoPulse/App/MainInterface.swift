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
    @ViewBuilder private var refreshGlassCircle: some View {
        if #available(iOS 26.0, *) {
            Circle().fill(.clear).frame(width: 44, height: 44).glassEffect(.regular.interactive(), in: .circle).allowsHitTesting(false)
        } else if #available(iOS 15.0, *) {
            Circle().fill(.ultraThinMaterial).frame(width: 44, height: 44).allowsHitTesting(false)
        } else {
            Circle().fill(Color.white.opacity(0.55)).frame(width: 44, height: 44).allowsHitTesting(false)
        }
    }

    @ObservedObject var lang: LanguageManager
    @ObservedObject var engine: ST7
    @ObservedObject var info: NI7
    @Binding var unitRaw: String
    @Binding var nodeRaw: String
    @Binding var showIPQuery: Bool
    @Binding var showNodePicker: Bool
    @Binding var nodeGroupChina: Bool
    @Binding var nodePickerLevel: Int
    @State private var showDiagnostics = false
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
                                refreshGlassCircle
                                Image(systemName: "arrow.clockwise").font(.system(size: 20, weight: .bold)).foregroundColor(.black).rotationEffect(.degrees(info.isRefreshing ? 360 : 0)).compatAnimation(info.isRefreshing ? .linear(duration: 0.8).repeatForever(autoreverses: false) : .default, value: info.isRefreshing)
                            }.frame(width: 44, height: 44).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    gaugeSection
                    startButton
                    infoCard
                    metricsRow
                    Button {
                        showDiagnostics = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 26, weight: .semibold))
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(lang.lang == .zh ? "专业网络诊断" : "Network Diagnostics")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                Text(lang.lang == .zh ? "Ping · DNS · 端口 · 一键诊断" : "Ping · DNS · Port · Diagnose")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.16))
                        .cornerRadius(18)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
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
        .fullScreenCover(isPresented: $showDiagnostics) {
            NetworkDiagnosticsView(lang: lang)
        }
        .onAppear { info.refresh(); DispatchQueue.main.asyncAfter(deadline: .now() + 2) { info.refresh() } }
        .onChange(of: info.countryCode) { code in
            if code == "CN" { nodeRaw = SpeedNode.chinaAuto.rawValue }
            else if !code.isEmpty { nodeRaw = SpeedNode.cloudflare.rawValue }
        }
        .overlay(Group {
            if showNodePicker {
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            showNodePicker = false
                        }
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
                    .frame(width: 300, height: nodePickerLevel == 0 ? 118 : (nodeGroupChina ? 424 : 424), alignment: .top)
                    .materialBackground(in: RoundedRectangle(cornerRadius: 20))
                    
                    .shadow(color: .black.opacity(0.25), radius: 20, y: 8)
                    .transition(.identity)
                    .compatAnimation(nil, value: nodePickerLevel)
                    .compatAnimation(nil, value: showNodePicker)
                }
            }
        })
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
                    .accentColor(engine.phase.color)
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
                    .font(Font.headline.monospacedDigit()).foregroundColor(.primary)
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
    private func historyDateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = lang.locale
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    // 历史记录
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(t(.history)).font(.headline)
                Spacer()
                if !engine.history.isEmpty {
                    Button(t(.clear)) { engine.clearHistory() }.foregroundColor(.red)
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
                        Text(historyDateText(r.date))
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
                        Button { engine.deleteResult(r) } label: { Text(t(.deleteItem)).foregroundColor(.red) }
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
// 导航时隐藏系统悬浮菜单：SwiftUI 每次更新都会重置 UITabBar.isHidden，
// 所以在 updateUIView 里每次都重新设置；结束导航 hidden 变 false 自动恢复。
// 非全面屏（假菜单机型）系统标签栏始终隐藏，只显示假菜单。
private struct TabBarHider: UIViewRepresentable {
    var hidden: Bool
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        let fakeMenuDevice = UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0
        let shouldHide = hidden || fakeMenuDevice
        DispatchQueue.main.async {
            func apply(_ view: UIView) {
                if let bar = view as? UITabBar {
                    bar.isHidden = shouldHide
                }
                for sub in view.subviews { apply(sub) }
            }
            for window in UIApplication.shared.windows { apply(window) }
        }
    }
}
// 第一次显示时才创建地图，不依赖 selectedTab
private struct LazyMapTab: View {
    @ObservedObject var lang: LanguageManager
    @ObservedObject private var navMgr = MN7.shared
    @State private var opened = false
    var body: some View {
        ZStack {
            Color(UIColor.systemBackground).ignoresSafeArea()
            if opened { MP7(lang: lang) }
        }
        // toolbar 隐藏必须声明在标签页内容内部，加在 TabView 外层不生效
        .modifier(TabBarHidden(hidden: navMgr.navigating))
        .onAppear {
            opened = true
            AppDelegate.mask = .allButUpsideDown
            if #available(iOS 16.0, *) {
                let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
                scene?.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
                scene?.requestGeometryUpdate(.iOS(interfaceOrientations: .allButUpsideDown))
            }
            UIViewController.attemptRotationToDeviceOrientation()
        }
        .onDisappear {
            AppDelegate.mask = .portrait
            if #available(iOS 16.0, *) {
                let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
                scene?.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
                scene?.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
            }
        }
    }
}
private let geoPulseDisclaimerVersion = "2027-01-01"

struct ContentView: View {
    @StateObject private var engine = ST7()
    @StateObject private var info = NI7()
    @StateObject private var lang = LanguageManager()
    @ObservedObject private var navMgr = MN7.shared
    @State private var unitRaw = SpeedUnit.mbps.rawValue
    @AppStorage("speed.node") private var nodeRaw = SpeedNode.chinaAuto.rawValue
    @State private var showAbout = false
    @State private var showNotify = false
    @AppStorage("disclaimer.acceptedVersion")
    private var disclaimerAcceptedVersion = ""
    @State private var showFirstDisclaimer = false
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
    @AppStorage("feature.carSpeed") private var carSpeed = true
    @AppStorage("feature.carCoords") private var carCoords = true
    @AppStorage("feature.carPlace") private var carPlace = true
    @AppStorage("feature.carAltitude") private var carAltitude = true
    @AppStorage("feature.carPressure") private var carPressure = true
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
    // 切换语言后系统标签栏不刷新标题（#281 实测有效）：遍历视图层级找到 UITabBar 直接改标题，不重建页面。
    // Claude 版遍历 viewController.children 找 UITabBarController 找不到（SwiftUI TabView 的标签栏不在 children 链里），#282 菜单不英文。
    private func updateTabTitles() {
        for delay in [0.0, 0.35, 0.8] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let titles = lang.lang == .zh
                    ? ["地震", "指南针", "测速", "地图", "设置"]
                    : ["Quake", "Compass", "Speed", "Map", "Settings"]
                func apply(_ view: UIView) {
                    if let bar = view as? UITabBar, let items = bar.items {
                        for (item, title) in zip(items, titles) { item.title = title }
                    }
                    for sub in view.subviews { apply(sub) }
                }
                for window in UIApplication.shared.windows { apply(window) }
            }
        }
    }
    private var settingsView: some View {
        SettingsView(lang: lang, autoCheckUpdate: $autoCheckUpdate,
                     onCheckUpdate: { checkUpdate(manual: true) },
                     onToggleIsland: { toggleDynamicIsland($0) })
    }
    var body: some View {
        ZStack(alignment:.bottom) { TabView(selection: $selectedTab) {
            QP7(lang: lang).tag(0)
                .tabItem { Label(lang.lang == .zh ? "地震" : "Quake", systemImage: "exclamationmark.triangle.fill") }
            CV7(lang: lang, placeText: lang.lang == .zh ? info.place : info.placeEn).tag(1)
                .tabItem { Label(lang.lang == .zh ? "指南针" : "Compass", systemImage: "location.north.fill") }
            speedBody.tag(2)
                .tabItem { Label(lang.lang == .zh ? "测速" : "Speed", systemImage: compatSymbol("gauge.with.dots.needle.33percent", "gauge")) }
            LazyMapTab(lang: lang)
            .tag(3)
                .tabItem { Label(lang.lang == .zh ? "地图" : "Map", systemImage: "map.fill") }
            settingsView.tag(4)
                .tabItem { Label(lang.lang == .zh ? "设置" : "Settings", systemImage: "gearshape.fill") }
        }
        .background(TabBarHider(hidden: navMgr.navigating))
        if UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0 && !navMgr.navigating { HStack { ForEach(lang.lang == .zh ? [(0,"地震","exclamationmark.triangle.fill"),(1,"指南针","location.north.fill"),(2,"测速",compatSymbol("gauge.with.dots.needle.33percent", "gauge")),(3,"地图","map.fill"),(4,"设置","gearshape.fill")] : [(0,"Quake","exclamationmark.triangle.fill"),(1,"Compass","location.north.fill"),(2,"Speed",compatSymbol("gauge.with.dots.needle.33percent", "gauge")),(3,"Map","map.fill"),(4,"Settings","gearshape.fill")], id:\.0) { it in Button { selectedTab = it.0 } label: { VStack(spacing:2) { Image(systemName: it.2).font(.title3); Text(it.1).font(.caption2) }.foregroundColor(selectedTab == it.0 ? .blue : .gray).frame(maxWidth:.infinity) } } }.padding(.vertical,10).background(RoundedRectangle(cornerRadius:28).fill(Color.white.opacity(0.92)).shadow(color:.black.opacity(0.15), radius:12)).padding(.horizontal,16).padding(.bottom,12) } }
        
        .onReceive(lang.objectWillChange) { _ in updateTabTitles() }
        .onChange(of: navMgr.navigating) { navigating in
            func hideTabBars(_ view: UIView) { for sub in view.subviews { if let bar = sub as? UITabBar { bar.isHidden = navigating || (UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0) }; hideTabBars(sub) } }
            for d in [0.0,0.3,1.0] { DispatchQueue.main.asyncAfter(deadline: .now()+d) { UIApplication.shared.windows.forEach { hideTabBars($0) } } }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("quakeShowMap"))) { _ in selectedTab = 3; DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { NotificationCenter.default.post(name: Notification.Name("quakeLocate"), object: nil) } }
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.Name("shelterShowMap")
            )
        ) { _ in
            selectedTab = 3
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4
            ) {
                NotificationCenter.default.post(
                    name: Notification.Name("shelterSearch"),
                    object: nil
                )
            }
        }
        .onChange(of: selectedTab) { t in
            updateTabTitles()
            AppDelegate.mask = t == 3 ? .allButUpsideDown : .portrait
            if #available(iOS 16.0, *) { let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first; func upd(_ vc: UIViewController?) { vc?.setNeedsUpdateOfSupportedInterfaceOrientations(); vc?.children.forEach { upd($0) }; if let p = vc?.presentedViewController { upd(p) } }; upd(scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController); if t == 3 { scene?.requestGeometryUpdate(.iOS(interfaceOrientations: .allButUpsideDown)) } }
            UIViewController.attemptRotationToDeviceOrientation()
            if t != 3 {
                if #available(iOS 16.0, *) {
                    UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
                }
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            }
        }
        .onAppear {
            if UIApplication.shared.windows.first?.safeAreaInsets.bottom == 0 {
                UITabBar.appearance().isHidden = true
            }
            if disclaimerAcceptedVersion != geoPulseDisclaimerVersion {
                showFirstDisclaimer = true
            } else if autoCheckUpdate {
                checkUpdate()
            }
            updateTabTitles()
        }
        .fullScreenCover(isPresented: $showFirstDisclaimer) {
            DisclaimerSheet(lang: lang) {
                disclaimerAcceptedVersion = geoPulseDisclaimerVersion
                if autoCheckUpdate {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        checkUpdate()
                    }
                }
            }
        }
            .sheet(isPresented: $showAbout) {
                settingsView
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
            let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.5"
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
}
// rebuild

private struct SettingsView: View {
    @ObservedObject var lang: LanguageManager
    @Binding var autoCheckUpdate: Bool
    var onCheckUpdate: () -> Void
    var onToggleIsland: (Bool) -> Void
    @State private var showLanguage = false
    @State private var showLockScreen = false
    @State private var showDisclaimer = false
    @AppStorage("disclaimer.acceptedVersion")
    private var disclaimerAcceptedVersion = ""
    @State private var showLicense = false
    @State private var showIntro = false
    private func ax7(_ i: Int, _ c: Int) -> String {
        let v = NCVault.s(i)
        var x = 0
        for (j, b) in v.utf8.enumerated() { x = (x + (j + 1) * Int(b)) % 1000003 }
        return x == c ? v : "about:blank"
    }
    var body: some View {
        ScrollView(showsIndicators: true) {
        VStack(spacing: 16) {
            Spacer().frame(height: 8)
            ZStack {
                Text(lang.lang == .zh ? "设置" : "Settings").font(.headline)
            }
                    Text(lang.lang == .zh ? "通用" : "General").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Button { showLanguage = true } label: { HStack { HStack(spacing: 10) { ZStack { Circle().fill(Color.blue).frame(width: 36, height: 36); Image(systemName: "globe").foregroundColor(.white).font(.system(size: 20)) }; Text(lang.lang == .zh ? "语言" : "Language") }.foregroundColor(.primary); Spacer(); Text(lang.setting == .system ? lang.t(.langSystem) : (lang.setting == .zh ? "中文" : "English")).foregroundColor(.gray); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        Button { showLockScreen = true } label: { HStack { HStack(spacing: 10) { ZStack { Circle().fill(Color(red: 0.45, green: 0.45, blue: 1)).frame(width: 36, height: 36); Image(systemName: "iphone").foregroundColor(.white).font(.system(size: 16)) }; Text(lang.lang == .zh ? "显示" : "Display") }.foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(lang.lang == .zh ? "开发者" : "Developer").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        Link(destination: URL(string: ax7(16229, 47261))!) { HStack { Label(lang.t(.authorQQ), systemImage: "paperplane").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Link(destination: URL(string: ax7(16230, 92343))!) { HStack { Label(lang.t(.supportAuthor), systemImage: "heart").foregroundColor(.blue); Spacer() }.contentShape(Rectangle()) }
                        Divider()
                        Link(destination: URL(string: "mailto:" + ["17498","24662"].joined() + "@" + ["qq","com"].joined(separator: "."))!) { HStack { Label(lang.lang == .zh ? "联系邮件" : "Contact Email", systemImage: "envelope").foregroundColor(.blue); Spacer(); Text(["17498","24662"].joined() + "@" + ["qq","com"].joined(separator: ".")).foregroundColor(.gray) }.contentShape(Rectangle()) }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                    Text(lang.t(.about)).foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(uiImage: UIImage(named: "AppIcon60x60") ?? UIImage()).resizable().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 14))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lang.t(.title)); Text((lang.lang == .zh ? "版本号：" : "Version: ") + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.5")).foregroundColor(.gray)
                            }
                        }
                        Divider()
                        Button { onCheckUpdate() } label: { HStack { Text(lang.lang == .zh ? "检查更新" : "Check for Updates").foregroundColor(.primary); Spacer(); Image(systemName: "chevron.right").foregroundColor(.gray) }.contentShape(Rectangle()) }
                        Divider()
                        HStack { Text(lang.lang == .zh ? "自动检查更新" : "Auto Check Updates"); Spacer(); Toggle("", isOn: $autoCheckUpdate).labelsHidden().accentColor(.black) }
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
        .fullScreenCover(isPresented: $showLanguage) { LanguageSheet(lang: lang) }
        .fullScreenCover(isPresented: $showLockScreen) { DisplaySettingsView(lang: lang, onToggleIsland: onToggleIsland) }
        .fullScreenCover(isPresented: $showDisclaimer) {
            DisclaimerSheet(lang: lang) {
                disclaimerAcceptedVersion = geoPulseDisclaimerVersion
            }
        }
        .fullScreenCover(isPresented: $showIntro) { IntroSheet(lang: lang) }
        .fullScreenCover(isPresented: $showLicense) { NavigationView { ScrollView { Text(lang.lang == .zh ? "GeoPulse 使用 GNU 通用公共许可证第 3 版（GPL-3.0）。\n\n你可以自由使用、复制、修改和发布本软件，但修改后发布时必须公开源代码，并继续使用 GPL-3.0 许可证。\n\n本软件按原样提供，不提供任何担保。\n\n完整许可证文本见项目仓库的 LICENSE 文件。" : "GeoPulse is licensed under the GNU General Public License v3.0 (GPL-3.0).\n\nYou may use, copy, modify and distribute this software, but modified versions must be released with source code under GPL-3.0.\n\nThis software is provided as-is, without warranty.\n\nSee the LICENSE file in the project repository for the full text.").padding() }.navigationTitle(lang.lang == .zh ? "许可证" : "License") } .overlay(VStack(spacing: 0) { Spacer(); VStack(spacing: 0) { Divider(); Button { showLicense = false } label: { Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.red).frame(maxWidth: .infinity).padding(.vertical, 16).background(RoundedRectangle(cornerRadius: 28).fill(Color.red.opacity(0.12))) }.padding(.horizontal, 24).padding(.vertical, 16) }.background(Color.white) }) }
        }
}

private struct DisplaySettingsView: View {
    @ObservedObject var lang: LanguageManager
    var onToggleIsland: (Bool) -> Void
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("feature.lockScreen") private var lockScreen = true
    @AppStorage("feature.dynamicIsland") private var dynamicIsland = false
    @AppStorage("feature.lockAltitude") private var lockAltitude = true
    @AppStorage("feature.lockPressure") private var lockPressure = true
    @AppStorage("feature.lockCoords") private var lockCoords = false
    @AppStorage("feature.lockPlace") private var lockPlace = true
    @AppStorage("feature.carSpeed") private var carSpeed = true
    @AppStorage("feature.carCoords") private var carCoords = true
    @AppStorage("feature.carPlace") private var carPlace = true
    @AppStorage("feature.carAltitude") private var carAltitude = true
    @AppStorage("feature.carPressure") private var carPressure = true
    var body: some View {
        ZStack { Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea()
            ScrollView(showsIndicators: true) { VStack(alignment: .leading, spacing: 16) {
                Text(lang.lang == .zh ? "显示" : "Display").font(.system(size:20, weight:.bold))
                VStack(alignment: .leading, spacing: 8) { HStack { Text(lang.lang == .zh ? "显示开关" : "Display"); Spacer(); Toggle("", isOn: Binding(get: { lockScreen }, set: { v in lockScreen = v; dynamicIsland = v; onToggleIsland(v) })).labelsHidden().accentColor(.black) }; Text(lang.lang == .zh ? "支持灵动岛和锁屏实时活动" : "Supports Dynamic Island and Lock Screen Live Activity").foregroundColor(.gray) }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Group {
                Text(lang.lang == .zh ? "灵动岛和锁屏显示" : "Lock Screen Content").foregroundColor(.gray)
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Text(lang.lang == .zh ? "海拔显示" : "Show Altitude"); Spacer(); Toggle("", isOn: Binding(get: { lockAltitude }, set: { guard lockScreen else { return }; lockAltitude = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "气压显示" : "Show Pressure"); Spacer(); Toggle("", isOn: Binding(get: { lockPressure }, set: { guard lockScreen else { return }; lockPressure = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "经纬度显示" : "Show Coordinates"); Spacer(); Toggle("", isOn: Binding(get: { lockCoords }, set: { guard lockScreen else { return }; lockCoords = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "位置显示" : "Show Place"); Spacer(); Toggle("", isOn: Binding(get: { lockPlace }, set: { guard lockScreen else { return }; lockPlace = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Text(lang.lang == .zh ? "小岛显示" : "Small Island").foregroundColor(.gray)
                SmallIslandPicker(lang: lang).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35).allowsHitTesting(lockScreen)
                Text(lang.lang == .zh ? "CarPlay显示" : "CarPlay").foregroundColor(.gray)
                VStack(alignment: .leading, spacing: 8) {
                    HStack { Text(lang.lang == .zh ? "速度显示" : "Show Speed"); Spacer(); Toggle("", isOn: Binding(get: { carSpeed }, set: { guard lockScreen else { return }; carSpeed = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "经纬度显示" : "Show Coordinates"); Spacer(); Toggle("", isOn: Binding(get: { carCoords }, set: { guard lockScreen else { return }; carCoords = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "位置显示" : "Show Place"); Spacer(); Toggle("", isOn: Binding(get: { carPlace }, set: { guard lockScreen else { return }; carPlace = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "海拔显示" : "Show Altitude"); Spacer(); Toggle("", isOn: Binding(get: { carAltitude }, set: { guard lockScreen else { return }; carAltitude = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                    Divider()
                    HStack { Text(lang.lang == .zh ? "气压显示" : "Show Pressure"); Spacer(); Toggle("", isOn: Binding(get: { carPressure }, set: { guard lockScreen else { return }; carPressure = $0; CM7.shared.pushIsland() })).labelsHidden().accentColor(.black).disabled(!lockScreen).opacity(lockScreen ? 1 : 0.35) }
                }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))

                }
                .disabled(!lockScreen)
                .allowsHitTesting(lockScreen)
                .opacity(lockScreen ? 1 : 0.35)
                Spacer()
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Text(lang.lang == .zh ? "关闭" : "Close")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .contentShape(Rectangle())
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.blue))
                }
            }.padding(.horizontal).padding(.top, 8).padding(.bottom, 24).frame(minHeight: UIScreen.main.bounds.height - 110)
            } }
            }
}

private struct IntroSheet: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.presentationMode) private var presentationMode
    var body: some View {
        let sections: [(String, String)] = lang.lang == .zh ? [
            ("地震预警", "国内及港澳台地震信息通过 Wolfx 转发接收中国地震台网发布的数据，国外地震信息来自 USGS；GeoPulse 不是中国地震台网或 USGS 的官方应用，也不代表官方发布或授权。数据经第三方转发和网络接收，可能延迟、遗漏或中断，不保证每次都能在地震波到达前收到，不能作为唯一安全保障，请以当地政府和地震部门发布为准。可选和自定义提醒距离，倒计时、声音、震动、灵动岛、锁屏实时活动和通知，避险要点，紧急联系人短信，闪光灯求救，记录只存本机。"),
            ("网络测速", "最高 10000 Mbps（10 Gbps），下载、上传、延迟、抖动和丢包测试，国内和全球 190 个国家/地区 14794 条线路最快路线，下载 48 连接、上传 48 连接，Mbps / MB/s 切换，历史记录和趋势图。专业网络诊断：Ping、DNS 查询、端口检测和一键诊断，定位网络慢在哪一层。"),
            ("指南针", "苹果风格表盘，十六方位，目标方向锁定，牛眼/管式水平仪，日出日落方向和时间，当前太阳位置，月出月落和月相，黄金时刻，银河方向、最佳时间和高度，真北/磁北和磁偏角，海拔、气压、定位精度、GPS 经纬度，位置（网络优先、离线可用），点按复制经纬度和位置，GPS 速度（公里/英里切换），天气（国内中央气象台、国外 Open-Meteo，含湿度、风和降水，空气质量来自国控监测站，紫外线和体感温度来自 Open-Meteo，风盘风速、阵风和方向来自和风天气），天气预报通知（台风、降雨、雷电、空气质量和紫外线）。"),
            ("地图", "苹果风格地图，地点和经纬度搜索，语音听写，Siri 建议，最近搜索，家/工作置顶，标记位置，地点详情，探索/驾车/公共交通/卫星模式，驾车和步行路线选择与导航，驾车巡航（无目的地车头向上跟随、电子狗提醒、已巡航里程和时间、平均速度），HUD 速度显示（全屏大字速度和方向，镜像反射到挡风玻璃，屏幕常亮），自动重规划，转弯前500/200米提前语音播报（普通话/粤语可选），超速提醒，夜间模式，停车和服务区图标，共享到达时间，电子狗测速摄像头和红绿灯提醒（路线前方500/200米语音提醒、限速和超速提醒，灵动岛和锁屏同步显示，数据来自OpenStreetMap，覆盖不全请以现场为准），路线白色方向箭头、路口引导箭头、备选路线和道路名称，路况显示条和沿途经过城市天气提醒（雨、雪、雾、雷雨语音提醒），轨迹记录，导航记录，停车找车（驾车导航到达或停稳结束自动保存停车位置和经纬度，可补楼层备注照片并步行导航找车），指南/收藏，指南针和速度徽章，横屏侧边面板，内地 GCJ-02、港澳台和国外 WGS-84。"),
            ("查询", "IP 和手机号查询，支持离线和国际区号识别。"),
            ("更多", "地震 / 指南针 / 测速 / 地图 / 设置页面，钴蓝液态玻璃界面，中英文切换，灵动岛显示（展开可开关方向、水平仪、速度、海拔、气压、经纬度和位置，经纬度和位置默认关；小岛指南针、速度或指南针/速度勾选模式；自动检测支持），iOS 14 及以上。")
        ] : [
            ("Earthquake", "Earthquake information for mainland China, Hong Kong, Macau and Taiwan is received through Wolfx relaying data published by the China Earthquake Networks Center, and earthquake information elsewhere comes from USGS. GeoPulse is not an official app of the China Earthquake Networks Center or USGS and does not represent official publication or authorisation. Data received through third-party relay and the network may be delayed, missed or interrupted, and arrival before seismic waves is not guaranteed; it must not be your sole safety measure, so follow local government and earthquake authorities. Selectable and custom alert distances, countdown, sound, vibration, Dynamic Island, lock-screen Live Activity and notifications, safety tips, emergency-contact SMS, flashlight SOS, and records stored only on this device."),
            ("Speed Test", "Up to 10000 Mbps (10 Gbps), download, upload, latency, jitter and packet-loss tests, fastest routes among 14794 lines in 190 countries and regions including China, 48 download connections and 48 upload connections, Mbps / MB/s switching, history and trend charts."),
            ("Compass", "Apple-style dial, sixteen directions, target-direction lock, bullseye and tube levels, sunrise and sunset directions and times, current sun position, moonrise, moonset and moon phase, golden hour, Milky Way direction, best time and altitude, true and magnetic north with declination, altitude, pressure, location accuracy, GPS coordinates, place (online first, offline available), tap to copy coordinates and place, GPS speed (km/h and mph switching), weather (National Meteorological Center of China in China and Open-Meteo abroad, including humidity, wind and precipitation; air quality from national monitoring stations; UV and feels-like temperature from Open-Meteo; wind-dial speed, gusts and direction from QWeather), and weather forecast alerts (typhoon, rain, lightning, air quality and UV)."),
            ("Map", "Apple-style map, place and coordinate search, voice dictation, Siri suggestions, recent searches, pinned home and work, marked places, place details, explore, driving, transit and satellite modes, driving and walking route selection and navigation, driving cruise (no destination, heading-up follow, electronic-dog alerts, cruised distance and time, average speed), HUD speed display (full-screen large speed and direction, mirrored for windshield reflection, screen stays awake), automatic rerouting, voice guidance 500/200 m before turns (Mandarin/Cantonese selectable), overspeed alerts, night mode, parking and service-area icons, shared arrival time, electronic-dog speed-camera and traffic-light alerts (voice alerts 500/200 m ahead on your route, speed limits and overspeed warnings, shown on the Dynamic Island and lock screen too; data from OpenStreetMap, coverage is incomplete, follow on-site signs), route direction arrows, turn guide arrow, alternate routes and road names, traffic bar and weather alerts for cities along the route (voice alerts for rain, snow, fog and thunderstorms), track recording, navigation records, find my car (parking spot and coordinates saved automatically when driving navigation arrives or ends after stopping; add floor, note and photo, then walk back), guides and favourites, compass and speed badges, landscape side panel, GCJ-02 in mainland China and WGS-84 in Hong Kong, Macau, Taiwan and abroad."),
            ("Lookup", "IP and phone-number lookup with offline support and international dialling-code recognition."),
            ("More", "Earthquake, compass, speed test, map and settings pages, cobalt-blue liquid-glass interface, Chinese and English switching, Dynamic Island display (expanded toggles for direction, level, speed, altitude, pressure, coordinates and place, with coordinates and place off by default; compact island compass, speed or compass/speed modes; automatic support detection), iOS 14 and later.")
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
            Button { presentationMode.wrappedValue.dismiss() } label: {
                Text(lang.lang == .zh ? "关闭" : "Close").font(.headline).foregroundColor(.blue)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 28).fill(Color.blue.opacity(0.12)))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color.white.ignoresSafeArea())
        }
}

private struct DisclaimerSheet: View {
    @ObservedObject var lang: LanguageManager
    var onAgree: () -> Void = {}
    @Environment(\.presentationMode) private var presentationMode
    var body: some View {
        let sections: [(String, String)] = lang.lang == .zh ? [
            ("1. 软件性质", "GeoPulse（地脉）是一款第三方综合工具软件，仅提供地震信息、网络测速、指南针、地图导航、天气查询、天气预报通知、SOS 紧急求救、闪光灯求救、地震后避难所查找等辅助功能。本软件不属于任何政府部门、地震监测机构、气象部门、应急救援机构、通信运营商或地图服务提供商，也不代表上述机构发布信息、发出官方预警或提供救援服务。SOS、闪光灯、紧急短信和避难所查找不能代替拨打 110、120、119 或当地紧急电话。"),
            ("2. 数据来源与准确性", "本软件部分数据和功能依赖第三方接口及服务。国内及港澳台地震信息通过 Wolfx 转发接收中国地震台网发布的数据，国外地震信息来自 USGS；这不是与中国地震台网或 USGS 的官方直连，也不代表官方发布或授权。天气数据可能来自中央气象台、Open-Meteo、和风天气及国控监测站；地图数据可能来自苹果地图、高德地图和 OpenStreetMap，车道指引可能来自 Valhalla；网络测速会连接第三方测速节点，IP 和手机号查询会使用第三方查询服务。第三方数据可能延迟、错误、缺失或中断，本软件不保证准确性、完整性、实时性和持续可用性。天气预报通知中的台风、降雨、雷电、空气质量和紫外线提醒，是软件根据天气数据作出的推断，不是气象部门官方预警推送，可能延迟、漏报或误报。所有结果仅供参考，请以相关官方机构或服务提供商发布的信息为准。"),
            ("3. 地震信息与预警声明", "本软件提供的地震信息及预警功能仅作为辅助参考，不构成官方地震监测、预警或应急信息发布服务。地震预警不等于地震预测。受 Wolfx 转发、数据来源、网络连接、设备定位、系统权限、后台运行限制及第三方服务等因素影响，地震信息和预警可能延迟、遗漏、误报或无法接收。本软件不能保证每次都能在地震波到达前收到预警，也不能保证预警的准确性和及时性，用户不得将本软件作为唯一的地震预警或安全保障手段。紧急短信必须由用户本人确认并点发送，苹果系统不允许软件自动发送短信。地震后避难所是地图搜索结果，公园、学校操场、广场等空旷处不等于政府公布的官方避难场所，请以当地政府公布的避难场所和现场标识为准。发生地震时，请以当地政府、地震部门及应急管理机构发布的信息和指引为准，并及时采取必要的避险措施。"),
            ("4. 地图导航、传感器与使用安全", "本软件提供的地图、路线规划、导航、定位及轨迹记录等功能仅供辅助参考，不构成专业导航或安全保障服务。测速摄像头、红绿灯、限速、路况和车道指引数据可能不完整、过期或与现场不一致。由于 GPS 定位误差、网络状况、地图数据更新延迟、道路施工、交通管制及其他不可预见因素，软件显示的位置、路线、距离和导航指引可能与实际情况存在偏差。指南针、水平仪、海拔、气压、日出日落、月亮和银河方向等是设备传感器读数或离线计算估算，可能受磁干扰、设备传感器误差和环境影响。用户应结合实际道路状况、交通标志及现场指示独立判断，不得完全依赖本软件进行驾驶、骑行或其他出行决策。驾驶或骑行过程中，包括使用 CarPlay 时，请遵守交通法规，保持注意力，不要在行驶过程中操作手机或车机。因依赖导航信息或不当使用软件而产生的风险，应由用户结合实际情况谨慎判断和处理。"),
            ("5. 软件版权与使用规范", "本软件按照 GNU General Public License v3.0（GPL-3.0）开源许可证发布。用户使用、复制、修改或分发本软件时，应遵守 GPL-3.0 许可证的相关条款及适用法律法规。如对本软件进行修改并向外分发，应按照 GPL-3.0 的适用条款履行相应义务，包括保留版权声明、许可证信息，并在许可证要求的情况下向接收者提供对应的完整源代码。第三方名称、商标、标志和数据权利归各自权利人所有，提及第三方不表示其对本软件的认可或授权。用户不得利用本软件从事任何违反法律法规或侵害他人合法权益的活动，包括但不限于未经授权访问、攻击网络系统、非法收集或传播个人信息及其他违法行为。用户应依法、合理使用本软件，并对其自身使用行为及由此产生的法律后果承担相应责任。"),
            ("6. 隐私与数据说明", "开发者尊重用户隐私，并尽可能减少不必要的信息处理。软件会根据用户授权和功能需要使用定位、网络连接、IP 地址、步数、相机和相册等权限。使用天气功能时，位置坐标可能发送给中央气象台、和风天气或 Open-Meteo 等天气服务；使用车道指引时，路线起点和终点可能发送给 Valhalla 服务器；使用语音听写时，语音可能发送给 Apple 处理；使用 IP 或手机号查询时，查询内容可能发送给相应查询服务；测速时会连接第三方测速节点，节点可能看到你的 IP 地址；检查更新时会访问 GitHub。步数仅在用户授权后通过 HealthKit 读取。拍照打点和停车照片按用户操作保存在软件内，用户允许时也会保存到系统相册。紧急联系人、轨迹、导航记录和个人设置保存在本机。用户应妥善保管个人设备及相关数据。"),
            ("7. 责任限制", "本软件按现有状态提供。开发者将尽合理努力维护软件的正常运行，但不保证软件始终无错误、不中断或完全满足用户的特定需求。网络测速会消耗流量，在蜂窝网络下可能产生运营商费用；测速结果受节点、网络、设备和运营商影响，不代表运营商承诺的带宽。在适用法律允许的范围内，对于因使用或无法使用本软件、第三方服务中断、数据错误、网络故障、设备故障或用户不当操作而造成的损失，开发者不承担法律规定之外的责任。本条不排除或限制适用法律明确规定不得排除或限制的责任。"),
            ("8. 侵权与联系", "如果你认为本软件中的内容、图片、数据或其他资源侵犯了你的合法权益，请通过软件提供的联系方式与开发者联系，并提供相关权利证明及具体说明。开发者在收到有效通知并核实相关情况后，将依法采取必要措施，包括删除、屏蔽或停止使用相关内容。本免责声明可能随软件功能、数据来源和服务变化而更新，请以软件内最新版本为准。感谢你使用 GeoPulse。")
        ] : [
            ("1. Nature of the App", "GeoPulse is a third-party utility app providing auxiliary earthquake information, network speed testing, compass, map navigation, weather, weather forecast alerts, SOS, flashlight SOS and earthquake shelter search. It is not part of, and does not represent, any government body, earthquake monitoring agency, weather authority, emergency service, telecommunications operator or map service provider, and it does not issue official warnings or provide rescue services. SOS, flashlight, emergency SMS and shelter search cannot replace calling local emergency services."),
            ("2. Data Sources and Accuracy", "Some data and features rely on third-party APIs and services. Earthquake information for mainland China, Hong Kong, Macau and Taiwan is received through Wolfx relaying data published by the China Earthquake Networks Center, and earthquake information elsewhere comes from USGS; this is not an official direct connection to either organisation and does not represent official publication or authorisation. Weather data may come from the National Meteorological Center of China, Open-Meteo, QWeather and national air-quality monitoring stations. Map data may come from Apple Maps, Gaode Maps and OpenStreetMap, and lane guidance may come from Valhalla. Speed tests connect to third-party nodes, and IP and phone-number lookup use third-party lookup services. Third-party data may be delayed, inaccurate, incomplete or unavailable, and accuracy, completeness, timeliness and continuous availability are not guaranteed. Typhoon, rain, lightning, air-quality and UV weather alerts are inferred by the app from weather data, are not official weather warnings, and may be delayed, missed or false. Results are for reference only; rely on official agencies and service providers."),
            ("3. Earthquake Information and Alerts", "Earthquake information and alerts are auxiliary references only and are not official earthquake monitoring, warning or emergency services. Earthquake early warning is not earthquake prediction. Alerts may be delayed, missed, false or not received due to the Wolfx relay, data sources, network, location, system permissions, background limits and third-party services. GeoPulse cannot guarantee that every alert will arrive before seismic waves, and it must not be your sole means of earthquake warning or safety. Emergency SMS messages must be confirmed and sent by you; Apple does not allow the app to send SMS automatically. Earthquake shelters are map search results, and parks, school playgrounds, squares and other open places are not necessarily government-published official shelters; follow shelters published by local government and on-site signs. Follow local government, earthquake and emergency authorities."),
            ("4. Map Navigation, Sensors and Safety", "Maps, routing, navigation, location and tracks are auxiliary references, not professional navigation or safety services. Speed-camera, traffic-light, speed-limit, traffic and lane-guidance data may be incomplete, outdated or different from conditions on site. GPS error, network conditions, map updates, roadworks, traffic controls and other factors may cause differences from actual conditions. Compass, level, altitude, pressure, sunrise and sunset, moon and Milky Way directions are sensor readings or offline estimates and may be affected by magnetic interference, sensor error and the environment. Judge independently using road conditions, signs and on-site instructions. While driving or riding, including when using CarPlay, obey traffic laws, pay attention, and do not operate your phone or car display while moving."),
            ("5. Copyright and Use", "This app is released under the GNU General Public License v3.0 (GPL-3.0). Use, copying, modification and distribution must comply with GPL-3.0 and applicable laws. Modified versions distributed to others must meet GPL-3.0 obligations, including retaining copyright and licence notices and providing complete corresponding source code to recipients where required. Third-party names, trademarks, logos and data rights belong to their respective owners, and mentioning a third party does not imply endorsement or authorisation. You must not use this app for unlawful activity or to infringe others rights, including unauthorised access, attacking network systems, or unlawfully collecting or spreading personal information. You are responsible for your use and its legal consequences."),
            ("6. Privacy and Data", "The developer respects privacy and minimises unnecessary information processing. With your permission and as features require, the app may use location, network connection, IP address, step count, camera and photo library access. When weather features are used, location coordinates may be sent to weather services such as the National Meteorological Center of China, QWeather or Open-Meteo. When lane guidance is used, route origin and destination may be sent to a Valhalla server. Voice dictation may be sent to Apple for processing. IP or phone-number queries may be sent to the relevant lookup service. Speed tests connect to third-party nodes, which may see your IP address. Update checks access GitHub. Step count is read through HealthKit only after you authorise it. Track and parking photos are stored in the app as you choose and, with your permission, in the system photo library. Emergency contacts, tracks, navigation records and personal settings are stored on this device."),
            ("7. Limitation of Liability", "The app is provided as is. Reasonable efforts are made to maintain operation, but error-free, uninterrupted operation or fitness for a particular need is not guaranteed. Speed tests consume data and may incur carrier charges on cellular networks; results depend on nodes, network, device and carrier and do not represent bandwidth promised by your carrier. To the extent permitted by law, the developer is not liable beyond legal requirements for losses caused by use or inability to use the app, third-party interruptions, data errors, network or device faults, or improper use. Nothing here excludes liability that cannot legally be excluded."),
            ("8. Infringement and Contact", "If you believe content, images, data or other resources infringe your rights, contact the developer through the app with proof and details. After receiving a valid notice and verification, necessary measures will be taken as required by law, including removal, blocking or discontinuing use. This disclaimer may be updated as app features, data sources and services change; the latest version in the app applies. Thank you for using GeoPulse.")
        ]
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "exclamationmark.shield").font(.largeTitle).foregroundColor(.red)
                    Text(lang.lang == .zh ? "GeoPulse（地脉）免责声明" : "GeoPulse Disclaimer").font(.system(size:20, weight:.bold))
                    Text(lang.lang == .zh ? "请在使用本软件前仔细阅读以下声明。使用本软件即表示你已阅读并理解本免责声明。版本日期：2027年1月1日。" : "Please read this disclaimer carefully before using the app. Using the app means you have read and understood this disclaimer. Version date: 1 January 2027.").foregroundColor(.gray)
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
            Button {
                onAgree()
                presentationMode.wrappedValue.dismiss()
            } label: {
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

private struct LanguageSheet: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.presentationMode) private var presentationMode
    @State private var selected: AppLanguage = .system
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                Text(lang.lang == .zh ? "语言" : "Language").font(.system(size: 20, weight: .bold))
                Button { lang.select(.system); presentationMode.wrappedValue.dismiss() } label: {
                    HStack {
                        Image(systemName: "globe").foregroundColor(.gray)
                        VStack(alignment: .leading) {
                            Text(lang.lang == .zh ? "跟随系统" : "System").foregroundColor(.black)
                            Text(lang.lang == .zh ? "中文" : "English").foregroundColor(.gray)
                        }
                        Spacer()
                        if lang.setting == .system { Image(systemName: "checkmark").foregroundColor(.blue) }
                    }
                    .padding().frame(maxWidth: .infinity).contentShape(Rectangle())
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                }
                VStack(spacing: 0) {
                    Button { lang.select(.zh); presentationMode.wrappedValue.dismiss() } label: {
                        HStack {
                            Text("🇨🇳")
                            VStack(alignment: .leading) { Text("简体中文").foregroundColor(.black); Text("中文").foregroundColor(.gray) }
                            Spacer()
                            if lang.setting == .zh { Image(systemName: "checkmark").foregroundColor(.blue) }
                        }.padding().frame(maxWidth: .infinity).contentShape(Rectangle())
                    }
                    Divider()
                    Button { lang.select(.en); presentationMode.wrappedValue.dismiss() } label: {
                        HStack {
                            Text("🇺🇸")
                            VStack(alignment: .leading) { Text("English").foregroundColor(.black); Text(lang.lang == .zh ? "英文" : "English").foregroundColor(.gray) }
                            Spacer()
                            if lang.setting == .en { Image(systemName: "checkmark").foregroundColor(.blue) }
                        }.padding().frame(maxWidth: .infinity).contentShape(Rectangle())
                    }
                }.background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
                Spacer()
                Button { presentationMode.wrappedValue.dismiss() } label: {
                    Text(lang.lang == .zh ? "关闭" : "Close")
                        .font(.system(size: 20, weight: .bold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 56).contentShape(Rectangle())
                        .background(RoundedRectangle(cornerRadius: 20).fill(Color.blue))
                }
            }.padding()
        }
        .onAppear { selected = lang.setting }
    }
}

private struct SmallIslandPicker: View {
    @ObservedObject var lang: LanguageManager
    @AppStorage("feature.smallMode") private var storedMode = 0
    @State private var selectedMode = 0
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { selectedMode = 0; storedMode = 0 } label: {
                HStack { Text(lang.lang == .zh ? "指南针显示" : "Show Compass").foregroundColor(.black); Spacer(); if selectedMode == 0 { Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundColor(.black) } }.contentShape(Rectangle())
            }
            Divider()
            Button { selectedMode = 1; storedMode = 1 } label: {
                HStack { Text(lang.lang == .zh ? "速度显示" : "Show Speed").foregroundColor(.black); Spacer(); if selectedMode == 1 { Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundColor(.black) } }.contentShape(Rectangle())
            }
            Divider()
            Button { selectedMode = 2; storedMode = 2 } label: {
                HStack { Text(lang.lang == .zh ? "指南针 / 速度显示" : "Compass / Speed").foregroundColor(.black); Spacer(); if selectedMode == 2 { Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundColor(.black) } }.contentShape(Rectangle())
            }
        }.padding().background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        .onAppear { selectedMode = storedMode }
    }
}
