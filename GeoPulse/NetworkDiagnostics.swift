// NetworkDiagnostics.swift
// 专业网络诊断：Ping（TCP）、DNS 查询、端口检测、一键诊断。
// iOS 普通应用拿不到 ICMP 原始套接字权限，所以 Ping 用 TCP
// 连接耗时测量，界面上如实标注 TCP Ping。真路由追踪同样
// 需要原始套接字，iOS 不给，一键诊断用连接类型、DNS、
// TCP 延迟和 HTTPS 耗时定位问题在哪一层。

import SwiftUI
import Network
import Foundation
import Darwin

final class NetworkDiagnosticsEngine: ObservableObject {
    @Published var running = false
    @Published var lines: [String] = []
    @Published var conclusion = ""

    private func add(_ line: String) {
        DispatchQueue.main.async { self.lines.append(line) }
    }

    private func cleanHost(_ raw: String) -> String {
        var host = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        for prefix in ["https://", "http://"] {
            if host.hasPrefix(prefix) {
                host = String(host.dropFirst(prefix.count))
            }
        }
        if let slash = host.firstIndex(of: "/") {
            host = String(host[..<slash])
        }
        if let colon = host.firstIndex(of: ":") {
            host = String(host[..<colon])
        }
        return host
    }

    // One TCP connect, returns milliseconds or nil on failure.
    private func tcpConnect(host: String, port: UInt16, timeout: TimeInterval = 3) -> Double? {
        guard let nwPort = NWEndpoint.Port(rawValue: port) else { return nil }
        let connection = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .tcp)
        let semaphore = DispatchSemaphore(value: 0)
        var result: Double?
        let start = Date()
        connection.stateUpdateHandler = { state in
            switch state {
            case .ready:
                result = Date().timeIntervalSince(start) * 1000
                semaphore.signal()
            case .failed, .cancelled:
                semaphore.signal()
            default:
                break
            }
        }
        connection.start(queue: DispatchQueue.global(qos: .userInitiated))
        _ = semaphore.wait(timeout: .now() + timeout)
        connection.cancel()
        return result
    }

    private func resolveDNS(host: String) -> (ms: Double, addresses: [String]) {
        let start = Date()
        var hints = addrinfo()
        hints.ai_family = AF_UNSPEC
        hints.ai_socktype = SOCK_STREAM
        var result: UnsafeMutablePointer<addrinfo>?
        let status = getaddrinfo(host, nil, &hints, &result)
        let ms = Date().timeIntervalSince(start) * 1000
        guard status == 0, let first = result else {
            return (ms, [])
        }
        defer { freeaddrinfo(result) }
        var addresses: [String] = []
        var pointer: UnsafeMutablePointer<addrinfo>? = first
        while let current = pointer {
            var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            let nameStatus = getnameinfo(
                current.pointee.ai_addr,
                current.pointee.ai_addrlen,
                &buffer,
                socklen_t(buffer.count),
                nil,
                0,
                NI_NUMERICHOST
            )
            if nameStatus == 0 {
                let address = String(cString: buffer)
                if !addresses.contains(address) {
                    addresses.append(address)
                }
            }
            pointer = current.pointee.ai_next
        }
        return (ms, addresses)
    }

    private func httpsTime(host: String) -> Double? {
        guard let url = URL(string: "https://\(host)") else { return nil }
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 8
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let semaphore = DispatchSemaphore(value: 0)
        var result: Double?
        let start = Date()
        let task = URLSession.shared.dataTask(with: request) { _, response, _ in
            if response != nil {
                result = Date().timeIntervalSince(start) * 1000
            }
            semaphore.signal()
        }
        task.resume()
        _ = semaphore.wait(timeout: .now() + 9)
        task.cancel()
        return result
    }

    private func connectionType() -> String {
        let monitor = NWPathMonitor()
        let semaphore = DispatchSemaphore(value: 0)
        var text = "未知"
        monitor.pathUpdateHandler = { path in
            if path.status != .satisfied {
                text = "无网络"
            } else if path.usesInterfaceType(.wifi) {
                text = "Wi-Fi"
            } else if path.usesInterfaceType(.cellular) {
                text = "蜂窝数据"
            } else if path.usesInterfaceType(.wiredEthernet) {
                text = "有线网络"
            } else {
                text = "其他网络"
            }
            semaphore.signal()
        }
        monitor.start(queue: DispatchQueue.global(qos: .userInitiated))
        _ = semaphore.wait(timeout: .now() + 2)
        monitor.cancel()
        return text
    }

    private func begin() {
        DispatchQueue.main.async {
            self.running = true
            self.lines = []
            self.conclusion = ""
        }
    }

    private func end() {
        DispatchQueue.main.async { self.running = false }
    }

    func ping(rawHost: String) {
        let host = cleanHost(rawHost)
        guard !host.isEmpty else { return }
        begin()
        DispatchQueue.global(qos: .userInitiated).async {
            self.add("TCP Ping \(host):443，共 5 次")
            var samples: [Double] = []
            for index in 1...5 {
                if let ms = self.tcpConnect(host: host, port: 443) {
                    samples.append(ms)
                    self.add("第 \(index) 次：\(String(format: "%.0f", ms)) ms")
                } else {
                    self.add("第 \(index) 次：超时")
                }
                Thread.sleep(forTimeInterval: 0.3)
            }
            if samples.isEmpty {
                self.add("结果：全部超时，目标不可达或 443 端口不通")
            } else {
                let average = samples.reduce(0, +) / Double(samples.count)
                let loss = (5 - samples.count) * 20
                self.add("结果：平均 \(String(format: "%.0f", average)) ms，最快 \(String(format: "%.0f", samples.min() ?? 0)) ms，最慢 \(String(format: "%.0f", samples.max() ?? 0)) ms，丢包 \(loss)%")
            }
            self.end()
        }
    }

    func dns(rawHost: String) {
        let host = cleanHost(rawHost)
        guard !host.isEmpty else { return }
        begin()
        DispatchQueue.global(qos: .userInitiated).async {
            self.add("DNS 查询 \(host)")
            let result = self.resolveDNS(host: host)
            if result.addresses.isEmpty {
                self.add("结果：解析失败（\(String(format: "%.0f", result.ms)) ms），DNS 可能有问题")
            } else {
                self.add("解析耗时：\(String(format: "%.0f", result.ms)) ms")
                for address in result.addresses.prefix(8) {
                    self.add(address)
                }
            }
            self.end()
        }
    }

    func portCheck(rawHost: String, rawPort: String) {
        let host = cleanHost(rawHost)
        guard !host.isEmpty, let port = UInt16(rawPort) else { return }
        begin()
        DispatchQueue.global(qos: .userInitiated).async {
            self.add("端口检测 \(host):\(port)")
            if let ms = self.tcpConnect(host: host, port: port, timeout: 4) {
                self.add("结果：端口开放，连接耗时 \(String(format: "%.0f", ms)) ms")
            } else {
                self.add("结果：端口不通（关闭、被防火墙拦截或目标不可达）")
            }
            self.end()
        }
    }

    func fullDiagnosis(rawHost: String) {
        let host = cleanHost(rawHost)
        guard !host.isEmpty else { return }
        begin()
        DispatchQueue.global(qos: .userInitiated).async {
            var problems: [String] = []

            let type = self.connectionType()
            self.add("连接类型：\(type)")
            if type == "无网络" {
                problems.append("当前没有可用网络，先检查 Wi-Fi 或蜂窝数据开关")
            }

            let dns = self.resolveDNS(host: host)
            if dns.addresses.isEmpty {
                self.add("DNS 解析：失败")
                problems.append("DNS 解析失败，问题可能在 DNS 服务器，换个网络或重启路由器试试")
            } else {
                self.add("DNS 解析：\(String(format: "%.0f", dns.ms)) ms，\(dns.addresses.first ?? "")")
                if dns.ms > 800 {
                    problems.append("DNS 解析偏慢（\(String(format: "%.0f", dns.ms)) ms），打开网页会先卡一下")
                }
            }

            var samples: [Double] = []
            for _ in 1...5 {
                if let ms = self.tcpConnect(host: host, port: 443) {
                    samples.append(ms)
                }
                Thread.sleep(forTimeInterval: 0.3)
            }
            if samples.isEmpty {
                self.add("TCP 延迟：全部超时")
                problems.append("连不上目标服务器，可能是目标网站故障、被拦截，或当前网络出口有问题")
            } else {
                let average = samples.reduce(0, +) / Double(samples.count)
                let loss = (5 - samples.count) * 20
                self.add("TCP 延迟：平均 \(String(format: "%.0f", average)) ms，丢包 \(loss)%")
                if loss > 0 {
                    problems.append("有丢包（\(loss)%），网络不稳定，Wi-Fi 信号或运营商线路可能有问题")
                }
                if average > 300 {
                    problems.append("延迟偏高（平均 \(String(format: "%.0f", average)) ms），服务器离得远或线路拥堵")
                }
            }

            if let https = self.httpsTime(host: host) {
                self.add("HTTPS 响应：\(String(format: "%.0f", https)) ms")
                if https > 3000 {
                    problems.append("网站响应慢（\(String(format: "%.0f", https)) ms），更像是网站服务器本身慢")
                }
            } else {
                self.add("HTTPS 响应：无响应")
                if !samples.isEmpty {
                    problems.append("能连上但网站不响应，问题更可能在网站服务器")
                }
            }

            DispatchQueue.main.async {
                if problems.isEmpty {
                    self.conclusion = "诊断结论：网络各层都正常，连接类型、DNS、延迟和网站响应都没发现问题。"
                } else {
                    self.conclusion = "诊断结论：" + problems.joined(separator: "；") + "。"
                }
            }
            self.end()
        }
    }
}

