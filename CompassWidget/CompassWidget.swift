import WidgetKit
import SwiftUI
import ActivityKit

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

@main
struct CompassWidgetBundle: WidgetBundle {
    var body: some Widget {
        CompassLiveActivity()
    }
}


@available(iOS 16.1, *)
struct CarPlayQuakeView: View {
    let state: CompassAttributes.ContentState
    var counting: Bool {
        state.quakeCountdown > 1 && state.quakeEnd > Date().timeIntervalSince1970
    }
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            HStack(alignment: .center, spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.yellow)
                VStack(alignment: .leading, spacing: 1) {
                    // The countdown timer claims all offered width,
                    // which squeezed the title and suffix into
                    // "地..." / "秒后..." on CarPlay. Pin the timer
                    // to the width of "0:16" and shrink the row so
                    // all three parts fit on one line.
                    HStack(spacing: 4) {
                        Text("地震预警")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.red)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .layoutPriority(2)
                        if counting {
                            Text(timerInterval: Date()...Date(timeIntervalSince1970: state.quakeEnd), countsDown: true)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.yellow)
                                .monospacedDigit()
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(width: 46, alignment: .leading)
                        }
                        Text(counting ? "秒后到达" : "地震波已到达")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.yellow)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .layoutPriority(2)
                    }
                    Text(state.quake)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .allowsTightening(true)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯")
                        .font(.system(size: 9))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
        }
    }
}

@available(iOS 16.1, *)
struct CarPlayNavView: View {
    let state: CompassAttributes.ContentState

    private var isCruise: Bool {
        if state.navInstruction.contains("巡航") {
            return true
        }
        return state.navInstruction.contains("cruise")
    }

    private var turnText: String {
        let distance = state.navTurnDistance
        if isCruise {
            if state.navInstruction.contains("cruise") {
                return "Speed " + distance
            }
            return "速度 " + distance
        }
        if distance.isEmpty || distance == "已到达" || distance == "Arrived" {
            return distance
        }
        if distance.contains("米") || distance.contains("公里") {
            return "前方" + distance.replacingOccurrences(of: " ", with: "")
        }
        return "In " + distance
    }

    var body: some View {
        // Dedicated CarPlay navigation layout. Reusing the lock
        // card squeezed the centre column between the left and
        // right overlays: the instruction wrapped one word per
        // line and the distance / arrival rows were clipped.
        HStack(alignment: .center, spacing: 8) {
            VStack(spacing: 2) {
                Image(systemName: state.navIcon)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.green)
                Text(isCruise ? "巡航" : "导航")
                    .font(.system(size: 11))
                    .foregroundColor(.white)
            }
            .frame(width: 44)
            VStack(alignment: .center, spacing: 1) {
                Text(turnText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(state.navInstruction)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(3)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                Text("\(state.navArrival) · \(state.navRemaining)")
                    .font(.system(size: 11))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if !state.navCameraText.isEmpty {
                    NavCameraRow(state: state)
                } else if !state.navDestination.isEmpty {
                    Text(state.navDestination)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity)
            VStack(spacing: 1) {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)
                    .rotationEffect(.degrees(state.heading))
                    .animation(.linear(duration: 0.5), value: state.heading)
                Text("\(state.direction) \(Int(state.heading))°")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("速度 \(Int(max(0, state.navSpeed).rounded())) km/h")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.green)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 78)
        }
        .frame(maxWidth: .infinity)
    }
}

