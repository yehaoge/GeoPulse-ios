// AppConfiguration.swift
// Extracted from GeoPulse.swift: lines 2561-3092
// Module: 应用入口与语言配置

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

class AppDelegate: NSObject, UIApplicationDelegate { static var mask: UIInterfaceOrientationMask = .portrait; func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { AppDelegate.mask } }
@main
struct GeoPulseApp: App { @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    init() {
        if UserDefaults.standard.object(forKey: "feature.lockScreen") == nil { UserDefaults.standard.set(true, forKey: "feature.lockScreen") }; UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "feature.lockScreen"), forKey: "feature.dynamicIsland"); DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            print("GeoPulse startup: compass")
            CM7.shared.start()
            print("GeoPulse startup: island")
            CM7.shared.pushIsland()
            print("GeoPulse startup: track")
            _ = MT7.shared
            print("GeoPulse startup: done")
        }
        NotificationCenter.default.addObserver(forName: UIApplication.willTerminateNotification, object: nil, queue: .main) { _ in
            if #available(iOS 16.2, *) { let sem = DispatchSemaphore(value: 0); Task { for a in Activity<CompassAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }; sem.signal() }; _ = sem.wait(timeout: .now() + 2) }
        }
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
// MARK: - 多语言（中文 / English，默认跟随系统）
enum Lang { case zh, en }
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, zh, en
    var id: String { rawValue }
}
enum K: Hashable {
    case title, connection, localIP, subnetMask, publicIP, publicIPv6, regionNode, cellularTech
    case ipLocation, ipPhoneQuery, ipQueryTitle, ipInputHint, query, querying, queryFailed, isp, asn
    case phoneQueryTitle, phoneInputHint, phoneLocation, phoneFailed, phoneNumber, ipSectionTitle
    case connChecking, connNone, connWifi, connCellular, connWired, connOther
    case phaseIdle, phasePing, phaseDownload, phaseUpload, phaseDone
    case download, upload, latency, jitter
    case start, running, stop, again
    case history, clear, noHistory, deleteItem, time, type, ipPrefix
    case testFailed, language, langSystem, unit
    case about, done, versionLabel, aboutFeatures, aboutNote, authorQQ, supportAuthor
    case statsMax, statsMin, statsAvg, stability, stableGood, stableOk, stableBad
    case liveCurve, loss, node, nodeChinaAuto, nodeMobile, nodeUnicom, nodeTelecom, nodeBroadnet, nodeEducation
    case nodeGlobal, nodeGlobalCloudflare, nodeGlobalTokyo, nodeGlobalSeoul
    case nodeGlobalSingapore, nodeGlobalSydney, nodeGlobalLosAngeles
    case nodeGlobalHongKong, nodeGlobalMacau, nodeGlobalTaiwan, nodeGlobalCanada
    case nodeGlobalGermany
    case nodeGlobalNetherlands
    case nodeGlobalSweden
    case nodeGlobalIndia
    case nodeGlobalIsrael
    case nodeGlobalFinland
    case nodeGlobalPoland
    case nodeGlobalItaly
    case nodeGlobalTurkey
    case nodeGlobalSpain
    case nodeGlobalUK
    case nodeGlobalPakistan
    case nodeGlobalUAE
    case nodeGlobalUkraine
    case nodeGlobalRussia
    case nodeGlobalSwitzerland
    case nodeGlobalBelgium
    case nodeGlobalBrazil
    case nodeGlobalFrance
    case nodeGlobalRomania
    case nodeGlobalThailand
    case nodeGlobalVietnam
    case nodeGlobalSouthAfrica
    case nodeGlobalArmenia
    case nodeGlobalColombia
    case nodeGlobalTurkmenistan
    case nodeGlobalPhilippines
    case nodeGlobalAfghanistan
    case nodeGlobalOman
    case nodeGlobalAzerbaijan
    case nodeGlobalBahrain
    case nodeGlobalBhutan
    case nodeGlobalTimorLeste
    case nodeGlobalGeorgia
    case nodeGlobalKazakhstan
    case nodeGlobalKyrgyzstan
    case nodeGlobalCambodia
    case nodeGlobalQatar
    case nodeGlobalKuwait
    case nodeGlobalLaos
    case nodeGlobalLebanon
    case nodeGlobalMaldives
    case nodeGlobalMalaysia
    case nodeGlobalMongolia
    case nodeGlobalBangladesh
    case nodeGlobalMyanmar
    case nodeGlobalNepal
    case nodeGlobalSaudiArabia
    case nodeGlobalSriLanka
    case nodeGlobalTajikistan
    case nodeGlobalBrunei
    case nodeGlobalUzbekistan
    case nodeGlobalSyria
    case nodeGlobalYemen
    case nodeGlobalIraq
    case nodeGlobalIran
    case nodeGlobalIndonesia
    case nodeGlobalJordan
    case nodeGlobalCyprus
    case nodeGlobalAlbania
    case nodeGlobalAndorra
    case nodeGlobalAustria
    case nodeGlobalBelarus
    case nodeGlobalBulgaria
    case nodeGlobalNorthMacedonia
    case nodeGlobalIceland
    case nodeGlobalBosnia
    case nodeGlobalDenmark
    case nodeGlobalMontenegro
    case nodeGlobalCzechia
    case nodeGlobalCroatia
    case nodeGlobalLatvia
    case nodeGlobalLithuania
    case nodeGlobalLiechtenstein
    case nodeGlobalLuxembourg
    case nodeGlobalMalta
    case nodeGlobalMoldova
    case nodeGlobalNorway
    case nodeGlobalPortugal
    case nodeGlobalSerbia
    case nodeGlobalSlovakia
    case nodeGlobalSlovenia
    case nodeGlobalGreece
    case nodeGlobalHungary
    case nodeGlobalEstonia
    case nodeGlobalIreland
    case nodeGlobalAlgeria
    case nodeGlobalEgypt
    case nodeGlobalEthiopia
    case nodeGlobalAngola
    case nodeGlobalBenin
    case nodeGlobalBotswana
    case nodeGlobalBurkinaFaso
    case nodeGlobalBurundi
    case nodeGlobalEquatorialGuinea
    case nodeGlobalTogo
    case nodeGlobalGambia
    case nodeGlobalDRCongo
    case nodeGlobalGhana
    case nodeGlobalGabon
    case nodeGlobalDjibouti
    case nodeGlobalGuinea
    case nodeGlobalZimbabwe
    case nodeGlobalCameroon
    case nodeGlobalComoros
    case nodeGlobalCoteDIvoire
    case nodeGlobalKenya
    case nodeGlobalLesotho
    case nodeGlobalLiberia
    case nodeGlobalLibya
    case nodeGlobalRwanda
    case nodeGlobalMadagascar
    case nodeGlobalMalawi
    case nodeGlobalMali
    case nodeGlobalMauritius
    case nodeGlobalMauritania
    case nodeGlobalMorocco
    case nodeGlobalMozambique
    case nodeGlobalNamibia
    case nodeGlobalNiger
    case nodeGlobalNigeria
    case nodeGlobalSierraLeone
    case nodeGlobalSenegal
    case nodeGlobalSeychelles
    case nodeGlobalSaoTome
    case nodeGlobalEswatini
    case nodeGlobalSomalia
    case nodeGlobalTanzania
    case nodeGlobalTunisia
    case nodeGlobalUganda
    case nodeGlobalChad
    case nodeGlobalCentralAfricanRepublic
    case nodeGlobalAntiguaBarbuda
    case nodeGlobalBarbados
    case nodeGlobalBahamas
    case nodeGlobalPanama
    case nodeGlobalBelize
    case nodeGlobalDominicanRepublic
    case nodeGlobalDominica
    case nodeGlobalGrenada
    case nodeGlobalCostaRica
    case nodeGlobalHaiti
    case nodeGlobalHonduras
    case nodeGlobalMexico
    case nodeGlobalNicaragua
    case nodeGlobalElSalvador
    case nodeGlobalSaintKittsNevis
    case nodeGlobalSaintLucia
    case nodeGlobalSaintVincentGrenadines
    case nodeGlobalTrinidadTobago
    case nodeGlobalGuatemala
    case nodeGlobalJamaica
    case nodeGlobalMonaco
    case nodeGlobalSudan
    case nodeGlobalSouthSudan
    case nodeGlobalZambia
    case nodeGlobalCapeVerde
    case nodeGlobalArgentina
    case nodeGlobalParaguay
    case nodeGlobalPeru
    case nodeGlobalBolivia
    case nodeGlobalEcuador
    case nodeGlobalGuyana
    case nodeGlobalSuriname
    case nodeGlobalVenezuela
    case nodeGlobalUruguay
    case nodeGlobalChile
    case nodeGlobalPapuaNewGuinea
    case nodeGlobalFiji
    case nodeGlobalKiribati
    case nodeGlobalMarshallIslands
    case nodeGlobalMicronesia
    case nodeGlobalNauru
    case nodeGlobalPalau
    case nodeGlobalSamoa
    case nodeGlobalSolomonIslands
    case nodeGlobalTonga
    case nodeGlobalTuvalu
    case nodeGlobalVanuatu
    case nodeGlobalNewZealand
}
final class LanguageManager: ObservableObject {
    private let key = "app.language"
    @Published var setting: AppLanguage {
        didSet { UserDefaults.standard.set(setting.rawValue, forKey: key) }
    }
    init() {
        let saved = UserDefaults.standard.string(forKey: "app.language") ?? ""
        setting = AppLanguage(rawValue: saved) ?? .system
        NotificationCenter.default.addObserver(forName: NSLocale.currentLocaleDidChangeNotification, object: nil, queue: .main) { [weak self] _ in self?.objectWillChange.send() }
        NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { [weak self] _ in self?.objectWillChange.send() }
    }
    // 实际使用的语言：选"跟随系统"时按系统首选语言判断，中文系统用中文，其余用英文
    var lang: Lang {
        switch setting {
        case .zh: return .zh
        case .en: return .en
        case .system:
            let code = (UserDefaults.standard.array(forKey: "AppleLanguages")?.first as? String) ?? Locale.preferredLanguages.first ?? "en"
            return code.hasPrefix("zh") ? .zh : .en
        }
    }
    var locale: Locale { Locale(identifier: lang == .zh ? "zh_CN" : "en_US") }
    func t(_ k: K) -> String {
        guard let pair = Self.table[k] else { return "" }
        return lang == .zh ? pair.zh : pair.en
    }
    func name(of l: AppLanguage) -> String {
        switch l {
        case .system: return t(.langSystem)
        case .zh: return "中文"
        case .en: return "English"
        }
    }
    private typealias Pair = (zh: String, en: String)
    private static let table: [K: Pair] = [
        .title: ("GeoPulse", "GeoPulse"),
        .connection: ("连接方式", "Connection"),
        .localIP: ("局域网 IP", "Local IP"),
        .subnetMask: ("子网掩码", "Subnet Mask"),
        .publicIP: ("公网 IPv4", "Public IPv4"),
        .publicIPv6: ("公网 IPv6", "Public IPv6"),
        .regionNode: ("出口地区 / 节点", "Region / Server"),
        .ipLocation: ("IP 归属地", "IP Location"),
        .ipPhoneQuery: ("IP 和手机号归属地查询", "IP & Phone Lookup"),
        .ipQueryTitle: ("IP 和手机号码归属地查询", "IP & Phone Lookup"),
        .phoneQueryTitle: ("手机号码归属地查询", "Phone Number Lookup"),
        .phoneInputHint: ("输入手机号码", "Enter a phone number"),
        .phoneLocation: ("手机归属地", "Phone Location"),
        .phoneFailed: ("查询失败，检查号码是否正确", "Lookup failed, check the number"),
        .phoneNumber: ("手机号码", "Phone Number"),
        .ipSectionTitle: ("IP 地址归属地查询", "IP Address Lookup"),
        .ipInputHint: ("输入 IP 地址", "Enter an IP address"),
        .query: ("查询", "Look Up"),
        .querying: ("查询中…", "Looking up…"),
        .queryFailed: ("查询失败，检查 IP 是否正确", "Lookup failed, check the IP"),
        .isp: ("运营商", "ISP"),
        .asn: ("ASN", "ASN"),
        .cellularTech: ("蜂窝制式", "Cellular"),
        .statsMax: ("最高", "Max"),
        .statsMin: ("最低", "Min"),
        .statsAvg: ("平均", "Avg"),
        .stability: ("稳定性", "Stability"),
        .stableGood: ("很稳定", "Very stable"),
        .stableOk: ("比较稳定", "Fairly stable"),
        .stableBad: ("波动较大", "Unstable"),
        .liveCurve: ("实时速度曲线", "Live Speed"),
        .loss: ("丢包", "Loss"),
        .node: ("测速节点", "Server"),
        .nodeChinaAuto: ("国内节点 · 自动", "China · Auto"),
        .nodeMobile: ("国内节点 · 中国移动", "China Mobile"),
        .nodeUnicom: ("国内节点 · 中国联通", "China Unicom"),
        .nodeTelecom: ("国内节点 · 中国电信", "China Telecom"),
        .nodeBroadnet: ("国内节点 · 中国广电", "China Broadnet"),
        .nodeEducation: ("国内节点 · 中国教育网", "China Education Network"),
        .nodeGlobal: ("全球节点 · 自动", "Global · Auto"),
        .nodeGlobalCloudflare: ("全球节点 · Cloudflare", "Global · Cloudflare"),
        .nodeGlobalTokyo: ("全球节点 · 日本", "Global · Japan"),
        .nodeGlobalSeoul: ("全球节点 · 韩国", "Global · Korea"),
        .nodeGlobalSingapore: ("全球节点 · 新加坡", "Global · Singapore"),
        .nodeGlobalSydney: ("全球节点 · 澳大利亚", "Global · Australia"),
        .nodeGlobalLosAngeles: ("全球节点 · 美国", "Global · USA"),
        .nodeGlobalHongKong: ("全球节点 · 香港", "Global · Hong Kong"),
        .nodeGlobalMacau: ("全球节点 · 澳门", "Global · Macau"),
        .nodeGlobalTaiwan: ("全球节点 · 台湾", "Global · Taiwan"),
        .nodeGlobalCanada: ("全球节点 · 加拿大", "Global · Canada"),
        .nodeGlobalGermany: ("全球节点 · 德国", "Global · Germany"),
        .nodeGlobalNetherlands: ("全球节点 · 荷兰", "Global · Netherlands"),
        .nodeGlobalSweden: ("全球节点 · 瑞典", "Global · Sweden"),
        .nodeGlobalIndia: ("全球节点 · 印度", "Global · India"),
        .nodeGlobalIsrael: ("全球节点 · 以色列", "Global · Israel"),
        .nodeGlobalFinland: ("全球节点 · 芬兰", "Global · Finland"),
        .nodeGlobalPoland: ("全球节点 · 波兰", "Global · Poland"),
        .nodeGlobalItaly: ("全球节点 · 意大利", "Global · Italy"),
        .nodeGlobalTurkey: ("全球节点 · 土耳其", "Global · Turkey"),
        .nodeGlobalSpain: ("全球节点 · 西班牙", "Global · Spain"),
        .nodeGlobalUK: ("全球节点 · 英国", "Global · United Kingdom"),
        .nodeGlobalPakistan: ("全球节点 · 巴基斯坦", "Global · Pakistan"),
        .nodeGlobalUAE: ("全球节点 · 阿联酋", "Global · UAE"),
        .nodeGlobalUkraine: ("全球节点 · 乌克兰", "Global · Ukraine"),
        .nodeGlobalRussia: ("全球节点 · 俄罗斯", "Global · Russia"),
        .nodeGlobalSwitzerland: ("全球节点 · 瑞士", "Global · Switzerland"),
        .nodeGlobalBelgium: ("全球节点 · 比利时", "Global · Belgium"),
        .nodeGlobalBrazil: ("全球节点 · 巴西", "Global · Brazil"),
        .nodeGlobalFrance: ("全球节点 · 法国", "Global · France"),
        .nodeGlobalRomania: ("全球节点 · 罗马尼亚", "Global · Romania"),
        .nodeGlobalThailand: ("全球节点 · 泰国", "Global · Thailand"),
        .nodeGlobalVietnam: ("全球节点 · 越南", "Global · Vietnam"),
        .nodeGlobalSouthAfrica: ("全球节点 · 南非", "Global · South Africa"),
        .nodeGlobalArmenia: ("全球节点 · 亚美尼亚", "Global · Armenia"),
        .nodeGlobalColombia: ("全球节点 · 哥伦比亚", "Global · Colombia"),
        .nodeGlobalTurkmenistan: ("全球节点 · 土库曼斯坦", "Global · Turkmenistan"),
        .nodeGlobalPhilippines: ("全球节点 · 菲律宾", "Global · Philippines"),
        .nodeGlobalAfghanistan: ("全球节点 · 阿富汗", "Global · Afghanistan"),
        .nodeGlobalOman: ("全球节点 · 阿曼", "Global · Oman"),
        .nodeGlobalAzerbaijan: ("全球节点 · 阿塞拜疆", "Global · Azerbaijan"),
        .nodeGlobalBahrain: ("全球节点 · 巴林", "Global · Bahrain"),
        .nodeGlobalBhutan: ("全球节点 · 不丹", "Global · Bhutan"),
        .nodeGlobalTimorLeste: ("全球节点 · 东帝汶", "Global · Timor-Leste"),
        .nodeGlobalGeorgia: ("全球节点 · 格鲁吉亚", "Global · Georgia"),
        .nodeGlobalKazakhstan: ("全球节点 · 哈萨克斯坦", "Global · Kazakhstan"),
        .nodeGlobalKyrgyzstan: ("全球节点 · 吉尔吉斯斯坦", "Global · Kyrgyzstan"),
        .nodeGlobalCambodia: ("全球节点 · 柬埔寨", "Global · Cambodia"),
        .nodeGlobalQatar: ("全球节点 · 卡塔尔", "Global · Qatar"),
        .nodeGlobalKuwait: ("全球节点 · 科威特", "Global · Kuwait"),
        .nodeGlobalLaos: ("全球节点 · 老挝", "Global · Laos"),
        .nodeGlobalLebanon: ("全球节点 · 黎巴嫩", "Global · Lebanon"),
        .nodeGlobalMaldives: ("全球节点 · 马尔代夫", "Global · Maldives"),
        .nodeGlobalMalaysia: ("全球节点 · 马来西亚", "Global · Malaysia"),
        .nodeGlobalMongolia: ("全球节点 · 蒙古", "Global · Mongolia"),
        .nodeGlobalBangladesh: ("全球节点 · 孟加拉国", "Global · Bangladesh"),
        .nodeGlobalMyanmar: ("全球节点 · 缅甸", "Global · Myanmar"),
        .nodeGlobalNepal: ("全球节点 · 尼泊尔", "Global · Nepal"),
        .nodeGlobalSaudiArabia: ("全球节点 · 沙特阿拉伯", "Global · Saudi Arabia"),
        .nodeGlobalSriLanka: ("全球节点 · 斯里兰卡", "Global · Sri Lanka"),
        .nodeGlobalTajikistan: ("全球节点 · 塔吉克斯坦", "Global · Tajikistan"),
        .nodeGlobalBrunei: ("全球节点 · 文莱", "Global · Brunei"),
        .nodeGlobalUzbekistan: ("全球节点 · 乌兹别克斯坦", "Global · Uzbekistan"),
        .nodeGlobalSyria: ("全球节点 · 叙利亚", "Global · Syria"),
        .nodeGlobalYemen: ("全球节点 · 也门", "Global · Yemen"),
        .nodeGlobalIraq: ("全球节点 · 伊拉克", "Global · Iraq"),
        .nodeGlobalIran: ("全球节点 · 伊朗", "Global · Iran"),
        .nodeGlobalIndonesia: ("全球节点 · 印度尼西亚", "Global · Indonesia"),
        .nodeGlobalJordan: ("全球节点 · 约旦", "Global · Jordan"),
        .nodeGlobalCyprus: ("全球节点 · 塞浦路斯", "Global · Cyprus"),
        .nodeGlobalAlbania: ("全球节点 · 阿尔巴尼亚", "Global · Albania"),
        .nodeGlobalAndorra: ("全球节点 · 安道尔", "Global · Andorra"),
        .nodeGlobalAustria: ("全球节点 · 奥地利", "Global · Austria"),
        .nodeGlobalBelarus: ("全球节点 · 白俄罗斯", "Global · Belarus"),
        .nodeGlobalBulgaria: ("全球节点 · 保加利亚", "Global · Bulgaria"),
        .nodeGlobalNorthMacedonia: ("全球节点 · 北马其顿", "Global · North Macedonia"),
        .nodeGlobalIceland: ("全球节点 · 冰岛", "Global · Iceland"),
        .nodeGlobalBosnia: ("全球节点 · 波黑", "Global · Bosnia and Herzegovina"),
        .nodeGlobalDenmark: ("全球节点 · 丹麦", "Global · Denmark"),
        .nodeGlobalMontenegro: ("全球节点 · 黑山", "Global · Montenegro"),
        .nodeGlobalCzechia: ("全球节点 · 捷克", "Global · Czechia"),
        .nodeGlobalCroatia: ("全球节点 · 克罗地亚", "Global · Croatia"),
        .nodeGlobalLatvia: ("全球节点 · 拉脱维亚", "Global · Latvia"),
        .nodeGlobalLithuania: ("全球节点 · 立陶宛", "Global · Lithuania"),
        .nodeGlobalLiechtenstein: ("全球节点 · 列支敦士登", "Global · Liechtenstein"),
        .nodeGlobalLuxembourg: ("全球节点 · 卢森堡", "Global · Luxembourg"),
        .nodeGlobalMalta: ("全球节点 · 马耳他", "Global · Malta"),
        .nodeGlobalMoldova: ("全球节点 · 摩尔多瓦", "Global · Moldova"),
        .nodeGlobalNorway: ("全球节点 · 挪威", "Global · Norway"),
        .nodeGlobalPortugal: ("全球节点 · 葡萄牙", "Global · Portugal"),
        .nodeGlobalSerbia: ("全球节点 · 塞尔维亚", "Global · Serbia"),
        .nodeGlobalSlovakia: ("全球节点 · 斯洛伐克", "Global · Slovakia"),
        .nodeGlobalSlovenia: ("全球节点 · 斯洛文尼亚", "Global · Slovenia"),
        .nodeGlobalGreece: ("全球节点 · 希腊", "Global · Greece"),
        .nodeGlobalHungary: ("全球节点 · 匈牙利", "Global · Hungary"),
        .nodeGlobalEstonia: ("全球节点 · 爱沙尼亚", "Global · Estonia"),
        .nodeGlobalIreland: ("全球节点 · 爱尔兰", "Global · Ireland"),
        .nodeGlobalAlgeria: ("全球节点 · 阿尔及利亚", "Global · Algeria"),
        .nodeGlobalEgypt: ("全球节点 · 埃及", "Global · Egypt"),
        .nodeGlobalEthiopia: ("全球节点 · 埃塞俄比亚", "Global · Ethiopia"),
        .nodeGlobalAngola: ("全球节点 · 安哥拉", "Global · Angola"),
        .nodeGlobalBenin: ("全球节点 · 贝宁", "Global · Benin"),
        .nodeGlobalBotswana: ("全球节点 · 博茨瓦纳", "Global · Botswana"),
        .nodeGlobalBurkinaFaso: ("全球节点 · 布基纳法索", "Global · Burkina Faso"),
        .nodeGlobalBurundi: ("全球节点 · 布隆迪", "Global · Burundi"),
        .nodeGlobalEquatorialGuinea: ("全球节点 · 赤道几内亚", "Global · Equatorial Guinea"),
        .nodeGlobalTogo: ("全球节点 · 多哥", "Global · Togo"),
        .nodeGlobalGambia: ("全球节点 · 冈比亚", "Global · Gambia"),
        .nodeGlobalDRCongo: ("全球节点 · 刚果（金）", "Global · DR Congo"),
        .nodeGlobalGhana: ("全球节点 · 加纳", "Global · Ghana"),
        .nodeGlobalGabon: ("全球节点 · 加蓬", "Global · Gabon"),
        .nodeGlobalDjibouti: ("全球节点 · 吉布提", "Global · Djibouti"),
        .nodeGlobalGuinea: ("全球节点 · 几内亚", "Global · Guinea"),
        .nodeGlobalZimbabwe: ("全球节点 · 津巴布韦", "Global · Zimbabwe"),
        .nodeGlobalCameroon: ("全球节点 · 喀麦隆", "Global · Cameroon"),
        .nodeGlobalComoros: ("全球节点 · 科摩罗", "Global · Comoros"),
        .nodeGlobalCoteDIvoire: ("全球节点 · 科特迪瓦", "Global · Cote d'Ivoire"),
        .nodeGlobalKenya: ("全球节点 · 肯尼亚", "Global · Kenya"),
        .nodeGlobalLesotho: ("全球节点 · 莱索托", "Global · Lesotho"),
        .nodeGlobalLiberia: ("全球节点 · 利比里亚", "Global · Liberia"),
        .nodeGlobalLibya: ("全球节点 · 利比亚", "Global · Libya"),
        .nodeGlobalRwanda: ("全球节点 · 卢旺达", "Global · Rwanda"),
        .nodeGlobalMadagascar: ("全球节点 · 马达加斯加", "Global · Madagascar"),
        .nodeGlobalMalawi: ("全球节点 · 马拉维", "Global · Malawi"),
        .nodeGlobalMali: ("全球节点 · 马里", "Global · Mali"),
        .nodeGlobalMauritius: ("全球节点 · 毛里求斯", "Global · Mauritius"),
        .nodeGlobalMauritania: ("全球节点 · 毛里塔尼亚", "Global · Mauritania"),
        .nodeGlobalMorocco: ("全球节点 · 摩洛哥", "Global · Morocco"),
        .nodeGlobalMozambique: ("全球节点 · 莫桑比克", "Global · Mozambique"),
        .nodeGlobalNamibia: ("全球节点 · 纳米比亚", "Global · Namibia"),
        .nodeGlobalNiger: ("全球节点 · 尼日尔", "Global · Niger"),
        .nodeGlobalNigeria: ("全球节点 · 尼日利亚", "Global · Nigeria"),
        .nodeGlobalSierraLeone: ("全球节点 · 塞拉利昂", "Global · Sierra Leone"),
        .nodeGlobalSenegal: ("全球节点 · 塞内加尔", "Global · Senegal"),
        .nodeGlobalSeychelles: ("全球节点 · 塞舌尔", "Global · Seychelles"),
        .nodeGlobalSaoTome: ("全球节点 · 圣多美和普林西比", "Global · Sao Tome and Principe"),
        .nodeGlobalEswatini: ("全球节点 · 斯威士兰", "Global · Eswatini"),
        .nodeGlobalSomalia: ("全球节点 · 索马里", "Global · Somalia"),
        .nodeGlobalTanzania: ("全球节点 · 坦桑尼亚", "Global · Tanzania"),
        .nodeGlobalTunisia: ("全球节点 · 突尼斯", "Global · Tunisia"),
        .nodeGlobalUganda: ("全球节点 · 乌干达", "Global · Uganda"),
        .nodeGlobalChad: ("全球节点 · 乍得", "Global · Chad"),
        .nodeGlobalCentralAfricanRepublic: ("全球节点 · 中非共和国", "Global · Central African Republic"),
        .nodeGlobalAntiguaBarbuda: ("全球节点 · 安提瓜和巴布达", "Global · Antigua and Barbuda"),
        .nodeGlobalBarbados: ("全球节点 · 巴巴多斯", "Global · Barbados"),
        .nodeGlobalBahamas: ("全球节点 · 巴哈马", "Global · Bahamas"),
        .nodeGlobalPanama: ("全球节点 · 巴拿马", "Global · Panama"),
        .nodeGlobalBelize: ("全球节点 · 伯利兹", "Global · Belize"),
        .nodeGlobalDominicanRepublic: ("全球节点 · 多米尼加", "Global · Dominican Republic"),
        .nodeGlobalDominica: ("全球节点 · 多米尼克", "Global · Dominica"),
        .nodeGlobalGrenada: ("全球节点 · 格林纳达", "Global · Grenada"),
        .nodeGlobalCostaRica: ("全球节点 · 哥斯达黎加", "Global · Costa Rica"),
        .nodeGlobalHaiti: ("全球节点 · 海地", "Global · Haiti"),
        .nodeGlobalHonduras: ("全球节点 · 洪都拉斯", "Global · Honduras"),
        .nodeGlobalMexico: ("全球节点 · 墨西哥", "Global · Mexico"),
        .nodeGlobalNicaragua: ("全球节点 · 尼加拉瓜", "Global · Nicaragua"),
        .nodeGlobalElSalvador: ("全球节点 · 萨尔瓦多", "Global · El Salvador"),
        .nodeGlobalSaintKittsNevis: ("全球节点 · 圣基茨和尼维斯", "Global · Saint Kitts and Nevis"),
        .nodeGlobalSaintLucia: ("全球节点 · 圣卢西亚", "Global · Saint Lucia"),
        .nodeGlobalSaintVincentGrenadines: ("全球节点 · 圣文森特和格林纳丁斯", "Global · Saint Vincent and the Grenadines"),
        .nodeGlobalTrinidadTobago: ("全球节点 · 特立尼达和多巴哥", "Global · Trinidad and Tobago"),
        .nodeGlobalGuatemala: ("全球节点 · 危地马拉", "Global · Guatemala"),
        .nodeGlobalJamaica: ("全球节点 · 牙买加", "Global · Jamaica"),
        .nodeGlobalMonaco: ("全球节点 · 摩纳哥", "Global · Monaco"),
        .nodeGlobalSudan: ("全球节点 · 苏丹", "Global · Sudan"),
        .nodeGlobalSouthSudan: ("全球节点 · 南苏丹", "Global · South Sudan"),
        .nodeGlobalZambia: ("全球节点 · 赞比亚", "Global · Zambia"),
        .nodeGlobalCapeVerde: ("全球节点 · 佛得角", "Global · Cape Verde"),
        .nodeGlobalArgentina: ("全球节点 · 阿根廷", "Global · Argentina"),
        .nodeGlobalParaguay: ("全球节点 · 巴拉圭", "Global · Paraguay"),
        .nodeGlobalPeru: ("全球节点 · 秘鲁", "Global · Peru"),
        .nodeGlobalBolivia: ("全球节点 · 玻利维亚", "Global · Bolivia"),
        .nodeGlobalEcuador: ("全球节点 · 厄瓜多尔", "Global · Ecuador"),
        .nodeGlobalGuyana: ("全球节点 · 圭亚那", "Global · Guyana"),
        .nodeGlobalSuriname: ("全球节点 · 苏里南", "Global · Suriname"),
        .nodeGlobalVenezuela: ("全球节点 · 委内瑞拉", "Global · Venezuela"),
        .nodeGlobalUruguay: ("全球节点 · 乌拉圭", "Global · Uruguay"),
        .nodeGlobalChile: ("全球节点 · 智利", "Global · Chile"),
        .nodeGlobalPapuaNewGuinea: ("全球节点 · 巴布亚新几内亚", "Global · Papua New Guinea"),
        .nodeGlobalFiji: ("全球节点 · 斐济", "Global · Fiji"),
        .nodeGlobalKiribati: ("全球节点 · 基里巴斯", "Global · Kiribati"),
        .nodeGlobalMarshallIslands: ("全球节点 · 马绍尔群岛", "Global · Marshall Islands"),
        .nodeGlobalMicronesia: ("全球节点 · 密克罗尼西亚", "Global · Micronesia"),
        .nodeGlobalNauru: ("全球节点 · 瑙鲁", "Global · Nauru"),
        .nodeGlobalPalau: ("全球节点 · 帕劳", "Global · Palau"),
        .nodeGlobalSamoa: ("全球节点 · 萨摩亚", "Global · Samoa"),
        .nodeGlobalSolomonIslands: ("全球节点 · 所罗门群岛", "Global · Solomon Islands"),
        .nodeGlobalTonga: ("全球节点 · 汤加", "Global · Tonga"),
        .nodeGlobalTuvalu: ("全球节点 · 图瓦卢", "Global · Tuvalu"),
        .nodeGlobalVanuatu: ("全球节点 · 瓦努阿图", "Global · Vanuatu"),
        .nodeGlobalNewZealand: ("全球节点 · 新西兰", "Global · New Zealand"),
        .connChecking: ("检测中…", "Checking…"),
        .connNone: ("未连接", "Offline"),
        .connWifi: ("Wi-Fi", "Wi-Fi"),
        .connCellular: ("蜂窝网络", "Cellular"),
        .connWired: ("有线网络", "Ethernet"),
        .connOther: ("其他", "Other"),
        .phaseIdle: ("准备就绪", "Ready"),
        .phasePing: ("测试延迟…", "Testing latency…"),
        .phaseDownload: ("测试下载…", "Testing download…"),
        .phaseUpload: ("测试上传…", "Testing upload…"),
        .phaseDone: ("测试完成", "Test complete"),
        .download: ("下载", "Download"),
        .upload: ("上传", "Upload"),
        .latency: ("延迟", "Ping"),
        .jitter: ("抖动", "Jitter"),
        .start: ("开始测速", "Start Test"),
        .running: ("测试中…", "Testing…"),
        .stop: ("停止测速", "Stop"),
        .again: ("重新测速", "Test Again"),
        .history: ("历史记录", "History"),
        .clear: ("清空", "Clear"),
        .noHistory: ("还没有测试记录", "No test results yet"),
        .deleteItem: ("删除这条", "Delete"),
        .time: ("时间", "Time"),
        .type: ("类型", "Type"),
        .ipPrefix: ("IP：", "IP: "),
        .testFailed: ("测试失败：请检查网络连接", "Test failed. Please check your network connection."),
        .language: ("语言", "Language"),
        .langSystem: ("跟随系统", "System"),
        .unit: ("单位", "Unit"),
        .about: ("关于", "About"),
        .done: ("完成", "Done"),
        .versionLabel: ("版本", "Version"),
        .aboutFeatures: (
            "「网络测速」是一款简洁的 iOS 网络测速工具，最高支持 5000 Mbps（5 Gbps）高速网络测试。可检测下载、上传、延迟、抖动与丢包，界面干净清爽，无多余干扰。\n\n• 实时仪表盘：测速过程动态显示，中途可随时停止\n• 多节点选择：国内自动 / 移动 / 联通 / 电信 / 广电 / 教育网；全球自动及香港、澳门、台湾、日本、韩国、新加坡、澳大利亚、美国、加拿大、德国、荷兰、瑞典、印度、以色列、芬兰、波兰、意大利、土耳其、西班牙、英国、巴基斯坦等节点，台湾 63 个、香港 27 个，国内自动 152 个节点，全部优先最快路线\n• 网络信息：连接方式、蜂窝制式、局域网 IP、子网掩码、公网 IPv4 / IPv6、出口地区、运营商、位置、GPS 经纬度与海拔\n• IP 和手机号码归属地：自动显示 IP 归属地与运营商，点一下可查询任意 IP 和手机号码，国际号码带 + 区号可识别国家，国内 IP 和手机号码都可以离线查询\n• 历史记录：自动保存，趋势图对比最高 / 最低 / 平均与稳定性\n• Mbps / MB/s 单位切换，中英文切换",
            "Speed Test measures download, upload, ping, jitter and packet loss in one run.\n\n• Live gauge with tap-to-stop during a test\n• Many servers: China Auto / Mobile / Unicom / Telecom / Broadnet / Education; Global Auto plus Hong Kong, Macau, Taiwan, Japan, Korea, Singapore, Australia, USA, Canada, Germany, Netherlands, Sweden, India, Israel, Finland, Poland, Italy, Turkey, Spain, United Kingdom, Pakistan and more, fastest route first\n• Network info: connection type, cellular radio, local IP, subnet mask, public IPv4 / IPv6, exit region, ISP, place, GPS coordinates and altitude\n• IP & phone lookup: your IP location and ISP shown automatically; tap to look up any IP or phone number, with + country codes recognized\n• History saved automatically with a trend chart and max / min / average stats\n• Mbps / MB/s units and Chinese / English language"
        ),
        .authorQQ: ("关注作者", "Follow the Author"),
        .supportAuthor: ("支持作者", "Support the author"),
        .aboutNote: (
            "国内下载走华为云、阿里云、清华、南大、浙大五镜像加移动、联通、电信、广电、教育网各地区节点并行、优先最快路线，上传走国内节点加 Cloudflare 全球线路兜底；全球下载多线路并行、失败自动切换，各国家地区线路全部测延迟，下载、上传优先最快路线，上传带 Cloudflare 兜底，延迟用 118 个延迟专用节点选最快的测平均值，下载上传结果取整个过程仪表盘平均，数字又快又稳。开着代理或 VPN 时，测到的是代理线路的速度和延迟；想测真实宽带，请关掉代理再测。蜂窝网络测速会消耗较多流量，建议在 Wi-Fi 下使用。右上角地球图标切换语言，刷新图标重新获取 IP 信息。",
            "China downloads run over Huawei Cloud, Aliyun, Tsinghua, Nanjing and Zhejiang university mirrors plus carrier nodes across regions in parallel, preferring the fastest route; uploads use carrier nodes with a Cloudflare global fallback; Global downloads run over many routes in parallel with automatic failover; every regional route is probed and the fastest is preferred for download and upload, with a Cloudflare upload fallback; ping uses the fastest of 118 dedicated latency nodes and averages it; download and upload results average the gauge readings, for fast and stable numbers. With a proxy or VPN on, you measure the proxy route; turn it off to measure your real connection. Testing on cellular uses a lot of data, so Wi-Fi is recommended. The globe icon switches language; the refresh icon re-checks your IP info."
        ),
    ]
}