struct NetworkDiagnosticsView: View {
    @ObservedObject var lang: LanguageManager
    @Environment(\.presentationMode) private var presentationMode
    @StateObject private var engine = NetworkDiagnosticsEngine()
    @State private var host = "www.baidu.com"
    @State private var port = "443"

    private var zh: Bool { lang.lang == .zh }

    private func toolButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background(Color.white.opacity(0.16))
            .cornerRadius(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(engine.running)
        .opacity(engine.running ? 0.5 : 1)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.0, green: 0.28, blue: 0.85),
                    Color(red: 0.02, green: 0.16, blue: 0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Text(zh ? "专业网络诊断" : "Network Diagnostics")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 10) {
                    TextField(zh ? "输入网址或 IP" : "Host or IP", text: $host)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(.horizontal, 12)
                        .frame(height: 44)
                        .background(Color.white.opacity(0.16))
                        .cornerRadius(12)
                    TextField(zh ? "端口" : "Port", text: $port)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 72, height: 44)
                        .background(Color.white.opacity(0.16))
                        .cornerRadius(12)
                }

                HStack(spacing: 10) {
                    toolButton(title: zh ? "一键诊断" : "Diagnose", icon: compatSymbol("stethoscope", "heart.text.square")) {
                        engine.fullDiagnosis(rawHost: host)
                    }
                    toolButton(title: "Ping", icon: "waveform.path.ecg") {
                        engine.ping(rawHost: host)
                    }
                    toolButton(title: "DNS", icon: "list.bullet.rectangle") {
                        engine.dns(rawHost: host)
                    }
                    toolButton(title: zh ? "端口" : "Port", icon: compatSymbol("door.left.hand.open", "lock.open")) {
                        engine.portCheck(rawHost: host, rawPort: port)
                    }
                }

                if engine.running {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        Text(zh ? "诊断中…" : "Running…")
                            .foregroundColor(.white)
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(engine.lines.indices, id: \.self) { index in
                            Text(engine.lines[index])
                                .font(.system(size: 15, design: .monospaced))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if !engine.conclusion.isEmpty {
                            Text(engine.conclusion)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.yellow)
                                .padding(.top, 6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.25))
                    .cornerRadius(16)
                }

                Text(zh
                    ? "iOS 不给普通应用 ICMP 权限，Ping 用 TCP 连接耗时测量；真路由追踪同样做不了，一键诊断代替定位问题。"
                    : "iOS does not grant ICMP access, so Ping measures TCP connect time.")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
            }
            .padding(16)
        }
    }
}