@available(iOS 16.1, *)
struct CarPlayInfoView: View {
    let state: CompassAttributes.ContentState
    var body: some View {
        // All five switches on is five rows of content in a short
        // CarPlay card. The stacked compass icon + label made the
        // column taller than the card, clipping the compass at
        // the top and altitude / pressure at the bottom. Put the
        // compass icon on the left, vertically centred, and keep
        // every text row compact so compass, speed, coords,
        // place and altitude / pressure all fit.
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "location.north.fill")
                .font(.system(size: 44))
                .foregroundColor(.blue)
            VStack(alignment: .center, spacing: 1) {
                Text("指南针 \(state.direction) \(Int(state.heading))°")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if state.carSpeed {
                    Text(state.mileSpeed
                        ? "速度 \(Int(max(0, state.speed * 0.621371))) mph"
                        : "速度 \(Int(max(0, state.speed))) km/h")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                if state.carCoords {
                    Text(String(format: "%.5f°, %.5f°", state.latitude, state.longitude))
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                if state.carPlace && !state.place.isEmpty {
                    Text(state.place)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                if state.carAltitude || (state.carPressure && state.pressure >= 0) {
                    Text("\(state.carAltitude ? "海拔 \(Int(state.altitude))m " : "")\(state.carPressure && state.pressure >= 0 ? "气压 \(String(format: "%.1f", state.pressure))hPa" : "")")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }
}

// 电子狗行：导航时在锁屏卡片和大岛底部显示
// 前方测速摄像头 / 红绿灯、限速圆牌，超速时整行变红。
// 小岛地方小，只显示摄像头图标加限速数字。
@available(iOS 16.1, *)
struct NavCameraRow: View {
    let state: CompassAttributes.ContentState

    var body: some View {
        HStack(spacing: 8) {
            Image(
                systemName: state.navCameraIsLight
                    ? "trafficlight.fill"
                    : "video.fill"
            )
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(
                state.navOverspeeding ? .white : .yellow
            )
            Text(state.navCameraText)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(
                    state.navOverspeeding ? .white : .yellow
                )
                .lineLimit(2)
                .minimumScaleFactor(0.65)
                .multilineTextAlignment(.leading)
            if !state.navSpeedLimitText.isEmpty {
                Text(state.navSpeedLimitText)
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.white))
                    .overlay(
                        Circle().stroke(Color.red, lineWidth: 5)
                    )
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    state.navOverspeeding
                        ? Color.red.opacity(0.92)
                        : Color.white.opacity(0.12)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    state.navOverspeeding
                        ? Color.red
                        : Color.yellow.opacity(0.7),
                    lineWidth: 1.5
                )
        )
    }
}

@available(iOS 16.1, *)
struct LockView: View {
    let context: ActivityViewContext<CompassAttributes>
    var isCarPlayFamily: Bool = false

    // The weather column is an overlay, so it does not make the lock
    // card taller by itself. When the altitude / pressure / coords /
    // place rows are switched off, the centre column shrinks and the
    // weather icon and last lines get clipped. Reserve the height the
    // weather column needs; the expanded island has its own regions
    // and is not affected.
    private var showsLockWeather: Bool {
        if isCarPlayFamily { return false }
        if !context.state.quake.isEmpty { return false }
        if context.state.navActive { return false }
        if !context.state.lockWeather { return false }
        return !context.state.weather.isEmpty
    }

    private var lockContentMinHeight: CGFloat {
        guard showsLockWeather else { return 0 }
        var extraRows = 0
        if context.state.humidity >= 0 { extraRows += 1 }
        if !context.state.windText.isEmpty { extraRows += 1 }
        if context.state.aqi >= 0 { extraRows += 1 }
        if context.state.feelsLike > -900 { extraRows += 1 }
        // Icon + weather line, plus one line per extra weather row.
        return CGFloat(64 + extraRows * 20)
    }

    // Cruise reuses the navigation card. The left overlay already
    // shows the big icon (car for cruise, turn arrow for navigation),
    // so the centre row shows text only, no repeated small icon.
    private var isCruise: Bool {
        if context.state.navInstruction.contains("巡航") {
            return true
        }
        return context.state.navInstruction.contains("cruise")
    }

    // Lock card centre text only. Cruise shows the current speed
    // labelled as speed; navigation shows the turn distance with
    // an "ahead" prefix. The compact island and CarPlay keep the
    // short text so they do not stretch or clip.
    private var lockNavTurnText: String {
        let distance = context.state.navTurnDistance
        if isCarPlayFamily {
            return distance
        }
        if isCruise {
            if context.state.navInstruction.contains("cruise") {
                return "Speed " + distance
            }
            return "速度 " + distance
        }
        if distance.isEmpty {
            return distance
        }
        if distance == "已到达" || distance == "Arrived" {
            return distance
        }
        if distance.contains("米") || distance.contains("公里") {
            let compact = distance.replacingOccurrences(
                of: " ",
                with: ""
            )
            return "前方" + compact
        }
        return "In " + distance
    }

    var body: some View {
            VStack(alignment: .center, spacing: 6) {
                if isCarPlayFamily && !context.state.quake.isEmpty { CarPlayQuakeView(state: context.state) }
                if isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive { CarPlayInfoView(state: context.state) }
                if isCarPlayFamily && context.state.quake.isEmpty && context.state.navActive { CarPlayNavView(state: context.state) }
                if !isCarPlayFamily && !context.state.quake.isEmpty { TimelineView(.periodic(from: .now, by: 1)) { _ in VStack(alignment: .center, spacing: 2) { Text("地震预警").font(.system(size: 22, weight: .bold)).foregroundColor(.red); Text(context.state.quake).font(.system(size: isCarPlayFamily ? 15 : 17, weight: .bold)).foregroundColor(.white).lineLimit(2).minimumScaleFactor(0.6).multilineTextAlignment(.center); if context.state.quakeCountdown > 1 && context.state.quakeEnd > Date().timeIntervalSince1970 { Text(timerInterval: Date()...Date(timeIntervalSince1970: context.state.quakeEnd), countsDown: true).font(.system(size: 30, weight: .bold)).foregroundColor(.yellow).monospacedDigit().multilineTextAlignment(.center).frame(maxWidth: .infinity, alignment: .center) }; Text(context.state.quakeCountdown > 1 && context.state.quakeEnd > Date().timeIntervalSince1970 ? "秒后到达" : "地震波已到达").font(.system(size: 24, weight: .bold)).foregroundColor(.yellow); Text("地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯").font(.system(size: 10)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.5) }.padding(.leading, isCarPlayFamily ? 8 : 64).padding(.trailing, 8) } }
                if !isCarPlayFamily && context.state.quake.isEmpty && context.state.navActive { VStack(spacing: 3) { HStack(spacing: 10) { Text(lockNavTurnText).font(.system(size: 27, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7) }; Text(context.state.navInstruction).font(.system(size: 15, weight: .semibold)).foregroundColor(.white).lineLimit(3).multilineTextAlignment(.center).minimumScaleFactor(0.55).allowsTightening(true).fixedSize(horizontal: false, vertical: true); Text("\(context.state.navArrival) · \(context.state.navRemaining)").font(.system(size: 14)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.55); if !context.state.navDestination.isEmpty && !(isCarPlayFamily && !context.state.navCameraText.isEmpty) { Text(context.state.navDestination).font(.system(size: 13)).foregroundColor(.gray).lineLimit(1).minimumScaleFactor(0.7) }; if !context.state.navCameraText.isEmpty { NavCameraRow(state: context.state) } }.padding(.leading, 64).padding(.trailing, 118) }
                if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && (context.state.lockCompass || context.state.lockLevel) { HStack(spacing: 8) { if context.state.lockCompass { Text("\(context.state.direction) \(Int(context.state.heading))°").font(.system(size: 24, weight: .bold)).foregroundColor(.white) }; if context.state.lockLevel { Text("\(context.state.level.isEmpty ? "水平仪" : context.state.level) \(String(format: "%.1f", context.state.tilt))°").font(.system(size: 18, weight: .semibold)).foregroundColor(.white) } } }
                if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && (isCarPlayFamily ? context.state.carSpeed : context.state.lockSpeed) { Text(context.state.mileSpeed ? "速度 \(Int(max(0, context.state.speed * 0.621371))) mph" : "速度 \(Int(max(0, context.state.speed))) km/h").font(.system(size: 24, weight: .semibold)).foregroundColor(.white) }
                if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && ((isCarPlayFamily ? context.state.carAltitude : context.state.lockAltitude) || (isCarPlayFamily ? context.state.carPressure : context.state.lockPressure)) { Text("\((isCarPlayFamily ? context.state.carAltitude : context.state.lockAltitude) ? "海拔 \(Int(context.state.altitude))m " : "")\((isCarPlayFamily ? context.state.carPressure : context.state.lockPressure) && context.state.pressure >= 0 ? "气压 \(String(format: "%.1f", context.state.pressure))hPa" : "")").foregroundColor(.white) }
                if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && (isCarPlayFamily ? context.state.carCoords : context.state.lockCoords) { Text(String(format: "%.5f°, %.5f°", context.state.latitude, context.state.longitude)).foregroundColor(.white) }
                if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && (isCarPlayFamily ? context.state.carPlace : context.state.lockPlace) && !context.state.place.isEmpty { Text(context.state.place).foregroundColor(.white) }
            }.frame(maxWidth: .infinity, minHeight: lockContentMinHeight).overlay(alignment: .leading) { if !isCarPlayFamily && !context.state.quake.isEmpty { Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 44)).foregroundColor(.yellow).padding(.leading, 16) } else if !isCarPlayFamily && context.state.quake.isEmpty && context.state.navActive { VStack(spacing: 2) { Image(systemName: context.state.navIcon).font(.system(size: 44, weight: .bold)).foregroundColor(.green); Text(context.state.navInstruction.contains("巡航") || context.state.navInstruction.contains("cruise") ? "巡航" : "导航").font(.system(size: 12)).foregroundColor(.white) }.padding(.leading, 16) } else if !isCarPlayFamily && context.state.quake.isEmpty && context.state.lockCompass { VStack(spacing: 2) { Image(systemName: "location.north.fill").font(.system(size: 44)).foregroundColor(.blue); Text("指南针").font(.system(size: 12)).foregroundColor(.white) }.padding(.leading, 16) } else if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.lockCompass && context.state.lockLevel == false { VStack(spacing: 2) { Image(systemName: "location.north.fill").font(.system(size: 44)).foregroundColor(.blue); Text("指南针").font(.system(size: 12)).foregroundColor(.white) }.padding(.leading, 16) } else if !isCarPlayFamily && context.state.quake.isEmpty && context.state.lockLevel { VStack(spacing: 2) { ZStack { Circle().stroke(Color.white, lineWidth: 1.5).frame(width: 56, height: 56); Circle().stroke(Color.white.opacity(0.7), lineWidth: 1).frame(width: 30, height: 30); Circle().fill(abs(context.state.tilt) < 0.5 ? Color.green : Color.white).frame(width: 20, height: 20).offset(x: CGFloat(max(-14, min(14, context.state.tiltX * 40))), y: CGFloat(max(-14, min(14, context.state.tiltY * 40)))) }; Text("牛眼水平仪").font(.system(size: 12)).foregroundColor(.white) } } }.overlay(alignment: .trailing) { if !isCarPlayFamily && context.state.quake.isEmpty && context.state.navActive { VStack(spacing: 2) { Image(systemName: "location.north.fill").font(.system(size: 34)).foregroundColor(.blue).rotationEffect(.degrees(context.state.heading)).animation(.linear(duration: 0.5), value: context.state.heading); Text("\(context.state.direction) \(Int(context.state.heading))°").font(.system(size: 16, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.8); Text("速度 \(Int(max(0, context.state.navSpeed).rounded())) km/h").font(.system(size: 15, weight: .semibold)).foregroundColor(.green).lineLimit(1) }.padding(.trailing, 14) } else if !isCarPlayFamily && context.state.quake.isEmpty && !context.state.navActive && context.state.lockWeather && !context.state.weather.isEmpty { VStack(spacing: 2) { Image(systemName: context.state.weatherIcon).font(.system(size: 36)).foregroundColor(.white); Text(context.state.weather).font(.system(size: 16)).foregroundColor(.white); if context.state.humidity >= 0 { Text("湿度 \(Int(context.state.humidity))%").font(.system(size: 14)).foregroundColor(.white) }; if !context.state.windText.isEmpty { Text(context.state.windText).font(.system(size: 14)).foregroundColor(.white) }; if context.state.aqi >= 0 { Text("空气质量 \(Int(context.state.aqi.rounded()))").font(.system(size: 14)).foregroundColor(.white) }; if context.state.feelsLike > -900 { Text("体感温度 \(Int(context.state.feelsLike.rounded()))°").font(.system(size: 14)).foregroundColor(.white) } } } }.padding(isCarPlayFamily ? 6 : 16).activityBackgroundTint(Color.black)
    }
}

@available(iOS 18.0, *)
struct SupplementalLockView: View {
    let context: ActivityViewContext<CompassAttributes>
    @Environment(\.activityFamily) private var family
    var body: some View { LockView(context: context, isCarPlayFamily: family == .small) }
}

@available(iOS 16.1, *)
struct CompassLiveActivity: Widget {
    var body: some WidgetConfiguration {
        if #available(iOS 18.0, *) {
            return config.supplementalActivityFamilies([.small])
        }
        return config
    }
    var config: some WidgetConfiguration {
        ActivityConfiguration(for: CompassAttributes.self) { context in
            Group { if #available(iOS 18.0, *) { SupplementalLockView(context: context) } else { LockView(context: context) } }
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    if !context.state.quake.isEmpty { VStack(spacing: 2) { Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 44)).foregroundColor(.yellow); Text("").font(.system(size: 12, weight: .bold)).foregroundColor(.red) }.offset(y: 32) } else if context.state.navActive { VStack(spacing: 2) { Image(systemName: context.state.navIcon).font(.system(size: 36, weight: .bold)).foregroundColor(.green); Text(context.state.navTurnDistance).font(.system(size: 13, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.65) }.offset(x: 8, y: 18) } else if context.state.lockLevel && context.state.level == "牛眼" {
                        VStack(spacing: 2) { ZStack {
                            Circle().stroke(Color.white, lineWidth: 1.5).frame(width: 56, height: 56)
                            Circle().stroke(Color.white.opacity(0.7), lineWidth: 1).frame(width: 30, height: 30)
                            Circle().fill(abs(context.state.tilt) < 0.5 ? Color.green : Color.white).frame(width: 20, height: 20).offset(x: CGFloat(max(-14, min(14, context.state.tiltX * 40))), y: CGFloat(max(-14, min(14, -context.state.tiltY * 40))))
                        }; Text("牛眼水平仪").font(.system(size: 12)).foregroundColor(.white) }.offset(y: 20)
                    } else if context.state.lockCompass {
                        VStack(spacing: 2) { Image(systemName: "location.north.fill").font(.system(size: 56)).foregroundColor(.blue); Text("指南针").font(.system(size: 16)).foregroundColor(.white) }.offset(x: 14, y: 28)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    if !context.state.quake.isEmpty { TimelineView(.periodic(from: .now, by: 1)) { _ in VStack(alignment: .center, spacing: 1) { Text("地震预警").font(.system(size: 18, weight: .bold)).foregroundColor(.red); Text(context.state.quake).font(.system(size: 13, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.65); if context.state.quakeCountdown > 1 && context.state.quakeEnd > Date().timeIntervalSince1970 { Text(timerInterval: Date()...Date(timeIntervalSince1970: context.state.quakeEnd), countsDown: true).font(.system(size: 26, weight: .bold)).foregroundColor(.yellow).monospacedDigit().multilineTextAlignment(.center).frame(maxWidth: .infinity, alignment: .center) }; Text(context.state.quakeCountdown > 1 && context.state.quakeEnd > Date().timeIntervalSince1970 ? "秒后到达" : "地震波已到达").font(.system(size: 17, weight: .bold)).foregroundColor(.yellow); Text("地震避险要点：勿慌乱、先躲避、后撤离、找空间、保护头、忌电梯").font(.system(size: 9)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.5) }.offset(y: 4) } } else if context.state.navActive { VStack(spacing: 2) { Text(context.state.navInstruction).font(.system(size: 16, weight: .bold)).foregroundColor(.white).lineLimit(3).multilineTextAlignment(.center).minimumScaleFactor(0.55).allowsTightening(true).fixedSize(horizontal: false, vertical: true); if !context.state.navDestination.isEmpty { Text(context.state.navDestination).font(.system(size: 12)).foregroundColor(.gray).lineLimit(1).minimumScaleFactor(0.7) }; Text("\(context.state.navArrival) · \(context.state.navRemaining)").font(.system(size: 14, weight: .semibold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.6) }.offset(y: 8) } else { VStack(spacing: 1) { HStack(spacing: 6) { if context.state.lockCompass { Text("\(context.state.direction) \(Int(context.state.heading))°").foregroundColor(.white) }; HStack(spacing: 4) { if context.state.lockLevel && !context.state.level.isEmpty { Text("\(context.state.level) \(String(format: "%.1f", context.state.tilt))°"); if abs(context.state.tilt) < 0.5 { Text("已水平") } } }.foregroundColor(abs(context.state.tilt) < 0.5 ? .green : .white) }.font(.system(size: 20, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7); if context.state.lockSpeed && context.state.bigSpeed >= 0 { Text("速度 \(Int(context.state.bigSpeed.rounded())) km/h").font(.system(size: 19, weight: .semibold)).foregroundColor(.white).lineLimit(1) }; if (context.state.lockAltitude && context.state.altitude > -9999) || (context.state.lockPressure && context.state.pressure >= 0) { Text("\(!context.state.lockAltitude || context.state.altitude < -9999 ? "" : "海拔 \(Int(context.state.altitude))m  ")\(!context.state.lockPressure || context.state.pressure < 0 ? "" : "气压 \(String(format: "%.1f", context.state.pressure))hPa")").font(.system(size: 13)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.6) }; if context.state.lockCoords && (context.state.latitude != 0 || context.state.longitude != 0) { Text("经纬度：\(String(format: "%.5f", context.state.latitude)), \(String(format: "%.5f", context.state.longitude))").font(.system(size: 12)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.55) }; if context.state.lockPlace && !context.state.place.isEmpty { Text(context.state.place).font(.system(size: 12)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.65) } }.offset(y: 6) }
                }
                DynamicIslandExpandedRegion(.trailing) { if context.state.quake.isEmpty && context.state.navActive { VStack(spacing: 2) { Text("\(Int(max(0, context.state.navSpeed).rounded()))").font(.system(size: 30, weight: .bold)).foregroundColor(.white); Text("km/h").font(.system(size: 12)).foregroundColor(.gray) }.offset(x: -6, y: 14) } else if context.state.quake.isEmpty { VStack(spacing: 2) { Image(systemName: context.state.weatherIcon).font(.system(size: 36)).foregroundColor(.white); Text(context.state.weather).font(.system(size: 16, weight: .semibold)).foregroundColor(.white); if context.state.humidity >= 0 { Text("湿度 \(Int(context.state.humidity))%").font(.system(size: 12)).foregroundColor(.white) }; if !context.state.windText.isEmpty { Text(context.state.windText).font(.system(size: 12)).foregroundColor(.white) }; if context.state.aqi >= 0 { Text("空气质量 \(Int(context.state.aqi.rounded()))").font(.system(size: 12)).foregroundColor(.white) }; if context.state.feelsLike > -900 { Text("体感温度 \(Int(context.state.feelsLike.rounded()))°").font(.system(size: 12)).foregroundColor(.white) } }.offset(y: -6) } }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.quake.isEmpty
                        && context.state.navActive
                        && !context.state.navCameraText.isEmpty {
                        NavCameraRow(state: context.state)
                            .padding(.top, 6)
                    } else {
                        EmptyView()
                    }
                }
            } compactLeading: {
                if !context.state.quake.isEmpty { Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 18, weight: .bold)).foregroundColor(.yellow) } else if context.state.navActive { if !context.state.navCameraText.isEmpty && !context.state.navCameraIsLight && !context.state.navSpeedLimitText.isEmpty { HStack(spacing: 3) { Image(systemName: context.state.navIcon).font(.system(size: 16, weight: .bold)).foregroundColor(.green); Text(context.state.navTurnDistance).font(.system(size: 14, weight: .semibold)).foregroundColor(.white).lineLimit(1) } } else { Image(systemName: context.state.navIcon).font(.system(size: 18, weight: .bold)).foregroundColor(.green) } } else if context.state.smallMode == 1 { Image(systemName: "gauge.with.dots.needle.33percent").font(.system(size: 18)).foregroundColor(.green) } else if context.state.smallMode == 2 { HStack(spacing: 2) { Image(systemName: "location.north.fill").font(.system(size: 12)).foregroundColor(.blue); Text("\(Int(context.state.heading))°").font(.system(size: 14, weight: .semibold)).foregroundColor(.white) } } else { Image(systemName: "location.north.fill").font(.system(size: 18)).foregroundColor(.blue) }
            } compactTrailing: {
                if !context.state.quake.isEmpty {
                    // Compact island height fits one line only; the
                    // three-line stack was clipped top and bottom.
                    // A timer Text also claims all offered width, which
                    // stretched the compact island across the screen,
                    // so pin it to the width of "0:14" at this font.
                    if context.state.quakeCountdown > 1 && context.state.quakeEnd > Date().timeIntervalSince1970 {
                        Text(timerInterval: Date()...Date(timeIntervalSince1970: context.state.quakeEnd), countsDown: true)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.yellow)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 46, alignment: .trailing)
                    } else {
                        Text("已到达")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.yellow)
                            .lineLimit(1)
                    }
                } else if context.state.navActive { if !context.state.navCameraText.isEmpty && !context.state.navCameraIsLight && !context.state.navSpeedLimitText.isEmpty { HStack(spacing: 3) { Image(systemName: "video.fill").font(.system(size: 14, weight: .bold)).foregroundColor(context.state.navOverspeeding ? .red : .yellow); Text(context.state.navSpeedLimitText).font(.system(size: 15, weight: .bold)).foregroundColor(context.state.navOverspeeding ? .red : .yellow).lineLimit(1) } } else { Text(context.state.navTurnDistance).font(.system(size: 15, weight: .semibold)).foregroundColor(.white) } } else if context.state.smallMode == 1 { Text(context.state.mileSpeed ? "\(Int(max(0, context.state.speed * 0.621371).rounded())) mph" : "\(Int(max(0, context.state.speed).rounded())) km/h").font(.system(size: 15, weight: .semibold)).foregroundColor(.white) } else if context.state.smallMode == 2 { Text(context.state.mileSpeed ? "\(Int(max(0, context.state.speed * 0.621371).rounded())) mph" : "\(Int(max(0, context.state.speed).rounded())) km/h").font(.system(size: 14, weight: .semibold)).foregroundColor(.white) } else { Text("\(context.state.direction) \(Int(context.state.heading))°").font(.system(size: 15, weight: .semibold)).foregroundColor(.white) }
            } minimal: {
                if context.state.quake.isEmpty
                    && context.state.navActive
                    && !context.state.navCameraText.isEmpty
                    && !context.state.navCameraIsLight {
                    Image(systemName: "video.fill")
                        .foregroundColor(
                            context.state.navOverspeeding
                                ? .red
                                : .yellow
                        )
                } else {
                    Image(systemName: !context.state.quake.isEmpty ? "exclamationmark.triangle.fill" : (context.state.navActive ? context.state.navIcon : "location.north.fill")).foregroundColor(!context.state.quake.isEmpty ? .yellow : (context.state.navActive ? .green : .blue))
                }
            }
        }
    }

}

@available(iOS 18.0, *)
struct CompassLiveActivity18: Widget {
    var body: some WidgetConfiguration {
        CompassLiveActivity().config.supplementalActivityFamilies([.small])
    }
}
