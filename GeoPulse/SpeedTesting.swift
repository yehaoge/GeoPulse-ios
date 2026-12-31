// SpeedTesting.swift
// Extracted from GeoPulse.swift: lines 3093-7305
// Module: 测速节点、测速引擎、网络与定位信息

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

enum SpeedUnit: String, CaseIterable, Identifiable {
    case mbps
    case mbs
    var id: String { rawValue }
    var label: String {
        switch self {
        case .mbps: return "Mbps"
        case .mbs: return "MB/s"
        }
    }

    func convert(_ mbps: Double) -> Double {
        switch self {
        case .mbps: return mbps
        case .mbs: return mbps / 8
        }
    }
}

enum SpeedNode: String, CaseIterable, Identifiable {
    case chinaAuto
    case chinaMobile
    case chinaUnicom
    case chinaTelecom
    case chinaBroadnet
    case chinaEducation
    case cloudflare
    case globalCloudflare
    case globalHongKong
    case globalMacau
    case globalTaiwan
    case globalTokyo
    case globalSeoul
    case globalSingapore
    case globalSydney
    case globalLosAngeles
    case globalCanada
    case globalGermany
    case globalNetherlands
    case globalSweden
    case globalIndia
    case globalIsrael
    case globalFinland
    case globalPoland
    case globalItaly
    case globalTurkey
    case globalSpain
    case globalUK
    case globalPakistan
    case globalUAE
    case globalUkraine
    case globalRussia
    case globalSwitzerland
    case globalBelgium
    case globalBrazil
    case globalFrance
    case globalRomania
    case globalThailand
    case globalVietnam
    case globalSouthAfrica
    case globalArmenia
    case globalColombia
    case globalTurkmenistan
    case globalPhilippines
    case globalAfghanistan
    case globalOman
    case globalAzerbaijan
    case globalBahrain
    case globalBhutan
    case globalTimorLeste
    case globalGeorgia
    case globalKazakhstan
    case globalKyrgyzstan
    case globalCambodia
    case globalQatar
    case globalKuwait
    case globalLaos
    case globalLebanon
    case globalMaldives
    case globalMalaysia
    case globalMongolia
    case globalBangladesh
    case globalMyanmar
    case globalNepal
    case globalSaudiArabia
    case globalSriLanka
    case globalTajikistan
    case globalBrunei
    case globalUzbekistan
    case globalSyria
    case globalYemen
    case globalIraq
    case globalIran
    case globalIndonesia
    case globalJordan
    case globalCyprus
    case globalAlbania
    case globalAndorra
    case globalAustria
    case globalBelarus
    case globalBulgaria
    case globalNorthMacedonia
    case globalIceland
    case globalBosnia
    case globalDenmark
    case globalMontenegro
    case globalCzechia
    case globalCroatia
    case globalLatvia
    case globalLithuania
    case globalLiechtenstein
    case globalLuxembourg
    case globalMalta
    case globalMoldova
    case globalNorway
    case globalPortugal
    case globalSerbia
    case globalSlovakia
    case globalSlovenia
    case globalGreece
    case globalHungary
    case globalEstonia
    case globalIreland
    case globalAlgeria
    case globalEgypt
    case globalEthiopia
    case globalAngola
    case globalBenin
    case globalBotswana
    case globalBurkinaFaso
    case globalBurundi
    case globalEquatorialGuinea
    case globalTogo
    case globalGambia
    case globalDRCongo
    case globalGhana
    case globalGabon
    case globalDjibouti
    case globalGuinea
    case globalZimbabwe
    case globalCameroon
    case globalComoros
    case globalCoteDIvoire
    case globalKenya
    case globalLesotho
    case globalLiberia
    case globalLibya
    case globalRwanda
    case globalMadagascar
    case globalMalawi
    case globalMali
    case globalMauritius
    case globalMauritania
    case globalMorocco
    case globalMozambique
    case globalNamibia
    case globalNiger
    case globalNigeria
    case globalSierraLeone
    case globalSenegal
    case globalSeychelles
    case globalSaoTome
    case globalEswatini
    case globalSomalia
    case globalTanzania
    case globalTunisia
    case globalUganda
    case globalChad
    case globalCentralAfricanRepublic
    case globalAntiguaBarbuda
    case globalBarbados
    case globalBahamas
    case globalPanama
    case globalBelize
    case globalDominicanRepublic
    case globalDominica
    case globalGrenada
    case globalCostaRica
    case globalHaiti
    case globalHonduras
    case globalMexico
    case globalNicaragua
    case globalElSalvador
    case globalSaintKittsNevis
    case globalSaintLucia
    case globalSaintVincentGrenadines
    case globalTrinidadTobago
    case globalGuatemala
    case globalJamaica
    case globalMonaco
    case globalSudan
    case globalSouthSudan
    case globalZambia
    case globalCapeVerde
    case globalArgentina
    case globalParaguay
    case globalPeru
    case globalBolivia
    case globalEcuador
    case globalGuyana
    case globalSuriname
    case globalVenezuela
    case globalUruguay
    case globalChile
    case globalPapuaNewGuinea
    case globalFiji
    case globalKiribati
    case globalMarshallIslands
    case globalMicronesia
    case globalNauru
    case globalPalau
    case globalSamoa
    case globalSolomonIslands
    case globalTonga
    case globalTuvalu
    case globalVanuatu
    case globalNewZealand
    var id: String { rawValue }
    var isChina: Bool {
        switch self {
        case .chinaAuto, .chinaMobile, .chinaUnicom, .chinaTelecom, .chinaBroadnet, .chinaEducation: return true
        default: return false
        }
    }
    var labelKey: K {
        switch self {
        case .chinaAuto: return .nodeChinaAuto
        case .chinaMobile: return .nodeMobile
        case .chinaUnicom: return .nodeUnicom
        case .chinaTelecom: return .nodeTelecom
        case .chinaBroadnet: return .nodeBroadnet
        case .chinaEducation: return .nodeEducation
        case .cloudflare: return .nodeGlobal
        case .globalCloudflare: return .nodeGlobalCloudflare
        case .globalTokyo: return .nodeGlobalTokyo
        case .globalSeoul: return .nodeGlobalSeoul
        case .globalSingapore: return .nodeGlobalSingapore
        case .globalSydney: return .nodeGlobalSydney
        case .globalLosAngeles: return .nodeGlobalLosAngeles
        case .globalHongKong: return .nodeGlobalHongKong
        case .globalMacau: return .nodeGlobalMacau
        case .globalTaiwan: return .nodeGlobalTaiwan
        case .globalCanada: return .nodeGlobalCanada
        case .globalGermany: return .nodeGlobalGermany
        case .globalNetherlands: return .nodeGlobalNetherlands
        case .globalSweden: return .nodeGlobalSweden
        case .globalIndia: return .nodeGlobalIndia
        case .globalIsrael: return .nodeGlobalIsrael
        case .globalFinland: return .nodeGlobalFinland
        case .globalPoland: return .nodeGlobalPoland
        case .globalItaly: return .nodeGlobalItaly
        case .globalTurkey: return .nodeGlobalTurkey
        case .globalSpain: return .nodeGlobalSpain
        case .globalUK: return .nodeGlobalUK
        case .globalPakistan: return .nodeGlobalPakistan
        case .globalUAE: return .nodeGlobalUAE
        case .globalUkraine: return .nodeGlobalUkraine
        case .globalRussia: return .nodeGlobalRussia
        case .globalSwitzerland: return .nodeGlobalSwitzerland
        case .globalBelgium: return .nodeGlobalBelgium
        case .globalBrazil: return .nodeGlobalBrazil
        case .globalFrance: return .nodeGlobalFrance
        case .globalRomania: return .nodeGlobalRomania
        case .globalThailand: return .nodeGlobalThailand
        case .globalVietnam: return .nodeGlobalVietnam
        case .globalSouthAfrica: return .nodeGlobalSouthAfrica
        case .globalArmenia: return .nodeGlobalArmenia
        case .globalColombia: return .nodeGlobalColombia
        case .globalTurkmenistan: return .nodeGlobalTurkmenistan
        case .globalPhilippines: return .nodeGlobalPhilippines
        case .globalAfghanistan: return .nodeGlobalAfghanistan
        case .globalOman: return .nodeGlobalOman
        case .globalAzerbaijan: return .nodeGlobalAzerbaijan
        case .globalBahrain: return .nodeGlobalBahrain
        case .globalBhutan: return .nodeGlobalBhutan
        case .globalTimorLeste: return .nodeGlobalTimorLeste
        case .globalGeorgia: return .nodeGlobalGeorgia
        case .globalKazakhstan: return .nodeGlobalKazakhstan
        case .globalKyrgyzstan: return .nodeGlobalKyrgyzstan
        case .globalCambodia: return .nodeGlobalCambodia
        case .globalQatar: return .nodeGlobalQatar
        case .globalKuwait: return .nodeGlobalKuwait
        case .globalLaos: return .nodeGlobalLaos
        case .globalLebanon: return .nodeGlobalLebanon
        case .globalMaldives: return .nodeGlobalMaldives
        case .globalMalaysia: return .nodeGlobalMalaysia
        case .globalMongolia: return .nodeGlobalMongolia
        case .globalBangladesh: return .nodeGlobalBangladesh
        case .globalMyanmar: return .nodeGlobalMyanmar
        case .globalNepal: return .nodeGlobalNepal
        case .globalSaudiArabia: return .nodeGlobalSaudiArabia
        case .globalSriLanka: return .nodeGlobalSriLanka
        case .globalTajikistan: return .nodeGlobalTajikistan
        case .globalBrunei: return .nodeGlobalBrunei
        case .globalUzbekistan: return .nodeGlobalUzbekistan
        case .globalSyria: return .nodeGlobalSyria
        case .globalYemen: return .nodeGlobalYemen
        case .globalIraq: return .nodeGlobalIraq
        case .globalIran: return .nodeGlobalIran
        case .globalIndonesia: return .nodeGlobalIndonesia
        case .globalJordan: return .nodeGlobalJordan
        case .globalCyprus: return .nodeGlobalCyprus
        case .globalAlbania: return .nodeGlobalAlbania
        case .globalAndorra: return .nodeGlobalAndorra
        case .globalAustria: return .nodeGlobalAustria
        case .globalBelarus: return .nodeGlobalBelarus
        case .globalBulgaria: return .nodeGlobalBulgaria
        case .globalNorthMacedonia: return .nodeGlobalNorthMacedonia
        case .globalIceland: return .nodeGlobalIceland
        case .globalBosnia: return .nodeGlobalBosnia
        case .globalDenmark: return .nodeGlobalDenmark
        case .globalMontenegro: return .nodeGlobalMontenegro
        case .globalCzechia: return .nodeGlobalCzechia
        case .globalCroatia: return .nodeGlobalCroatia
        case .globalLatvia: return .nodeGlobalLatvia
        case .globalLithuania: return .nodeGlobalLithuania
        case .globalLiechtenstein: return .nodeGlobalLiechtenstein
        case .globalLuxembourg: return .nodeGlobalLuxembourg
        case .globalMalta: return .nodeGlobalMalta
        case .globalMoldova: return .nodeGlobalMoldova
        case .globalNorway: return .nodeGlobalNorway
        case .globalPortugal: return .nodeGlobalPortugal
        case .globalSerbia: return .nodeGlobalSerbia
        case .globalSlovakia: return .nodeGlobalSlovakia
        case .globalSlovenia: return .nodeGlobalSlovenia
        case .globalGreece: return .nodeGlobalGreece
        case .globalHungary: return .nodeGlobalHungary
        case .globalEstonia: return .nodeGlobalEstonia
        case .globalIreland: return .nodeGlobalIreland
        case .globalAlgeria: return .nodeGlobalAlgeria
        case .globalEgypt: return .nodeGlobalEgypt
        case .globalEthiopia: return .nodeGlobalEthiopia
        case .globalAngola: return .nodeGlobalAngola
        case .globalBenin: return .nodeGlobalBenin
        case .globalBotswana: return .nodeGlobalBotswana
        case .globalBurkinaFaso: return .nodeGlobalBurkinaFaso
        case .globalBurundi: return .nodeGlobalBurundi
        case .globalEquatorialGuinea: return .nodeGlobalEquatorialGuinea
        case .globalTogo: return .nodeGlobalTogo
        case .globalGambia: return .nodeGlobalGambia
        case .globalDRCongo: return .nodeGlobalDRCongo
        case .globalGhana: return .nodeGlobalGhana
        case .globalGabon: return .nodeGlobalGabon
        case .globalDjibouti: return .nodeGlobalDjibouti
        case .globalGuinea: return .nodeGlobalGuinea
        case .globalZimbabwe: return .nodeGlobalZimbabwe
        case .globalCameroon: return .nodeGlobalCameroon
        case .globalComoros: return .nodeGlobalComoros
        case .globalCoteDIvoire: return .nodeGlobalCoteDIvoire
        case .globalKenya: return .nodeGlobalKenya
        case .globalLesotho: return .nodeGlobalLesotho
        case .globalLiberia: return .nodeGlobalLiberia
        case .globalLibya: return .nodeGlobalLibya
        case .globalRwanda: return .nodeGlobalRwanda
        case .globalMadagascar: return .nodeGlobalMadagascar
        case .globalMalawi: return .nodeGlobalMalawi
        case .globalMali: return .nodeGlobalMali
        case .globalMauritius: return .nodeGlobalMauritius
        case .globalMauritania: return .nodeGlobalMauritania
        case .globalMorocco: return .nodeGlobalMorocco
        case .globalMozambique: return .nodeGlobalMozambique
        case .globalNamibia: return .nodeGlobalNamibia
        case .globalNiger: return .nodeGlobalNiger
        case .globalNigeria: return .nodeGlobalNigeria
        case .globalSierraLeone: return .nodeGlobalSierraLeone
        case .globalSenegal: return .nodeGlobalSenegal
        case .globalSeychelles: return .nodeGlobalSeychelles
        case .globalSaoTome: return .nodeGlobalSaoTome
        case .globalEswatini: return .nodeGlobalEswatini
        case .globalSomalia: return .nodeGlobalSomalia
        case .globalTanzania: return .nodeGlobalTanzania
        case .globalTunisia: return .nodeGlobalTunisia
        case .globalUganda: return .nodeGlobalUganda
        case .globalChad: return .nodeGlobalChad
        case .globalCentralAfricanRepublic: return .nodeGlobalCentralAfricanRepublic
        case .globalAntiguaBarbuda: return .nodeGlobalAntiguaBarbuda
        case .globalBarbados: return .nodeGlobalBarbados
        case .globalBahamas: return .nodeGlobalBahamas
        case .globalPanama: return .nodeGlobalPanama
        case .globalBelize: return .nodeGlobalBelize
        case .globalDominicanRepublic: return .nodeGlobalDominicanRepublic
        case .globalDominica: return .nodeGlobalDominica
        case .globalGrenada: return .nodeGlobalGrenada
        case .globalCostaRica: return .nodeGlobalCostaRica
        case .globalHaiti: return .nodeGlobalHaiti
        case .globalHonduras: return .nodeGlobalHonduras
        case .globalMexico: return .nodeGlobalMexico
        case .globalNicaragua: return .nodeGlobalNicaragua
        case .globalElSalvador: return .nodeGlobalElSalvador
        case .globalSaintKittsNevis: return .nodeGlobalSaintKittsNevis
        case .globalSaintLucia: return .nodeGlobalSaintLucia
        case .globalSaintVincentGrenadines: return .nodeGlobalSaintVincentGrenadines
        case .globalTrinidadTobago: return .nodeGlobalTrinidadTobago
        case .globalGuatemala: return .nodeGlobalGuatemala
        case .globalJamaica: return .nodeGlobalJamaica
        case .globalMonaco: return .nodeGlobalMonaco
        case .globalSudan: return .nodeGlobalSudan
        case .globalSouthSudan: return .nodeGlobalSouthSudan
        case .globalZambia: return .nodeGlobalZambia
        case .globalCapeVerde: return .nodeGlobalCapeVerde
        case .globalArgentina: return .nodeGlobalArgentina
        case .globalParaguay: return .nodeGlobalParaguay
        case .globalPeru: return .nodeGlobalPeru
        case .globalBolivia: return .nodeGlobalBolivia
        case .globalEcuador: return .nodeGlobalEcuador
        case .globalGuyana: return .nodeGlobalGuyana
        case .globalSuriname: return .nodeGlobalSuriname
        case .globalVenezuela: return .nodeGlobalVenezuela
        case .globalUruguay: return .nodeGlobalUruguay
        case .globalChile: return .nodeGlobalChile
        case .globalPapuaNewGuinea: return .nodeGlobalPapuaNewGuinea
        case .globalFiji: return .nodeGlobalFiji
        case .globalKiribati: return .nodeGlobalKiribati
        case .globalMarshallIslands: return .nodeGlobalMarshallIslands
        case .globalMicronesia: return .nodeGlobalMicronesia
        case .globalNauru: return .nodeGlobalNauru
        case .globalPalau: return .nodeGlobalPalau
        case .globalSamoa: return .nodeGlobalSamoa
        case .globalSolomonIslands: return .nodeGlobalSolomonIslands
        case .globalTonga: return .nodeGlobalTonga
        case .globalTuvalu: return .nodeGlobalTuvalu
        case .globalVanuatu: return .nodeGlobalVanuatu
        case .globalNewZealand: return .nodeGlobalNewZealand
        }
    }

    var dl7: [String] {
        if isChina {
            var urls = [
                NCVault.s(2),
                NCVault.s(3),
                NCVault.s(4),
                NCVault.s(5),
                NCVault.s(6),
            ]
            if self == .chinaMobile {
                urls += [
                    NCVault.s(7),
                    NCVault.s(8),
                    NCVault.s(9),
                    NCVault.s(10),
                    NCVault.s(11),
                    NCVault.s(12),
                    NCVault.s(13),
                    NCVault.s(14),
                    NCVault.s(15),
                    NCVault.s(16),
                    NCVault.s(17),
                    NCVault.s(18),
                ]
            }
            if self == .chinaUnicom {
                urls += [
                    NCVault.s(19),
                    NCVault.s(20),
                    NCVault.s(21),
                    NCVault.s(22),
                    NCVault.s(23),
                    NCVault.s(24),
                    NCVault.s(25),
                    NCVault.s(26),
                    NCVault.s(27),
                    NCVault.s(28),
                    NCVault.s(29),
                    NCVault.s(30),
                    NCVault.s(31),
                    NCVault.s(32),
                    NCVault.s(33),
                ]
            }
            if self == .chinaTelecom {
                urls += [
                    NCVault.s(34),
                    NCVault.s(35),
                    NCVault.s(36),
                    NCVault.s(37),
                    NCVault.s(38),
                    NCVault.s(39),
                    NCVault.s(40),
                    NCVault.s(41),
                    NCVault.s(42),
                    NCVault.s(43),
                    NCVault.s(44),
                    NCVault.s(45),
                    NCVault.s(46),
                ]
}
            if self == .chinaBroadnet {
                urls += [
                    NCVault.s(47),
                    NCVault.s(48),
                    NCVault.s(49),
                ]
            }
            if self == .chinaEducation {
                urls += [NCVault.s(50)]
            }
            return urls
        }
        switch self {
        case .globalCloudflare:
            return [NCVault.s(51)]
        case .globalTokyo:
            return [NCVault.s(52),
                    NCVault.s(53),
                    NCVault.s(54),
                    NCVault.s(55),
                    NCVault.s(56),
                    NCVault.s(57),
                    NCVault.s(58),
                    NCVault.s(59),
                    NCVault.s(60),
                    NCVault.s(61),
                    NCVault.s(62)]
        case .globalSeoul:
            return [NCVault.s(63),
                    NCVault.s(64),
                    NCVault.s(65),
                    NCVault.s(66)]
        case .globalSingapore:
            return [NCVault.s(67),
                    NCVault.s(68),
                    NCVault.s(69),
                    NCVault.s(70),
                    NCVault.s(71),
                    NCVault.s(72)]
        case .globalSydney:
            return [NCVault.s(73),
                    NCVault.s(74),
                    NCVault.s(75),
                    NCVault.s(76),
                    NCVault.s(77),
                    NCVault.s(78),
                    NCVault.s(79),
                    NCVault.s(80),
                    NCVault.s(81),
                    NCVault.s(82),
                    NCVault.s(83),
                    NCVault.s(84),
                    NCVault.s(85),
                    NCVault.s(86),
                    NCVault.s(87),
                    NCVault.s(88)]
        case .globalLosAngeles:
            return [NCVault.s(89),
                    NCVault.s(90),
                    NCVault.s(91),
                    NCVault.s(92),
                    NCVault.s(93),
                    NCVault.s(94),
                    NCVault.s(95),
                    NCVault.s(96),
                    NCVault.s(97),
                    NCVault.s(98),
                    NCVault.s(99)]
        case .globalHongKong:
            return [NCVault.s(100),
                    NCVault.s(101),
                    NCVault.s(102),
                    NCVault.s(103)]
        case .globalMacau:
            return [NCVault.s(104),
                    NCVault.s(105),
                    NCVault.s(106),
                    NCVault.s(107),
                    NCVault.s(108)]
        case .globalTaiwan:
            return [NCVault.s(109),
                    NCVault.s(110),
                    NCVault.s(111),
                    NCVault.s(112),
                    NCVault.s(113),
                    NCVault.s(114),
                    NCVault.s(115),
                    NCVault.s(116)]
        case .globalCanada:
            return [NCVault.s(117),
                    NCVault.s(118),
                    NCVault.s(119),
                    NCVault.s(120),
                    NCVault.s(121),
                    NCVault.s(122),
                    NCVault.s(123),
                    NCVault.s(124),
                    NCVault.s(125),
                    NCVault.s(126)]
        case .globalGermany:
            return [NCVault.s(127),
                    NCVault.s(128),
                    NCVault.s(129),
                    NCVault.s(130),
                    NCVault.s(131),
                    NCVault.s(132),
                    NCVault.s(133),
                    NCVault.s(134),
                    NCVault.s(135)]
        case .globalNetherlands:
            return [NCVault.s(136),
                    NCVault.s(137),
                    NCVault.s(138),
                    NCVault.s(139),
                    NCVault.s(140),
                    NCVault.s(141),
                    NCVault.s(142),
                    NCVault.s(143),
                    NCVault.s(144),
                    NCVault.s(145),
                    NCVault.s(146),
                    NCVault.s(147),
                    NCVault.s(148),
                    NCVault.s(149),
                    NCVault.s(150),
                    NCVault.s(151),
                    NCVault.s(152),
                    NCVault.s(153),
                    NCVault.s(154)]
        case .globalSweden:
            return [NCVault.s(155),
                    NCVault.s(156),
                    NCVault.s(157),
                    NCVault.s(158),
                    NCVault.s(159),
                    NCVault.s(160)]
        case .globalIndia:
            return [NCVault.s(161),
                    NCVault.s(162),
                    NCVault.s(163),
                    NCVault.s(164),
                    NCVault.s(165),
                    NCVault.s(166),
                    NCVault.s(167),
                    NCVault.s(168),
                    NCVault.s(169)]
        case .globalIsrael:
            return [NCVault.s(170),
                    NCVault.s(171),
                    NCVault.s(172),
                    NCVault.s(173),
                    NCVault.s(174),
                    NCVault.s(175),
                    NCVault.s(176)]
        case .globalFinland:
            return [NCVault.s(177),
                    NCVault.s(178),
                    NCVault.s(179),
                    NCVault.s(180),
                    NCVault.s(181),
                    NCVault.s(182)]
        case .globalPoland:
            return [NCVault.s(183),
                    NCVault.s(184),
                    NCVault.s(185),
                    NCVault.s(186),
                    NCVault.s(187),
                    NCVault.s(188)]
        case .globalItaly:
            return [NCVault.s(189),
                    NCVault.s(190),
                    NCVault.s(191),
                    NCVault.s(192),
                    NCVault.s(193)]
        case .globalTurkey:
            return [NCVault.s(194),
                    NCVault.s(195),
                    NCVault.s(196),
                    NCVault.s(197),
                    NCVault.s(198),
                    NCVault.s(199)]
        case .globalSpain:
            return [NCVault.s(200),
                    NCVault.s(201),
                    NCVault.s(202),
                    NCVault.s(203),
                    NCVault.s(204),
                    NCVault.s(205)]
        case .globalUK:
            return [NCVault.s(206),
                    NCVault.s(207),
                    NCVault.s(208),
                    NCVault.s(209),
                    NCVault.s(210),
                    NCVault.s(211),
                    NCVault.s(212)]
        case .globalPakistan:
            return [NCVault.s(213),
                    NCVault.s(214),
                    NCVault.s(215)]
        case .globalUAE:
            return [NCVault.s(216),
                    NCVault.s(217),
                    NCVault.s(218),
                    NCVault.s(219)]
        case .globalUkraine:
            return [NCVault.s(220),
                    NCVault.s(221),
                    NCVault.s(222),
                    NCVault.s(223)]
        case .globalRussia:
            return [NCVault.s(224),
                    NCVault.s(225),
                    NCVault.s(226)]
        case .globalSwitzerland:
            return [NCVault.s(227),
                    NCVault.s(228),
                    NCVault.s(229)]
        case .globalBelgium:
            return [NCVault.s(230),
                    NCVault.s(231),
                    NCVault.s(232)]
        case .globalBrazil:
            return [NCVault.s(233),
                    NCVault.s(234),
                    NCVault.s(235)]
        case .globalFrance:
            return [NCVault.s(236),
                    NCVault.s(237),
                    NCVault.s(238)]
        case .globalRomania:
            return [NCVault.s(239),
                    NCVault.s(240),
                    NCVault.s(241)]
        case .globalThailand:
            return [NCVault.s(242),
                    NCVault.s(243),
                    NCVault.s(244)]
        case .globalVietnam:
            return [NCVault.s(245),
                    NCVault.s(246),
                    NCVault.s(247)]
        case .globalSouthAfrica:
            return [NCVault.s(248),
                    NCVault.s(249),
                    NCVault.s(250)]
        case .globalArmenia:
            return [NCVault.s(251),
                    NCVault.s(252),
                    NCVault.s(253)]
        case .globalColombia:
            return [NCVault.s(254),
                    NCVault.s(255),
                    NCVault.s(256)]
        case .globalTurkmenistan:
            return [NCVault.s(257),
                    NCVault.s(258),
                    NCVault.s(259)]
        case .globalPhilippines:
            return [NCVault.s(260),
                    NCVault.s(261),
                    NCVault.s(262)]
        case .globalAfghanistan:
            return [NCVault.s(263)]
        case .globalOman:
            return [NCVault.s(264),
                    NCVault.s(265)]
        case .globalAzerbaijan:
            return [NCVault.s(266)]
        case .globalBahrain:
            return [NCVault.s(267),
                    NCVault.s(268),
                    NCVault.s(269)]
        case .globalBhutan:
            return [NCVault.s(270),
                    NCVault.s(271)]
        case .globalTimorLeste:
            return [NCVault.s(272)]
        case .globalGeorgia:
            return [NCVault.s(273)]
        case .globalKazakhstan:
            return [NCVault.s(274),
                    NCVault.s(275),
                    NCVault.s(276)]
        case .globalKyrgyzstan:
            return [NCVault.s(277)]
        case .globalCambodia:
            return [NCVault.s(278),
                    NCVault.s(279)]
        case .globalQatar:
            return [NCVault.s(280),
                    NCVault.s(281),
                    NCVault.s(282)]
        case .globalKuwait:
            return [NCVault.s(283)]
        case .globalLaos:
            return [NCVault.s(284),
                    NCVault.s(285),
                    NCVault.s(286)]
        case .globalLebanon:
            return [NCVault.s(287)]
        case .globalMaldives:
            return [NCVault.s(288),
                    NCVault.s(289)]
        case .globalMalaysia:
            return [NCVault.s(290),
                    NCVault.s(291)]
        case .globalMongolia:
            return [NCVault.s(292),
                    NCVault.s(293),
                    NCVault.s(294)]
        case .globalBangladesh:
            return [NCVault.s(295),
                    NCVault.s(296),
                    NCVault.s(297)]
        case .globalMyanmar:
            return [NCVault.s(298),
                    NCVault.s(299),
                    NCVault.s(300)]
        case .globalNepal:
            return [NCVault.s(301),
                    NCVault.s(302),
                    NCVault.s(303)]
        case .globalSaudiArabia:
            return [NCVault.s(304)]
        case .globalSriLanka:
            return [NCVault.s(305),
                    NCVault.s(306),
                    NCVault.s(307)]
        case .globalTajikistan:
            return [NCVault.s(308),
                    NCVault.s(309)]
        case .globalBrunei:
            return [NCVault.s(310),
                    NCVault.s(311),
                    NCVault.s(312)]
        case .globalUzbekistan:
            return [NCVault.s(313),
                    NCVault.s(314),
                    NCVault.s(315)]
        case .globalSyria:
            return [NCVault.s(316),
                    NCVault.s(317),
                    NCVault.s(318)]
        case .globalYemen:
            return [NCVault.s(319)]
        case .globalIraq:
            return [NCVault.s(320),
                    NCVault.s(321),
                    NCVault.s(322)]
        case .globalIran:
            return [NCVault.s(323),
                    NCVault.s(324),
                    NCVault.s(325)]
        case .globalIndonesia:
            return [NCVault.s(326),
                    NCVault.s(327),
                    NCVault.s(328)]
        case .globalJordan:
            return [NCVault.s(329)]
        case .globalCyprus:
            return [NCVault.s(330)]
        case .globalAlbania:
            return [NCVault.s(331)]
        case .globalAndorra:
            return [NCVault.s(332)]
        case .globalAustria:
            return [NCVault.s(333),
                    NCVault.s(334),
                    NCVault.s(335)]
        case .globalBelarus:
            return [NCVault.s(336),
                    NCVault.s(337),
                    NCVault.s(338)]
        case .globalBulgaria:
            return [NCVault.s(339)]
        case .globalNorthMacedonia:
            return [NCVault.s(340)]
        case .globalIceland:
            return [NCVault.s(341)]
        case .globalBosnia:
            return [NCVault.s(342),
                    NCVault.s(343)]
        case .globalDenmark:
            return [NCVault.s(344)]
        case .globalMontenegro:
            return [NCVault.s(345)]
        case .globalCzechia:
            return [NCVault.s(346)]
        case .globalCroatia:
            return [NCVault.s(347),
                    NCVault.s(348)]
        case .globalLatvia:
            return [NCVault.s(349),
                    NCVault.s(350)]
        case .globalLithuania:
            return [NCVault.s(351),
                    NCVault.s(352)]
        case .globalLiechtenstein:
            return [NCVault.s(353)]
        case .globalLuxembourg:
            return [NCVault.s(354)]
        case .globalMalta:
            return [NCVault.s(355),
                    NCVault.s(356)]
        case .globalMoldova:
            return [NCVault.s(357),
                    NCVault.s(358)]
        case .globalNorway:
            return [NCVault.s(359),
                    NCVault.s(360)]
        case .globalPortugal:
            return [NCVault.s(361),
                    NCVault.s(362)]
        case .globalSerbia:
            return [NCVault.s(363)]
        case .globalSlovakia:
            return [NCVault.s(364),
                    NCVault.s(365)]
        case .globalSlovenia:
            return [NCVault.s(366),
                    NCVault.s(367)]
        case .globalGreece:
            return [NCVault.s(368),
                    NCVault.s(369)]
        case .globalHungary:
            return [NCVault.s(370),
                    NCVault.s(371)]
        case .globalEstonia:
            return [NCVault.s(372),
                    NCVault.s(373)]
        case .globalIreland:
            return [NCVault.s(374),
                    NCVault.s(375)]
        case .globalAlgeria:
            return [NCVault.s(376),
                    NCVault.s(377),
                    NCVault.s(378)]
        case .globalEgypt:
            return [NCVault.s(379),
                    NCVault.s(380)]
        case .globalEthiopia:
            return [NCVault.s(381)]
        case .globalAngola:
            return [NCVault.s(382),
                    NCVault.s(383),
                    NCVault.s(384)]
        case .globalBenin:
            return [NCVault.s(385)]
        case .globalBotswana:
            return [NCVault.s(386),
                    NCVault.s(387)]
        case .globalBurkinaFaso:
            return [NCVault.s(388),
                    NCVault.s(389),
                    NCVault.s(390)]
        case .globalBurundi:
            return [NCVault.s(391)]
        case .globalEquatorialGuinea:
            return [NCVault.s(392),
                    NCVault.s(393)]
        case .globalTogo:
            return [NCVault.s(394),
                    NCVault.s(395),
                    NCVault.s(396)]
        case .globalGambia:
            return [NCVault.s(397)]
        case .globalDRCongo:
            return [NCVault.s(398)]
        case .globalGhana:
            return [NCVault.s(399),
                    NCVault.s(400),
                    NCVault.s(401)]
        case .globalGabon:
            return [NCVault.s(402)]
        case .globalDjibouti:
            return [NCVault.s(403)]
        case .globalGuinea:
            return [NCVault.s(404),
                    NCVault.s(405),
                    NCVault.s(406)]
        case .globalZimbabwe:
            return [NCVault.s(407),
                    NCVault.s(408),
                    NCVault.s(409)]
        case .globalCameroon:
            return [NCVault.s(410),
                    NCVault.s(411),
                    NCVault.s(412)]
        case .globalComoros:
            return [NCVault.s(413)]
        case .globalCoteDIvoire:
            return [NCVault.s(414),
                    NCVault.s(415)]
        case .globalKenya:
            return [NCVault.s(416),
                    NCVault.s(417),
                    NCVault.s(418)]
        case .globalLesotho:
            return [NCVault.s(419),
                    NCVault.s(420)]
        case .globalLiberia:
            return [NCVault.s(421),
                    NCVault.s(422),
                    NCVault.s(423)]
        case .globalLibya:
            return [NCVault.s(424),
                    NCVault.s(425)]
        case .globalRwanda:
            return [NCVault.s(426),
                    NCVault.s(427),
                    NCVault.s(428)]
        case .globalMadagascar:
            return [NCVault.s(429)]
        case .globalMalawi:
            return [NCVault.s(430),
                    NCVault.s(431),
                    NCVault.s(432)]
        case .globalMali:
            return [NCVault.s(433),
                    NCVault.s(434),
                    NCVault.s(435)]
        case .globalMauritius:
            return [NCVault.s(436),
                    NCVault.s(437),
                    NCVault.s(438)]
        case .globalMauritania:
            return [NCVault.s(439)]
        case .globalMorocco:
            return [NCVault.s(440)]
        case .globalMozambique:
            return [NCVault.s(441)]
        case .globalNamibia:
            return [NCVault.s(442),
                    NCVault.s(443),
                    NCVault.s(444)]
        case .globalNiger:
            return [NCVault.s(445),
                    NCVault.s(446)]
        case .globalNigeria:
            return [NCVault.s(447),
                    NCVault.s(448),
                    NCVault.s(449)]
        case .globalSierraLeone:
            return [NCVault.s(450),
                    NCVault.s(451),
                    NCVault.s(452)]
        case .globalSenegal:
            return [NCVault.s(453),
                    NCVault.s(454),
                    NCVault.s(455)]
        case .globalSeychelles:
            return [NCVault.s(456)]
        case .globalSaoTome:
            return [NCVault.s(457),
                    NCVault.s(458)]
        case .globalEswatini:
            return [NCVault.s(459)]
        case .globalSomalia:
            return [NCVault.s(460),
                    NCVault.s(461)]
        case .globalTanzania:
            return [NCVault.s(462)]
        case .globalTunisia:
            return [NCVault.s(463)]
        case .globalUganda:
            return [NCVault.s(464),
                    NCVault.s(465),
                    NCVault.s(466)]
        case .globalChad:
            return [NCVault.s(467)]
        case .globalCentralAfricanRepublic:
            return [NCVault.s(468),
                    NCVault.s(469)]
        case .globalAntiguaBarbuda:
            return [NCVault.s(470),
                    NCVault.s(471),
                    NCVault.s(472)]
        case .globalBarbados:
            return [NCVault.s(473),
                    NCVault.s(474)]
        case .globalBahamas:
            return [NCVault.s(475)]
        case .globalPanama:
            return [NCVault.s(476),
                    NCVault.s(477),
                    NCVault.s(478)]
        case .globalBelize:
            return [NCVault.s(479),
                    NCVault.s(480),
                    NCVault.s(481)]
        case .globalDominicanRepublic:
            return [NCVault.s(482),
                    NCVault.s(483),
                    NCVault.s(484)]
        case .globalDominica:
            return [NCVault.s(485)]
        case .globalGrenada:
            return [NCVault.s(486),
                    NCVault.s(487)]
        case .globalCostaRica:
            return [NCVault.s(488),
                    NCVault.s(489),
                    NCVault.s(490)]
        case .globalHaiti:
            return [NCVault.s(491),
                    NCVault.s(492),
                    NCVault.s(493)]
        case .globalHonduras:
            return [NCVault.s(494),
                    NCVault.s(495),
                    NCVault.s(496)]
        case .globalMexico:
            return [NCVault.s(497),
                    NCVault.s(498),
                    NCVault.s(499)]
        case .globalNicaragua:
            return [NCVault.s(500),
                    NCVault.s(501),
                    NCVault.s(502)]
        case .globalElSalvador:
            return [NCVault.s(503),
                    NCVault.s(504),
                    NCVault.s(505)]
        case .globalSaintKittsNevis:
            return [NCVault.s(506),
                    NCVault.s(507),
                    NCVault.s(508)]
        case .globalSaintLucia:
            return [NCVault.s(509),
                    NCVault.s(510)]
        case .globalSaintVincentGrenadines:
            return [NCVault.s(511)]
        case .globalTrinidadTobago:
            return [NCVault.s(512),
                    NCVault.s(513),
                    NCVault.s(514)]
        case .globalGuatemala:
            return [NCVault.s(515),
                    NCVault.s(516),
                    NCVault.s(517)]
        case .globalJamaica:
            return [NCVault.s(518),
                    NCVault.s(519),
                    NCVault.s(520)]
        case .globalMonaco:
            return [NCVault.s(521)]
        case .globalSudan:
            return [NCVault.s(522)]
        case .globalSouthSudan:
            return [NCVault.s(523),
                    NCVault.s(524)]
        case .globalZambia:
            return [NCVault.s(525),
                    NCVault.s(526)]
        case .globalCapeVerde:
            return [NCVault.s(527),
                    NCVault.s(528)]
        case .globalArgentina:
            return [NCVault.s(529),
                    NCVault.s(530),
                    NCVault.s(531)]
        case .globalParaguay:
            return [NCVault.s(532),
                    NCVault.s(533),
                    NCVault.s(534)]
        case .globalPeru:
            return [NCVault.s(535),
                    NCVault.s(536),
                    NCVault.s(537)]
        case .globalBolivia:
            return [NCVault.s(538),
                    NCVault.s(539),
                    NCVault.s(540)]
        case .globalEcuador:
            return [NCVault.s(541),
                    NCVault.s(542),
                    NCVault.s(543)]
        case .globalGuyana:
            return [NCVault.s(544),
                    NCVault.s(545),
                    NCVault.s(546)]
        case .globalSuriname:
            return [NCVault.s(547),
                    NCVault.s(548),
                    NCVault.s(549)]
        case .globalVenezuela:
            return [NCVault.s(550),
                    NCVault.s(551),
                    NCVault.s(552)]
        case .globalUruguay:
            return [NCVault.s(553),
                    NCVault.s(554),
                    NCVault.s(555)]
        case .globalChile:
            return [NCVault.s(556),
                    NCVault.s(557),
                    NCVault.s(558)]
        case .globalPapuaNewGuinea:
            return [NCVault.s(559),
                    NCVault.s(560),
                    NCVault.s(561)]
        case .globalFiji:
            return [NCVault.s(562),
                    NCVault.s(563),
                    NCVault.s(564)]
        case .globalKiribati:
            return [NCVault.s(565),
                    NCVault.s(566)]
        case .globalMarshallIslands:
            return [NCVault.s(567)]
        case .globalMicronesia:
            return [NCVault.s(568),
                    NCVault.s(569)]
        case .globalNauru:
            return [NCVault.s(570),
                    NCVault.s(571)]
        case .globalPalau:
            return [NCVault.s(572),
                    NCVault.s(573)]
        case .globalSamoa:
            return [NCVault.s(574)]
        case .globalSolomonIslands:
            return [NCVault.s(575),
                    NCVault.s(576),
                    NCVault.s(577)]
        case .globalTonga:
            return [NCVault.s(578)]
        case .globalTuvalu:
            return [NCVault.s(579)]
        case .globalVanuatu:
            return [NCVault.s(580),
                    NCVault.s(581)]
        case .globalNewZealand:
            return [NCVault.s(582),
                    NCVault.s(583),
                    NCVault.s(584)]
        default:
            return [
                NCVault.s(51),
                NCVault.s(52),
                NCVault.s(63),
                NCVault.s(67),
                NCVault.s(73),
                NCVault.s(89),
                NCVault.s(100),
                NCVault.s(109),
                NCVault.s(53),
                NCVault.s(68),
                NCVault.s(74),
                NCVault.s(90),
                NCVault.s(117),
                NCVault.s(118),
            ]
        }
    }

    var ul7: [String] {
        let cf = NCVault.s(585)

        switch self {
        case .chinaMobile:
            return [cf, cf, cf,
                    NCVault.s(586),
                    NCVault.s(587),
                    NCVault.s(588),
                    NCVault.s(589),
                    NCVault.s(590),
                    NCVault.s(591),
                    NCVault.s(592),
                    NCVault.s(593),
                    NCVault.s(594),
                    NCVault.s(595),
                    NCVault.s(596),]
        case .chinaUnicom:
            return [cf, cf, cf,
                    NCVault.s(597),
                    NCVault.s(598),
                    NCVault.s(599),
                    NCVault.s(600),
                    NCVault.s(601),
                    NCVault.s(602),
                    NCVault.s(603),
                    NCVault.s(604),
                    NCVault.s(605),
                    NCVault.s(606),
                    NCVault.s(607),
                    NCVault.s(608),
                    NCVault.s(609),
                    NCVault.s(610),
                    NCVault.s(611),]
        case .chinaTelecom:
            return [cf, cf, cf,
                    NCVault.s(612),
                    NCVault.s(613),
                    NCVault.s(614),
                    NCVault.s(615),
                    NCVault.s(616),
                    NCVault.s(617),
                    NCVault.s(618),
                    NCVault.s(619),
                    NCVault.s(620),
                    NCVault.s(621),
                    NCVault.s(622),
                    NCVault.s(623),
                    NCVault.s(624),]
        case .chinaBroadnet:
            return [cf, cf, cf,
                    NCVault.s(625),
                    NCVault.s(626),
                    NCVault.s(627)]
        case .chinaEducation:
            return [cf, cf, cf, NCVault.s(628)]
        case .chinaAuto:
            return [cf, cf, cf,
                    NCVault.s(586),
                    NCVault.s(597),
                    NCVault.s(614),
                    NCVault.s(628),
                    NCVault.s(629)]
        case .globalUK:
            return [cf,
                    NCVault.s(630),
                    NCVault.s(631),
                    NCVault.s(632)]
        case .globalPakistan:
            return [cf,
                    NCVault.s(633)]
        case .globalUAE:
            return [cf,
                    NCVault.s(634),
                    NCVault.s(635),
                    NCVault.s(636)]
        case .globalUkraine:
            return [cf,
                    NCVault.s(637),
                    NCVault.s(638),
                    NCVault.s(639)]
        case .globalRussia:
            return [cf,
                    NCVault.s(640),
                    NCVault.s(641)]
        case .globalSwitzerland:
            return [cf,
                    NCVault.s(642),
                    NCVault.s(643)]
        case .globalBelgium:
            return [cf,
                    NCVault.s(644),
                    NCVault.s(645)]
        case .globalBrazil:
            return [cf,
                    NCVault.s(646),
                    NCVault.s(647)]
        case .globalFrance:
            return [cf,
                    NCVault.s(648),
                    NCVault.s(649)]
        case .globalRomania:
            return [cf,
                    NCVault.s(650),
                    NCVault.s(651)]
        case .globalThailand:
            return [cf,
                    NCVault.s(652),
                    NCVault.s(653)]
        case .globalVietnam:
            return [cf,
                    NCVault.s(654),
                    NCVault.s(655)]
        case .globalSouthAfrica:
            return [cf,
                    NCVault.s(656),
                    NCVault.s(657)]
        case .globalArmenia:
            return [cf,
                    NCVault.s(658),
                    NCVault.s(659)]
        case .globalColombia:
            return [cf,
                    NCVault.s(660),
                    NCVault.s(661)]
        case .globalTurkmenistan:
            return [cf,
                    NCVault.s(662),
                    NCVault.s(663)]
        case .globalPhilippines:
            return [cf,
                    NCVault.s(664),
                    NCVault.s(665)]
        case .globalAfghanistan:
            return [cf,
                    NCVault.s(666)]
        case .globalOman:
            return [cf,
                    NCVault.s(667),
                    NCVault.s(668)]
        case .globalAzerbaijan:
            return [cf,
                    NCVault.s(669)]
        case .globalBahrain:
            return [cf,
                    NCVault.s(670),
                    NCVault.s(671)]
        case .globalBhutan:
            return [cf,
                    NCVault.s(672),
                    NCVault.s(673)]
        case .globalTimorLeste:
            return [cf,
                    NCVault.s(674)]
        case .globalGeorgia:
            return [cf,
                    NCVault.s(675)]
        case .globalKazakhstan:
            return [cf,
                    NCVault.s(676),
                    NCVault.s(677)]
        case .globalKyrgyzstan:
            return [cf,
                    NCVault.s(678)]
        case .globalCambodia:
            return [cf,
                    NCVault.s(679),
                    NCVault.s(680)]
        case .globalQatar:
            return [cf,
                    NCVault.s(681),
                    NCVault.s(682)]
        case .globalKuwait:
            return [cf,
                    NCVault.s(683)]
        case .globalLaos:
            return [cf,
                    NCVault.s(684),
                    NCVault.s(685)]
        case .globalLebanon:
            return [cf,
                    NCVault.s(686)]
        case .globalMaldives:
            return [cf,
                    NCVault.s(687),
                    NCVault.s(688)]
        case .globalMalaysia:
            return [cf,
                    NCVault.s(689),
                    NCVault.s(690)]
        case .globalMongolia:
            return [cf,
                    NCVault.s(691),
                    NCVault.s(692)]
        case .globalBangladesh:
            return [cf,
                    NCVault.s(693),
                    NCVault.s(694)]
        case .globalMyanmar:
            return [cf,
                    NCVault.s(695),
                    NCVault.s(696)]
        case .globalNepal:
            return [cf,
                    NCVault.s(697),
                    NCVault.s(698)]
        case .globalSaudiArabia:
            return [cf,
                    NCVault.s(699)]
        case .globalSriLanka:
            return [cf,
                    NCVault.s(700),
                    NCVault.s(701)]
        case .globalTajikistan:
            return [cf,
                    NCVault.s(702),
                    NCVault.s(703)]
        case .globalBrunei:
            return [cf,
                    NCVault.s(704),
                    NCVault.s(705)]
        case .globalUzbekistan:
            return [cf,
                    NCVault.s(706),
                    NCVault.s(707)]
        case .globalSyria:
            return [cf,
                    NCVault.s(708),
                    NCVault.s(709)]
        case .globalYemen:
            return [cf,
                    NCVault.s(710)]
        case .globalIraq:
            return [cf,
                    NCVault.s(711),
                    NCVault.s(712)]
        case .globalIran:
            return [cf,
                    NCVault.s(713),
                    NCVault.s(714)]
        case .globalIndonesia:
            return [cf,
                    NCVault.s(715),
                    NCVault.s(716)]
        case .globalJordan:
            return [cf,
                    NCVault.s(717)]
        case .globalCyprus:
            return [cf,
                    NCVault.s(718)]
        case .globalAlbania:
            return [cf,
                    NCVault.s(719)]
        case .globalAndorra:
            return [cf,
                    NCVault.s(720)]
        case .globalAustria:
            return [cf,
                    NCVault.s(721),
                    NCVault.s(722)]
        case .globalBelarus:
            return [cf,
                    NCVault.s(723),
                    NCVault.s(724)]
        case .globalBulgaria:
            return [cf,
                    NCVault.s(725)]
        case .globalNorthMacedonia:
            return [cf,
                    NCVault.s(726)]
        case .globalIceland:
            return [cf,
                    NCVault.s(727)]
        case .globalBosnia:
            return [cf,
                    NCVault.s(728),
                    NCVault.s(729)]
        case .globalDenmark:
            return [cf,
                    NCVault.s(730)]
        case .globalMontenegro:
            return [cf,
                    NCVault.s(731)]
        case .globalCzechia:
            return [cf,
                    NCVault.s(732)]
        case .globalCroatia:
            return [cf,
                    NCVault.s(733),
                    NCVault.s(734)]
        case .globalLatvia:
            return [cf,
                    NCVault.s(735),
                    NCVault.s(736)]
        case .globalLithuania:
            return [cf,
                    NCVault.s(737),
                    NCVault.s(738)]
        case .globalLiechtenstein:
            return [cf,
                    NCVault.s(739)]
        case .globalLuxembourg:
            return [cf,
                    NCVault.s(740)]
        case .globalMalta:
            return [cf,
                    NCVault.s(741),
                    NCVault.s(742)]
        case .globalMoldova:
            return [cf,
                    NCVault.s(743),
                    NCVault.s(744)]
        case .globalNorway:
            return [cf,
                    NCVault.s(745),
                    NCVault.s(746)]
        case .globalPortugal:
            return [cf,
                    NCVault.s(747),
                    NCVault.s(748)]
        case .globalSerbia:
            return [cf,
                    NCVault.s(749)]
        case .globalSlovakia:
            return [cf,
                    NCVault.s(750),
                    NCVault.s(751)]
        case .globalSlovenia:
            return [cf,
                    NCVault.s(752),
                    NCVault.s(753)]
        case .globalGreece:
            return [cf,
                    NCVault.s(754),
                    NCVault.s(755)]
        case .globalHungary:
            return [cf,
                    NCVault.s(756),
                    NCVault.s(757)]
        case .globalEstonia:
            return [cf,
                    NCVault.s(758),
                    NCVault.s(759)]
        case .globalIreland:
            return [cf,
                    NCVault.s(760),
                    NCVault.s(761)]
        case .globalAlgeria:
            return [cf,
                    NCVault.s(762),
                    NCVault.s(763)]
        case .globalEgypt:
            return [cf,
                    NCVault.s(764),
                    NCVault.s(765)]
        case .globalEthiopia:
            return [cf,
                    NCVault.s(766)]
        case .globalAngola:
            return [cf,
                    NCVault.s(767),
                    NCVault.s(768)]
        case .globalBenin:
            return [cf,
                    NCVault.s(769)]
        case .globalBotswana:
            return [cf,
                    NCVault.s(770),
                    NCVault.s(771)]
        case .globalBurkinaFaso:
            return [cf,
                    NCVault.s(772),
                    NCVault.s(773)]
        case .globalBurundi:
            return [cf,
                    NCVault.s(774)]
        case .globalEquatorialGuinea:
            return [cf,
                    NCVault.s(775),
                    NCVault.s(776)]
        case .globalTogo:
            return [cf,
                    NCVault.s(777),
                    NCVault.s(778)]
        case .globalGambia:
            return [cf,
                    NCVault.s(779)]
        case .globalDRCongo:
            return [cf,
                    NCVault.s(780)]
        case .globalGhana:
            return [cf,
                    NCVault.s(781),
                    NCVault.s(782)]
        case .globalGabon:
            return [cf,
                    NCVault.s(783)]
        case .globalDjibouti:
            return [cf,
                    NCVault.s(784)]
        case .globalGuinea:
            return [cf,
                    NCVault.s(785),
                    NCVault.s(786)]
        case .globalZimbabwe:
            return [cf,
                    NCVault.s(787),
                    NCVault.s(788)]
        case .globalCameroon:
            return [cf,
                    NCVault.s(789),
                    NCVault.s(790)]
        case .globalComoros:
            return [cf,
                    NCVault.s(791)]
        case .globalCoteDIvoire:
            return [cf,
                    NCVault.s(792),
                    NCVault.s(793)]
        case .globalKenya:
            return [cf,
                    NCVault.s(794),
                    NCVault.s(795)]
        case .globalLesotho:
            return [cf,
                    NCVault.s(796),
                    NCVault.s(797)]
        case .globalLiberia:
            return [cf,
                    NCVault.s(798),
                    NCVault.s(799)]
        case .globalLibya:
            return [cf,
                    NCVault.s(800),
                    NCVault.s(801)]
        case .globalRwanda:
            return [cf,
                    NCVault.s(802),
                    NCVault.s(803)]
        case .globalMadagascar:
            return [cf,
                    NCVault.s(804)]
        case .globalMalawi:
            return [cf,
                    NCVault.s(805),
                    NCVault.s(806)]
        case .globalMali:
            return [cf,
                    NCVault.s(807),
                    NCVault.s(808)]
        case .globalMauritius:
            return [cf,
                    NCVault.s(809),
                    NCVault.s(810)]
        case .globalMauritania:
            return [cf,
                    NCVault.s(811)]
        case .globalMorocco:
            return [cf,
                    NCVault.s(812)]
        case .globalMozambique:
            return [cf,
                    NCVault.s(813)]
        case .globalNamibia:
            return [cf,
                    NCVault.s(814),
                    NCVault.s(815)]
        case .globalNiger:
            return [cf,
                    NCVault.s(816),
                    NCVault.s(817)]
        case .globalNigeria:
            return [cf,
                    NCVault.s(818),
                    NCVault.s(819)]
        case .globalSierraLeone:
            return [cf,
                    NCVault.s(820),
                    NCVault.s(821)]
        case .globalSenegal:
            return [cf,
                    NCVault.s(822),
                    NCVault.s(823)]
        case .globalSeychelles:
            return [cf,
                    NCVault.s(824)]
        case .globalSaoTome:
            return [cf,
                    NCVault.s(825),
                    NCVault.s(826)]
        case .globalEswatini:
            return [cf,
                    NCVault.s(827)]
        case .globalSomalia:
            return [cf,
                    NCVault.s(828),
                    NCVault.s(829)]
        case .globalTanzania:
            return [cf,
                    NCVault.s(830)]
        case .globalTunisia:
            return [cf,
                    NCVault.s(831)]
        case .globalUganda:
            return [cf,
                    NCVault.s(832),
                    NCVault.s(833)]
        case .globalChad:
            return [cf,
                    NCVault.s(834)]
        case .globalCentralAfricanRepublic:
            return [cf,
                    NCVault.s(835),
                    NCVault.s(836)]
        case .globalAntiguaBarbuda:
            return [cf,
                    NCVault.s(837),
                    NCVault.s(838),
                    NCVault.s(839)]
        case .globalBarbados:
            return [cf,
                    NCVault.s(840),
                    NCVault.s(841)]
        case .globalBahamas:
            return [cf,
                    NCVault.s(842)]
        case .globalPanama:
            return [cf,
                    NCVault.s(843),
                    NCVault.s(844),
                    NCVault.s(845)]
        case .globalBelize:
            return [cf,
                    NCVault.s(846),
                    NCVault.s(847),
                    NCVault.s(848)]
        case .globalDominicanRepublic:
            return [cf,
                    NCVault.s(849),
                    NCVault.s(850),
                    NCVault.s(851)]
        case .globalDominica:
            return [cf,
                    NCVault.s(852)]
        case .globalGrenada:
            return [cf,
                    NCVault.s(853),
                    NCVault.s(854)]
        case .globalCostaRica:
            return [cf,
                    NCVault.s(855),
                    NCVault.s(856),
                    NCVault.s(857)]
        case .globalHaiti:
            return [cf,
                    NCVault.s(858),
                    NCVault.s(859),
                    NCVault.s(860)]
        case .globalHonduras:
            return [cf,
                    NCVault.s(861),
                    NCVault.s(862),
                    NCVault.s(863)]
        case .globalMexico:
            return [cf,
                    NCVault.s(864),
                    NCVault.s(865),
                    NCVault.s(866)]
        case .globalNicaragua:
            return [cf,
                    NCVault.s(867),
                    NCVault.s(868),
                    NCVault.s(869)]
        case .globalElSalvador:
            return [cf,
                    NCVault.s(870),
                    NCVault.s(871),
                    NCVault.s(872)]
        case .globalSaintKittsNevis:
            return [cf,
                    NCVault.s(873),
                    NCVault.s(874),
                    NCVault.s(875)]
        case .globalSaintLucia:
            return [cf,
                    NCVault.s(876),
                    NCVault.s(877)]
        case .globalSaintVincentGrenadines:
            return [cf,
                    NCVault.s(878)]
        case .globalTrinidadTobago:
            return [cf,
                    NCVault.s(879),
                    NCVault.s(880),
                    NCVault.s(881)]
        case .globalGuatemala:
            return [cf,
                    NCVault.s(882),
                    NCVault.s(883),
                    NCVault.s(884)]
        case .globalJamaica:
            return [cf,
                    NCVault.s(885),
                    NCVault.s(886),
                    NCVault.s(887)]
        case .globalMonaco:
            return [cf,
                    NCVault.s(888)]
        case .globalSudan:
            return [cf,
                    NCVault.s(889)]
        case .globalSouthSudan:
            return [cf,
                    NCVault.s(890),
                    NCVault.s(891)]
        case .globalZambia:
            return [cf,
                    NCVault.s(892),
                    NCVault.s(893)]
        case .globalCapeVerde:
            return [cf,
                    NCVault.s(894),
                    NCVault.s(895)]
        case .globalArgentina:
            return [cf,
                    NCVault.s(896),
                    NCVault.s(897),
                    NCVault.s(898)]
        case .globalParaguay:
            return [cf,
                    NCVault.s(899),
                    NCVault.s(900),
                    NCVault.s(901)]
        case .globalPeru:
            return [cf,
                    NCVault.s(902),
                    NCVault.s(903),
                    NCVault.s(904)]
        case .globalBolivia:
            return [cf,
                    NCVault.s(905),
                    NCVault.s(906),
                    NCVault.s(907)]
        case .globalEcuador:
            return [cf,
                    NCVault.s(908),
                    NCVault.s(909),
                    NCVault.s(910)]
        case .globalGuyana:
            return [cf,
                    NCVault.s(911),
                    NCVault.s(912),
                    NCVault.s(913)]
        case .globalSuriname:
            return [cf,
                    NCVault.s(914),
                    NCVault.s(915),
                    NCVault.s(916)]
        case .globalVenezuela:
            return [cf,
                    NCVault.s(917),
                    NCVault.s(918),
                    NCVault.s(919)]
        case .globalUruguay:
            return [cf,
                    NCVault.s(920),
                    NCVault.s(921),
                    NCVault.s(922)]
        case .globalChile:
            return [cf,
                    NCVault.s(923),
                    NCVault.s(924),
                    NCVault.s(925)]
        case .globalPapuaNewGuinea:
            return [cf,
                    NCVault.s(926),
                    NCVault.s(927),
                    NCVault.s(928)]
        case .globalFiji:
            return [cf,
                    NCVault.s(929),
                    NCVault.s(930),
                    NCVault.s(931)]
        case .globalKiribati:
            return [cf,
                    NCVault.s(932),
                    NCVault.s(933)]
        case .globalMarshallIslands:
            return [cf,
                    NCVault.s(934)]
        case .globalMicronesia:
            return [cf,
                    NCVault.s(935),
                    NCVault.s(936)]
        case .globalNauru:
            return [cf,
                    NCVault.s(937),
                    NCVault.s(938)]
        case .globalPalau:
            return [cf,
                    NCVault.s(939),
                    NCVault.s(940)]
        case .globalSamoa:
            return [cf,
                    NCVault.s(941)]
        case .globalSolomonIslands:
            return [cf,
                    NCVault.s(942),
                    NCVault.s(943),
                    NCVault.s(944)]
        case .globalTonga:
            return [cf,
                    NCVault.s(945)]
        case .globalTuvalu:
            return [cf,
                    NCVault.s(946)]
        case .globalVanuatu:
            return [cf,
                    NCVault.s(947),
                    NCVault.s(948)]
        case .globalNewZealand:
            return [cf,
                    NCVault.s(949),
                    NCVault.s(950),
                    NCVault.s(951)]
        case .globalSpain:
            return [cf,
                    NCVault.s(952),
                    NCVault.s(953),
                    NCVault.s(954)]
        case .globalTurkey:
            return [cf,
                    NCVault.s(955),
                    NCVault.s(956),
                    NCVault.s(957)]
        case .globalItaly:
            return [cf,
                    NCVault.s(958),
                    NCVault.s(959)]
        case .globalPoland:
            return [cf,
                    NCVault.s(960),
                    NCVault.s(961),
                    NCVault.s(962)]
        case .globalFinland:
            return [cf,
                    NCVault.s(963),
                    NCVault.s(964),
                    NCVault.s(965)]
        case .globalIsrael:
            return [cf,
                    NCVault.s(966),
                    NCVault.s(967),
                    NCVault.s(968)]
        case .globalIndia:
            return [cf,
                    NCVault.s(969),
                    NCVault.s(970),
                    NCVault.s(971)]
        case .globalSweden:
            return [cf,
                    NCVault.s(972),
                    NCVault.s(973),
                    NCVault.s(974)]
        case .globalNetherlands:
            return [cf,
                    NCVault.s(975),
                    NCVault.s(976),
                    NCVault.s(977),
                    NCVault.s(978),
                    NCVault.s(979),
                    NCVault.s(980),
                    NCVault.s(981),
                    NCVault.s(982),
                    NCVault.s(983),
                    NCVault.s(984),
                    NCVault.s(985),
                    NCVault.s(986),
                    NCVault.s(987),
                    NCVault.s(988),
                    NCVault.s(989),
                    NCVault.s(990),
                    NCVault.s(991)]
        case .globalGermany:
            return [cf,
                    NCVault.s(992),
                    NCVault.s(993),
                    NCVault.s(994)]
        case .globalCanada:
            return [cf,
                    NCVault.s(995),
                    NCVault.s(996),
                    NCVault.s(997),
                    NCVault.s(998)]
        case .globalLosAngeles:
            return [cf,
                    NCVault.s(999),
                    NCVault.s(1000),
                    NCVault.s(1001),
                    NCVault.s(1002),
                    NCVault.s(1003)]
        case .globalSydney:
            return [cf,
                    NCVault.s(1004),
                    NCVault.s(1005),
                    NCVault.s(1006),
                    NCVault.s(1007),
                    NCVault.s(1008),
                    NCVault.s(1009),
                    NCVault.s(1010),
                    NCVault.s(1011),
                    NCVault.s(1012),
                    NCVault.s(1013),
                    NCVault.s(1014),
                    NCVault.s(1015),
                    NCVault.s(1016),
                    NCVault.s(1017)]
        case .globalSingapore:
            return [cf,
                    NCVault.s(1018),
                    NCVault.s(1019),
                    NCVault.s(1020),
                    NCVault.s(1021)]
        case .globalSeoul:
            return [cf,
                    NCVault.s(1022),
                    NCVault.s(1023),
                    NCVault.s(1024)]
        case .globalTokyo:
            return [cf,
                    NCVault.s(1025),
                    NCVault.s(1026),
                    NCVault.s(1027),
                    NCVault.s(1028),
                    NCVault.s(1029),
                    NCVault.s(1030),
                    NCVault.s(1031),
                    NCVault.s(1032),
                    NCVault.s(1033)]
        case .globalTaiwan:
            return [cf,
                    NCVault.s(1034),
                    NCVault.s(1035),
                    NCVault.s(1036)]
        default:
            return [cf]
        }
    }

    var pc7: [String] {
        if isChina {
            return [
                NCVault.s(1037),
                NCVault.s(1038),
                NCVault.s(1039),
                NCVault.s(1040),
            ]
        }
        return [pu7]
    }
    var pu7: String {
        if isChina {
            return NCVault.s(1037)
        }
        switch self {
        case .globalTokyo: return NCVault.s(52)
        case .globalSeoul: return NCVault.s(63)
        case .globalSingapore: return NCVault.s(67)
        case .globalSydney: return NCVault.s(73)
        case .globalLosAngeles: return NCVault.s(89)
        case .globalHongKong: return NCVault.s(100)
        case .globalMacau: return NCVault.s(104)
        case .globalTaiwan: return NCVault.s(109)
        case .globalCanada: return NCVault.s(117)
        case .globalGermany: return NCVault.s(127)
        case .globalNetherlands: return NCVault.s(136)
        case .globalSweden: return NCVault.s(155)
        case .globalIndia: return NCVault.s(161)
        case .globalIsrael: return NCVault.s(170)
        case .globalFinland: return NCVault.s(177)
        case .globalPoland: return NCVault.s(183)
        case .globalItaly: return NCVault.s(189)
        case .globalTurkey: return NCVault.s(194)
        case .globalSpain: return NCVault.s(200)
        case .globalUK: return NCVault.s(206)
        case .globalPakistan: return NCVault.s(213)
        case .globalUAE: return NCVault.s(216)
        case .globalUkraine: return NCVault.s(220)
        case .globalRussia: return NCVault.s(224)
        case .globalSwitzerland: return NCVault.s(227)
        case .globalBelgium: return NCVault.s(230)
        case .globalBrazil: return NCVault.s(233)
        case .globalFrance: return NCVault.s(236)
        case .globalRomania: return NCVault.s(239)
        case .globalThailand: return NCVault.s(242)
        case .globalVietnam: return NCVault.s(245)
        case .globalSouthAfrica: return NCVault.s(248)
        case .globalArmenia: return NCVault.s(251)
        case .globalColombia: return NCVault.s(254)
        case .globalTurkmenistan: return NCVault.s(257)
        case .globalPhilippines: return NCVault.s(260)
        case .globalAfghanistan: return NCVault.s(263)
        case .globalOman: return NCVault.s(264)
        case .globalAzerbaijan: return NCVault.s(266)
        case .globalBahrain: return NCVault.s(267)
        case .globalBhutan: return NCVault.s(270)
        case .globalTimorLeste: return NCVault.s(272)
        case .globalGeorgia: return NCVault.s(273)
        case .globalKazakhstan: return NCVault.s(274)
        case .globalKyrgyzstan: return NCVault.s(277)
        case .globalCambodia: return NCVault.s(278)
        case .globalQatar: return NCVault.s(280)
        case .globalKuwait: return NCVault.s(283)
        case .globalLaos: return NCVault.s(284)
        case .globalLebanon: return NCVault.s(287)
        case .globalMaldives: return NCVault.s(288)
        case .globalMalaysia: return NCVault.s(290)
        case .globalMongolia: return NCVault.s(292)
        case .globalBangladesh: return NCVault.s(295)
        case .globalMyanmar: return NCVault.s(298)
        case .globalNepal: return NCVault.s(301)
        case .globalSaudiArabia: return NCVault.s(304)
        case .globalSriLanka: return NCVault.s(305)
        case .globalTajikistan: return NCVault.s(308)
        case .globalBrunei: return NCVault.s(310)
        case .globalUzbekistan: return NCVault.s(313)
        case .globalSyria: return NCVault.s(316)
        case .globalYemen: return NCVault.s(319)
        case .globalIraq: return NCVault.s(320)
        case .globalIran: return NCVault.s(323)
        case .globalIndonesia: return NCVault.s(326)
        case .globalJordan: return NCVault.s(329)
        case .globalCyprus: return NCVault.s(330)
        case .globalAlbania: return NCVault.s(331)
        case .globalAndorra: return NCVault.s(332)
        case .globalAustria: return NCVault.s(333)
        case .globalBelarus: return NCVault.s(336)
        case .globalBulgaria: return NCVault.s(339)
        case .globalNorthMacedonia: return NCVault.s(340)
        case .globalIceland: return NCVault.s(341)
        case .globalBosnia: return NCVault.s(342)
        case .globalDenmark: return NCVault.s(344)
        case .globalMontenegro: return NCVault.s(345)
        case .globalCzechia: return NCVault.s(346)
        case .globalCroatia: return NCVault.s(347)
        case .globalLatvia: return NCVault.s(349)
        case .globalLithuania: return NCVault.s(351)
        case .globalLiechtenstein: return NCVault.s(353)
        case .globalLuxembourg: return NCVault.s(354)
        case .globalMalta: return NCVault.s(355)
        case .globalMoldova: return NCVault.s(357)
        case .globalNorway: return NCVault.s(359)
        case .globalPortugal: return NCVault.s(361)
        case .globalSerbia: return NCVault.s(363)
        case .globalSlovakia: return NCVault.s(364)
        case .globalSlovenia: return NCVault.s(366)
        case .globalGreece: return NCVault.s(368)
        case .globalHungary: return NCVault.s(370)
        case .globalEstonia: return NCVault.s(372)
        case .globalIreland: return NCVault.s(374)
        case .globalAlgeria: return NCVault.s(376)
        case .globalEgypt: return NCVault.s(379)
        case .globalEthiopia: return NCVault.s(381)
        case .globalAngola: return NCVault.s(382)
        case .globalBenin: return NCVault.s(385)
        case .globalBotswana: return NCVault.s(386)
        case .globalBurkinaFaso: return NCVault.s(388)
        case .globalBurundi: return NCVault.s(391)
        case .globalEquatorialGuinea: return NCVault.s(392)
        case .globalTogo: return NCVault.s(394)
        case .globalGambia: return NCVault.s(397)
        case .globalDRCongo: return NCVault.s(398)
        case .globalGhana: return NCVault.s(399)
        case .globalGabon: return NCVault.s(402)
        case .globalDjibouti: return NCVault.s(403)
        case .globalGuinea: return NCVault.s(404)
        case .globalZimbabwe: return NCVault.s(407)
        case .globalCameroon: return NCVault.s(410)
        case .globalComoros: return NCVault.s(413)
        case .globalCoteDIvoire: return NCVault.s(414)
        case .globalKenya: return NCVault.s(416)
        case .globalLesotho: return NCVault.s(419)
        case .globalLiberia: return NCVault.s(421)
        case .globalLibya: return NCVault.s(424)
        case .globalRwanda: return NCVault.s(426)
        case .globalMadagascar: return NCVault.s(429)
        case .globalMalawi: return NCVault.s(430)
        case .globalMali: return NCVault.s(433)
        case .globalMauritius: return NCVault.s(436)
        case .globalMauritania: return NCVault.s(439)
        case .globalMorocco: return NCVault.s(440)
        case .globalMozambique: return NCVault.s(441)
        case .globalNamibia: return NCVault.s(442)
        case .globalNiger: return NCVault.s(445)
        case .globalNigeria: return NCVault.s(447)
        case .globalSierraLeone: return NCVault.s(450)
        case .globalSenegal: return NCVault.s(453)
        case .globalSeychelles: return NCVault.s(456)
        case .globalSaoTome: return NCVault.s(457)
        case .globalEswatini: return NCVault.s(459)
        case .globalSomalia: return NCVault.s(460)
        case .globalTanzania: return NCVault.s(462)
        case .globalTunisia: return NCVault.s(463)
        case .globalUganda: return NCVault.s(464)
        case .globalChad: return NCVault.s(467)
        case .globalCentralAfricanRepublic: return NCVault.s(468)
        case .globalAntiguaBarbuda: return NCVault.s(470)
        case .globalBarbados: return NCVault.s(473)
        case .globalBahamas: return NCVault.s(475)
        case .globalPanama: return NCVault.s(476)
        case .globalBelize: return NCVault.s(479)
        case .globalDominicanRepublic: return NCVault.s(482)
        case .globalDominica: return NCVault.s(485)
        case .globalGrenada: return NCVault.s(486)
        case .globalCostaRica: return NCVault.s(488)
        case .globalHaiti: return NCVault.s(491)
        case .globalHonduras: return NCVault.s(494)
        case .globalMexico: return NCVault.s(497)
        case .globalNicaragua: return NCVault.s(500)
        case .globalElSalvador: return NCVault.s(503)
        case .globalSaintKittsNevis: return NCVault.s(506)
        case .globalSaintLucia: return NCVault.s(509)
        case .globalSaintVincentGrenadines: return NCVault.s(511)
        case .globalTrinidadTobago: return NCVault.s(512)
        case .globalGuatemala: return NCVault.s(515)
        case .globalJamaica: return NCVault.s(518)
        case .globalMonaco: return NCVault.s(521)
        case .globalSudan: return NCVault.s(522)
        case .globalSouthSudan: return NCVault.s(523)
        case .globalZambia: return NCVault.s(525)
        case .globalCapeVerde: return NCVault.s(527)
        case .globalArgentina: return NCVault.s(529)
        case .globalParaguay: return NCVault.s(532)
        case .globalPeru: return NCVault.s(535)
        case .globalBolivia: return NCVault.s(538)
        case .globalEcuador: return NCVault.s(541)
        case .globalGuyana: return NCVault.s(544)
        case .globalSuriname: return NCVault.s(547)
        case .globalVenezuela: return NCVault.s(550)
        case .globalUruguay: return NCVault.s(553)
        case .globalChile: return NCVault.s(556)
        case .globalPapuaNewGuinea: return NCVault.s(559)
        case .globalFiji: return NCVault.s(562)
        case .globalKiribati: return NCVault.s(565)
        case .globalMarshallIslands: return NCVault.s(567)
        case .globalMicronesia: return NCVault.s(568)
        case .globalNauru: return NCVault.s(570)
        case .globalPalau: return NCVault.s(572)
        case .globalSamoa: return NCVault.s(574)
        case .globalSolomonIslands: return NCVault.s(575)
        case .globalTonga: return NCVault.s(578)
        case .globalTuvalu: return NCVault.s(579)
        case .globalVanuatu: return NCVault.s(580)
        case .globalNewZealand: return NCVault.s(582)
        default: return NCVault.s(1041)
        }
    }

    var pingUsesHead: Bool {
        self != .cloudflare && self != .globalCloudflare
    }
}

struct TestResult: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var download: Double
    var upload: Double
    var ping: Double
    var jitter: Double
    var loss: Double?
    var ip: String
    var downloadNode: String?
    var uploadNode: String?
    var latencyNode: String?
    var modeRaw: String?
}

final class ByteCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var _bytes: Int64 = 0
    private var _stopped = false
    private var _packetSize = 1_000_000
    var packetSize: Int { lock.lock(); defer { lock.unlock() }; return _packetSize }
    func setPacketSize(_ n: Int) { lock.lock(); _packetSize = n; lock.unlock() }
    func add(_ n: Int64) { lock.lock(); _bytes += n; lock.unlock() }
    var total: Int64 { lock.lock(); defer { lock.unlock() }; return _bytes }
    func stop() { lock.lock(); _stopped = true; lock.unlock() }
    var stopped: Bool { lock.lock(); defer { lock.unlock() }; return _stopped }
}

final class DownloadDelegate: NSObject, URLSessionDataDelegate {
    let counter: ByteCounter
    let requests: [URLRequest]
    let shouldContinue: () -> Bool
    private var currentIndex: Int
    private var switchingNode = false
    init(counter: ByteCounter, requests: [URLRequest], startIndex: Int,
         shouldContinue: @escaping () -> Bool) {
        self.counter = counter
        self.requests = requests
        self.currentIndex = startIndex
        self.shouldContinue = shouldContinue
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                    didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            switchingNode = true
            completionHandler(.cancel)
        } else {
            completionHandler(.allow)
        }
    }

    func dynamicRequest(_ base: URLRequest) -> URLRequest {
        var req = base
        let size = 100_000_000
        if var url = req.url?.absoluteString {
            for old in ["size=8000000", "size=1000000"] {
                url = url.replacingOccurrences(of: old, with: "size=\(size)")
            }
            for old in ["bytes=8000000", "bytes=1000000"] {
                url = url.replacingOccurrences(of: old, with: "bytes=\(size)")
            }
            req.url = URL(string: url)
        }
        if req.value(forHTTPHeaderField: "Range") != nil {
            req.setValue("bytes=0-\(size - 1)", forHTTPHeaderField: "Range")
        }
        return req
    }
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        counter.add(Int64(data.count))
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard !counter.stopped, shouldContinue() else { return }
        let failed = error != nil || switchingNode
        switchingNode = false
        if failed {

            currentIndex = (currentIndex + 1) % requests.count
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { [weak self] in
                guard let self, !self.counter.stopped, self.shouldContinue() else { return }
                session.dataTask(with: self.dynamicRequest(self.requests[self.currentIndex])).resume()
            }
        } else {
            session.dataTask(with: dynamicRequest(requests[currentIndex])).resume()
        }
    }
}
final class UploadDelegate: NSObject, URLSessionTaskDelegate {
    let counter: ByteCounter
    var request: URLRequest
    let requests: [URLRequest]
    var currentIndex: Int
    let payload: Data
    private var payloadCache: [Int: Data] = [:]
    init(counter: ByteCounter, requests: [URLRequest], startIndex: Int, payload: Data) {
        self.counter = counter
        self.requests = requests
        self.currentIndex = startIndex
        self.request = requests[startIndex]
        self.payload = payload
    }
    func currentPayload() -> Data {
        let size = payload.count
        if let cached = payloadCache[size] { return cached }
        let data = Data(count: size)
        payloadCache = [size: data]
        return data
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64,
                    totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {

    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard !counter.stopped else { return }
        if error == nil {
            counter.add(Int64(payload.count))
            session.uploadTask(with: request, from: currentPayload()).resume()
        } else {
            currentIndex = (currentIndex + 1) % requests.count
            request = requests[currentIndex]
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { [weak self] in
                guard let self, !self.counter.stopped else { return }
                session.uploadTask(with: self.request, from: self.currentPayload()).resume()
            }
        }
    }
}

@MainActor
final class ST7: ObservableObject {
    enum Phase {
        case idle, ping, download, upload, done
        var titleKey: K {
            switch self {
            case .idle: return .phaseIdle
            case .ping: return .phasePing
            case .download: return .phaseDownload
            case .upload: return .phaseUpload
            case .done: return .phaseDone
            }
        }
        var color: Color {
            switch self {
            case .idle: return .blue
            case .ping: return .orange
            case .download: return .blue
            case .upload: return .green
            case .done: return .blue
            }
        }
    }
    @Published var phase: Phase = .idle
    @Published var liveSpeed: Double = 0
    @Published var speedHistory: [Double] = []
    @Published var progress: Double = 0
    @Published var download: Double = 0
    @Published var upload: Double = 0
    @Published var ping: Double = 0
    @Published var jitter: Double = 0
    @Published var loss: Double = 0
    @Published var history: [TestResult] = []
    @Published var errorDetail: String?
    private let historyKey = "speedtest.history.v1"
    private let base = NCVault.s(1042)
    private var node: SpeedNode = .chinaAuto
    private var stopped = false
    private var runGeneration = 0

    private static let globalAutoCountryHosts0: [String] = [NCVault.s(1043), NCVault.s(1044), NCVault.s(1045), NCVault.s(1046), NCVault.s(1047), NCVault.s(1048), NCVault.s(1049), NCVault.s(1050), NCVault.s(1051), NCVault.s(1052), NCVault.s(1053), NCVault.s(1054), NCVault.s(1055), NCVault.s(1056), NCVault.s(1057), NCVault.s(1058), NCVault.s(1059), NCVault.s(1060), NCVault.s(1061), NCVault.s(1062), NCVault.s(1063), NCVault.s(1064), NCVault.s(1065), NCVault.s(1066), NCVault.s(1067), NCVault.s(1068), NCVault.s(1069), NCVault.s(1070), NCVault.s(1071), NCVault.s(1072), NCVault.s(1073), NCVault.s(1074), NCVault.s(1075), NCVault.s(1076), NCVault.s(1077), NCVault.s(1078), NCVault.s(1079), NCVault.s(1080), NCVault.s(1081), NCVault.s(1082), NCVault.s(1083), NCVault.s(1084)]
    private static let globalAutoCountryHosts1: [String] = [NCVault.s(1085), NCVault.s(1086), NCVault.s(1087), NCVault.s(1088), NCVault.s(1089), NCVault.s(1090), NCVault.s(1091), NCVault.s(1092), NCVault.s(1093), NCVault.s(1094), NCVault.s(1095), NCVault.s(1096), NCVault.s(1097), NCVault.s(1098), NCVault.s(1099), NCVault.s(1100), NCVault.s(1101), NCVault.s(1102), NCVault.s(1103), NCVault.s(1104), NCVault.s(1105), NCVault.s(1106), NCVault.s(1107), NCVault.s(1108), NCVault.s(1109), NCVault.s(1110), NCVault.s(1111), NCVault.s(1112), NCVault.s(1113), NCVault.s(1114), NCVault.s(1115), NCVault.s(1116), NCVault.s(1117), NCVault.s(1118), NCVault.s(1119), NCVault.s(1120), NCVault.s(1121), NCVault.s(1122), NCVault.s(1123), NCVault.s(1124), NCVault.s(1125), NCVault.s(1126)]
    private static let globalAutoCountryHosts2: [String] = [NCVault.s(1127), NCVault.s(1128), NCVault.s(1129), NCVault.s(1130), NCVault.s(1131), NCVault.s(1132), NCVault.s(1133), NCVault.s(1134), NCVault.s(1135), NCVault.s(1136), NCVault.s(1137), NCVault.s(1138), NCVault.s(1139), NCVault.s(1140), NCVault.s(1141), NCVault.s(1142), NCVault.s(1143), NCVault.s(1144), NCVault.s(1145), NCVault.s(1146), NCVault.s(1147), NCVault.s(1148), NCVault.s(1149), NCVault.s(1150), NCVault.s(1151), NCVault.s(1152), NCVault.s(1153), NCVault.s(1154), NCVault.s(1155), NCVault.s(1156), NCVault.s(1157), NCVault.s(1158), NCVault.s(1159), NCVault.s(1160), NCVault.s(1161), NCVault.s(1162), NCVault.s(1163), NCVault.s(1164), NCVault.s(1165), NCVault.s(1166), NCVault.s(1167), NCVault.s(1168)]
    private static let globalAutoCountryHosts3: [String] = [NCVault.s(1169), NCVault.s(1170), NCVault.s(1171), NCVault.s(1172), NCVault.s(1173), NCVault.s(1174), NCVault.s(1175), NCVault.s(1176), NCVault.s(1177), NCVault.s(1178), NCVault.s(1179), NCVault.s(1180), NCVault.s(1181), NCVault.s(1182), NCVault.s(1183), NCVault.s(1184), NCVault.s(1185), NCVault.s(1186), NCVault.s(1187), NCVault.s(1188), NCVault.s(1189), NCVault.s(1190), NCVault.s(1191), NCVault.s(1192), NCVault.s(1193), NCVault.s(1194), NCVault.s(1195), NCVault.s(1196), NCVault.s(1197), NCVault.s(1198), NCVault.s(1199), NCVault.s(1200), NCVault.s(1201), NCVault.s(1202), NCVault.s(1203), NCVault.s(1204), NCVault.s(1205), NCVault.s(1206), NCVault.s(1207), NCVault.s(1208), NCVault.s(1209), NCVault.s(1210)]
    private var lastLatencyNode = ""
    private var autoDownloadURLs: [String] = []
    private var autoUploadURLs: [String] = []
    private var activeSessions: [URLSession] = []
    private var activeConnections: [ObjectIdentifier: NWConnection] = [:]
    private let connectionLock = NSLock()
    func stop() {
        runGeneration += 1
        let stoppedGeneration = runGeneration
        DispatchQueue.main.async {
            guard self.runGeneration == stoppedGeneration else {
                return
            }
            self.liveSpeed = 0
            self.progress = 0
            self.phase = .idle
        }
        stopped = true
        activeSessions.forEach { $0.invalidateAndCancel() }
        activeSessions = []
        connectionLock.lock()
        let connections = Array(activeConnections.values)
        activeConnections = [:]
        connectionLock.unlock()
        connections.forEach { $0.cancel() }
        phase = .idle
        liveSpeed = 0
        progress = 0
    }
    private let testDuration: TimeInterval = 15
    var isRunning: Bool { phase == .ping || phase == .download || phase == .upload }
    init() { loadHistory() }

    func start(ip: String, node: SpeedNode) async {
        guard !isRunning else { return }
        activeSessions.forEach { $0.invalidateAndCancel() }
        activeSessions = []
        connectionLock.lock()
        let oldConnections = Array(activeConnections.values)
        activeConnections = [:]
        connectionLock.unlock()
        oldConnections.forEach { $0.cancel() }
        runGeneration += 1
        let gen = runGeneration
        stopped = false
        self.node = node
        errorDetail = nil
        download = 0; upload = 0; ping = 0; jitter = 0; loss = 0
        liveSpeed = 0; progress = 0; speedHistory = []
        autoDownloadURLs = []
        autoUploadURLs = []
        guard NCVault.table.count >= 16235 else {
            errorDetail = "数据未解密"
            phase = .idle
            return
        }
        do {
            phase = .ping
            try await runPing(gen: gen)
            if stopped || gen != runGeneration { return }
            phase = .download
            liveSpeed = 0
            download = await runThroughput(upload: false, gen: gen)
            if stopped || gen != runGeneration { return }
            liveSpeed = download
            try? await Task.sleep(nanoseconds: 200_000_000)
            if stopped || gen != runGeneration { return }
            phase = .upload
            liveSpeed = 0
            upload = await runThroughput(upload: true, gen: gen)
            if stopped || gen != runGeneration { return }
            liveSpeed = upload
            try? await Task.sleep(nanoseconds: 200_000_000)
            if stopped || gen != runGeneration { return }
            progress = 1
            phase = .done
            liveSpeed = 0
            func nodeName(_ urls: [String]) -> String {
                guard let first = urls.first, let host = URL(string: first)?.host else { return "Cloudflare" }
                return host.contains(NCVault.s(1211)) ? "Cloudflare" : host
            }
            let result = TestResult(date: Date(), download: download, upload: upload,
                                    ping: ping, jitter: jitter, loss: loss, ip: ip,
                                    downloadNode: nodeName(autoDownloadURLs),
                                    uploadNode: nodeName(autoUploadURLs),
                                    latencyNode: lastLatencyNode.isEmpty ? nil : lastLatencyNode,
                                    modeRaw: node.rawValue)
            history.insert(result, at: 0)
            if history.count > 50 { history.removeLast(history.count - 50) }
            saveHistory()
        } catch {
            errorDetail = error.localizedDescription
            phase = .idle
        }
    }

    private func tcpPing(host: String, port overridePort: UInt16? = nil, timeout: TimeInterval = 3) async -> Double? {
        await withCheckedContinuation { cont in

            let port: NWEndpoint.Port
            if let overridePort { port = NWEndpoint.Port(rawValue: overridePort)! }
            else if host.contains(NCVault.s(1212)) { port = 80 }
            else if host.hasSuffix(NCVault.s(1213)) { port = 51090 }
            else if host.hasSuffix(NCVault.s(1214))
                    || host.contains(NCVault.s(1215))
                    || host.contains(NCVault.s(1216))
                    || host.contains(NCVault.s(1217))
                    || host.contains(NCVault.s(1218))
                    || host.contains(NCVault.s(1219))
                    || host.contains(NCVault.s(1220))
                    || host.contains(NCVault.s(1221)) { port = 8080 }
            else if host.contains(NCVault.s(1222)) || host.contains(NCVault.s(1223))
                    || host.contains(NCVault.s(1224)) || host.contains(NCVault.s(1225))
                    || host.contains(NCVault.s(1226)) || host.contains(NCVault.s(1227))
                    || host.contains(NCVault.s(1228)) || host.contains(NCVault.s(1229))
                    || host.contains(NCVault.s(1230)) || host.contains(NCVault.s(1231))
                    || host.contains(NCVault.s(1232)) || host.contains(NCVault.s(1233))
                    || host.contains(NCVault.s(1234)) || host.contains(NCVault.s(1235))
                    || host.contains(NCVault.s(1236)) || host.contains(NCVault.s(1237))
                    || host.contains(NCVault.s(1238)) || host.contains(NCVault.s(1239))
                    || host.contains(NCVault.s(1240)) || host.contains(NCVault.s(1241)) || host.contains(NCVault.s(1242)) || host.contains(NCVault.s(1243)) { port = 8080 }
            else { port = 443 }
            let conn = NWConnection(host: NWEndpoint.Host(host),
                                    port: port, using: .tcp)
            let connectionID = ObjectIdentifier(conn)
            self.connectionLock.lock()
            self.activeConnections[connectionID] = conn
            self.connectionLock.unlock()
            let queue = DispatchQueue(label: NCVault.s(1244))
            var resumed = false
            let t0 = CFAbsoluteTimeGetCurrent()
            func finish(_ value: Double?) {
                queue.async {
                    guard !resumed else { return }
                    resumed = true
                    self.connectionLock.lock()
                    self.activeConnections[connectionID] = nil
                    self.connectionLock.unlock()
                    conn.cancel()
                    cont.resume(returning: value)
                }
            }
            conn.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    finish((CFAbsoluteTimeGetCurrent() - t0) * 1000)
                case .failed, .cancelled:
                    finish(nil)
                default:
                    break
                }
            }
            conn.start(queue: queue)
            queue.asyncAfter(deadline: .now() + timeout) { finish(nil) }
        }
    }

    private func runPing(gen: Int) async throws {


        do {
            let hosts: [String]
            if node == .chinaAuto {

                hosts = [NCVault.s(1245), NCVault.s(1246), NCVault.s(1247), NCVault.s(1248), NCVault.s(1249), NCVault.s(1250), NCVault.s(1251), NCVault.s(1252), NCVault.s(1253), NCVault.s(1254), NCVault.s(1255), NCVault.s(1256), NCVault.s(1257), NCVault.s(1258), NCVault.s(1259), NCVault.s(1260), NCVault.s(1261), NCVault.s(1262), NCVault.s(1263), NCVault.s(1264), NCVault.s(1265), NCVault.s(1266), NCVault.s(1267), NCVault.s(1268), NCVault.s(1269), NCVault.s(1270), NCVault.s(1271), NCVault.s(1272), NCVault.s(1273), NCVault.s(1274), NCVault.s(1275), NCVault.s(1276), NCVault.s(1277), NCVault.s(1278), NCVault.s(1279), NCVault.s(1280), NCVault.s(1281), NCVault.s(1282), NCVault.s(1283), NCVault.s(1284), NCVault.s(1285), NCVault.s(1286), NCVault.s(1287), NCVault.s(1288), NCVault.s(1289), NCVault.s(1290), NCVault.s(1291), NCVault.s(1292), NCVault.s(1293), NCVault.s(1294), NCVault.s(1295), NCVault.s(1296), NCVault.s(1297), NCVault.s(1298), NCVault.s(1299), NCVault.s(1300), NCVault.s(1301), NCVault.s(1302), NCVault.s(1303), NCVault.s(1304), NCVault.s(1305), NCVault.s(1306), NCVault.s(1307), NCVault.s(1308), NCVault.s(1309), NCVault.s(1310), NCVault.s(1311), NCVault.s(1312), NCVault.s(1313), NCVault.s(1314), NCVault.s(1315), NCVault.s(1316), NCVault.s(1317), NCVault.s(1318), NCVault.s(1319), NCVault.s(1320), NCVault.s(1321), NCVault.s(1322), NCVault.s(1323), NCVault.s(1324), NCVault.s(1325), NCVault.s(1326), NCVault.s(1327), NCVault.s(1328), NCVault.s(1329), NCVault.s(1330), NCVault.s(1331), NCVault.s(1332), NCVault.s(1333), NCVault.s(1334), NCVault.s(1335), NCVault.s(1336), NCVault.s(1337), NCVault.s(1338), NCVault.s(1339), NCVault.s(1340), NCVault.s(1341), NCVault.s(1342), NCVault.s(1343), NCVault.s(1344), NCVault.s(1345), NCVault.s(1346), NCVault.s(1347), NCVault.s(1348), NCVault.s(1349), NCVault.s(1350), NCVault.s(1351), NCVault.s(1352), NCVault.s(1353), NCVault.s(1354), NCVault.s(1355), NCVault.s(1356), NCVault.s(1357), NCVault.s(1358), NCVault.s(1359), NCVault.s(1360), NCVault.s(1361), NCVault.s(1362), NCVault.s(1363), NCVault.s(1364), NCVault.s(1365), NCVault.s(1366), NCVault.s(1367), NCVault.s(1368), NCVault.s(1369), NCVault.s(1370), NCVault.s(1371), NCVault.s(1372), NCVault.s(1373), NCVault.s(1374), NCVault.s(1375), NCVault.s(1376), NCVault.s(1377), NCVault.s(1378), NCVault.s(1379), NCVault.s(1380), NCVault.s(1381), NCVault.s(1382), NCVault.s(1383), NCVault.s(1384), NCVault.s(1385), NCVault.s(1386), NCVault.s(1387), NCVault.s(1388), NCVault.s(1389), NCVault.s(1390), NCVault.s(1391), NCVault.s(1392), NCVault.s(1393), NCVault.s(1394), NCVault.s(1395), NCVault.s(1396)]
            } else if node == .chinaMobile {
                hosts = [NCVault.s(1245),
                         NCVault.s(1246),
                         NCVault.s(1247),
                         NCVault.s(1248),
                         NCVault.s(1250),
                         NCVault.s(1251),
                         NCVault.s(1252),
                         NCVault.s(1253),
                         NCVault.s(1254),
                         NCVault.s(1255),
                         NCVault.s(1256),
                         NCVault.s(1257),
                         NCVault.s(1258),
                         NCVault.s(1259),
                         NCVault.s(1292),
                         NCVault.s(1293),
                         NCVault.s(1294),
                         NCVault.s(1375),
                         NCVault.s(1377),
                         NCVault.s(1378)]
            } else if node == .chinaUnicom {
                hosts = [NCVault.s(1245),
                         NCVault.s(1246),
                         NCVault.s(1247),
                         NCVault.s(1248),
                         NCVault.s(1250),
                         NCVault.s(1251),
                         NCVault.s(1252),
                         NCVault.s(1260),
                         NCVault.s(1261),
                         NCVault.s(1262),
                         NCVault.s(1263),
                         NCVault.s(1264),
                         NCVault.s(1265),
                         NCVault.s(1266),
                         NCVault.s(1267),
                         NCVault.s(1268),
                         NCVault.s(1269),
                         NCVault.s(1270),
                         NCVault.s(1371),
                         NCVault.s(1376),
                         NCVault.s(1373),
                         NCVault.s(1374),
                         NCVault.s(1379),
                         NCVault.s(1380),
                         NCVault.s(1381),
                         NCVault.s(1382),
                         NCVault.s(1383)]
            } else if node == .chinaTelecom {
                hosts = [NCVault.s(1245),
                         NCVault.s(1246),
                         NCVault.s(1247),
                         NCVault.s(1248),
                         NCVault.s(1250),
                         NCVault.s(1251),
                         NCVault.s(1252),
                         NCVault.s(1271),
                         NCVault.s(1272),
                         NCVault.s(1273),
                         NCVault.s(1274),
                         NCVault.s(1275),
                         NCVault.s(1276),
                         NCVault.s(1277),
                         NCVault.s(1278),
                         NCVault.s(1279),
                         NCVault.s(1280),
                         NCVault.s(1281),
                         NCVault.s(1370),
                         NCVault.s(1372),
                         NCVault.s(1384),
                         NCVault.s(1385)]
            } else if node == .chinaBroadnet {
                hosts = [NCVault.s(1289), NCVault.s(1290),
                         NCVault.s(1291)]
            } else if node == .chinaEducation {
                hosts = [NCVault.s(1250), NCVault.s(1251),
                         NCVault.s(1252), NCVault.s(1284),
                         NCVault.s(1285), NCVault.s(1286),
                         NCVault.s(1287), NCVault.s(1282),
                         NCVault.s(1386),
                         NCVault.s(1387),
                         NCVault.s(1388),
                         NCVault.s(1389),
                         NCVault.s(1390),
                         NCVault.s(1391),
                         NCVault.s(1392),
                         NCVault.s(1393),
                         NCVault.s(1394),
                         NCVault.s(1395),
                         NCVault.s(1396)]
            } else if node.isChina {
                hosts = [NCVault.s(1245), NCVault.s(1246), NCVault.s(1247),
                         NCVault.s(1248), NCVault.s(1250)]
            } else {
                switch node {
                case .cloudflare:
                    hosts = [NCVault.s(1397), NCVault.s(1398),
                             NCVault.s(1399), NCVault.s(1400),
                             NCVault.s(1401), NCVault.s(1402),
                             NCVault.s(1403), NCVault.s(1404),
                             NCVault.s(1405),
                             NCVault.s(1406),
                             NCVault.s(1407),
                             NCVault.s(1408),
                             NCVault.s(1409),
                             NCVault.s(1410),
                             NCVault.s(1411),
                             NCVault.s(1412), NCVault.s(1413), NCVault.s(1414), NCVault.s(1415), NCVault.s(1416), NCVault.s(1417), NCVault.s(1418),
                             NCVault.s(1419),
                             NCVault.s(1420),
                             NCVault.s(1421),
                             NCVault.s(1422),
                             NCVault.s(1423),
                             NCVault.s(1424),
                             NCVault.s(1425),
                             NCVault.s(1426),
                             NCVault.s(1427),
                             NCVault.s(1428),
                             NCVault.s(1429),
                             NCVault.s(1430), NCVault.s(1431),
                             NCVault.s(1432),
                             NCVault.s(1433),
                             NCVault.s(1434),
                             NCVault.s(1430), NCVault.s(1431), NCVault.s(1432), NCVault.s(1433), NCVault.s(1434), NCVault.s(1435), NCVault.s(1436), NCVault.s(1437), NCVault.s(1438), NCVault.s(1439), NCVault.s(1440), NCVault.s(1441), NCVault.s(1442), NCVault.s(1443), NCVault.s(1444), NCVault.s(1445), NCVault.s(1446), NCVault.s(1447), NCVault.s(1448), NCVault.s(1449), NCVault.s(1450), NCVault.s(1451), NCVault.s(1452), NCVault.s(1453), NCVault.s(1454), NCVault.s(1455), NCVault.s(1456), NCVault.s(1457), NCVault.s(1458), NCVault.s(1459), NCVault.s(1460), NCVault.s(1461), NCVault.s(1462), NCVault.s(1463), NCVault.s(1464), NCVault.s(1465), NCVault.s(1466), NCVault.s(1467), NCVault.s(1468), NCVault.s(1469), NCVault.s(1470), NCVault.s(1471), NCVault.s(1472), NCVault.s(1473), NCVault.s(1474), NCVault.s(1475), NCVault.s(1476), NCVault.s(1405), NCVault.s(1410), NCVault.s(1429), NCVault.s(1428), NCVault.s(1477), NCVault.s(1478), NCVault.s(1402), NCVault.s(1409), NCVault.s(1426), NCVault.s(1427), NCVault.s(1479), NCVault.s(1480), NCVault.s(1481), NCVault.s(1401), NCVault.s(1408), NCVault.s(1425), NCVault.s(1482), NCVault.s(1483), NCVault.s(1484), NCVault.s(1485), NCVault.s(1400), NCVault.s(1407), NCVault.s(1420), NCVault.s(1421), NCVault.s(1486), NCVault.s(1487), NCVault.s(1399), NCVault.s(1419), NCVault.s(1398), NCVault.s(1406), NCVault.s(1411), NCVault.s(1488), NCVault.s(1412), NCVault.s(1245), NCVault.s(1246), NCVault.s(1247), NCVault.s(1248), NCVault.s(1249), NCVault.s(1250), NCVault.s(1251), NCVault.s(1252), NCVault.s(1253), NCVault.s(1254), NCVault.s(1255), NCVault.s(1256), NCVault.s(1257), NCVault.s(1258), NCVault.s(1259), NCVault.s(1260), NCVault.s(1261), NCVault.s(1262), NCVault.s(1263), NCVault.s(1264), NCVault.s(1265), NCVault.s(1266), NCVault.s(1267), NCVault.s(1268), NCVault.s(1269), NCVault.s(1270), NCVault.s(1271), NCVault.s(1272), NCVault.s(1273), NCVault.s(1274), NCVault.s(1275), NCVault.s(1276), NCVault.s(1277), NCVault.s(1278), NCVault.s(1279), NCVault.s(1280), NCVault.s(1281), NCVault.s(1282), NCVault.s(1283), NCVault.s(1284), NCVault.s(1285), NCVault.s(1286), NCVault.s(1287), NCVault.s(1288), NCVault.s(1289), NCVault.s(1290), NCVault.s(1291), NCVault.s(1292), NCVault.s(1293), NCVault.s(1294), NCVault.s(1295), NCVault.s(1296), NCVault.s(1297), NCVault.s(1298), NCVault.s(1299), NCVault.s(1300), NCVault.s(1301), NCVault.s(1302), NCVault.s(1303), NCVault.s(1304), NCVault.s(1305), NCVault.s(1306), NCVault.s(1307), NCVault.s(1308), NCVault.s(1309), NCVault.s(1310), NCVault.s(1311), NCVault.s(1312), NCVault.s(1313), NCVault.s(1314), NCVault.s(1315), NCVault.s(1316), NCVault.s(1317), NCVault.s(1318), NCVault.s(1319), NCVault.s(1320), NCVault.s(1321), NCVault.s(1322), NCVault.s(1323), NCVault.s(1324), NCVault.s(1325), NCVault.s(1326), NCVault.s(1327), NCVault.s(1328), NCVault.s(1329), NCVault.s(1330), NCVault.s(1331), NCVault.s(1332), NCVault.s(1333), NCVault.s(1334), NCVault.s(1335), NCVault.s(1336), NCVault.s(1337), NCVault.s(1338), NCVault.s(1339), NCVault.s(1340), NCVault.s(1341), NCVault.s(1342), NCVault.s(1343), NCVault.s(1344), NCVault.s(1345), NCVault.s(1346), NCVault.s(1347), NCVault.s(1348), NCVault.s(1349), NCVault.s(1350), NCVault.s(1351), NCVault.s(1352), NCVault.s(1353), NCVault.s(1354), NCVault.s(1355), NCVault.s(1356), NCVault.s(1357), NCVault.s(1358), NCVault.s(1359), NCVault.s(1360), NCVault.s(1361), NCVault.s(1362), NCVault.s(1363), NCVault.s(1364), NCVault.s(1365), NCVault.s(1366), NCVault.s(1367), NCVault.s(1368), NCVault.s(1369), NCVault.s(1370), NCVault.s(1371), NCVault.s(1372), NCVault.s(1373), NCVault.s(1374), NCVault.s(1375), NCVault.s(1376), NCVault.s(1489), NCVault.s(1490), NCVault.s(1491), NCVault.s(1492), NCVault.s(1493), NCVault.s(1494), NCVault.s(1495), NCVault.s(1496), NCVault.s(1497), NCVault.s(1498), NCVault.s(1499), NCVault.s(1500), NCVault.s(1501), NCVault.s(1502), NCVault.s(1503), NCVault.s(1504), NCVault.s(1505), NCVault.s(1506), NCVault.s(1507), NCVault.s(1508), NCVault.s(1509), NCVault.s(1510), NCVault.s(1511), NCVault.s(1512), NCVault.s(1513), NCVault.s(1514), NCVault.s(1515), NCVault.s(1516), NCVault.s(1517), NCVault.s(1518), NCVault.s(1519), NCVault.s(1520), NCVault.s(1521), NCVault.s(1522), NCVault.s(1523), NCVault.s(1524), NCVault.s(1525), NCVault.s(1526), NCVault.s(1527), NCVault.s(1528), NCVault.s(1529), NCVault.s(1530), NCVault.s(1531), NCVault.s(1532), NCVault.s(1533), NCVault.s(1534), NCVault.s(1535), NCVault.s(1536), NCVault.s(1537), NCVault.s(1538), NCVault.s(1539), NCVault.s(1540), NCVault.s(1541), NCVault.s(1542), NCVault.s(1543), NCVault.s(1544), NCVault.s(1545), NCVault.s(1546), NCVault.s(1547), NCVault.s(1548), NCVault.s(1549), NCVault.s(1550), NCVault.s(1551), NCVault.s(1552), NCVault.s(1553), NCVault.s(1554), NCVault.s(1555), NCVault.s(1556), NCVault.s(1557), NCVault.s(1558), NCVault.s(1559), NCVault.s(1560), NCVault.s(1561), NCVault.s(1562), NCVault.s(1563), NCVault.s(1564), NCVault.s(1565), NCVault.s(1566), NCVault.s(1567), NCVault.s(1568), NCVault.s(1569), NCVault.s(1570), NCVault.s(1571), NCVault.s(1572), NCVault.s(1573), NCVault.s(1574), NCVault.s(1575), NCVault.s(1576), NCVault.s(1577), NCVault.s(1578), NCVault.s(1579), NCVault.s(1580), NCVault.s(1581), NCVault.s(1582), NCVault.s(1583), NCVault.s(1584), NCVault.s(1585), NCVault.s(1586), NCVault.s(1587), NCVault.s(1588), NCVault.s(1589), NCVault.s(1590), NCVault.s(1591), NCVault.s(1592), NCVault.s(1593), NCVault.s(1594), NCVault.s(1595), NCVault.s(1596), NCVault.s(1597), NCVault.s(1598), NCVault.s(1599), NCVault.s(1600), NCVault.s(1601), NCVault.s(1602), NCVault.s(1603), NCVault.s(1604), NCVault.s(1605), NCVault.s(1606), NCVault.s(1607), NCVault.s(1608), NCVault.s(1609), NCVault.s(1610), NCVault.s(1611), NCVault.s(1612), NCVault.s(1613), NCVault.s(1614), NCVault.s(1615), NCVault.s(1616), NCVault.s(1617), NCVault.s(1618), NCVault.s(1619), NCVault.s(1620), NCVault.s(1621), NCVault.s(1622), NCVault.s(1623), NCVault.s(1624), NCVault.s(1625), NCVault.s(1626), NCVault.s(1377), NCVault.s(1378), NCVault.s(1379), NCVault.s(1380), NCVault.s(1381), NCVault.s(1382), NCVault.s(1383), NCVault.s(1384), NCVault.s(1385), NCVault.s(1386), NCVault.s(1387), NCVault.s(1388), NCVault.s(1389), NCVault.s(1390), NCVault.s(1391), NCVault.s(1392), NCVault.s(1393), NCVault.s(1394), NCVault.s(1395), NCVault.s(1396)] + Self.globalAutoCountryHosts0 + Self.globalAutoCountryHosts1 + Self.globalAutoCountryHosts2 + Self.globalAutoCountryHosts3
                case .globalCloudflare: hosts = [NCVault.s(1397)]
                case .globalTokyo: hosts = [NCVault.s(1627), NCVault.s(1628), NCVault.s(1629), NCVault.s(1630), NCVault.s(1631), NCVault.s(1632), NCVault.s(1398),
                                              NCVault.s(1406),
                                              NCVault.s(1411),
                                              NCVault.s(1488),
                                              NCVault.s(1412),
                                              NCVault.s(1514),
                                              NCVault.s(1515),
                                              NCVault.s(1516),
                                              NCVault.s(1517),
                                              NCVault.s(1518),
                                              NCVault.s(1519),
                                              NCVault.s(1520),
                                              NCVault.s(1521),
                                              NCVault.s(1522),
                                              NCVault.s(1523),
                                              NCVault.s(1524),
                                              NCVault.s(1525),
                                              NCVault.s(1526),
                                              NCVault.s(1527),
                                              NCVault.s(1528),
                                              NCVault.s(1529),
                                              NCVault.s(1530),
                                              NCVault.s(1531),
                                              NCVault.s(1532),
                                              NCVault.s(1621), NCVault.s(1633), NCVault.s(1634), NCVault.s(1635), NCVault.s(1636), NCVault.s(1637), NCVault.s(1638), NCVault.s(1639), NCVault.s(1640), NCVault.s(1641), NCVault.s(1642), "openvz4.terence.cf.", NCVault.s(1643), NCVault.s(1644), NCVault.s(1645), NCVault.s(1646), NCVault.s(1647), NCVault.s(1648), NCVault.s(1649), NCVault.s(1650), NCVault.s(1651), NCVault.s(1652), NCVault.s(1653), NCVault.s(1654), NCVault.s(1655), NCVault.s(1656), NCVault.s(1657), NCVault.s(1658), NCVault.s(1659)]
                case .globalSeoul: hosts = [NCVault.s(1660), NCVault.s(1661), NCVault.s(1399),
                                              NCVault.s(1419),
                                              NCVault.s(1622)]
                case .globalSingapore: hosts = [NCVault.s(1662), NCVault.s(1663), NCVault.s(1664), NCVault.s(1665), NCVault.s(1400),
                                              NCVault.s(1407),
                                              NCVault.s(1420),
                                              NCVault.s(1421),
                                              NCVault.s(1486),
                                              NCVault.s(1487),
                                              NCVault.s(1533),
                                              NCVault.s(1534),
                                              NCVault.s(1535),
                                              NCVault.s(1536),
                                              NCVault.s(1537),
                                              NCVault.s(1538),
                                              NCVault.s(1539),
                                              NCVault.s(1540),
                                              NCVault.s(1541),
                                              NCVault.s(1542),
                                              NCVault.s(1543),
                                              NCVault.s(1544),
                                              NCVault.s(1545),
                                              NCVault.s(1546),
                                              NCVault.s(1547),
                                              NCVault.s(1548),
                                              NCVault.s(1549),
                                              NCVault.s(1550),
                                              NCVault.s(1551),
                                              NCVault.s(1552),
                                              NCVault.s(1553),
                                              NCVault.s(1554),
                                              NCVault.s(1555),
                                              NCVault.s(1556),
                                              NCVault.s(1557),
                                              NCVault.s(1558),
                                              NCVault.s(1559),
                                              NCVault.s(1560),
                                              NCVault.s(1623), NCVault.s(1666), NCVault.s(1667), NCVault.s(1668), NCVault.s(1669), NCVault.s(1670), NCVault.s(1671), NCVault.s(1672), NCVault.s(1673), NCVault.s(1674), NCVault.s(1675), NCVault.s(1676), NCVault.s(1677), NCVault.s(1678), NCVault.s(1679), NCVault.s(1680), NCVault.s(1681), NCVault.s(1682), NCVault.s(1683), NCVault.s(1684), NCVault.s(1685), NCVault.s(1686), NCVault.s(1687)]
                case .globalSydney: hosts = [NCVault.s(1688), NCVault.s(1689), NCVault.s(1690), NCVault.s(1691), NCVault.s(1692), NCVault.s(1693), NCVault.s(1694), NCVault.s(1695), NCVault.s(1696), NCVault.s(1697), NCVault.s(1698), NCVault.s(1699), NCVault.s(1700), NCVault.s(1701), NCVault.s(1702), NCVault.s(1703), NCVault.s(1704), NCVault.s(1705), NCVault.s(1706), NCVault.s(1707), NCVault.s(1708), NCVault.s(1709), NCVault.s(1710), NCVault.s(1711), NCVault.s(1712), NCVault.s(1401),
                                              NCVault.s(1408),
                                              NCVault.s(1425),
                                              NCVault.s(1482),
                                              NCVault.s(1483),
                                              NCVault.s(1484),
                                              NCVault.s(1485), NCVault.s(1713), NCVault.s(1714), NCVault.s(1715), NCVault.s(1716), NCVault.s(1717), NCVault.s(1718), NCVault.s(1719), NCVault.s(1720), NCVault.s(1721), NCVault.s(1722), NCVault.s(1723), NCVault.s(1724), NCVault.s(1725), NCVault.s(1726), NCVault.s(1727), NCVault.s(1728), NCVault.s(1729), NCVault.s(1730), NCVault.s(1731), NCVault.s(1732), NCVault.s(1733), NCVault.s(1734), NCVault.s(1735), NCVault.s(1736), NCVault.s(1737)]
                case .globalLosAngeles: hosts = [NCVault.s(1402),
                                              NCVault.s(1409),
                                              NCVault.s(1426),
                                              NCVault.s(1427),
                                              NCVault.s(1479),
                                              NCVault.s(1480),
                                              NCVault.s(1481), NCVault.s(1738), NCVault.s(1739), NCVault.s(1740), NCVault.s(1741), NCVault.s(1742), NCVault.s(1743), NCVault.s(1744), NCVault.s(1745), NCVault.s(1746), NCVault.s(1747), NCVault.s(1748), NCVault.s(1749), NCVault.s(1750), NCVault.s(1751), NCVault.s(1752), NCVault.s(1753), NCVault.s(1754), NCVault.s(1755), NCVault.s(1756), NCVault.s(1757), NCVault.s(1758), NCVault.s(1759), NCVault.s(1760), NCVault.s(1761), NCVault.s(1762), NCVault.s(1763), NCVault.s(1764), NCVault.s(1765), NCVault.s(1766), NCVault.s(1767), NCVault.s(1768), NCVault.s(1769), NCVault.s(1770), NCVault.s(1771), NCVault.s(1772), NCVault.s(1773), NCVault.s(1774), NCVault.s(1775), NCVault.s(1776), NCVault.s(1777), NCVault.s(1778)]
                case .globalHongKong: hosts = [NCVault.s(1403),
                                              NCVault.s(1489),
                                              NCVault.s(1490),
                                              NCVault.s(1491),
                                              NCVault.s(1492),
                                              NCVault.s(1493),
                                              NCVault.s(1494),
                                              NCVault.s(1495),
                                              NCVault.s(1496),
                                              NCVault.s(1497),
                                              NCVault.s(1498),
                                              NCVault.s(1499),
                                              NCVault.s(1500),
                                              NCVault.s(1501),
                                              NCVault.s(1502),
                                              NCVault.s(1503),
                                              NCVault.s(1504),
                                              NCVault.s(1505),
                                              NCVault.s(1506),
                                              NCVault.s(1507),
                                              NCVault.s(1508),
                                              NCVault.s(1509),
                                              NCVault.s(1510),
                                              NCVault.s(1511),
                                              NCVault.s(1512),
                                              NCVault.s(1513),
                                              NCVault.s(1617), NCVault.s(1779), NCVault.s(1780), NCVault.s(1781), NCVault.s(1782), NCVault.s(1783), NCVault.s(1784), NCVault.s(1785), NCVault.s(1786), NCVault.s(1787), NCVault.s(1788), NCVault.s(1789), NCVault.s(1790), NCVault.s(1791), NCVault.s(1792), NCVault.s(1793), NCVault.s(1794), NCVault.s(1795), NCVault.s(1796), NCVault.s(1797)]
                case .globalMacau: hosts = [NCVault.s(1624),
                                              NCVault.s(1625), NCVault.s(1798), NCVault.s(1799), NCVault.s(1800)]
                case .globalTaiwan: hosts = [NCVault.s(1404),
                                              NCVault.s(1422),
                                              NCVault.s(1423),
                                              NCVault.s(1424),
                                              NCVault.s(1561),
                                              NCVault.s(1562),
                                              NCVault.s(1563),
                                              NCVault.s(1564),
                                              NCVault.s(1565),
                                              NCVault.s(1566),
                                              NCVault.s(1567),
                                              NCVault.s(1568),
                                              NCVault.s(1569),
                                              NCVault.s(1570),
                                              NCVault.s(1571),
                                              NCVault.s(1572),
                                              NCVault.s(1573),
                                              NCVault.s(1574),
                                              NCVault.s(1575),
                                              NCVault.s(1576),
                                              NCVault.s(1577),
                                              NCVault.s(1578),
                                              NCVault.s(1579),
                                              NCVault.s(1580),
                                              NCVault.s(1581),
                                              NCVault.s(1582),
                                              NCVault.s(1583),
                                              NCVault.s(1584),
                                              NCVault.s(1585),
                                              NCVault.s(1586),
                                              NCVault.s(1587),
                                              NCVault.s(1588),
                                              NCVault.s(1589),
                                              NCVault.s(1590),
                                              NCVault.s(1591),
                                              NCVault.s(1592),
                                              NCVault.s(1593),
                                              NCVault.s(1594),
                                              NCVault.s(1595),
                                              NCVault.s(1596),
                                              NCVault.s(1597),
                                              NCVault.s(1598),
                                              NCVault.s(1599),
                                              NCVault.s(1600),
                                              NCVault.s(1601),
                                              NCVault.s(1602),
                                              NCVault.s(1603),
                                              NCVault.s(1604),
                                              NCVault.s(1605),
                                              NCVault.s(1606),
                                              NCVault.s(1607),
                                              NCVault.s(1608),
                                              NCVault.s(1609),
                                              NCVault.s(1610),
                                              NCVault.s(1611),
                                              NCVault.s(1612),
                                              NCVault.s(1613),
                                              NCVault.s(1614),
                                              NCVault.s(1615),
                                              NCVault.s(1616),
                                              NCVault.s(1618),
                                              NCVault.s(1619),
                                              NCVault.s(1620), "spttp1_tc.taiwanmobile.com", NCVault.s(1801), NCVault.s(1802), NCVault.s(1803), NCVault.s(1804), NCVault.s(1805), NCVault.s(1806), NCVault.s(1807), NCVault.s(1808), NCVault.s(1809), NCVault.s(1810), NCVault.s(1811), NCVault.s(1812), NCVault.s(1813), NCVault.s(1814), NCVault.s(1815), NCVault.s(1816), NCVault.s(1817), NCVault.s(1818), NCVault.s(1819), NCVault.s(1820), NCVault.s(1821), NCVault.s(1822), NCVault.s(1823), NCVault.s(1824), NCVault.s(1825), NCVault.s(1826), NCVault.s(1827), NCVault.s(1828), NCVault.s(1829), NCVault.s(1830), NCVault.s(1831), NCVault.s(1832), NCVault.s(1833), NCVault.s(1834), NCVault.s(1835), NCVault.s(1836), NCVault.s(1837), NCVault.s(1838), NCVault.s(1839), NCVault.s(1840), NCVault.s(1841), NCVault.s(1842), NCVault.s(1843), NCVault.s(1844), NCVault.s(1845), NCVault.s(1846), NCVault.s(1847), NCVault.s(1848), NCVault.s(1849), NCVault.s(1850), NCVault.s(1851), NCVault.s(1852), NCVault.s(1853), NCVault.s(1854), NCVault.s(1855), NCVault.s(1856), NCVault.s(1857), NCVault.s(1858), NCVault.s(1859), NCVault.s(1860), NCVault.s(1861), NCVault.s(1862), NCVault.s(1863), NCVault.s(1864), NCVault.s(1865), NCVault.s(1866), NCVault.s(1867), NCVault.s(1868), NCVault.s(1869), NCVault.s(1870), NCVault.s(1871), NCVault.s(1872), NCVault.s(1873)]
                case .globalCanada: hosts = [NCVault.s(1405),
                                              NCVault.s(1410),
                                              NCVault.s(1429),
                                              NCVault.s(1428),
                                              NCVault.s(1477),
                                              NCVault.s(1478), NCVault.s(1874), NCVault.s(1875), NCVault.s(1876), NCVault.s(1877), NCVault.s(1878), NCVault.s(1879), NCVault.s(1880), NCVault.s(1881), NCVault.s(1882), NCVault.s(1883), NCVault.s(1884), NCVault.s(1885), NCVault.s(1886), NCVault.s(1887), NCVault.s(1888), NCVault.s(1889), NCVault.s(1890), NCVault.s(1891), NCVault.s(1892), NCVault.s(1893), NCVault.s(1894), NCVault.s(1895), NCVault.s(1896), NCVault.s(1897), NCVault.s(1898), NCVault.s(1899), NCVault.s(1900), NCVault.s(1901), NCVault.s(1902), NCVault.s(1903), NCVault.s(1904), NCVault.s(1905), NCVault.s(1906), NCVault.s(1907), NCVault.s(1908), NCVault.s(1909), NCVault.s(1910), NCVault.s(1911), NCVault.s(1912), NCVault.s(1913), NCVault.s(1914), NCVault.s(1915), NCVault.s(1916), NCVault.s(1917), NCVault.s(1918), NCVault.s(1919), NCVault.s(1920), NCVault.s(1921), NCVault.s(1922), NCVault.s(1923), NCVault.s(1924), NCVault.s(1925), NCVault.s(1926), NCVault.s(1927), NCVault.s(1928), NCVault.s(1929), NCVault.s(1930), NCVault.s(1931), NCVault.s(1932), NCVault.s(1933), NCVault.s(1934), NCVault.s(1935), NCVault.s(1936), NCVault.s(1937), NCVault.s(1938), NCVault.s(1939), NCVault.s(1940), NCVault.s(1941), NCVault.s(1942), NCVault.s(1943), NCVault.s(1944), NCVault.s(1945), NCVault.s(1946), NCVault.s(1947), NCVault.s(1948), NCVault.s(1949), NCVault.s(1950), NCVault.s(1951), NCVault.s(1952), NCVault.s(1953), NCVault.s(1954), NCVault.s(1955), NCVault.s(1956), NCVault.s(1957), NCVault.s(1958), NCVault.s(1959), NCVault.s(1960), NCVault.s(1961), NCVault.s(1962), NCVault.s(1963), NCVault.s(1964), NCVault.s(1965), NCVault.s(1966), NCVault.s(1967), NCVault.s(1968), NCVault.s(1969), NCVault.s(1970), NCVault.s(1971), NCVault.s(1972), NCVault.s(1973), NCVault.s(1974), NCVault.s(1975), NCVault.s(1976), NCVault.s(1977), NCVault.s(1978), NCVault.s(1979), NCVault.s(1980), NCVault.s(1981), NCVault.s(1982), NCVault.s(1983), NCVault.s(1984), NCVault.s(1985), NCVault.s(1986), NCVault.s(1987), NCVault.s(1988), NCVault.s(1989), NCVault.s(1990), NCVault.s(1991), NCVault.s(1992), NCVault.s(1993), NCVault.s(1994), NCVault.s(1995), NCVault.s(1996), NCVault.s(1997), NCVault.s(1998), NCVault.s(1999), NCVault.s(2000), NCVault.s(2001), NCVault.s(2002), NCVault.s(2003), NCVault.s(2004), NCVault.s(2005), NCVault.s(2006), NCVault.s(2007), NCVault.s(2008), NCVault.s(2009), NCVault.s(2010), NCVault.s(2011), NCVault.s(2012), NCVault.s(2013), NCVault.s(2014), NCVault.s(2015), NCVault.s(2016), NCVault.s(2017), NCVault.s(2018), NCVault.s(2019), NCVault.s(2020), NCVault.s(2021), NCVault.s(2022), NCVault.s(2023), NCVault.s(2024), NCVault.s(2025), NCVault.s(2026), NCVault.s(2027), NCVault.s(2028), NCVault.s(2029), NCVault.s(2030), NCVault.s(2031), NCVault.s(2032), NCVault.s(2033), NCVault.s(2034), NCVault.s(2035), NCVault.s(2036), NCVault.s(2037), NCVault.s(2038), NCVault.s(2039), NCVault.s(2040), NCVault.s(2041), NCVault.s(2042), NCVault.s(2043), NCVault.s(2044), NCVault.s(2045), NCVault.s(2046), NCVault.s(2047), NCVault.s(2048), NCVault.s(2049), NCVault.s(2050), NCVault.s(2051), NCVault.s(2052), NCVault.s(2053), NCVault.s(2054), NCVault.s(2055), NCVault.s(2056), NCVault.s(2057), NCVault.s(2058), NCVault.s(2059), NCVault.s(2060), NCVault.s(2061), NCVault.s(2062), NCVault.s(2063), NCVault.s(2064), NCVault.s(2065), NCVault.s(2066), NCVault.s(2067), NCVault.s(2068), NCVault.s(2069), NCVault.s(2070), NCVault.s(2071), NCVault.s(2072), NCVault.s(2073), NCVault.s(2074), NCVault.s(2075), NCVault.s(2076), NCVault.s(2077), NCVault.s(2078), NCVault.s(2079), NCVault.s(2080), NCVault.s(2081), NCVault.s(2082), NCVault.s(2083), NCVault.s(2084), NCVault.s(2085), NCVault.s(2086), NCVault.s(2087), NCVault.s(2088), NCVault.s(2089), NCVault.s(2090), NCVault.s(2091), NCVault.s(2092), NCVault.s(2093), NCVault.s(2094), NCVault.s(2095), NCVault.s(2096), NCVault.s(2097), NCVault.s(2098), NCVault.s(2099), NCVault.s(2100), NCVault.s(2101), NCVault.s(2102), NCVault.s(2103), NCVault.s(2104), NCVault.s(2105), NCVault.s(2106), NCVault.s(2107), NCVault.s(2108), NCVault.s(2109), NCVault.s(2110), NCVault.s(2111), NCVault.s(2112), NCVault.s(2113), NCVault.s(2114), NCVault.s(2115), NCVault.s(2116), NCVault.s(2117), NCVault.s(2118), NCVault.s(2119), NCVault.s(2120), NCVault.s(2121), NCVault.s(2122), NCVault.s(2123), NCVault.s(2124), NCVault.s(2125), NCVault.s(2126), NCVault.s(2127), NCVault.s(2128), NCVault.s(2129), NCVault.s(2130), NCVault.s(2131), NCVault.s(2132), NCVault.s(2133), NCVault.s(2134), NCVault.s(2135), NCVault.s(2136), NCVault.s(2137), NCVault.s(2138), NCVault.s(2139), NCVault.s(2140), NCVault.s(2141), NCVault.s(2142), NCVault.s(2143), NCVault.s(2144), NCVault.s(2145), NCVault.s(2146), NCVault.s(2147), NCVault.s(2148), NCVault.s(2149), NCVault.s(2150), NCVault.s(2151), NCVault.s(2152), NCVault.s(2153), NCVault.s(2154), NCVault.s(2155), NCVault.s(2156), NCVault.s(2157), NCVault.s(2158), NCVault.s(2159), NCVault.s(2160), NCVault.s(2161), NCVault.s(2162), NCVault.s(2163), NCVault.s(2164), NCVault.s(2165), NCVault.s(2166), NCVault.s(2167), NCVault.s(2168), NCVault.s(2169), NCVault.s(2170), NCVault.s(2171), NCVault.s(2172), NCVault.s(2173), NCVault.s(2174), NCVault.s(2175), NCVault.s(2176), NCVault.s(2177), NCVault.s(2178), NCVault.s(2179), NCVault.s(2180), NCVault.s(2181), NCVault.s(2182), NCVault.s(2183), NCVault.s(2184), NCVault.s(2185), NCVault.s(2186), NCVault.s(2187), NCVault.s(2188), NCVault.s(2189), NCVault.s(2190), NCVault.s(2191), NCVault.s(2192), NCVault.s(2193), NCVault.s(2194), NCVault.s(2195), NCVault.s(2196), NCVault.s(2197), NCVault.s(2198), NCVault.s(2199), NCVault.s(2200), NCVault.s(2201), NCVault.s(2202), NCVault.s(2203), NCVault.s(2204)]
                case .globalGermany: hosts = [NCVault.s(1472),
                                              NCVault.s(1473),
                                              NCVault.s(1474),
                                              NCVault.s(1475),
                                              NCVault.s(1476), NCVault.s(2205), NCVault.s(2206), NCVault.s(2207), NCVault.s(2208), NCVault.s(2209), NCVault.s(2210), NCVault.s(2211), NCVault.s(2212), NCVault.s(2213), NCVault.s(2214), NCVault.s(2215), NCVault.s(2216), NCVault.s(2217), NCVault.s(2218), NCVault.s(2219), NCVault.s(2220), NCVault.s(2221), NCVault.s(2222), NCVault.s(2223), NCVault.s(2224), NCVault.s(2225), NCVault.s(2226), NCVault.s(2227), NCVault.s(2228), NCVault.s(2229), NCVault.s(2230), NCVault.s(2231), NCVault.s(2232), NCVault.s(2233), NCVault.s(2234), NCVault.s(2235), NCVault.s(2236), NCVault.s(2237), NCVault.s(2238), NCVault.s(2239), NCVault.s(2240), NCVault.s(2241), NCVault.s(2242), NCVault.s(2243), NCVault.s(2244), NCVault.s(2245), NCVault.s(2246), NCVault.s(2247), NCVault.s(2248), NCVault.s(2249), NCVault.s(2250), NCVault.s(2251), NCVault.s(2252), NCVault.s(2253), NCVault.s(2254), NCVault.s(2255), NCVault.s(2256), NCVault.s(2257), NCVault.s(2258), NCVault.s(2259), NCVault.s(2260), NCVault.s(2261), NCVault.s(2262), NCVault.s(2263), NCVault.s(2264), NCVault.s(2265), NCVault.s(2266), NCVault.s(2267), NCVault.s(2268), NCVault.s(2269), NCVault.s(2270), NCVault.s(2271), NCVault.s(2272), NCVault.s(2273), NCVault.s(2274), NCVault.s(2275), NCVault.s(2276), NCVault.s(2277), NCVault.s(2278), NCVault.s(2279), NCVault.s(2280), NCVault.s(2281), NCVault.s(2282), NCVault.s(2283), NCVault.s(2284), NCVault.s(2285), NCVault.s(2286), NCVault.s(2287), NCVault.s(2288), NCVault.s(2289), NCVault.s(2290), NCVault.s(2291), NCVault.s(2292), NCVault.s(2293), NCVault.s(2294), NCVault.s(2295), NCVault.s(2296), NCVault.s(2297), NCVault.s(2298), NCVault.s(2299), NCVault.s(2300), NCVault.s(2301), NCVault.s(2302), NCVault.s(2303), NCVault.s(2304), NCVault.s(2305), NCVault.s(2306), NCVault.s(2307), NCVault.s(2308), NCVault.s(2309), NCVault.s(2310), NCVault.s(2311), NCVault.s(2312), NCVault.s(2313), NCVault.s(2314), NCVault.s(2315), NCVault.s(2316), NCVault.s(2317), NCVault.s(2318), NCVault.s(2319), NCVault.s(2320), NCVault.s(2321), NCVault.s(2322), NCVault.s(2323), NCVault.s(2324), NCVault.s(2325), NCVault.s(2326), NCVault.s(2327), NCVault.s(2328), NCVault.s(2329), NCVault.s(2330), NCVault.s(2331), NCVault.s(2332), NCVault.s(2333), NCVault.s(2334), NCVault.s(2335), NCVault.s(2336), NCVault.s(2337), NCVault.s(2338), NCVault.s(2339), NCVault.s(2340), NCVault.s(2341), NCVault.s(2342), NCVault.s(2343), NCVault.s(2344), NCVault.s(2345), NCVault.s(2346), NCVault.s(2347), NCVault.s(2348), NCVault.s(2349), NCVault.s(2350), NCVault.s(2351), NCVault.s(2352), NCVault.s(2353), NCVault.s(2354), NCVault.s(2355), NCVault.s(2356), NCVault.s(2357), NCVault.s(2358), NCVault.s(2359), NCVault.s(2360), NCVault.s(2361), NCVault.s(2362), NCVault.s(2363), NCVault.s(2364), NCVault.s(2365), NCVault.s(2366), NCVault.s(2367), NCVault.s(2368), NCVault.s(2369), NCVault.s(2370), NCVault.s(2371), NCVault.s(2372), NCVault.s(2373), NCVault.s(2374), NCVault.s(2375), NCVault.s(2376), NCVault.s(2377), NCVault.s(2378), NCVault.s(2379), NCVault.s(2380), NCVault.s(2381), NCVault.s(2382), NCVault.s(2383), NCVault.s(2384), NCVault.s(2385), NCVault.s(2386), NCVault.s(2387), NCVault.s(2388), NCVault.s(2389), NCVault.s(2390), NCVault.s(2391), NCVault.s(2392), NCVault.s(2393), NCVault.s(2394), NCVault.s(2395), NCVault.s(2396), NCVault.s(2397), NCVault.s(2398)]
                case .globalNetherlands: hosts = [NCVault.s(1467), NCVault.s(1468),
                                              NCVault.s(1469),
                                              NCVault.s(1470),
                                              NCVault.s(1471), NCVault.s(2399), NCVault.s(2400), NCVault.s(2401), NCVault.s(2402), NCVault.s(2403), NCVault.s(2404), NCVault.s(2405), NCVault.s(2406), NCVault.s(2407), NCVault.s(2408), NCVault.s(2409), NCVault.s(2410), NCVault.s(2411), NCVault.s(2412), NCVault.s(2413), NCVault.s(2414), NCVault.s(2415), NCVault.s(2416), NCVault.s(2417), NCVault.s(2418), NCVault.s(2419), NCVault.s(2420), NCVault.s(2421), NCVault.s(2422), NCVault.s(2423), NCVault.s(2424), NCVault.s(2425), NCVault.s(2426), NCVault.s(2427), NCVault.s(2428), NCVault.s(2429), NCVault.s(2430), NCVault.s(2431), NCVault.s(2432), NCVault.s(2433), NCVault.s(2434), NCVault.s(2435), NCVault.s(2436), NCVault.s(2437), NCVault.s(2438), NCVault.s(2439), NCVault.s(2440), NCVault.s(2441), NCVault.s(2442), NCVault.s(2443), NCVault.s(2444), NCVault.s(2445), NCVault.s(2446), NCVault.s(2447), NCVault.s(2448), NCVault.s(2449), NCVault.s(2450), NCVault.s(2451), NCVault.s(2452), NCVault.s(2453), NCVault.s(2454), NCVault.s(2455), NCVault.s(2456), NCVault.s(2457), NCVault.s(2458), NCVault.s(2459), NCVault.s(2460), NCVault.s(2461), NCVault.s(2462), NCVault.s(2463), NCVault.s(2464), NCVault.s(2465), NCVault.s(2466), NCVault.s(2467), NCVault.s(2468), NCVault.s(2469), NCVault.s(2470), NCVault.s(2471), NCVault.s(2472), NCVault.s(2473), NCVault.s(2474), NCVault.s(2475), NCVault.s(2476), NCVault.s(2477), NCVault.s(2478), NCVault.s(2479), NCVault.s(2480), NCVault.s(2481), NCVault.s(2482), NCVault.s(2483), NCVault.s(2484), NCVault.s(2485), NCVault.s(2486), NCVault.s(2487), NCVault.s(2488), NCVault.s(2489), NCVault.s(2490), NCVault.s(2491), NCVault.s(2492), NCVault.s(2493), NCVault.s(2494), NCVault.s(2495), NCVault.s(2496), NCVault.s(2497), NCVault.s(2498), NCVault.s(2499), NCVault.s(2500), NCVault.s(2501), NCVault.s(2502), NCVault.s(2503), NCVault.s(2504), NCVault.s(2505), NCVault.s(2506), NCVault.s(2507), NCVault.s(2508), NCVault.s(2509), NCVault.s(2510), NCVault.s(2511)]
                case .globalSweden: hosts = [NCVault.s(1463),
                                              NCVault.s(1464),
                                              NCVault.s(1465),
                                              NCVault.s(1466), NCVault.s(2512), NCVault.s(2513), NCVault.s(2514), NCVault.s(2515), NCVault.s(2516), NCVault.s(2517), NCVault.s(2518), NCVault.s(2519), NCVault.s(2520), NCVault.s(2521), NCVault.s(2522), NCVault.s(2523), NCVault.s(2524), NCVault.s(2525), NCVault.s(2526), NCVault.s(2527), NCVault.s(2528), NCVault.s(2529), NCVault.s(2530), NCVault.s(2531), NCVault.s(2532), NCVault.s(2533), NCVault.s(2534), NCVault.s(2535), NCVault.s(2536), NCVault.s(2537), NCVault.s(2538), NCVault.s(2539), NCVault.s(2540), NCVault.s(2541), NCVault.s(2542), NCVault.s(2543), NCVault.s(2544), NCVault.s(2545), NCVault.s(2546)]
                case .globalIndia: hosts = [NCVault.s(1458), NCVault.s(1459),
                                              NCVault.s(1460),
                                              NCVault.s(1461),
                                              NCVault.s(1462), NCVault.s(2547), NCVault.s(2548), NCVault.s(2549), NCVault.s(2550), NCVault.s(2551), NCVault.s(2552), NCVault.s(2553), NCVault.s(2554), NCVault.s(2555), NCVault.s(2556), NCVault.s(2557), NCVault.s(2558), NCVault.s(2559), NCVault.s(2560), NCVault.s(2561), NCVault.s(2562), NCVault.s(2563), NCVault.s(2564), NCVault.s(2565), NCVault.s(2566), NCVault.s(2567), NCVault.s(2568), NCVault.s(2569), NCVault.s(2570), NCVault.s(2571), NCVault.s(2572), NCVault.s(2573), NCVault.s(2574), NCVault.s(2575), NCVault.s(2576), NCVault.s(2577), NCVault.s(2578), NCVault.s(2579), NCVault.s(2580), NCVault.s(2581), NCVault.s(2582), NCVault.s(2583), NCVault.s(2584), NCVault.s(2585), NCVault.s(2586), NCVault.s(2587), NCVault.s(2588), NCVault.s(2589), NCVault.s(2590), NCVault.s(2591), NCVault.s(2592), NCVault.s(2593), NCVault.s(2594), NCVault.s(2595), NCVault.s(2596), NCVault.s(2597), NCVault.s(2598), NCVault.s(2599), NCVault.s(2600), NCVault.s(2601), NCVault.s(2602), NCVault.s(2603), NCVault.s(2604), NCVault.s(2605), NCVault.s(2606), NCVault.s(2607), NCVault.s(2608), NCVault.s(2609), NCVault.s(2610), NCVault.s(2611), NCVault.s(2612), NCVault.s(2613), NCVault.s(2614), NCVault.s(2615), NCVault.s(2616), NCVault.s(2617), NCVault.s(2618), NCVault.s(2619), NCVault.s(2620), NCVault.s(2621), NCVault.s(2622), NCVault.s(2623), NCVault.s(2624), NCVault.s(2625), NCVault.s(2626), NCVault.s(2627), NCVault.s(2628), NCVault.s(2629), NCVault.s(2630), NCVault.s(2631), NCVault.s(2632), NCVault.s(2633), NCVault.s(2634), NCVault.s(2635), NCVault.s(2636), NCVault.s(2637), NCVault.s(2638), NCVault.s(2639), NCVault.s(2640), NCVault.s(2641), NCVault.s(2642), NCVault.s(2643), NCVault.s(2644), NCVault.s(2645), NCVault.s(2646), NCVault.s(2647), NCVault.s(2648), NCVault.s(2649), NCVault.s(2650), NCVault.s(2651), NCVault.s(2652), NCVault.s(2653), NCVault.s(2654), NCVault.s(2655), NCVault.s(2656), NCVault.s(2657), NCVault.s(2658), NCVault.s(2659), NCVault.s(2660), NCVault.s(2661), NCVault.s(2662), NCVault.s(2663), NCVault.s(2664), NCVault.s(2665), NCVault.s(2666), NCVault.s(2667), NCVault.s(2668), NCVault.s(2669), NCVault.s(2670), NCVault.s(2671), NCVault.s(2672), NCVault.s(2673), NCVault.s(2674), NCVault.s(2675), NCVault.s(2676), NCVault.s(2677), NCVault.s(2678), NCVault.s(2679), NCVault.s(2680), NCVault.s(2681), NCVault.s(2682), NCVault.s(2683), NCVault.s(2684), NCVault.s(2685), NCVault.s(2686), NCVault.s(2687), NCVault.s(2688), NCVault.s(2689), NCVault.s(2690), NCVault.s(2691), NCVault.s(2692), NCVault.s(2693), NCVault.s(2694), NCVault.s(2695), NCVault.s(2696), NCVault.s(2697), NCVault.s(2698), NCVault.s(2699), NCVault.s(2700), NCVault.s(2701), NCVault.s(2702), NCVault.s(2703), NCVault.s(2704), NCVault.s(2705), NCVault.s(2706), NCVault.s(2707), NCVault.s(2708), NCVault.s(2709), NCVault.s(2710), NCVault.s(2711), NCVault.s(2712), NCVault.s(2713), NCVault.s(2714), NCVault.s(2715), NCVault.s(2716), NCVault.s(2717), NCVault.s(2718), NCVault.s(2719), NCVault.s(2720), NCVault.s(2721), NCVault.s(2722), NCVault.s(2723), NCVault.s(2724), NCVault.s(2725), NCVault.s(2726), NCVault.s(2727), NCVault.s(2728), NCVault.s(2729), NCVault.s(2730), NCVault.s(2731), NCVault.s(2732), NCVault.s(2733), NCVault.s(2734), NCVault.s(2735), NCVault.s(2736), NCVault.s(2737), NCVault.s(2738), NCVault.s(2739), NCVault.s(2740), NCVault.s(2741), NCVault.s(2742), NCVault.s(2743), NCVault.s(2744), NCVault.s(2745), NCVault.s(2746), NCVault.s(2747), NCVault.s(2748), NCVault.s(2749), NCVault.s(2750), NCVault.s(2751), NCVault.s(2752), NCVault.s(2753), NCVault.s(2754), NCVault.s(2755), NCVault.s(2756), NCVault.s(2757), NCVault.s(2758), NCVault.s(2759), NCVault.s(2760), NCVault.s(2761), NCVault.s(2762), NCVault.s(2763), NCVault.s(2764), NCVault.s(2765), NCVault.s(2766), NCVault.s(2767), NCVault.s(2768), NCVault.s(2769), NCVault.s(2770), NCVault.s(2771), NCVault.s(2772), NCVault.s(2773), NCVault.s(2774), NCVault.s(2775), NCVault.s(2776), NCVault.s(2777), NCVault.s(2778), NCVault.s(2779), NCVault.s(2780), NCVault.s(2781), NCVault.s(2782), NCVault.s(2783), NCVault.s(2784), NCVault.s(2785), NCVault.s(2786), NCVault.s(2787), NCVault.s(2788), NCVault.s(2789), NCVault.s(2790), NCVault.s(2791), NCVault.s(2792), NCVault.s(2793), NCVault.s(2794), NCVault.s(2795), NCVault.s(2796), NCVault.s(2797), NCVault.s(2798), NCVault.s(2799), NCVault.s(2800), NCVault.s(2801), NCVault.s(2802), NCVault.s(2803), NCVault.s(2804), NCVault.s(2805), NCVault.s(2806), NCVault.s(2807), NCVault.s(2808), NCVault.s(2809), NCVault.s(2810), NCVault.s(2811), NCVault.s(2812), NCVault.s(2813), NCVault.s(2814), NCVault.s(2815), NCVault.s(2816), NCVault.s(2817), NCVault.s(2818), NCVault.s(2819), NCVault.s(2820), NCVault.s(2821), NCVault.s(2822), NCVault.s(2823), NCVault.s(2824), NCVault.s(2825), NCVault.s(2826), NCVault.s(2827), NCVault.s(2828), NCVault.s(2829), NCVault.s(2830), NCVault.s(2831), NCVault.s(2832), NCVault.s(2833), NCVault.s(2834), NCVault.s(2835), NCVault.s(2836), NCVault.s(2837), NCVault.s(2838), NCVault.s(2839), NCVault.s(2840), NCVault.s(2841), NCVault.s(2842), NCVault.s(2843), NCVault.s(2844), NCVault.s(2845), NCVault.s(2846), NCVault.s(2847), NCVault.s(2848), NCVault.s(2849), NCVault.s(2850), NCVault.s(2851), NCVault.s(2852), NCVault.s(2853), NCVault.s(2854), NCVault.s(2855), NCVault.s(2856), NCVault.s(2857), NCVault.s(2858), NCVault.s(2859), NCVault.s(2860), NCVault.s(2861), NCVault.s(2862), NCVault.s(2863), NCVault.s(2864), NCVault.s(2865), NCVault.s(2866), NCVault.s(2867), NCVault.s(2868), NCVault.s(2869), NCVault.s(2870), NCVault.s(2871), NCVault.s(2872), NCVault.s(2873), NCVault.s(2874), NCVault.s(2875), NCVault.s(2876), NCVault.s(2877), NCVault.s(2878), NCVault.s(2879), NCVault.s(2880), NCVault.s(2881), NCVault.s(2882), NCVault.s(2883), NCVault.s(2884), NCVault.s(2885), NCVault.s(2886), NCVault.s(2887), NCVault.s(2888), NCVault.s(2889), NCVault.s(2890), NCVault.s(2891), NCVault.s(2892), NCVault.s(2893), NCVault.s(2894), NCVault.s(2895), NCVault.s(2896), NCVault.s(2897), NCVault.s(2898), NCVault.s(2899), NCVault.s(2900), NCVault.s(2901), NCVault.s(2902), NCVault.s(2903), NCVault.s(2904), NCVault.s(2905), NCVault.s(2906), NCVault.s(2907), NCVault.s(2908), NCVault.s(2909), NCVault.s(2910), NCVault.s(2911), NCVault.s(2912), NCVault.s(2913), NCVault.s(2914), NCVault.s(2915), NCVault.s(2916), NCVault.s(2917), NCVault.s(2918), NCVault.s(2919), NCVault.s(2920), NCVault.s(2921), NCVault.s(2922), NCVault.s(2923), NCVault.s(2924), NCVault.s(2925), NCVault.s(2926), NCVault.s(2927), NCVault.s(2928), NCVault.s(2929), NCVault.s(2930), NCVault.s(2931), NCVault.s(2932), NCVault.s(2933), NCVault.s(2934), NCVault.s(2935), NCVault.s(2936), NCVault.s(2937), NCVault.s(2938), NCVault.s(2939), NCVault.s(2940), NCVault.s(2941), NCVault.s(2942), NCVault.s(2943), NCVault.s(2944), NCVault.s(2945), NCVault.s(2946), NCVault.s(2947), NCVault.s(2948), NCVault.s(2949), NCVault.s(2950), NCVault.s(2951), NCVault.s(2952), NCVault.s(2953), NCVault.s(2954), NCVault.s(2955), NCVault.s(2956), NCVault.s(2957), NCVault.s(2958), NCVault.s(2959), NCVault.s(2960), NCVault.s(2961), NCVault.s(2962), NCVault.s(2963), NCVault.s(2964), NCVault.s(2965), NCVault.s(2966), NCVault.s(2967), NCVault.s(2968), NCVault.s(2969), NCVault.s(2970), NCVault.s(2971), NCVault.s(2972), NCVault.s(2973), NCVault.s(2974), NCVault.s(2975), NCVault.s(2976), NCVault.s(2977), NCVault.s(2978), NCVault.s(2979), NCVault.s(2980), NCVault.s(2981), NCVault.s(2982), NCVault.s(2983), NCVault.s(2984), NCVault.s(2985), NCVault.s(2986), NCVault.s(2987), NCVault.s(2988), NCVault.s(2989), NCVault.s(2990), NCVault.s(2991), NCVault.s(2992), NCVault.s(2993), NCVault.s(2994), NCVault.s(2995), NCVault.s(2996), NCVault.s(2997), NCVault.s(2998), NCVault.s(2999), NCVault.s(3000), NCVault.s(3001), NCVault.s(3002), NCVault.s(3003), NCVault.s(3004), NCVault.s(3005), NCVault.s(3006), NCVault.s(3007), NCVault.s(3008), NCVault.s(3009), NCVault.s(3010), NCVault.s(3011), NCVault.s(3012), NCVault.s(3013), NCVault.s(3014), NCVault.s(3015), NCVault.s(3016), NCVault.s(3017), NCVault.s(3018), NCVault.s(3019), NCVault.s(3020), NCVault.s(3021), NCVault.s(3022), NCVault.s(3023), NCVault.s(3024), NCVault.s(3025), NCVault.s(3026), NCVault.s(3027), NCVault.s(3028), NCVault.s(3029), NCVault.s(3030), NCVault.s(3031), NCVault.s(3032), NCVault.s(3033), NCVault.s(3034), NCVault.s(3035), NCVault.s(3036), NCVault.s(3037), NCVault.s(3038), NCVault.s(3039), NCVault.s(3040), NCVault.s(3041), NCVault.s(3042), NCVault.s(3043), NCVault.s(3044), NCVault.s(3045), NCVault.s(3046), NCVault.s(3047), NCVault.s(3048), NCVault.s(3049), NCVault.s(3050), NCVault.s(3051), NCVault.s(3052), NCVault.s(3053), NCVault.s(3054), NCVault.s(3055), NCVault.s(3056), NCVault.s(3057), NCVault.s(3058), NCVault.s(3059), NCVault.s(3060), NCVault.s(3061), NCVault.s(3062), NCVault.s(3063), NCVault.s(3064), NCVault.s(3065), NCVault.s(3066), NCVault.s(3067), NCVault.s(3068), NCVault.s(3069), NCVault.s(3070), NCVault.s(3071), NCVault.s(3072), NCVault.s(3073), NCVault.s(3074), NCVault.s(3075), NCVault.s(3076), NCVault.s(3077), NCVault.s(3078), NCVault.s(3079), NCVault.s(3080), NCVault.s(3081), NCVault.s(3082), NCVault.s(3083), NCVault.s(3084), NCVault.s(3085), NCVault.s(3086), NCVault.s(3087), NCVault.s(3088), NCVault.s(3089), NCVault.s(3090), NCVault.s(3091), NCVault.s(3092), NCVault.s(3093), NCVault.s(3094), NCVault.s(3095), NCVault.s(3096), NCVault.s(3097), NCVault.s(3098), NCVault.s(3099), NCVault.s(3100), NCVault.s(3101), NCVault.s(3102), NCVault.s(3103), NCVault.s(3104), NCVault.s(3105), NCVault.s(3106), NCVault.s(3107), NCVault.s(3108), NCVault.s(3109), NCVault.s(3110), NCVault.s(3111), NCVault.s(3112), NCVault.s(3113), NCVault.s(3114), NCVault.s(3115), NCVault.s(3116), NCVault.s(3117), NCVault.s(3118), NCVault.s(3119), NCVault.s(3120), NCVault.s(3121), NCVault.s(3122), NCVault.s(3123), NCVault.s(3124), NCVault.s(3125), NCVault.s(3126), NCVault.s(3127), NCVault.s(3128), NCVault.s(3129), NCVault.s(3130), NCVault.s(3131), NCVault.s(3132), NCVault.s(3133), NCVault.s(3134), NCVault.s(3135), NCVault.s(3136), NCVault.s(3137), NCVault.s(3138), NCVault.s(3139), NCVault.s(3140), NCVault.s(3141), NCVault.s(3142), NCVault.s(3143), NCVault.s(3144), NCVault.s(3145), NCVault.s(3146), NCVault.s(3147), NCVault.s(3148), NCVault.s(3149), NCVault.s(3150), NCVault.s(3151), NCVault.s(3152), NCVault.s(3153), NCVault.s(3154), NCVault.s(3155), NCVault.s(3156), NCVault.s(3157), NCVault.s(3158), NCVault.s(3159), NCVault.s(3160), NCVault.s(3161), NCVault.s(3162), NCVault.s(3163), NCVault.s(3164), NCVault.s(3165), NCVault.s(3166), NCVault.s(3167), NCVault.s(3168), NCVault.s(3169), NCVault.s(3170), NCVault.s(3171), NCVault.s(3172), NCVault.s(3173), NCVault.s(3174), NCVault.s(3175), NCVault.s(3176), NCVault.s(3177), NCVault.s(3178), NCVault.s(3179), NCVault.s(3180), NCVault.s(3181), NCVault.s(3182), NCVault.s(3183), NCVault.s(3184), NCVault.s(3185), NCVault.s(3186), NCVault.s(3187), NCVault.s(3188), NCVault.s(3189), NCVault.s(3190), NCVault.s(3191), NCVault.s(3192), NCVault.s(3193), NCVault.s(3194), NCVault.s(3195), NCVault.s(3196), NCVault.s(3197), NCVault.s(3198), NCVault.s(3199), NCVault.s(3200), NCVault.s(3201), NCVault.s(3202), NCVault.s(3203), NCVault.s(3204), NCVault.s(3205), NCVault.s(3206), NCVault.s(3207), NCVault.s(3208), NCVault.s(3209), NCVault.s(3210), NCVault.s(3211), NCVault.s(3212), NCVault.s(3213), NCVault.s(3214), NCVault.s(3215), NCVault.s(3216), NCVault.s(3217), NCVault.s(3218), NCVault.s(3219), NCVault.s(3220), NCVault.s(3221), NCVault.s(3222), NCVault.s(3223), NCVault.s(3224), NCVault.s(3225), NCVault.s(3226), NCVault.s(3227), NCVault.s(3228), NCVault.s(3229), NCVault.s(3230), NCVault.s(3231), NCVault.s(3232), NCVault.s(3233), NCVault.s(3234), NCVault.s(3235), NCVault.s(3236), NCVault.s(3237), NCVault.s(3238), NCVault.s(3239), NCVault.s(3240), NCVault.s(3241), NCVault.s(3242), NCVault.s(3243), NCVault.s(3244), NCVault.s(3245), NCVault.s(3246), NCVault.s(3247), NCVault.s(3248), NCVault.s(3249), NCVault.s(3250), NCVault.s(3251), NCVault.s(3252), NCVault.s(3253), NCVault.s(3254), NCVault.s(3255), NCVault.s(3256), NCVault.s(3257), NCVault.s(3258), NCVault.s(3259), NCVault.s(3260), NCVault.s(3261), NCVault.s(3262), NCVault.s(3263), NCVault.s(3264), NCVault.s(3265), NCVault.s(3266), NCVault.s(3267), NCVault.s(3268), NCVault.s(3269), NCVault.s(3270), NCVault.s(3271), NCVault.s(3272), NCVault.s(3273), NCVault.s(3274), NCVault.s(3275), NCVault.s(3276), NCVault.s(3277), NCVault.s(3278), NCVault.s(3279), NCVault.s(3280), NCVault.s(3281), NCVault.s(3282), NCVault.s(3283), NCVault.s(3284), NCVault.s(3285), NCVault.s(3286), NCVault.s(3287), NCVault.s(3288), NCVault.s(3289), NCVault.s(3290), NCVault.s(3291), NCVault.s(3292), NCVault.s(3293), NCVault.s(3294), NCVault.s(3295), NCVault.s(3296), NCVault.s(3297), NCVault.s(3298), NCVault.s(3299), NCVault.s(3300), NCVault.s(3301), NCVault.s(3302), NCVault.s(3303), NCVault.s(3304), NCVault.s(3305), NCVault.s(3306), NCVault.s(3307), NCVault.s(3308), NCVault.s(3309), NCVault.s(3310), NCVault.s(3311), NCVault.s(3312), NCVault.s(3313), NCVault.s(3314), NCVault.s(3315), NCVault.s(3316), NCVault.s(3317), NCVault.s(3318), NCVault.s(3319), NCVault.s(3320), NCVault.s(3321), NCVault.s(3322), NCVault.s(3323), NCVault.s(3324), NCVault.s(3325), NCVault.s(3326), NCVault.s(3327), NCVault.s(3328), NCVault.s(3329), NCVault.s(3330), NCVault.s(3331), NCVault.s(3332), NCVault.s(3333), NCVault.s(3334), NCVault.s(3335), NCVault.s(3336), NCVault.s(3337), NCVault.s(3338), NCVault.s(3339), NCVault.s(3340), NCVault.s(3341), NCVault.s(3342), NCVault.s(3343), NCVault.s(3344), NCVault.s(3345), NCVault.s(3346), NCVault.s(3347), NCVault.s(3348), NCVault.s(3349), NCVault.s(3350), NCVault.s(3351), NCVault.s(3352), NCVault.s(3353), NCVault.s(3354), NCVault.s(3355), NCVault.s(3356), NCVault.s(3357), NCVault.s(3358), NCVault.s(3359), NCVault.s(3360), NCVault.s(3361), NCVault.s(3362), NCVault.s(3363), NCVault.s(3364), NCVault.s(3365), NCVault.s(3366), NCVault.s(3367), NCVault.s(3368), NCVault.s(3369), NCVault.s(3370), NCVault.s(3371), NCVault.s(3372), NCVault.s(3373), NCVault.s(3374), NCVault.s(3375), NCVault.s(3376), NCVault.s(3377), NCVault.s(3378), NCVault.s(3379), NCVault.s(3380), NCVault.s(3381), NCVault.s(3382), NCVault.s(3383), NCVault.s(3384), NCVault.s(3385), NCVault.s(3386), NCVault.s(3387), NCVault.s(3388), NCVault.s(3389), NCVault.s(3390), NCVault.s(3391), NCVault.s(3392), NCVault.s(3393), NCVault.s(3394), NCVault.s(3395), NCVault.s(3396), NCVault.s(3397), NCVault.s(3398), NCVault.s(3399), NCVault.s(3400), NCVault.s(3401), NCVault.s(3402), NCVault.s(3403), NCVault.s(3404), NCVault.s(3405), NCVault.s(3406), NCVault.s(3407), NCVault.s(3408), NCVault.s(3409), NCVault.s(3410), NCVault.s(3411), NCVault.s(3412), NCVault.s(3413), NCVault.s(3414), NCVault.s(3415), NCVault.s(3416), NCVault.s(3417), NCVault.s(3418), NCVault.s(3419), NCVault.s(3420), NCVault.s(3421), NCVault.s(3422), NCVault.s(3423), NCVault.s(3424), NCVault.s(3425), NCVault.s(3426), NCVault.s(3427), NCVault.s(3428), NCVault.s(3429), NCVault.s(3430), NCVault.s(3431), NCVault.s(3432), NCVault.s(3433), NCVault.s(3434), NCVault.s(3435), NCVault.s(3436), NCVault.s(3437), NCVault.s(3438), NCVault.s(3439), NCVault.s(3440), NCVault.s(3441), NCVault.s(3442), NCVault.s(3443), NCVault.s(3444), NCVault.s(3445), NCVault.s(3446), NCVault.s(3447), NCVault.s(3448), NCVault.s(3449), NCVault.s(3450), NCVault.s(3451), NCVault.s(3452), NCVault.s(3453), NCVault.s(3454), NCVault.s(3455), NCVault.s(3456), NCVault.s(3457), NCVault.s(3458), NCVault.s(3459), NCVault.s(3460), NCVault.s(3461), NCVault.s(3462), NCVault.s(3463), NCVault.s(3464), NCVault.s(3465), NCVault.s(3466), NCVault.s(3467), NCVault.s(3468), NCVault.s(3469), NCVault.s(3470), NCVault.s(3471), NCVault.s(3472), NCVault.s(3473), NCVault.s(3474), NCVault.s(3475), NCVault.s(3476), NCVault.s(3477), NCVault.s(3478), NCVault.s(3479), NCVault.s(3480), NCVault.s(3481), NCVault.s(3482), NCVault.s(3483), NCVault.s(3484), NCVault.s(3485), NCVault.s(3486), NCVault.s(3487), NCVault.s(3488), NCVault.s(3489), NCVault.s(3490), NCVault.s(3491), NCVault.s(3492), NCVault.s(3493), NCVault.s(3494), NCVault.s(3495), NCVault.s(3496), NCVault.s(3497), NCVault.s(3498), NCVault.s(3499), NCVault.s(3500), NCVault.s(3501), NCVault.s(3502), NCVault.s(3503), NCVault.s(3504), NCVault.s(3505), NCVault.s(3506), NCVault.s(3507), NCVault.s(3508), NCVault.s(3509), NCVault.s(3510), NCVault.s(3511), NCVault.s(3512), NCVault.s(3513), NCVault.s(3514), NCVault.s(3515), NCVault.s(3516), NCVault.s(3517), NCVault.s(3518), NCVault.s(3519), NCVault.s(3520), NCVault.s(3521), NCVault.s(3522), NCVault.s(3523), NCVault.s(3524), NCVault.s(3525), NCVault.s(3526), NCVault.s(3527), NCVault.s(3528), NCVault.s(3529), NCVault.s(3530), NCVault.s(3531), NCVault.s(3532), NCVault.s(3533), NCVault.s(3534), NCVault.s(3535), NCVault.s(3536), NCVault.s(3537), NCVault.s(3538), NCVault.s(3539), NCVault.s(3540), NCVault.s(3541), NCVault.s(3542), NCVault.s(3543), NCVault.s(3544), NCVault.s(3545), NCVault.s(3546), NCVault.s(3547), NCVault.s(3548), NCVault.s(3549), NCVault.s(3550), NCVault.s(3551), NCVault.s(3552), NCVault.s(3553), NCVault.s(3554), NCVault.s(3555), NCVault.s(3556), NCVault.s(3557), NCVault.s(3558), NCVault.s(3559), NCVault.s(3560), NCVault.s(3561), NCVault.s(3562), NCVault.s(3563), NCVault.s(3564), NCVault.s(3565), NCVault.s(3566), NCVault.s(3567), NCVault.s(3568), NCVault.s(3569), NCVault.s(3570), NCVault.s(3571), NCVault.s(3572), NCVault.s(3573), NCVault.s(3574), NCVault.s(3575), NCVault.s(3576), NCVault.s(3577), NCVault.s(3578), NCVault.s(3579), NCVault.s(3580), NCVault.s(3581), NCVault.s(3582), NCVault.s(3583), NCVault.s(3584), NCVault.s(3585), NCVault.s(3586), NCVault.s(3587), NCVault.s(3588), NCVault.s(3589), NCVault.s(3590), NCVault.s(3591), NCVault.s(3592), NCVault.s(3593), NCVault.s(3594), NCVault.s(3595), NCVault.s(3596), NCVault.s(3597), NCVault.s(3598), NCVault.s(3599), NCVault.s(3600), NCVault.s(3601), NCVault.s(3602), NCVault.s(3603), NCVault.s(3604), NCVault.s(3605), NCVault.s(3606), NCVault.s(3607), NCVault.s(3608), NCVault.s(3609), NCVault.s(3610), NCVault.s(3611), NCVault.s(3612), NCVault.s(3613), NCVault.s(3614), NCVault.s(3615), NCVault.s(3616), NCVault.s(3617), NCVault.s(3618), NCVault.s(3619), NCVault.s(3620), NCVault.s(3621), NCVault.s(3622), NCVault.s(3623), NCVault.s(3624), NCVault.s(3625), NCVault.s(3626), NCVault.s(3627), NCVault.s(3628), NCVault.s(3629), NCVault.s(3630), NCVault.s(3631), NCVault.s(3632), NCVault.s(3633), NCVault.s(3634), NCVault.s(3635), NCVault.s(3636), NCVault.s(3637), NCVault.s(3638), NCVault.s(3639), NCVault.s(3640), NCVault.s(3641), NCVault.s(3642), NCVault.s(3643), NCVault.s(3644), NCVault.s(3645), NCVault.s(3646), NCVault.s(3647), NCVault.s(3648), NCVault.s(3649), NCVault.s(3650), NCVault.s(3651), NCVault.s(3652), NCVault.s(3653)]
                case .globalIsrael: hosts = [NCVault.s(1454),
                                              NCVault.s(1455),
                                              NCVault.s(1456),
                                              NCVault.s(1457), NCVault.s(3654), NCVault.s(3655), NCVault.s(3656), NCVault.s(3657), NCVault.s(3658), NCVault.s(3659), NCVault.s(3660), NCVault.s(3661), NCVault.s(3662), NCVault.s(3663), NCVault.s(3664), NCVault.s(3665), NCVault.s(3666), NCVault.s(3667), NCVault.s(3668), NCVault.s(3669), NCVault.s(3670), NCVault.s(3671), NCVault.s(3672), NCVault.s(3673), NCVault.s(3674), NCVault.s(3675), NCVault.s(3676), NCVault.s(3677), NCVault.s(3678), NCVault.s(3679), NCVault.s(3680), NCVault.s(3681), NCVault.s(3682), NCVault.s(3683), NCVault.s(3684), NCVault.s(3685), NCVault.s(3686), NCVault.s(3687), NCVault.s(3688), NCVault.s(3689), NCVault.s(3690), NCVault.s(3691)]
                case .globalFinland: hosts = [NCVault.s(1450),
                                              NCVault.s(1451),
                                              NCVault.s(1452),
                                              NCVault.s(1453), NCVault.s(3692), NCVault.s(3693), NCVault.s(3694), NCVault.s(3695), NCVault.s(3696), NCVault.s(3697), NCVault.s(3698), NCVault.s(3699), NCVault.s(3700), NCVault.s(3701), NCVault.s(3702), NCVault.s(3703), NCVault.s(3704), NCVault.s(3705), NCVault.s(3706), NCVault.s(3707), NCVault.s(3708), NCVault.s(3709), NCVault.s(3710), NCVault.s(3711), NCVault.s(3712), NCVault.s(3713), NCVault.s(3714), NCVault.s(3715), NCVault.s(3716), NCVault.s(3717), NCVault.s(3718), NCVault.s(3719), NCVault.s(3720), NCVault.s(3721), NCVault.s(3722), NCVault.s(3723), NCVault.s(3724), NCVault.s(3725), NCVault.s(3726), NCVault.s(3727), NCVault.s(3728), NCVault.s(3729), NCVault.s(3730), NCVault.s(3731), NCVault.s(3732), NCVault.s(3733)]
                case .globalPoland: hosts = [NCVault.s(1446),
                                              NCVault.s(1447),
                                              NCVault.s(1448),
                                              NCVault.s(1449), NCVault.s(3734), NCVault.s(3735), NCVault.s(3736), NCVault.s(3737), NCVault.s(3738), NCVault.s(3739), NCVault.s(3740), NCVault.s(3741), NCVault.s(3742), NCVault.s(3743), NCVault.s(3744), NCVault.s(3745), NCVault.s(3746), NCVault.s(3747), NCVault.s(3748), NCVault.s(3749), NCVault.s(3750), NCVault.s(3751), NCVault.s(3752), NCVault.s(3753), NCVault.s(3754), NCVault.s(3755), NCVault.s(3756), NCVault.s(3757), NCVault.s(3758), NCVault.s(3759), NCVault.s(3760), NCVault.s(3761), NCVault.s(3762), NCVault.s(3763), NCVault.s(3764), NCVault.s(3765), NCVault.s(3766), NCVault.s(3767), NCVault.s(3768), NCVault.s(3769), NCVault.s(3770), NCVault.s(3771), NCVault.s(3772), NCVault.s(3773), NCVault.s(3774), NCVault.s(3775), NCVault.s(3776), NCVault.s(3777), NCVault.s(3778), NCVault.s(3779), NCVault.s(3780), NCVault.s(3781), NCVault.s(3782), NCVault.s(3783), NCVault.s(3784), NCVault.s(3785), NCVault.s(3786), NCVault.s(3787), NCVault.s(3788), NCVault.s(3789), NCVault.s(3790), NCVault.s(3791), NCVault.s(3792), NCVault.s(3793), NCVault.s(3794), NCVault.s(3795), NCVault.s(3796), NCVault.s(3797), NCVault.s(3798), NCVault.s(3799), NCVault.s(3800), NCVault.s(3801), NCVault.s(3802), NCVault.s(3803), NCVault.s(3804), NCVault.s(3805), NCVault.s(3806), NCVault.s(3807), NCVault.s(3808), NCVault.s(3809), NCVault.s(3810), NCVault.s(3811), NCVault.s(3812), NCVault.s(3813), NCVault.s(3814), NCVault.s(3815), NCVault.s(3816), NCVault.s(3817), NCVault.s(3818), NCVault.s(3819), NCVault.s(3820), NCVault.s(3821), NCVault.s(3822), NCVault.s(3823), NCVault.s(3824), NCVault.s(3825), NCVault.s(3826), NCVault.s(3827), NCVault.s(3828), NCVault.s(3829), NCVault.s(3830), NCVault.s(3831), NCVault.s(3832), NCVault.s(3833), NCVault.s(3834), NCVault.s(3835), NCVault.s(3836), NCVault.s(3837), NCVault.s(3838), NCVault.s(3839), NCVault.s(3840), NCVault.s(3841), NCVault.s(3842), NCVault.s(3843), NCVault.s(3844), NCVault.s(3845), NCVault.s(3846), NCVault.s(3847), NCVault.s(3848), NCVault.s(3849), NCVault.s(3850), NCVault.s(3851), NCVault.s(3852), NCVault.s(3853), NCVault.s(3854), NCVault.s(3855), NCVault.s(3856), NCVault.s(3857), NCVault.s(3858), NCVault.s(3859), NCVault.s(3860), NCVault.s(3861), NCVault.s(3862), NCVault.s(3863), NCVault.s(3864), NCVault.s(3865), NCVault.s(3866), NCVault.s(3867), NCVault.s(3868), NCVault.s(3869), NCVault.s(3870), NCVault.s(3871), NCVault.s(3872), NCVault.s(3873), NCVault.s(3874), NCVault.s(3875), NCVault.s(3876), NCVault.s(3877), NCVault.s(3878), NCVault.s(3879), NCVault.s(3880), NCVault.s(3881), NCVault.s(3882), NCVault.s(3883), NCVault.s(3884), NCVault.s(3885), NCVault.s(3886), NCVault.s(3887), NCVault.s(3888), NCVault.s(3889), NCVault.s(3890), NCVault.s(3891), NCVault.s(3892), NCVault.s(3893), NCVault.s(3894), NCVault.s(3895), NCVault.s(3896), NCVault.s(3897), NCVault.s(3898), NCVault.s(3899), NCVault.s(3900), NCVault.s(3901), NCVault.s(3902), NCVault.s(3903), NCVault.s(3904), NCVault.s(3905), NCVault.s(3906), NCVault.s(3907), NCVault.s(3908), NCVault.s(3909), NCVault.s(3910), NCVault.s(3911), NCVault.s(3912), NCVault.s(3913), NCVault.s(3914), NCVault.s(3915), NCVault.s(3916), NCVault.s(3917), NCVault.s(3918), NCVault.s(3919), NCVault.s(3920), NCVault.s(3921), NCVault.s(3922), NCVault.s(3923), NCVault.s(3924), NCVault.s(3925), NCVault.s(3926), NCVault.s(3927), NCVault.s(3928), NCVault.s(3929), NCVault.s(3930), NCVault.s(3931), NCVault.s(3932), NCVault.s(3933), NCVault.s(3934), NCVault.s(3935), NCVault.s(3936), NCVault.s(3937), NCVault.s(3938), NCVault.s(3939), NCVault.s(3940), NCVault.s(3941), NCVault.s(3942), NCVault.s(3943), NCVault.s(3944), NCVault.s(3945), NCVault.s(3946), NCVault.s(3947), NCVault.s(3948), NCVault.s(3949), NCVault.s(3950), NCVault.s(3951), NCVault.s(3952), NCVault.s(3953), NCVault.s(3954), NCVault.s(3955), NCVault.s(3956), NCVault.s(3957), NCVault.s(3958), NCVault.s(3959), NCVault.s(3960), NCVault.s(3961), NCVault.s(3962), NCVault.s(3963), NCVault.s(3964), NCVault.s(3965), NCVault.s(3966), NCVault.s(3967), NCVault.s(3968), NCVault.s(3969), NCVault.s(3970), NCVault.s(3971), NCVault.s(3972), NCVault.s(3973), NCVault.s(3974), NCVault.s(3975), NCVault.s(3976), NCVault.s(3977), NCVault.s(3978), NCVault.s(3979), NCVault.s(3980)]
                case .globalItaly: hosts = [NCVault.s(1443),
                                              NCVault.s(1444),
                                              NCVault.s(1445),
                                              NCVault.s(3981),
                                              NCVault.s(3982),
                                              NCVault.s(3983),
                                              NCVault.s(3984),
                                              NCVault.s(3985),
                                              NCVault.s(3986),
                                              NCVault.s(3987),
                                              NCVault.s(3988),
                                              NCVault.s(3989),
                                              NCVault.s(3990),
                                              NCVault.s(3991),
                                              NCVault.s(3992), NCVault.s(3993), NCVault.s(3994), NCVault.s(3995), NCVault.s(3996), NCVault.s(3997), NCVault.s(3998), NCVault.s(3999), NCVault.s(4000), NCVault.s(4001), NCVault.s(4002), NCVault.s(4003), NCVault.s(4004), NCVault.s(4005), NCVault.s(4006), NCVault.s(4007), NCVault.s(4008), NCVault.s(4009), NCVault.s(4010), NCVault.s(4011), NCVault.s(4012), NCVault.s(4013), NCVault.s(4014), NCVault.s(4015), NCVault.s(4016), NCVault.s(4017), NCVault.s(4018), NCVault.s(4019), NCVault.s(4020), NCVault.s(4021), NCVault.s(4022), NCVault.s(4023), NCVault.s(4024), NCVault.s(4025), NCVault.s(4026), NCVault.s(4027), NCVault.s(4028), NCVault.s(4029), NCVault.s(4030), NCVault.s(4031), NCVault.s(4032), NCVault.s(4033), NCVault.s(4034), NCVault.s(4035), NCVault.s(4036), NCVault.s(4037), NCVault.s(4038), NCVault.s(4039), NCVault.s(4040), NCVault.s(4041), NCVault.s(4042), NCVault.s(4043), NCVault.s(4044), NCVault.s(4045), NCVault.s(4046), NCVault.s(4047), NCVault.s(4048), NCVault.s(4049), NCVault.s(4050), NCVault.s(4051), NCVault.s(4052), NCVault.s(4053), NCVault.s(4054), NCVault.s(4055), NCVault.s(4056), NCVault.s(4057), NCVault.s(4058), NCVault.s(4059), NCVault.s(4060), NCVault.s(4061), NCVault.s(4062), NCVault.s(4063), NCVault.s(4064), NCVault.s(4065), NCVault.s(4066), NCVault.s(4067), NCVault.s(4068), NCVault.s(4069), NCVault.s(4070), NCVault.s(4071), NCVault.s(4072), NCVault.s(4073), NCVault.s(4074), NCVault.s(4075), NCVault.s(4076), NCVault.s(4077), NCVault.s(4078), NCVault.s(4079), NCVault.s(4080), NCVault.s(4081), NCVault.s(4082), NCVault.s(4083), NCVault.s(4084), NCVault.s(4085), NCVault.s(4086), NCVault.s(4087), NCVault.s(4088), NCVault.s(4089), NCVault.s(4090), NCVault.s(4091), NCVault.s(4092), NCVault.s(4093), NCVault.s(4094), NCVault.s(4095), NCVault.s(4096), NCVault.s(4097), NCVault.s(4098), NCVault.s(4099), NCVault.s(4100), NCVault.s(4101), NCVault.s(4102), NCVault.s(4103), NCVault.s(4104), NCVault.s(4105), NCVault.s(4106), NCVault.s(4107), NCVault.s(4108), NCVault.s(4109), NCVault.s(4110), NCVault.s(4111), NCVault.s(4112), NCVault.s(4113), NCVault.s(4114), NCVault.s(4115), NCVault.s(4116), NCVault.s(4117), NCVault.s(4118), NCVault.s(4119), NCVault.s(4120), NCVault.s(4121), NCVault.s(4122), NCVault.s(4123), NCVault.s(4124), NCVault.s(4125), NCVault.s(4126), NCVault.s(4127), NCVault.s(4128), NCVault.s(4129), NCVault.s(4130), NCVault.s(4131), NCVault.s(4132), NCVault.s(4133), NCVault.s(4134), NCVault.s(4135), NCVault.s(4136), NCVault.s(4137), NCVault.s(4138), NCVault.s(4139), NCVault.s(4140), NCVault.s(4141), NCVault.s(4142), NCVault.s(4143), NCVault.s(4144), NCVault.s(4145), NCVault.s(4146), NCVault.s(4147), NCVault.s(4148), NCVault.s(4149), NCVault.s(4150), NCVault.s(4151), NCVault.s(4152), NCVault.s(4153), NCVault.s(4154), NCVault.s(4155), NCVault.s(4156), NCVault.s(4157), NCVault.s(4158), NCVault.s(4159), NCVault.s(4160), NCVault.s(4161), NCVault.s(4162), NCVault.s(4163), NCVault.s(4164), NCVault.s(4165), NCVault.s(4166), NCVault.s(4167), NCVault.s(4168), NCVault.s(4169), NCVault.s(4170), NCVault.s(4171), NCVault.s(4172), NCVault.s(4173), NCVault.s(4174), NCVault.s(4175), NCVault.s(4176), NCVault.s(4177), NCVault.s(4178), NCVault.s(4179), NCVault.s(4180), NCVault.s(4181), NCVault.s(4182), NCVault.s(4183), NCVault.s(4184), NCVault.s(4185), NCVault.s(4186), NCVault.s(4187), NCVault.s(4188), NCVault.s(4189), NCVault.s(4190), NCVault.s(4191), NCVault.s(4192), NCVault.s(4193), NCVault.s(4194), NCVault.s(4195), NCVault.s(4196), NCVault.s(4197), NCVault.s(4198), NCVault.s(4199), NCVault.s(4200), NCVault.s(4201), NCVault.s(4202), NCVault.s(4203), NCVault.s(4204), NCVault.s(4205), NCVault.s(4206), NCVault.s(4207), NCVault.s(4208), NCVault.s(4209), NCVault.s(4210), NCVault.s(4211), NCVault.s(4212), NCVault.s(4213), NCVault.s(4214), NCVault.s(4215), NCVault.s(4216), NCVault.s(4217), NCVault.s(4218), NCVault.s(4219), NCVault.s(4220)]
                case .globalTurkey: hosts = [NCVault.s(1439),
                                              NCVault.s(1440),
                                              NCVault.s(1441),
                                              NCVault.s(1442), NCVault.s(4221), NCVault.s(4222), NCVault.s(4223), NCVault.s(4224), NCVault.s(4225), NCVault.s(4226), NCVault.s(4227), NCVault.s(4228), NCVault.s(4229), NCVault.s(4230), NCVault.s(4231), NCVault.s(4232), NCVault.s(4233), NCVault.s(4234), NCVault.s(4235), NCVault.s(4236), NCVault.s(4237), NCVault.s(4238), NCVault.s(4239), NCVault.s(4240), NCVault.s(4241), NCVault.s(4242), NCVault.s(4243), NCVault.s(4244), NCVault.s(4245), NCVault.s(4246), NCVault.s(4247), NCVault.s(4248), NCVault.s(4249), NCVault.s(4250), NCVault.s(4251), NCVault.s(4252), NCVault.s(4253), NCVault.s(4254), NCVault.s(4255), NCVault.s(4256), NCVault.s(4257), NCVault.s(4258), NCVault.s(4259), NCVault.s(4260), NCVault.s(4261), NCVault.s(4262), NCVault.s(4263), NCVault.s(4264), NCVault.s(4265), NCVault.s(4266), NCVault.s(4267), NCVault.s(4268), NCVault.s(4269), NCVault.s(4270), NCVault.s(4271), NCVault.s(4272), NCVault.s(4273), NCVault.s(4274), NCVault.s(4275), NCVault.s(4276), NCVault.s(4277), NCVault.s(4278), NCVault.s(4279), NCVault.s(4280), NCVault.s(4281), NCVault.s(4282), NCVault.s(4283), NCVault.s(4284), NCVault.s(4285), NCVault.s(4286), NCVault.s(4287), NCVault.s(4288), NCVault.s(4289), NCVault.s(4290), NCVault.s(4291), NCVault.s(4292), NCVault.s(4293), NCVault.s(4294), NCVault.s(4295), NCVault.s(4296), NCVault.s(4297), NCVault.s(4298), NCVault.s(4299), NCVault.s(4300), NCVault.s(4301), NCVault.s(4302), NCVault.s(4303), NCVault.s(4304), NCVault.s(4305), NCVault.s(4306), NCVault.s(4307), NCVault.s(4308), NCVault.s(4309), NCVault.s(4310), NCVault.s(4311), NCVault.s(4312), NCVault.s(4313), NCVault.s(4314), NCVault.s(4315), NCVault.s(4316), NCVault.s(4317), NCVault.s(4318), NCVault.s(4319), NCVault.s(4320), NCVault.s(4321), NCVault.s(4322), NCVault.s(4323), NCVault.s(4324), NCVault.s(4325), NCVault.s(4326), NCVault.s(4327), NCVault.s(4328), NCVault.s(4329), NCVault.s(4330), NCVault.s(4331), NCVault.s(4332), NCVault.s(4333), NCVault.s(4334)]
                case .globalSpain: hosts = [NCVault.s(1435),
                                              NCVault.s(1436),
                                              NCVault.s(1437),
                                              NCVault.s(1438), NCVault.s(4335), NCVault.s(4336), NCVault.s(4337), NCVault.s(4338), NCVault.s(4339), NCVault.s(4340), NCVault.s(4341), NCVault.s(4342), NCVault.s(4343), NCVault.s(4344), NCVault.s(4345), NCVault.s(4346), NCVault.s(4347), NCVault.s(4348), NCVault.s(4349), NCVault.s(4350), NCVault.s(4351), NCVault.s(4352), NCVault.s(4353), NCVault.s(4354), NCVault.s(4355), NCVault.s(4356), NCVault.s(4357), NCVault.s(4358), NCVault.s(4359), NCVault.s(4360), NCVault.s(4361), NCVault.s(4362), NCVault.s(4363), NCVault.s(4364), NCVault.s(4365), NCVault.s(4366), NCVault.s(4367), NCVault.s(4368), NCVault.s(4369), NCVault.s(4370), NCVault.s(4371), NCVault.s(4372), NCVault.s(4373), NCVault.s(4374), NCVault.s(4375), NCVault.s(4376), NCVault.s(4377), NCVault.s(4378), NCVault.s(4379), NCVault.s(4380), NCVault.s(4381), NCVault.s(4382), NCVault.s(4383), NCVault.s(4384), NCVault.s(4385), NCVault.s(4386), NCVault.s(4387), NCVault.s(4388), NCVault.s(4389), NCVault.s(4390), NCVault.s(4391), NCVault.s(4392), NCVault.s(4393), NCVault.s(4394), NCVault.s(4395), NCVault.s(4396), NCVault.s(4397), NCVault.s(4398), NCVault.s(4399), NCVault.s(4400), NCVault.s(4401), NCVault.s(4402), NCVault.s(4403), NCVault.s(4404), NCVault.s(4405), NCVault.s(4406), NCVault.s(4407), NCVault.s(4408), NCVault.s(4409), NCVault.s(4410), NCVault.s(4411), NCVault.s(4412), NCVault.s(4413), NCVault.s(4414), NCVault.s(4415), NCVault.s(4416), NCVault.s(4417), NCVault.s(4418), NCVault.s(4419), NCVault.s(4420), NCVault.s(4421), NCVault.s(4422), NCVault.s(4423), NCVault.s(4424), NCVault.s(4425), NCVault.s(4426), NCVault.s(4427), NCVault.s(4428), NCVault.s(4429), NCVault.s(4430), NCVault.s(4431), NCVault.s(4432), NCVault.s(4433), NCVault.s(4434), NCVault.s(4435), NCVault.s(4436), NCVault.s(4437), NCVault.s(4438), NCVault.s(4439), NCVault.s(4440), NCVault.s(4441), NCVault.s(4442), NCVault.s(4443), NCVault.s(4444), NCVault.s(4445), NCVault.s(4446), NCVault.s(4447), NCVault.s(4448), NCVault.s(4449), NCVault.s(4450), NCVault.s(4451), NCVault.s(4452), NCVault.s(4453), NCVault.s(4454), NCVault.s(4455), NCVault.s(4456), NCVault.s(4457), NCVault.s(4458), NCVault.s(4459), NCVault.s(4460), NCVault.s(4461), NCVault.s(4462), NCVault.s(4463), NCVault.s(4464), NCVault.s(4465), NCVault.s(4466), NCVault.s(4467), NCVault.s(4468), NCVault.s(4469), NCVault.s(4470), NCVault.s(4471), NCVault.s(4472), NCVault.s(4473), NCVault.s(4474), NCVault.s(4475), NCVault.s(4476), NCVault.s(4477), NCVault.s(4478), NCVault.s(4479), NCVault.s(4480), NCVault.s(4481), NCVault.s(4482), NCVault.s(4483), NCVault.s(4484), NCVault.s(4485), NCVault.s(4486), NCVault.s(4487), NCVault.s(4488), NCVault.s(4489), NCVault.s(4490), NCVault.s(4491), NCVault.s(4492), NCVault.s(4493), NCVault.s(4494), NCVault.s(4495), NCVault.s(4496), NCVault.s(4497), NCVault.s(4498), NCVault.s(4499), NCVault.s(4500), NCVault.s(4501), NCVault.s(4502), NCVault.s(4503), NCVault.s(4504), NCVault.s(4505), NCVault.s(4506), NCVault.s(4507), NCVault.s(4508), NCVault.s(4509), NCVault.s(4510), NCVault.s(4511)]
                case .globalUK: hosts = [NCVault.s(4512), NCVault.s(4513), NCVault.s(4514), NCVault.s(4515), NCVault.s(4516), NCVault.s(4517), NCVault.s(4518), NCVault.s(4519), NCVault.s(4520), NCVault.s(4521), NCVault.s(4522), NCVault.s(4523), NCVault.s(4524), NCVault.s(4525), NCVault.s(4526), NCVault.s(4527), NCVault.s(4528), NCVault.s(4529), NCVault.s(4530), NCVault.s(4531), NCVault.s(4532), NCVault.s(4533), NCVault.s(4534), NCVault.s(4535), NCVault.s(4536), NCVault.s(4537), NCVault.s(4538), NCVault.s(4539), NCVault.s(4540), NCVault.s(4541), NCVault.s(4542), NCVault.s(4543), NCVault.s(4544), NCVault.s(4545), NCVault.s(4546), NCVault.s(4547), NCVault.s(4548), NCVault.s(4549), NCVault.s(4550), NCVault.s(4551), NCVault.s(4552), NCVault.s(4553), NCVault.s(4554), NCVault.s(4555), NCVault.s(4556), NCVault.s(4557), NCVault.s(4558), NCVault.s(4559), NCVault.s(4560), NCVault.s(4561), NCVault.s(4562), NCVault.s(4563), NCVault.s(4564), NCVault.s(4565), NCVault.s(4566), NCVault.s(4567), NCVault.s(4568), NCVault.s(4569), NCVault.s(4570), NCVault.s(4571), NCVault.s(4572), NCVault.s(4573), NCVault.s(4574), NCVault.s(4575), NCVault.s(4576), NCVault.s(4577), NCVault.s(1430), NCVault.s(1431),
                                              NCVault.s(1432),
                                              NCVault.s(1433),
                                              NCVault.s(1434), NCVault.s(4578), NCVault.s(4579), NCVault.s(4580), NCVault.s(4581)]
                case .globalPakistan: hosts = [NCVault.s(1626), NCVault.s(4582), NCVault.s(4583), NCVault.s(4584), NCVault.s(4585), NCVault.s(4586), NCVault.s(4587), NCVault.s(4588), NCVault.s(4589), NCVault.s(4590), NCVault.s(4591), NCVault.s(4592), NCVault.s(4593), NCVault.s(4594), NCVault.s(4595), NCVault.s(4596), NCVault.s(4597), NCVault.s(4598), NCVault.s(4599), NCVault.s(4600), NCVault.s(4601), NCVault.s(4602), NCVault.s(4603), NCVault.s(4604), NCVault.s(4605), NCVault.s(4606), NCVault.s(4607), NCVault.s(4608), NCVault.s(4609), NCVault.s(4610), NCVault.s(4611), NCVault.s(4612), NCVault.s(4613), NCVault.s(4614), NCVault.s(4615), NCVault.s(4616), NCVault.s(4617), NCVault.s(4618), NCVault.s(4619), NCVault.s(4620), NCVault.s(4621), NCVault.s(4622), NCVault.s(4623), NCVault.s(4624), NCVault.s(4625), NCVault.s(4626), NCVault.s(4627), NCVault.s(4628), NCVault.s(4629), NCVault.s(4630), NCVault.s(4631), NCVault.s(4632), NCVault.s(4633), NCVault.s(4634), NCVault.s(4635), NCVault.s(4636), NCVault.s(4637), NCVault.s(4638), NCVault.s(4639), NCVault.s(4640), NCVault.s(4641), NCVault.s(4642), NCVault.s(4643), NCVault.s(4644), NCVault.s(4645), NCVault.s(4646), NCVault.s(4647), NCVault.s(4648), NCVault.s(4649), NCVault.s(4650), NCVault.s(4651), NCVault.s(4652), NCVault.s(4653), NCVault.s(4654), NCVault.s(4655), NCVault.s(4656), NCVault.s(4657), NCVault.s(4658), NCVault.s(4659), NCVault.s(4660), NCVault.s(4661), NCVault.s(4662), NCVault.s(4663), NCVault.s(4664), NCVault.s(4665), NCVault.s(4666), NCVault.s(4667), NCVault.s(4668), NCVault.s(4669), NCVault.s(4670), NCVault.s(4671), NCVault.s(4672), NCVault.s(4673), NCVault.s(4674), NCVault.s(4675), NCVault.s(4676), NCVault.s(4677), NCVault.s(4678), NCVault.s(4679), NCVault.s(4680), NCVault.s(4681), NCVault.s(4682), NCVault.s(4683), NCVault.s(4684), NCVault.s(4685), NCVault.s(4686), NCVault.s(4687), NCVault.s(4688), NCVault.s(4689), NCVault.s(4690), NCVault.s(4691), NCVault.s(4692), NCVault.s(4693), NCVault.s(4694), NCVault.s(4695), NCVault.s(4696), NCVault.s(4697), NCVault.s(4698), NCVault.s(4699), NCVault.s(4700), NCVault.s(4701), NCVault.s(4702), NCVault.s(4703), NCVault.s(4704), NCVault.s(4705), NCVault.s(4706), NCVault.s(4707), NCVault.s(4708), NCVault.s(4709), NCVault.s(4710), NCVault.s(4711), NCVault.s(4712), NCVault.s(4713), NCVault.s(4714), NCVault.s(4715), NCVault.s(4716), NCVault.s(4717), NCVault.s(4718), NCVault.s(4719), NCVault.s(4720), NCVault.s(4721), NCVault.s(4722), NCVault.s(4723), NCVault.s(4724), NCVault.s(4725), NCVault.s(4726), NCVault.s(4727), NCVault.s(4728), NCVault.s(4729), NCVault.s(4730), NCVault.s(4731), NCVault.s(4732), NCVault.s(4733), NCVault.s(4734), NCVault.s(4735), NCVault.s(4736), NCVault.s(4737), NCVault.s(4738), NCVault.s(4739), NCVault.s(4740), NCVault.s(4741), NCVault.s(4742), NCVault.s(4743), NCVault.s(4744), NCVault.s(4745), NCVault.s(4746), NCVault.s(4747), NCVault.s(4748), NCVault.s(4749), NCVault.s(4750), NCVault.s(4751), NCVault.s(4752), NCVault.s(4753), NCVault.s(4754), NCVault.s(4755), NCVault.s(4756), NCVault.s(4757), NCVault.s(4758), NCVault.s(4759), NCVault.s(4760), NCVault.s(4761), NCVault.s(4762), NCVault.s(4763), NCVault.s(4764), NCVault.s(4765), NCVault.s(4766), NCVault.s(4767), NCVault.s(4768), NCVault.s(4769), NCVault.s(4770), NCVault.s(4771), NCVault.s(4772), NCVault.s(4773), NCVault.s(4774), NCVault.s(4775), NCVault.s(4776), NCVault.s(4777), NCVault.s(4778), NCVault.s(4779), NCVault.s(4780), NCVault.s(4781), NCVault.s(4782), NCVault.s(4783), NCVault.s(4784), NCVault.s(4785), NCVault.s(4786), NCVault.s(4787), NCVault.s(4788), NCVault.s(4789), NCVault.s(4790), NCVault.s(4791), NCVault.s(4792), NCVault.s(4793), NCVault.s(4794), NCVault.s(4795), NCVault.s(4796), NCVault.s(4797), NCVault.s(4798), NCVault.s(4799), NCVault.s(4800), NCVault.s(4801), NCVault.s(4802), NCVault.s(4803), NCVault.s(4804), NCVault.s(4805), NCVault.s(4806), NCVault.s(4807), NCVault.s(4808), NCVault.s(4809), NCVault.s(4810), NCVault.s(4811), NCVault.s(4812), NCVault.s(4813), NCVault.s(4814), NCVault.s(4815), NCVault.s(4816), NCVault.s(4817), NCVault.s(4818), NCVault.s(4819), NCVault.s(4820), NCVault.s(4821), NCVault.s(4822)]
                case .globalUAE: hosts = [NCVault.s(1043), NCVault.s(4823), NCVault.s(4824), NCVault.s(4825), NCVault.s(4826), NCVault.s(4827), NCVault.s(4828), NCVault.s(4829)]
                case .globalUkraine: hosts = [NCVault.s(1044), NCVault.s(4830), NCVault.s(4831), NCVault.s(4832), NCVault.s(4833), NCVault.s(4834), NCVault.s(4835), NCVault.s(4836), NCVault.s(4837), NCVault.s(4838), NCVault.s(4839), NCVault.s(4840), NCVault.s(4841), NCVault.s(4842), NCVault.s(4843), NCVault.s(4844), NCVault.s(4845), NCVault.s(4846), NCVault.s(4847), NCVault.s(4848), NCVault.s(4849), NCVault.s(4850), NCVault.s(4851), NCVault.s(4852), NCVault.s(4853), NCVault.s(4854), NCVault.s(4855), NCVault.s(4856), NCVault.s(4857), NCVault.s(4858), NCVault.s(4859), NCVault.s(4860), NCVault.s(4861), NCVault.s(4862), NCVault.s(4863), NCVault.s(4864), NCVault.s(4865), NCVault.s(4866), NCVault.s(4867), NCVault.s(4868), NCVault.s(4869), NCVault.s(4870), NCVault.s(4871), NCVault.s(4872), NCVault.s(4873), NCVault.s(4874), NCVault.s(4875), NCVault.s(4876), NCVault.s(4877), NCVault.s(4878), NCVault.s(4879), NCVault.s(4880), NCVault.s(4881), NCVault.s(4882), NCVault.s(4883), NCVault.s(4884), NCVault.s(4885), NCVault.s(4886), NCVault.s(4887), NCVault.s(4888), NCVault.s(4889), NCVault.s(4890), NCVault.s(4891), NCVault.s(4892), NCVault.s(4893), NCVault.s(4894), NCVault.s(4895), NCVault.s(4896), NCVault.s(4897), NCVault.s(4898), NCVault.s(4899), NCVault.s(4900), NCVault.s(4901), NCVault.s(4902), NCVault.s(4903), NCVault.s(4904), NCVault.s(4905), NCVault.s(4906), NCVault.s(4907), NCVault.s(4908), NCVault.s(4909), NCVault.s(4910), NCVault.s(4911), NCVault.s(4912), NCVault.s(4913), NCVault.s(4914), NCVault.s(4915), NCVault.s(4916), NCVault.s(4917), NCVault.s(4918), NCVault.s(4919), NCVault.s(4920), NCVault.s(4921), NCVault.s(4922), NCVault.s(4923), NCVault.s(4924), NCVault.s(4925), NCVault.s(4926), NCVault.s(4927), NCVault.s(4928), NCVault.s(4929), NCVault.s(4930), NCVault.s(4931), NCVault.s(4932), NCVault.s(4933), NCVault.s(4934), NCVault.s(4935), NCVault.s(4936), NCVault.s(4937), NCVault.s(4938), NCVault.s(4939), NCVault.s(4940), NCVault.s(4941), NCVault.s(4942), NCVault.s(4943), NCVault.s(4944), NCVault.s(4945), NCVault.s(4946), NCVault.s(4947), NCVault.s(4948), NCVault.s(4949), NCVault.s(4950), NCVault.s(4951), NCVault.s(4952), NCVault.s(4953), NCVault.s(4954), NCVault.s(4955), NCVault.s(4956), NCVault.s(4957), NCVault.s(4958), NCVault.s(4959), NCVault.s(4960), NCVault.s(4961), NCVault.s(4962), NCVault.s(4963), NCVault.s(4964), NCVault.s(4965), NCVault.s(4966), NCVault.s(4967), NCVault.s(4968), NCVault.s(4969), NCVault.s(4970), NCVault.s(4971), NCVault.s(4972), NCVault.s(4973), NCVault.s(4974), NCVault.s(4975), NCVault.s(4976), NCVault.s(4977), NCVault.s(4978), NCVault.s(4979), NCVault.s(4980), NCVault.s(4981), NCVault.s(4982), NCVault.s(4983), NCVault.s(4984), NCVault.s(4985), NCVault.s(4986), NCVault.s(4987), NCVault.s(4988), NCVault.s(4989), NCVault.s(4990), NCVault.s(4991), NCVault.s(4992), NCVault.s(4993), NCVault.s(4994), NCVault.s(4995), NCVault.s(4996), NCVault.s(4997), NCVault.s(4998), NCVault.s(4999), NCVault.s(5000), NCVault.s(5001), NCVault.s(5002), NCVault.s(5003), NCVault.s(5004), NCVault.s(5005), NCVault.s(5006), NCVault.s(5007), NCVault.s(5008), NCVault.s(5009), NCVault.s(5010), NCVault.s(5011), NCVault.s(5012), NCVault.s(5013), NCVault.s(5014), NCVault.s(5015), NCVault.s(5016), NCVault.s(5017), NCVault.s(5018), NCVault.s(5019), NCVault.s(5020), NCVault.s(5021), NCVault.s(5022), NCVault.s(5023), NCVault.s(5024), NCVault.s(5025), NCVault.s(5026), NCVault.s(5027), NCVault.s(5028), NCVault.s(5029), NCVault.s(5030), NCVault.s(5031), NCVault.s(5032), NCVault.s(5033), NCVault.s(5034), NCVault.s(5035), NCVault.s(5036), NCVault.s(5037), NCVault.s(5038), NCVault.s(5039), NCVault.s(5040), NCVault.s(5041), NCVault.s(5042), NCVault.s(5043), NCVault.s(5044), NCVault.s(5045), NCVault.s(5046), NCVault.s(5047), NCVault.s(5048), NCVault.s(5049), NCVault.s(5050), NCVault.s(5051), NCVault.s(5052), NCVault.s(5053), NCVault.s(5054), NCVault.s(5055), NCVault.s(5056), NCVault.s(5057), NCVault.s(5058), NCVault.s(5059), NCVault.s(5060), NCVault.s(5061), NCVault.s(5062), NCVault.s(5063), NCVault.s(5064), NCVault.s(5065), NCVault.s(5066), NCVault.s(5067), NCVault.s(5068), NCVault.s(5069), NCVault.s(5070), NCVault.s(5071), NCVault.s(5072), NCVault.s(5073), NCVault.s(5074), NCVault.s(5075), NCVault.s(5076), NCVault.s(5077), NCVault.s(5078), NCVault.s(5079), NCVault.s(5080), NCVault.s(5081), NCVault.s(5082)]
                case .globalRussia: hosts = [NCVault.s(1045), NCVault.s(5083), NCVault.s(5084), NCVault.s(5085), NCVault.s(5086), NCVault.s(5087), NCVault.s(5088), NCVault.s(5089), NCVault.s(5090), NCVault.s(5091), NCVault.s(5092), NCVault.s(5093), NCVault.s(5094), NCVault.s(5095), NCVault.s(5096), NCVault.s(5097), NCVault.s(5098), NCVault.s(5099), NCVault.s(5100), NCVault.s(5101)]
                case .globalSwitzerland: hosts = [NCVault.s(1046), NCVault.s(5102), NCVault.s(5103), NCVault.s(5104), NCVault.s(5105), NCVault.s(5106), NCVault.s(5107), NCVault.s(5108), NCVault.s(5109), NCVault.s(5110), NCVault.s(5111), NCVault.s(5112), NCVault.s(5113), NCVault.s(5114), NCVault.s(5115), NCVault.s(5116), NCVault.s(5117), NCVault.s(5118), NCVault.s(5119), NCVault.s(5120), NCVault.s(5121), NCVault.s(5122), NCVault.s(5123), NCVault.s(5124), NCVault.s(5125), NCVault.s(5126), NCVault.s(5127), NCVault.s(5128), NCVault.s(5129), NCVault.s(5130), NCVault.s(5131), NCVault.s(5132), NCVault.s(5133), NCVault.s(5134), NCVault.s(5135), NCVault.s(5136), NCVault.s(5137), NCVault.s(5138), NCVault.s(5139), NCVault.s(5140), NCVault.s(5141), NCVault.s(5142), NCVault.s(5143), NCVault.s(5144), NCVault.s(5145), NCVault.s(5146), NCVault.s(5147), NCVault.s(5148), NCVault.s(5149), NCVault.s(5150), NCVault.s(5151), NCVault.s(5152), NCVault.s(5153), NCVault.s(5154), NCVault.s(5155), NCVault.s(5156), NCVault.s(5157), NCVault.s(5158), NCVault.s(5159), NCVault.s(5160), NCVault.s(5161), NCVault.s(5162), NCVault.s(5163), NCVault.s(5164), NCVault.s(5165)]
                case .globalBelgium: hosts = [NCVault.s(1047), NCVault.s(5166), NCVault.s(5167), NCVault.s(5168), NCVault.s(5169), NCVault.s(5170), NCVault.s(5171), NCVault.s(5172), NCVault.s(5173), NCVault.s(5174), NCVault.s(5175), NCVault.s(5176), NCVault.s(5177), NCVault.s(5178), NCVault.s(5179), NCVault.s(5180), NCVault.s(5181), NCVault.s(5182), NCVault.s(5183), NCVault.s(5184), NCVault.s(5185), NCVault.s(5186), NCVault.s(5187), NCVault.s(5188)]
                case .globalBrazil: hosts = [NCVault.s(5189), NCVault.s(5190), NCVault.s(5191), NCVault.s(5192), NCVault.s(5193), NCVault.s(5194), NCVault.s(5195), NCVault.s(5196), NCVault.s(5197), NCVault.s(5198), NCVault.s(5199), NCVault.s(5200), NCVault.s(5201), NCVault.s(5202), NCVault.s(5203), NCVault.s(5204), NCVault.s(5205), NCVault.s(5206), NCVault.s(5207), NCVault.s(5208), NCVault.s(5209), NCVault.s(5210), NCVault.s(5211), NCVault.s(5212), NCVault.s(5213), NCVault.s(5214), NCVault.s(5215), NCVault.s(5216), NCVault.s(5217), NCVault.s(5218), NCVault.s(1048), NCVault.s(5219), NCVault.s(5220), NCVault.s(5221), NCVault.s(5222), NCVault.s(5223), NCVault.s(5224), NCVault.s(5225), NCVault.s(5226), NCVault.s(5227), NCVault.s(5228), NCVault.s(5229), NCVault.s(5230), NCVault.s(5231), NCVault.s(5232), NCVault.s(5233), NCVault.s(5234), NCVault.s(5235), NCVault.s(5236), NCVault.s(5237), NCVault.s(5238), NCVault.s(5239), NCVault.s(5240), NCVault.s(5241), NCVault.s(5242), NCVault.s(5243), NCVault.s(5244), NCVault.s(5245), NCVault.s(5246), NCVault.s(5247), NCVault.s(5248), NCVault.s(5249), NCVault.s(5250), NCVault.s(5251), NCVault.s(5252), NCVault.s(5253), NCVault.s(5254), NCVault.s(5255), NCVault.s(5256), NCVault.s(5257), NCVault.s(5258), NCVault.s(5259), NCVault.s(5260), NCVault.s(5261), NCVault.s(5262), NCVault.s(5263), NCVault.s(5264), NCVault.s(5265), NCVault.s(5266), NCVault.s(5267), NCVault.s(5268), NCVault.s(5269), NCVault.s(5270), NCVault.s(5271), NCVault.s(5272), NCVault.s(5273), NCVault.s(5274), NCVault.s(5275), NCVault.s(5276), NCVault.s(5277), NCVault.s(5278), NCVault.s(5279), NCVault.s(5280), NCVault.s(5281), NCVault.s(5282), NCVault.s(5283), NCVault.s(5284), NCVault.s(5285), NCVault.s(5286), NCVault.s(5287), NCVault.s(5288), NCVault.s(5289), NCVault.s(5290), NCVault.s(5291), NCVault.s(5292), NCVault.s(5293), NCVault.s(5294), NCVault.s(5295), NCVault.s(5296), NCVault.s(5297), NCVault.s(5298), NCVault.s(5299), NCVault.s(5300), NCVault.s(5301), NCVault.s(5302), NCVault.s(5303), NCVault.s(5304), NCVault.s(5305), NCVault.s(5306), NCVault.s(5307), NCVault.s(5308), NCVault.s(5309), NCVault.s(5310), NCVault.s(5311), NCVault.s(5312), NCVault.s(5313), NCVault.s(5314), NCVault.s(5315), NCVault.s(5316), NCVault.s(5317), NCVault.s(5318), NCVault.s(5319), NCVault.s(5320), NCVault.s(5321), NCVault.s(5322), NCVault.s(5323), NCVault.s(5324), NCVault.s(5325), NCVault.s(5326), NCVault.s(5327), NCVault.s(5328), NCVault.s(5329), NCVault.s(5330), NCVault.s(5331), NCVault.s(5332), NCVault.s(5333), NCVault.s(5334), NCVault.s(5335), NCVault.s(5336), NCVault.s(5337), NCVault.s(5338), NCVault.s(5339), NCVault.s(5340), NCVault.s(5341), NCVault.s(5342), NCVault.s(5343), NCVault.s(5344), NCVault.s(5345), NCVault.s(5346), NCVault.s(5347), NCVault.s(5348), NCVault.s(5349), NCVault.s(5350), NCVault.s(5351), NCVault.s(5352), NCVault.s(5353), NCVault.s(5354), NCVault.s(5355), NCVault.s(5356), NCVault.s(5357), NCVault.s(5358), NCVault.s(5359), NCVault.s(5360), NCVault.s(5361), NCVault.s(5362), NCVault.s(5363), NCVault.s(5364), NCVault.s(5365), NCVault.s(5366), NCVault.s(5367), NCVault.s(5368), NCVault.s(5369), NCVault.s(5370), NCVault.s(5371), NCVault.s(5372), NCVault.s(5373), NCVault.s(5374), NCVault.s(5375), NCVault.s(5376), NCVault.s(5377), NCVault.s(5378), NCVault.s(5379), NCVault.s(5380), NCVault.s(5381), NCVault.s(5382), NCVault.s(5383), NCVault.s(5384), NCVault.s(5385), NCVault.s(5386), NCVault.s(5387), NCVault.s(5388), NCVault.s(5389), NCVault.s(5390), NCVault.s(5391), NCVault.s(5392), NCVault.s(5393), NCVault.s(5394), NCVault.s(5395), NCVault.s(5396), NCVault.s(5397), NCVault.s(5398), NCVault.s(5399), NCVault.s(5400), NCVault.s(5401), NCVault.s(5402), NCVault.s(5403), NCVault.s(5404), NCVault.s(5405), NCVault.s(5406), NCVault.s(5407), NCVault.s(5408), NCVault.s(5409), NCVault.s(5410), NCVault.s(5411), NCVault.s(5412), NCVault.s(5413), NCVault.s(5414), NCVault.s(5415), NCVault.s(5416), NCVault.s(5417), NCVault.s(5418), NCVault.s(5419), NCVault.s(5420), NCVault.s(5421), NCVault.s(5422), NCVault.s(5423), NCVault.s(5424), NCVault.s(5425), NCVault.s(5426), NCVault.s(5427), NCVault.s(5428), NCVault.s(5429), NCVault.s(5430), NCVault.s(5431), NCVault.s(5432), NCVault.s(5433), NCVault.s(5434), NCVault.s(5435), NCVault.s(5436), NCVault.s(5437), NCVault.s(5438), NCVault.s(5439), NCVault.s(5440), NCVault.s(5441), NCVault.s(5442), NCVault.s(5443), NCVault.s(5444), NCVault.s(5445), NCVault.s(5446), NCVault.s(5447), NCVault.s(5448), NCVault.s(5449), NCVault.s(5450), NCVault.s(5451), NCVault.s(5452), NCVault.s(5453), NCVault.s(5454), NCVault.s(5455), NCVault.s(5456), NCVault.s(5457), NCVault.s(5458), NCVault.s(5459), NCVault.s(5460), NCVault.s(5461), NCVault.s(5462), NCVault.s(5463), NCVault.s(5464), NCVault.s(5465), NCVault.s(5466), NCVault.s(5467), NCVault.s(5468), NCVault.s(5469), NCVault.s(5470), NCVault.s(5471), NCVault.s(5472), NCVault.s(5473), NCVault.s(5474), NCVault.s(5475), NCVault.s(5476), NCVault.s(5477), NCVault.s(5478), NCVault.s(5479), NCVault.s(5480), NCVault.s(5481), NCVault.s(5482), NCVault.s(5483), NCVault.s(5484), NCVault.s(5485), NCVault.s(5486), NCVault.s(5487), NCVault.s(5488), NCVault.s(5489), NCVault.s(5490), NCVault.s(5491), NCVault.s(5492), NCVault.s(5493), NCVault.s(5494), NCVault.s(5495), NCVault.s(5496), NCVault.s(5497), NCVault.s(5498), NCVault.s(5499), NCVault.s(5500), NCVault.s(5501), NCVault.s(5502), NCVault.s(5503), NCVault.s(5504), NCVault.s(5505), NCVault.s(5506), NCVault.s(5507), NCVault.s(5508), NCVault.s(5509), NCVault.s(5510), NCVault.s(5511), NCVault.s(5512), NCVault.s(5513), NCVault.s(5514), NCVault.s(5515), NCVault.s(5516), NCVault.s(5517), NCVault.s(5518), NCVault.s(5519), NCVault.s(5520), NCVault.s(5521), NCVault.s(5522), NCVault.s(5523), NCVault.s(5524), NCVault.s(5525), NCVault.s(5526), NCVault.s(5527), NCVault.s(5528), NCVault.s(5529), NCVault.s(5530), NCVault.s(5531), NCVault.s(5532), NCVault.s(5533), NCVault.s(5534), NCVault.s(5535), NCVault.s(5536), NCVault.s(5537), NCVault.s(5538), NCVault.s(5539), NCVault.s(5540), NCVault.s(5541), NCVault.s(5542), NCVault.s(5543), NCVault.s(5544), NCVault.s(5545), NCVault.s(5546), NCVault.s(5547), NCVault.s(5548), NCVault.s(5549), NCVault.s(5550), NCVault.s(5551), NCVault.s(5552), NCVault.s(5553), NCVault.s(5554), NCVault.s(5555), NCVault.s(5556), NCVault.s(5557), NCVault.s(5558), NCVault.s(5559), NCVault.s(5560), NCVault.s(5561), NCVault.s(5562), NCVault.s(5563), NCVault.s(5564), NCVault.s(5565), NCVault.s(5566), NCVault.s(5567), NCVault.s(5568), NCVault.s(5569), NCVault.s(5570), NCVault.s(5571), NCVault.s(5572), NCVault.s(5573), NCVault.s(5574), NCVault.s(5575), NCVault.s(5576), NCVault.s(5577), NCVault.s(5578), NCVault.s(5579), NCVault.s(5580), NCVault.s(5581), NCVault.s(5582), NCVault.s(5583), NCVault.s(5584), NCVault.s(5585), NCVault.s(5586), NCVault.s(5587), NCVault.s(5588), NCVault.s(5589), NCVault.s(5590), NCVault.s(5591), NCVault.s(5592), NCVault.s(5593), NCVault.s(5594), NCVault.s(5595), NCVault.s(5596), NCVault.s(5597), NCVault.s(5598), NCVault.s(5599), NCVault.s(5600), NCVault.s(5601), NCVault.s(5602), NCVault.s(5603), NCVault.s(5604), NCVault.s(5605), NCVault.s(5606), NCVault.s(5607), NCVault.s(5608), NCVault.s(5609), NCVault.s(5610), NCVault.s(5611), NCVault.s(5612), NCVault.s(5613), NCVault.s(5614), NCVault.s(5615), NCVault.s(5616), NCVault.s(5617), NCVault.s(5618), NCVault.s(5619), NCVault.s(5620), NCVault.s(5621), NCVault.s(5622), NCVault.s(5623), NCVault.s(5624), NCVault.s(5625), NCVault.s(5626), NCVault.s(5627), NCVault.s(5628), NCVault.s(5629), NCVault.s(5630), NCVault.s(5631), NCVault.s(5632), NCVault.s(5633), NCVault.s(5634), NCVault.s(5635), NCVault.s(5636), NCVault.s(5637), NCVault.s(5638), NCVault.s(5639), NCVault.s(5640), NCVault.s(5641), NCVault.s(5642), NCVault.s(5643), NCVault.s(5644), NCVault.s(5645), NCVault.s(5646), NCVault.s(5647), NCVault.s(5648), NCVault.s(5649), NCVault.s(5650), NCVault.s(5651), NCVault.s(5652), NCVault.s(5653), NCVault.s(5654), NCVault.s(5655), NCVault.s(5656), NCVault.s(5657), NCVault.s(5658), NCVault.s(5659), NCVault.s(5660), NCVault.s(5661), NCVault.s(5662), NCVault.s(5663), NCVault.s(5664), NCVault.s(5665), NCVault.s(5666), NCVault.s(5667), NCVault.s(5668), NCVault.s(5669), NCVault.s(5670), NCVault.s(5671), NCVault.s(5672), NCVault.s(5673), NCVault.s(5674), NCVault.s(5675), NCVault.s(5676), NCVault.s(5677), NCVault.s(5678), NCVault.s(5679), NCVault.s(5680), NCVault.s(5681), NCVault.s(5682), NCVault.s(5683), NCVault.s(5684), NCVault.s(5685), NCVault.s(5686), NCVault.s(5687), NCVault.s(5688), NCVault.s(5689), NCVault.s(5690), NCVault.s(5691), NCVault.s(5692), NCVault.s(5693), NCVault.s(5694), NCVault.s(5695), NCVault.s(5696), NCVault.s(5697), NCVault.s(5698), NCVault.s(5699), NCVault.s(5700), NCVault.s(5701), NCVault.s(5702), NCVault.s(5703), NCVault.s(5704), NCVault.s(5705), NCVault.s(5706), NCVault.s(5707), NCVault.s(5708), NCVault.s(5709), NCVault.s(5710), NCVault.s(5711), NCVault.s(5712), NCVault.s(5713), NCVault.s(5714), NCVault.s(5715), NCVault.s(5716), NCVault.s(5717), NCVault.s(5718), NCVault.s(5719), NCVault.s(5720), NCVault.s(5721), NCVault.s(5722), NCVault.s(5723), NCVault.s(5724), NCVault.s(5725), NCVault.s(5726), NCVault.s(5727), NCVault.s(5728), NCVault.s(5729), NCVault.s(5730), NCVault.s(5731), NCVault.s(5732), NCVault.s(5733), NCVault.s(5734), NCVault.s(5735), NCVault.s(5736), NCVault.s(5737), NCVault.s(5738), NCVault.s(5739), NCVault.s(5740), NCVault.s(5741), NCVault.s(5742), NCVault.s(5743), NCVault.s(5744), NCVault.s(5745), NCVault.s(5746), NCVault.s(5747), NCVault.s(5748), NCVault.s(5749), NCVault.s(5750), NCVault.s(5751), NCVault.s(5752), NCVault.s(5753), NCVault.s(5754), NCVault.s(5755), NCVault.s(5756), NCVault.s(5757), NCVault.s(5758), NCVault.s(5759), NCVault.s(5760), NCVault.s(5761), NCVault.s(5762), NCVault.s(5763), NCVault.s(5764), NCVault.s(5765), NCVault.s(5766), NCVault.s(5767), NCVault.s(5768), NCVault.s(5769), NCVault.s(5770), NCVault.s(5771), NCVault.s(5772), NCVault.s(5773), NCVault.s(5774), NCVault.s(5775), NCVault.s(5776), NCVault.s(5777), NCVault.s(5778), NCVault.s(5779), NCVault.s(5780), NCVault.s(5781), NCVault.s(5782), NCVault.s(5783), NCVault.s(5784), NCVault.s(5785), NCVault.s(5786), NCVault.s(5787), NCVault.s(5788), NCVault.s(5789), NCVault.s(5790), NCVault.s(5791), NCVault.s(5792), NCVault.s(5793), NCVault.s(5794), NCVault.s(5795), NCVault.s(5796), NCVault.s(5797), NCVault.s(5798), NCVault.s(5799), NCVault.s(5800), NCVault.s(5801), NCVault.s(5802), NCVault.s(5803), NCVault.s(5804), NCVault.s(5805), NCVault.s(5806), NCVault.s(5807), NCVault.s(5808), NCVault.s(5809), NCVault.s(5810), NCVault.s(5811), NCVault.s(5812), NCVault.s(5813), NCVault.s(5814), NCVault.s(5815), NCVault.s(5816), NCVault.s(5817), NCVault.s(5818), NCVault.s(5819), NCVault.s(5820), NCVault.s(5821), NCVault.s(5822), NCVault.s(5823), NCVault.s(5824), NCVault.s(5825), NCVault.s(5826), NCVault.s(5827), NCVault.s(5828), NCVault.s(5829), NCVault.s(5830), NCVault.s(5831), NCVault.s(5832), NCVault.s(5833), NCVault.s(5834), NCVault.s(5835), NCVault.s(5836), NCVault.s(5837), NCVault.s(5838), NCVault.s(5839), NCVault.s(5840), NCVault.s(5841), NCVault.s(5842), NCVault.s(5843), NCVault.s(5844), NCVault.s(5845), NCVault.s(5846), NCVault.s(5847), NCVault.s(5848), NCVault.s(5849), NCVault.s(5850), NCVault.s(5851), NCVault.s(5852), NCVault.s(5853), NCVault.s(5854), NCVault.s(5855), NCVault.s(5856), NCVault.s(5857), NCVault.s(5858), NCVault.s(5859), NCVault.s(5860), NCVault.s(5861), NCVault.s(5862), NCVault.s(5863), NCVault.s(5864), NCVault.s(5865), NCVault.s(5866), NCVault.s(5867), NCVault.s(5868), NCVault.s(5869), NCVault.s(5870), NCVault.s(5871), NCVault.s(5872), NCVault.s(5873), NCVault.s(5874), NCVault.s(5875), NCVault.s(5876), NCVault.s(5877), NCVault.s(5878), NCVault.s(5879), NCVault.s(5880), NCVault.s(5881), NCVault.s(5882), NCVault.s(5883), NCVault.s(5884), NCVault.s(5885), NCVault.s(5886), NCVault.s(5887), NCVault.s(5888), NCVault.s(5889), NCVault.s(5890), NCVault.s(5891), NCVault.s(5892), NCVault.s(5893), NCVault.s(5894), NCVault.s(5895), NCVault.s(5896), NCVault.s(5897), NCVault.s(5898), NCVault.s(5899), NCVault.s(5900), NCVault.s(5901), NCVault.s(5902), NCVault.s(5903), NCVault.s(5904), NCVault.s(5905), NCVault.s(5906), NCVault.s(5907), NCVault.s(5908), NCVault.s(5909), NCVault.s(5910), NCVault.s(5911), NCVault.s(5912), NCVault.s(5913), NCVault.s(5914), NCVault.s(5915), NCVault.s(5916), NCVault.s(5917), NCVault.s(5918), NCVault.s(5919), NCVault.s(5920), NCVault.s(5921), NCVault.s(5922), NCVault.s(5923), NCVault.s(5924), NCVault.s(5925), NCVault.s(5926), NCVault.s(5927), NCVault.s(5928), NCVault.s(5929), NCVault.s(5930), NCVault.s(5931), NCVault.s(5932), NCVault.s(5933), NCVault.s(5934), NCVault.s(5935), NCVault.s(5936), NCVault.s(5937), NCVault.s(5938), NCVault.s(5939), NCVault.s(5940), NCVault.s(5941), NCVault.s(5942), NCVault.s(5943), NCVault.s(5944), NCVault.s(5945), NCVault.s(5946), NCVault.s(5947), NCVault.s(5948), NCVault.s(5949), NCVault.s(5950), NCVault.s(5951), NCVault.s(5952), NCVault.s(5953), NCVault.s(5954), NCVault.s(5955), NCVault.s(5956), NCVault.s(5957), NCVault.s(5958), NCVault.s(5959), NCVault.s(5960), NCVault.s(5961), NCVault.s(5962), NCVault.s(5963), NCVault.s(5964), NCVault.s(5965), NCVault.s(5966), NCVault.s(5967), NCVault.s(5968), NCVault.s(5969), NCVault.s(5970), NCVault.s(5971), NCVault.s(5972), NCVault.s(5973), NCVault.s(5974), NCVault.s(5975), NCVault.s(5976), NCVault.s(5977), NCVault.s(5978), NCVault.s(5979), NCVault.s(5980), NCVault.s(5981), NCVault.s(5982), NCVault.s(5983), NCVault.s(5984), NCVault.s(5985), NCVault.s(5986), NCVault.s(5987), NCVault.s(5988), NCVault.s(5989), NCVault.s(5990), NCVault.s(5991), NCVault.s(5992), NCVault.s(5993), NCVault.s(5994), NCVault.s(5995), NCVault.s(5996), NCVault.s(5997), NCVault.s(5998), NCVault.s(5999), NCVault.s(6000), NCVault.s(6001), NCVault.s(6002), NCVault.s(6003), NCVault.s(6004), NCVault.s(6005), NCVault.s(6006), NCVault.s(6007), NCVault.s(6008), NCVault.s(6009), NCVault.s(6010), NCVault.s(6011), NCVault.s(6012), NCVault.s(6013), NCVault.s(6014), NCVault.s(6015), NCVault.s(6016), NCVault.s(6017), NCVault.s(6018), NCVault.s(6019), NCVault.s(6020), NCVault.s(6021), NCVault.s(6022), NCVault.s(6023), NCVault.s(6024), NCVault.s(6025), NCVault.s(6026), NCVault.s(6027), NCVault.s(6028), NCVault.s(6029), NCVault.s(6030), NCVault.s(6031), NCVault.s(6032), NCVault.s(6033), NCVault.s(6034), NCVault.s(6035), NCVault.s(6036), NCVault.s(6037), NCVault.s(6038), NCVault.s(6039), NCVault.s(6040), NCVault.s(6041), NCVault.s(6042), NCVault.s(6043), NCVault.s(6044), NCVault.s(6045), NCVault.s(6046), NCVault.s(6047), NCVault.s(6048), NCVault.s(6049), NCVault.s(6050), NCVault.s(6051), NCVault.s(6052), NCVault.s(6053), NCVault.s(6054), NCVault.s(6055), NCVault.s(6056), NCVault.s(6057), NCVault.s(6058), NCVault.s(6059), NCVault.s(6060), NCVault.s(6061), NCVault.s(6062), NCVault.s(6063), NCVault.s(6064), NCVault.s(6065), NCVault.s(6066), NCVault.s(6067), NCVault.s(6068), NCVault.s(6069), NCVault.s(6070), NCVault.s(6071), NCVault.s(6072), NCVault.s(6073), NCVault.s(6074), NCVault.s(6075), NCVault.s(6076), NCVault.s(6077), NCVault.s(6078), NCVault.s(6079), NCVault.s(6080), NCVault.s(6081), NCVault.s(6082), NCVault.s(6083), NCVault.s(6084), NCVault.s(6085), NCVault.s(6086), NCVault.s(6087), NCVault.s(6088), NCVault.s(6089), NCVault.s(6090), NCVault.s(6091), NCVault.s(6092), NCVault.s(6093), NCVault.s(6094), NCVault.s(6095), NCVault.s(6096), NCVault.s(6097), NCVault.s(6098), NCVault.s(6099), NCVault.s(6100), NCVault.s(6101), NCVault.s(6102), NCVault.s(6103), NCVault.s(6104), NCVault.s(6105), NCVault.s(6106), NCVault.s(6107), NCVault.s(6108), NCVault.s(6109), NCVault.s(6110), NCVault.s(6111), NCVault.s(6112), NCVault.s(6113), NCVault.s(6114), NCVault.s(6115), NCVault.s(6116), NCVault.s(6117), NCVault.s(6118), NCVault.s(6119), NCVault.s(6120), NCVault.s(6121), NCVault.s(6122), NCVault.s(6123), NCVault.s(6124), NCVault.s(6125), NCVault.s(6126), NCVault.s(6127), NCVault.s(6128), NCVault.s(6129), NCVault.s(6130), NCVault.s(6131), NCVault.s(6132), NCVault.s(6133), NCVault.s(6134), NCVault.s(6135), NCVault.s(6136), NCVault.s(6137), NCVault.s(6138), NCVault.s(6139), NCVault.s(6140), NCVault.s(6141), NCVault.s(6142), NCVault.s(6143), NCVault.s(6144), NCVault.s(6145), NCVault.s(6146), NCVault.s(6147), NCVault.s(6148), NCVault.s(6149), NCVault.s(6150), NCVault.s(6151), NCVault.s(6152), NCVault.s(6153), NCVault.s(6154), NCVault.s(6155), NCVault.s(6156), NCVault.s(6157), NCVault.s(6158), NCVault.s(6159), NCVault.s(6160), NCVault.s(6161), NCVault.s(6162), NCVault.s(6163), NCVault.s(6164), NCVault.s(6165), NCVault.s(6166), NCVault.s(6167), NCVault.s(6168), NCVault.s(6169), NCVault.s(6170), NCVault.s(6171), NCVault.s(6172), NCVault.s(6173), NCVault.s(6174), NCVault.s(6175), NCVault.s(6176), NCVault.s(6177), NCVault.s(6178), NCVault.s(6179), NCVault.s(6180), NCVault.s(6181), NCVault.s(6182), NCVault.s(6183), NCVault.s(6184), NCVault.s(6185), NCVault.s(6186), NCVault.s(6187), NCVault.s(6188), NCVault.s(6189), NCVault.s(6190), NCVault.s(6191), NCVault.s(6192), NCVault.s(6193), NCVault.s(6194), NCVault.s(6195), NCVault.s(6196), NCVault.s(6197), NCVault.s(6198), NCVault.s(6199), NCVault.s(6200), NCVault.s(6201), NCVault.s(6202), NCVault.s(6203), NCVault.s(6204), NCVault.s(6205), NCVault.s(6206), NCVault.s(6207), NCVault.s(6208), NCVault.s(6209), NCVault.s(6210), NCVault.s(6211), NCVault.s(6212), NCVault.s(6213), NCVault.s(6214), NCVault.s(6215), NCVault.s(6216), NCVault.s(6217), NCVault.s(6218), NCVault.s(6219), NCVault.s(6220), NCVault.s(6221), NCVault.s(6222), NCVault.s(6223), NCVault.s(6224), NCVault.s(6225), NCVault.s(6226), NCVault.s(6227), NCVault.s(6228), NCVault.s(6229), NCVault.s(6230), NCVault.s(6231), NCVault.s(6232), NCVault.s(6233), NCVault.s(6234), NCVault.s(6235), NCVault.s(6236), NCVault.s(6237), NCVault.s(6238), NCVault.s(6239), NCVault.s(6240), NCVault.s(6241), NCVault.s(6242), NCVault.s(6243), NCVault.s(6244), NCVault.s(6245), NCVault.s(6246), NCVault.s(6247), NCVault.s(6248), NCVault.s(6249), NCVault.s(6250), NCVault.s(6251), NCVault.s(6252), NCVault.s(6253), NCVault.s(6254), NCVault.s(6255), NCVault.s(6256), NCVault.s(6257), NCVault.s(6258), NCVault.s(6259), NCVault.s(6260), NCVault.s(6261), NCVault.s(6262), NCVault.s(6263), NCVault.s(6264), NCVault.s(6265), NCVault.s(6266), NCVault.s(6267), NCVault.s(6268), NCVault.s(6269), NCVault.s(6270), NCVault.s(6271), NCVault.s(6272), NCVault.s(6273), NCVault.s(6274), NCVault.s(6275), NCVault.s(6276), NCVault.s(6277), NCVault.s(6278), NCVault.s(6279), NCVault.s(6280), NCVault.s(6281), NCVault.s(6282), NCVault.s(6283), NCVault.s(6284), NCVault.s(6285), NCVault.s(6286), NCVault.s(6287), NCVault.s(6288), NCVault.s(6289), NCVault.s(6290), NCVault.s(6291), NCVault.s(6292), NCVault.s(6293), NCVault.s(6294), NCVault.s(6295), NCVault.s(6296), NCVault.s(6297), NCVault.s(6298), NCVault.s(6299), NCVault.s(6300), NCVault.s(6301), NCVault.s(6302), NCVault.s(6303), NCVault.s(6304), NCVault.s(6305), NCVault.s(6306), NCVault.s(6307), NCVault.s(6308), NCVault.s(6309), NCVault.s(6310), NCVault.s(6311), NCVault.s(6312), NCVault.s(6313), NCVault.s(6314), NCVault.s(6315), NCVault.s(6316), NCVault.s(6317), NCVault.s(6318), NCVault.s(6319), NCVault.s(6320), NCVault.s(6321), NCVault.s(6322), NCVault.s(6323), NCVault.s(6324), NCVault.s(6325), NCVault.s(6326), NCVault.s(6327), NCVault.s(6328), NCVault.s(6329), NCVault.s(6330), NCVault.s(6331), NCVault.s(6332), NCVault.s(6333), NCVault.s(6334), NCVault.s(6335), NCVault.s(6336), NCVault.s(6337), NCVault.s(6338), NCVault.s(6339), NCVault.s(6340), NCVault.s(6341), NCVault.s(6342), NCVault.s(6343), NCVault.s(6344), NCVault.s(6345), NCVault.s(6346), NCVault.s(6347), NCVault.s(6348), NCVault.s(6349), NCVault.s(6350), NCVault.s(6351), NCVault.s(6352), NCVault.s(6353), NCVault.s(6354), NCVault.s(6355), NCVault.s(6356), NCVault.s(6357), NCVault.s(6358), NCVault.s(6359), NCVault.s(6360), NCVault.s(6361), NCVault.s(6362), NCVault.s(6363), NCVault.s(6364), NCVault.s(6365), NCVault.s(6366), NCVault.s(6367), NCVault.s(6368), NCVault.s(6369), NCVault.s(6370), NCVault.s(6371), NCVault.s(6372), NCVault.s(6373), NCVault.s(6374), NCVault.s(6375), NCVault.s(6376), NCVault.s(6377), NCVault.s(6378), NCVault.s(6379), NCVault.s(6380), NCVault.s(6381), NCVault.s(6382), NCVault.s(6383), NCVault.s(6384), NCVault.s(6385), NCVault.s(6386), NCVault.s(6387), NCVault.s(6388), NCVault.s(6389), NCVault.s(6390), NCVault.s(6391), NCVault.s(6392), NCVault.s(6393), NCVault.s(6394), NCVault.s(6395), NCVault.s(6396), NCVault.s(6397), NCVault.s(6398), NCVault.s(6399), NCVault.s(6400), NCVault.s(6401), NCVault.s(6402), NCVault.s(6403), NCVault.s(6404), NCVault.s(6405), NCVault.s(6406), NCVault.s(6407), NCVault.s(6408), NCVault.s(6409), NCVault.s(6410), NCVault.s(6411), NCVault.s(6412), NCVault.s(6413), NCVault.s(6414), NCVault.s(6415), NCVault.s(6416), NCVault.s(6417), NCVault.s(6418), NCVault.s(6419), NCVault.s(6420), NCVault.s(6421), NCVault.s(6422), NCVault.s(6423), NCVault.s(6424), NCVault.s(6425), NCVault.s(6426), NCVault.s(6427), NCVault.s(6428), NCVault.s(6429), NCVault.s(6430), NCVault.s(6431), NCVault.s(6432), NCVault.s(6433), NCVault.s(6434), NCVault.s(6435), NCVault.s(6436), NCVault.s(6437), NCVault.s(6438), NCVault.s(6439), NCVault.s(6440), NCVault.s(6441), NCVault.s(6442), NCVault.s(6443), NCVault.s(6444), NCVault.s(6445), NCVault.s(6446), NCVault.s(6447), NCVault.s(6448), NCVault.s(6449), NCVault.s(6450), NCVault.s(6451), NCVault.s(6452), NCVault.s(6453), NCVault.s(6454), NCVault.s(6455), NCVault.s(6456), NCVault.s(6457), NCVault.s(6458), NCVault.s(6459), NCVault.s(6460), NCVault.s(6461), NCVault.s(6462), NCVault.s(6463), NCVault.s(6464), NCVault.s(6465), NCVault.s(6466), NCVault.s(6467), NCVault.s(6468), NCVault.s(6469), NCVault.s(6470), NCVault.s(6471), NCVault.s(6472), NCVault.s(6473), NCVault.s(6474), NCVault.s(6475), NCVault.s(6476), NCVault.s(6477), NCVault.s(6478), NCVault.s(6479), NCVault.s(6480), NCVault.s(6481), NCVault.s(6482), NCVault.s(6483), NCVault.s(6484), NCVault.s(6485), NCVault.s(6486), NCVault.s(6487), NCVault.s(6488), NCVault.s(6489), NCVault.s(6490), NCVault.s(6491), NCVault.s(6492), NCVault.s(6493), NCVault.s(6494), NCVault.s(6495), NCVault.s(6496), NCVault.s(6497), NCVault.s(6498), NCVault.s(6499), NCVault.s(6500), NCVault.s(6501), NCVault.s(6502), NCVault.s(6503), NCVault.s(6504), NCVault.s(6505), NCVault.s(6506), NCVault.s(6507), NCVault.s(6508), NCVault.s(6509), NCVault.s(6510), NCVault.s(6511), NCVault.s(6512), NCVault.s(6513), NCVault.s(6514), NCVault.s(6515), NCVault.s(6516), NCVault.s(6517), NCVault.s(6518), NCVault.s(6519), NCVault.s(6520), NCVault.s(6521), NCVault.s(6522), NCVault.s(6523), NCVault.s(6524), NCVault.s(6525), NCVault.s(6526), NCVault.s(6527), NCVault.s(6528), NCVault.s(6529), NCVault.s(6530), NCVault.s(6531), NCVault.s(6532), NCVault.s(6533), NCVault.s(6534), NCVault.s(6535), NCVault.s(6536), NCVault.s(6537), NCVault.s(6538), NCVault.s(6539), NCVault.s(6540), NCVault.s(6541), NCVault.s(6542), NCVault.s(6543), NCVault.s(6544), NCVault.s(6545), NCVault.s(6546), NCVault.s(6547), NCVault.s(6548), NCVault.s(6549), NCVault.s(6550), NCVault.s(6551), NCVault.s(6552), NCVault.s(6553), NCVault.s(6554), NCVault.s(6555), NCVault.s(6556), NCVault.s(6557), NCVault.s(6558), NCVault.s(6559), NCVault.s(6560), NCVault.s(6561), NCVault.s(6562), NCVault.s(6563), NCVault.s(6564), NCVault.s(6565), NCVault.s(6566), NCVault.s(6567), NCVault.s(6568), NCVault.s(6569), NCVault.s(6570), NCVault.s(6571), NCVault.s(6572), NCVault.s(6573), NCVault.s(6574), NCVault.s(6575), NCVault.s(6576), NCVault.s(6577), NCVault.s(6578), NCVault.s(6579), NCVault.s(6580), NCVault.s(6581), NCVault.s(6582), NCVault.s(6583), NCVault.s(6584), NCVault.s(6585), NCVault.s(6586), NCVault.s(6587), NCVault.s(6588), NCVault.s(6589), NCVault.s(6590), NCVault.s(6591), NCVault.s(6592), NCVault.s(6593), NCVault.s(6594), NCVault.s(6595), NCVault.s(6596), NCVault.s(6597), NCVault.s(6598), NCVault.s(6599), NCVault.s(6600), NCVault.s(6601), NCVault.s(6602), NCVault.s(6603), NCVault.s(6604), NCVault.s(6605), NCVault.s(6606), NCVault.s(6607), NCVault.s(6608), NCVault.s(6609), NCVault.s(6610), NCVault.s(6611), NCVault.s(6612), NCVault.s(6613), NCVault.s(6614), NCVault.s(6615), NCVault.s(6616), NCVault.s(6617), NCVault.s(6618), NCVault.s(6619), NCVault.s(6620), NCVault.s(6621), NCVault.s(6622), NCVault.s(6623), NCVault.s(6624), NCVault.s(6625), NCVault.s(6626), NCVault.s(6627), NCVault.s(6628), NCVault.s(6629), NCVault.s(6630), NCVault.s(6631), NCVault.s(6632), NCVault.s(6633), NCVault.s(6634), NCVault.s(6635), NCVault.s(6636), NCVault.s(6637), NCVault.s(6638), NCVault.s(6639), NCVault.s(6640), NCVault.s(6641), NCVault.s(6642), NCVault.s(6643), NCVault.s(6644), NCVault.s(6645), NCVault.s(6646), NCVault.s(6647), NCVault.s(6648), NCVault.s(6649), NCVault.s(6650), NCVault.s(6651), NCVault.s(6652), NCVault.s(6653), NCVault.s(6654), NCVault.s(6655), NCVault.s(6656), NCVault.s(6657), NCVault.s(6658), NCVault.s(6659), NCVault.s(6660), NCVault.s(6661), NCVault.s(6662), NCVault.s(6663), NCVault.s(6664), NCVault.s(6665), NCVault.s(6666), NCVault.s(6667), NCVault.s(6668), NCVault.s(6669), NCVault.s(6670), NCVault.s(6671), NCVault.s(6672), NCVault.s(6673), NCVault.s(6674), NCVault.s(6675), NCVault.s(6676), NCVault.s(6677), NCVault.s(6678), NCVault.s(6679), NCVault.s(6680), NCVault.s(6681), NCVault.s(6682), NCVault.s(6683), NCVault.s(6684), NCVault.s(6685), NCVault.s(6686), NCVault.s(6687), NCVault.s(6688), NCVault.s(6689), NCVault.s(6690), NCVault.s(6691), NCVault.s(6692), NCVault.s(6693), NCVault.s(6694), NCVault.s(6695), NCVault.s(6696), NCVault.s(6697), NCVault.s(6698), NCVault.s(6699), NCVault.s(6700), NCVault.s(6701), NCVault.s(6702), NCVault.s(6703), NCVault.s(6704), NCVault.s(6705), NCVault.s(6706), NCVault.s(6707), NCVault.s(6708), NCVault.s(6709), NCVault.s(6710), NCVault.s(6711), NCVault.s(6712), NCVault.s(6713), NCVault.s(6714), NCVault.s(6715), NCVault.s(6716), NCVault.s(6717), NCVault.s(6718), NCVault.s(6719), NCVault.s(6720), NCVault.s(6721), NCVault.s(6722), NCVault.s(6723), NCVault.s(6724), NCVault.s(6725), NCVault.s(6726), NCVault.s(6727), NCVault.s(6728), NCVault.s(6729), NCVault.s(6730), NCVault.s(6731), NCVault.s(6732), NCVault.s(6733), NCVault.s(6734), NCVault.s(6735), NCVault.s(6736), NCVault.s(6737), NCVault.s(6738), NCVault.s(6739), NCVault.s(6740), NCVault.s(6741), NCVault.s(6742), NCVault.s(6743), NCVault.s(6744), NCVault.s(6745), NCVault.s(6746), NCVault.s(6747), NCVault.s(6748), NCVault.s(6749), NCVault.s(6750), NCVault.s(6751), NCVault.s(6752), NCVault.s(6753), NCVault.s(6754), NCVault.s(6755), NCVault.s(6756), NCVault.s(6757), NCVault.s(6758), NCVault.s(6759), NCVault.s(6760), NCVault.s(6761), NCVault.s(6762), NCVault.s(6763), NCVault.s(6764), NCVault.s(6765), NCVault.s(6766), NCVault.s(6767), NCVault.s(6768), NCVault.s(6769), NCVault.s(6770), NCVault.s(6771), NCVault.s(6772), NCVault.s(6773), NCVault.s(6774), NCVault.s(6775), NCVault.s(6776), NCVault.s(6777), NCVault.s(6778), NCVault.s(6779), NCVault.s(6780), NCVault.s(6781), NCVault.s(6782), NCVault.s(6783), NCVault.s(6784), NCVault.s(6785), NCVault.s(6786), NCVault.s(6787), NCVault.s(6788), NCVault.s(6789), NCVault.s(6790), NCVault.s(6791), NCVault.s(6792), NCVault.s(6793), NCVault.s(6794), NCVault.s(6795), NCVault.s(6796), NCVault.s(6797), NCVault.s(6798), NCVault.s(6799), NCVault.s(6800), NCVault.s(6801), NCVault.s(6802), NCVault.s(6803), NCVault.s(6804), NCVault.s(6805), NCVault.s(6806), NCVault.s(6807), NCVault.s(6808), NCVault.s(6809), NCVault.s(6810), NCVault.s(6811), NCVault.s(6812), NCVault.s(6813), NCVault.s(6814), NCVault.s(6815), NCVault.s(6816), NCVault.s(6817), NCVault.s(6818), NCVault.s(6819), NCVault.s(6820), NCVault.s(6821), NCVault.s(6822), NCVault.s(6823), NCVault.s(6824), NCVault.s(6825), NCVault.s(6826), NCVault.s(6827), NCVault.s(6828), NCVault.s(6829), NCVault.s(6830), NCVault.s(6831), NCVault.s(6832), NCVault.s(6833), NCVault.s(6834), NCVault.s(6835), NCVault.s(6836), NCVault.s(6837), NCVault.s(6838), NCVault.s(6839), NCVault.s(6840), NCVault.s(6841), NCVault.s(6842), NCVault.s(6843), NCVault.s(6844), NCVault.s(6845), NCVault.s(6846), NCVault.s(6847), NCVault.s(6848), NCVault.s(6849), NCVault.s(6850), NCVault.s(6851), NCVault.s(6852), NCVault.s(6853), NCVault.s(6854), NCVault.s(6855), NCVault.s(6856), NCVault.s(6857), NCVault.s(6858), NCVault.s(6859), NCVault.s(6860), NCVault.s(6861), NCVault.s(6862), NCVault.s(6863), NCVault.s(6864), NCVault.s(6865), NCVault.s(6866), NCVault.s(6867), NCVault.s(6868), NCVault.s(6869), NCVault.s(6870), NCVault.s(6871), NCVault.s(6872), NCVault.s(6873), NCVault.s(6874), NCVault.s(6875), NCVault.s(6876), NCVault.s(6877), NCVault.s(6878), NCVault.s(6879), NCVault.s(6880), NCVault.s(6881), NCVault.s(6882), NCVault.s(6883), NCVault.s(6884), NCVault.s(6885), NCVault.s(6886), NCVault.s(6887), NCVault.s(6888), NCVault.s(6889), NCVault.s(6890), NCVault.s(6891), NCVault.s(6892), NCVault.s(6893), NCVault.s(6894), NCVault.s(6895), NCVault.s(6896), NCVault.s(6897), NCVault.s(6898), NCVault.s(6899), NCVault.s(6900), NCVault.s(6901), NCVault.s(6902), NCVault.s(6903), NCVault.s(6904), NCVault.s(6905), NCVault.s(6906), NCVault.s(6907), NCVault.s(6908), NCVault.s(6909), NCVault.s(6910), NCVault.s(6911), NCVault.s(6912), NCVault.s(6913), NCVault.s(6914), NCVault.s(6915), NCVault.s(6916), NCVault.s(6917), NCVault.s(6918), NCVault.s(6919), NCVault.s(6920), NCVault.s(6921), NCVault.s(6922), NCVault.s(6923), NCVault.s(6924), NCVault.s(6925), NCVault.s(6926), NCVault.s(6927), NCVault.s(6928), NCVault.s(6929), NCVault.s(6930), NCVault.s(6931), NCVault.s(6932), NCVault.s(6933), NCVault.s(6934), NCVault.s(6935), NCVault.s(6936), NCVault.s(6937), NCVault.s(6938), NCVault.s(6939), NCVault.s(6940), NCVault.s(6941), NCVault.s(6942), NCVault.s(6943), NCVault.s(6944), NCVault.s(6945), NCVault.s(6946), NCVault.s(6947), NCVault.s(6948), NCVault.s(6949), NCVault.s(6950), NCVault.s(6951), NCVault.s(6952), NCVault.s(6953), NCVault.s(6954), NCVault.s(6955), NCVault.s(6956), NCVault.s(6957), NCVault.s(6958), NCVault.s(6959), NCVault.s(6960), NCVault.s(6961), NCVault.s(6962), NCVault.s(6963), NCVault.s(6964), NCVault.s(6965), NCVault.s(6966), NCVault.s(6967), NCVault.s(6968), NCVault.s(6969), NCVault.s(6970), NCVault.s(6971), NCVault.s(6972), NCVault.s(6973), NCVault.s(6974), NCVault.s(6975), NCVault.s(6976), NCVault.s(6977), NCVault.s(6978), NCVault.s(6979), NCVault.s(6980), NCVault.s(6981), NCVault.s(6982), NCVault.s(6983), NCVault.s(6984), NCVault.s(6985), NCVault.s(6986), NCVault.s(6987), NCVault.s(6988), NCVault.s(6989), NCVault.s(6990), NCVault.s(6991), NCVault.s(6992), NCVault.s(6993), NCVault.s(6994), NCVault.s(6995), NCVault.s(6996), NCVault.s(6997), NCVault.s(6998), NCVault.s(6999), NCVault.s(7000), NCVault.s(7001), NCVault.s(7002), NCVault.s(7003), NCVault.s(7004), NCVault.s(7005), NCVault.s(7006), NCVault.s(7007), NCVault.s(7008), NCVault.s(7009), NCVault.s(7010), NCVault.s(7011), NCVault.s(7012), NCVault.s(7013), NCVault.s(7014), NCVault.s(7015), NCVault.s(7016), NCVault.s(7017), NCVault.s(7018), NCVault.s(7019), NCVault.s(7020), NCVault.s(7021), NCVault.s(7022), NCVault.s(7023), NCVault.s(7024), NCVault.s(7025), NCVault.s(7026), NCVault.s(7027), NCVault.s(7028), NCVault.s(7029), NCVault.s(7030), NCVault.s(7031), NCVault.s(7032), NCVault.s(7033), NCVault.s(7034), NCVault.s(7035), NCVault.s(7036), NCVault.s(7037), NCVault.s(7038), NCVault.s(7039), NCVault.s(7040), NCVault.s(7041), NCVault.s(7042), NCVault.s(7043), NCVault.s(7044), NCVault.s(7045), NCVault.s(7046), NCVault.s(7047), NCVault.s(7048), NCVault.s(7049), NCVault.s(7050), NCVault.s(7051), NCVault.s(7052), NCVault.s(7053), NCVault.s(7054), NCVault.s(7055), NCVault.s(7056), NCVault.s(7057), NCVault.s(7058), NCVault.s(7059), NCVault.s(7060), NCVault.s(7061), NCVault.s(7062), NCVault.s(7063), NCVault.s(7064), NCVault.s(7065), NCVault.s(7066), NCVault.s(7067), NCVault.s(7068), NCVault.s(7069), NCVault.s(7070), NCVault.s(7071), NCVault.s(7072), NCVault.s(7073), NCVault.s(7074), NCVault.s(7075), NCVault.s(7076), NCVault.s(7077), NCVault.s(7078), NCVault.s(7079), NCVault.s(7080), NCVault.s(7081), NCVault.s(7082), NCVault.s(7083), NCVault.s(7084), NCVault.s(7085), NCVault.s(7086), NCVault.s(7087), NCVault.s(7088), NCVault.s(7089), NCVault.s(7090), NCVault.s(7091), NCVault.s(7092), NCVault.s(7093), NCVault.s(7094), NCVault.s(7095), NCVault.s(7096), NCVault.s(7097), NCVault.s(7098), NCVault.s(7099), NCVault.s(7100), NCVault.s(7101), NCVault.s(7102), NCVault.s(7103), NCVault.s(7104), NCVault.s(7105), NCVault.s(7106), NCVault.s(7107), NCVault.s(7108), NCVault.s(7109), NCVault.s(7110), NCVault.s(7111), NCVault.s(7112), NCVault.s(7113), NCVault.s(7114), NCVault.s(7115), NCVault.s(7116), NCVault.s(7117), NCVault.s(7118), NCVault.s(7119), NCVault.s(7120), NCVault.s(7121), NCVault.s(7122), NCVault.s(7123), NCVault.s(7124), NCVault.s(7125), NCVault.s(7126), NCVault.s(7127), NCVault.s(7128), NCVault.s(7129), NCVault.s(7130), NCVault.s(7131), NCVault.s(7132), NCVault.s(7133), NCVault.s(7134), NCVault.s(7135), NCVault.s(7136), NCVault.s(7137), NCVault.s(7138), NCVault.s(7139), NCVault.s(7140), NCVault.s(7141), NCVault.s(7142), NCVault.s(7143), NCVault.s(7144), NCVault.s(7145), NCVault.s(7146), NCVault.s(7147), NCVault.s(7148), NCVault.s(7149), NCVault.s(7150), NCVault.s(7151), NCVault.s(7152), NCVault.s(7153), NCVault.s(7154), NCVault.s(7155), NCVault.s(7156), NCVault.s(7157), NCVault.s(7158), NCVault.s(7159), NCVault.s(7160), NCVault.s(7161), NCVault.s(7162), NCVault.s(7163), NCVault.s(7164), NCVault.s(7165), NCVault.s(7166), NCVault.s(7167), NCVault.s(7168), NCVault.s(7169), NCVault.s(7170), NCVault.s(7171), NCVault.s(7172), NCVault.s(7173), NCVault.s(7174), NCVault.s(7175), NCVault.s(7176), NCVault.s(7177), NCVault.s(7178), NCVault.s(7179), NCVault.s(7180), NCVault.s(7181), NCVault.s(7182), NCVault.s(7183), NCVault.s(7184), NCVault.s(7185), NCVault.s(7186), NCVault.s(7187), NCVault.s(7188), NCVault.s(7189), NCVault.s(7190), NCVault.s(7191), NCVault.s(7192), NCVault.s(7193), NCVault.s(7194), NCVault.s(7195), NCVault.s(7196), NCVault.s(7197), NCVault.s(7198), NCVault.s(7199), NCVault.s(7200), NCVault.s(7201), NCVault.s(7202), NCVault.s(7203), NCVault.s(7204), NCVault.s(7205), NCVault.s(7206), NCVault.s(7207), NCVault.s(7208), NCVault.s(7209), NCVault.s(7210), NCVault.s(7211), NCVault.s(7212), NCVault.s(7213), NCVault.s(7214), NCVault.s(7215), NCVault.s(7216), NCVault.s(7217), NCVault.s(7218), NCVault.s(7219), NCVault.s(7220), NCVault.s(7221), NCVault.s(7222), NCVault.s(7223), NCVault.s(7224), NCVault.s(7225), NCVault.s(7226), NCVault.s(7227), NCVault.s(7228), NCVault.s(7229), NCVault.s(7230), NCVault.s(7231), NCVault.s(7232), NCVault.s(7233), NCVault.s(7234), NCVault.s(7235), NCVault.s(7236), NCVault.s(7237), NCVault.s(7238), NCVault.s(7239), NCVault.s(7240), NCVault.s(7241), NCVault.s(7242), NCVault.s(7243), NCVault.s(7244), NCVault.s(7245), NCVault.s(7246), NCVault.s(7247), NCVault.s(7248), NCVault.s(7249), NCVault.s(7250), NCVault.s(7251), NCVault.s(7252), NCVault.s(7253), NCVault.s(7254), NCVault.s(7255), NCVault.s(7256), NCVault.s(7257), NCVault.s(7258), NCVault.s(7259), NCVault.s(7260), NCVault.s(7261), NCVault.s(7262), NCVault.s(7263), NCVault.s(7264), NCVault.s(7265), NCVault.s(7266), NCVault.s(7267), NCVault.s(7268), NCVault.s(7269), NCVault.s(7270), NCVault.s(7271), NCVault.s(7272), NCVault.s(7273), NCVault.s(7274), NCVault.s(7275), NCVault.s(7276), NCVault.s(7277), NCVault.s(7278), NCVault.s(7279), NCVault.s(7280), NCVault.s(7281), NCVault.s(7282), NCVault.s(7283), NCVault.s(7284), NCVault.s(7285), NCVault.s(7286), NCVault.s(7287), NCVault.s(7288), NCVault.s(7289), NCVault.s(7290), NCVault.s(7291), NCVault.s(7292), NCVault.s(7293), NCVault.s(7294), NCVault.s(7295), NCVault.s(7296), NCVault.s(7297), NCVault.s(7298), NCVault.s(7299), NCVault.s(7300), NCVault.s(7301), NCVault.s(7302), NCVault.s(7303), NCVault.s(7304), NCVault.s(7305), NCVault.s(7306), NCVault.s(7307), NCVault.s(7308), NCVault.s(7309), NCVault.s(7310), NCVault.s(7311), NCVault.s(7312), NCVault.s(7313), NCVault.s(7314), NCVault.s(7315), NCVault.s(7316), NCVault.s(7317), NCVault.s(7318), NCVault.s(7319), NCVault.s(7320), NCVault.s(7321), NCVault.s(7322), NCVault.s(7323), NCVault.s(7324), NCVault.s(7325), NCVault.s(7326), NCVault.s(7327), NCVault.s(7328), NCVault.s(7329), NCVault.s(7330), NCVault.s(7331), NCVault.s(7332), NCVault.s(7333), NCVault.s(7334), NCVault.s(7335), NCVault.s(7336), NCVault.s(7337), NCVault.s(7338), NCVault.s(7339), NCVault.s(7340), NCVault.s(7341), NCVault.s(7342), NCVault.s(7343), NCVault.s(7344), NCVault.s(7345), NCVault.s(7346), NCVault.s(7347), NCVault.s(7348), NCVault.s(7349), NCVault.s(7350), NCVault.s(7351), NCVault.s(7352), NCVault.s(7353), NCVault.s(7354), NCVault.s(7355), NCVault.s(7356), NCVault.s(7357), NCVault.s(7358), NCVault.s(7359), NCVault.s(7360), NCVault.s(7361), NCVault.s(7362), NCVault.s(7363), NCVault.s(7364), NCVault.s(7365), NCVault.s(7366), NCVault.s(7367), NCVault.s(7368), NCVault.s(7369), NCVault.s(7370), NCVault.s(7371), NCVault.s(7372), NCVault.s(7373), NCVault.s(7374), NCVault.s(7375), NCVault.s(7376), NCVault.s(7377), NCVault.s(7378), NCVault.s(7379), NCVault.s(7380), NCVault.s(7381), NCVault.s(7382), NCVault.s(7383), NCVault.s(7384), NCVault.s(7385), NCVault.s(7386), NCVault.s(7387), NCVault.s(7388), NCVault.s(7389), NCVault.s(7390), NCVault.s(7391), NCVault.s(7392), NCVault.s(7393), NCVault.s(7394), NCVault.s(7395), NCVault.s(7396), NCVault.s(7397), NCVault.s(7398), NCVault.s(7399), NCVault.s(7400), NCVault.s(7401), NCVault.s(7402), NCVault.s(7403), NCVault.s(7404), NCVault.s(7405), NCVault.s(7406), NCVault.s(7407), NCVault.s(7408), NCVault.s(7409), NCVault.s(7410), NCVault.s(7411), NCVault.s(7412), NCVault.s(7413), NCVault.s(7414), NCVault.s(7415), NCVault.s(7416), NCVault.s(7417), NCVault.s(7418), NCVault.s(7419), NCVault.s(7420), NCVault.s(7421), NCVault.s(7422), NCVault.s(7423), NCVault.s(7424), NCVault.s(7425), NCVault.s(7426), NCVault.s(7427), NCVault.s(7428), NCVault.s(7429), NCVault.s(7430), NCVault.s(7431), NCVault.s(7432), NCVault.s(7433), NCVault.s(7434), NCVault.s(7435), NCVault.s(7436), NCVault.s(7437), NCVault.s(7438), NCVault.s(7439), NCVault.s(7440), NCVault.s(7441), NCVault.s(7442), NCVault.s(7443), NCVault.s(7444), NCVault.s(7445), NCVault.s(7446), NCVault.s(7447), NCVault.s(7448), NCVault.s(7449), NCVault.s(7450), NCVault.s(7451), NCVault.s(7452), NCVault.s(7453), NCVault.s(7454), NCVault.s(7455), NCVault.s(7456), NCVault.s(7457), NCVault.s(7458), NCVault.s(7459), NCVault.s(7460), NCVault.s(7461), NCVault.s(7462), NCVault.s(7463), NCVault.s(7464), NCVault.s(7465), NCVault.s(7466), NCVault.s(7467), NCVault.s(7468), NCVault.s(7469), NCVault.s(7470), NCVault.s(7471), NCVault.s(7472), NCVault.s(7473), NCVault.s(7474), NCVault.s(7475), NCVault.s(7476), NCVault.s(7477), NCVault.s(7478), NCVault.s(7479), NCVault.s(7480), NCVault.s(7481), NCVault.s(7482), NCVault.s(7483), NCVault.s(7484), NCVault.s(7485), NCVault.s(7486), NCVault.s(7487), NCVault.s(7488), NCVault.s(7489), NCVault.s(7490), NCVault.s(7491), NCVault.s(7492), NCVault.s(7493), NCVault.s(7494), NCVault.s(7495), NCVault.s(7496), NCVault.s(7497), NCVault.s(7498), NCVault.s(7499), NCVault.s(7500), NCVault.s(7501), NCVault.s(7502), NCVault.s(7503), NCVault.s(7504), NCVault.s(7505), NCVault.s(7506), NCVault.s(7507), NCVault.s(7508), NCVault.s(7509), NCVault.s(7510), NCVault.s(7511), NCVault.s(7512), NCVault.s(7513), NCVault.s(7514), NCVault.s(7515), NCVault.s(7516), NCVault.s(7517), NCVault.s(7518), NCVault.s(7519), NCVault.s(7520), NCVault.s(7521), NCVault.s(7522), NCVault.s(7523), NCVault.s(7524), NCVault.s(7525), NCVault.s(7526), NCVault.s(7527), NCVault.s(7528), NCVault.s(7529), NCVault.s(7530), NCVault.s(7531), NCVault.s(7532), NCVault.s(7533), NCVault.s(7534), NCVault.s(7535), NCVault.s(7536), NCVault.s(7537), NCVault.s(7538), NCVault.s(7539), NCVault.s(7540), NCVault.s(7541), NCVault.s(7542), NCVault.s(7543), NCVault.s(7544), NCVault.s(7545), NCVault.s(7546), NCVault.s(7547), NCVault.s(7548), NCVault.s(7549), NCVault.s(7550), NCVault.s(7551), NCVault.s(7552), NCVault.s(7553), NCVault.s(7554), NCVault.s(7555), NCVault.s(7556), NCVault.s(7557), NCVault.s(7558), NCVault.s(7559), NCVault.s(7560), NCVault.s(7561), NCVault.s(7562), NCVault.s(7563), NCVault.s(7564), NCVault.s(7565), NCVault.s(7566), NCVault.s(7567), NCVault.s(7568), NCVault.s(7569), NCVault.s(7570), NCVault.s(7571), NCVault.s(7572), NCVault.s(7573), NCVault.s(7574), NCVault.s(7575), NCVault.s(7576), NCVault.s(7577), NCVault.s(7578), NCVault.s(7579), NCVault.s(7580), NCVault.s(7581), NCVault.s(7582), NCVault.s(7583), NCVault.s(7584), NCVault.s(7585), NCVault.s(7586), NCVault.s(7587), NCVault.s(7588), NCVault.s(7589), NCVault.s(7590), NCVault.s(7591), NCVault.s(7592), NCVault.s(7593), NCVault.s(7594), NCVault.s(7595), NCVault.s(7596), NCVault.s(7597), NCVault.s(7598), NCVault.s(7599), NCVault.s(7600), NCVault.s(7601), NCVault.s(7602), NCVault.s(7603), NCVault.s(7604), NCVault.s(7605), NCVault.s(7606), NCVault.s(7607), NCVault.s(7608), NCVault.s(7609), NCVault.s(7610), NCVault.s(7611), NCVault.s(7612), NCVault.s(7613), NCVault.s(7614), NCVault.s(7615), NCVault.s(7616), NCVault.s(7617), NCVault.s(7618), NCVault.s(7619), NCVault.s(7620), NCVault.s(7621), NCVault.s(7622), NCVault.s(7623), NCVault.s(7624), NCVault.s(7625), NCVault.s(7626), NCVault.s(7627), NCVault.s(7628), NCVault.s(7629), NCVault.s(7630), NCVault.s(7631), NCVault.s(7632), NCVault.s(7633), NCVault.s(7634), NCVault.s(7635), NCVault.s(7636), NCVault.s(7637), NCVault.s(7638), NCVault.s(7639), NCVault.s(7640), NCVault.s(7641), NCVault.s(7642), NCVault.s(7643), NCVault.s(7644), NCVault.s(7645), NCVault.s(7646), NCVault.s(7647), NCVault.s(7648), NCVault.s(7649), NCVault.s(7650), NCVault.s(7651), NCVault.s(7652), NCVault.s(7653), NCVault.s(7654), NCVault.s(7655), NCVault.s(7656), NCVault.s(7657), NCVault.s(7658), NCVault.s(7659), NCVault.s(7660), NCVault.s(7661), NCVault.s(7662), NCVault.s(7663), NCVault.s(7664), NCVault.s(7665), NCVault.s(7666), NCVault.s(7667), NCVault.s(7668), NCVault.s(7669), NCVault.s(7670), NCVault.s(7671), NCVault.s(7672), NCVault.s(7673), NCVault.s(7674), NCVault.s(7675), NCVault.s(7676), NCVault.s(7677), NCVault.s(7678), NCVault.s(7679), NCVault.s(7680), NCVault.s(7681), NCVault.s(7682), NCVault.s(7683), NCVault.s(7684), NCVault.s(7685), NCVault.s(7686), NCVault.s(7687), NCVault.s(7688), NCVault.s(7689), NCVault.s(7690), NCVault.s(7691), NCVault.s(7692), NCVault.s(7693), NCVault.s(7694), NCVault.s(7695), NCVault.s(7696), NCVault.s(7697), NCVault.s(7698), NCVault.s(7699), NCVault.s(7700), NCVault.s(7701), NCVault.s(7702), NCVault.s(7703), NCVault.s(7704), NCVault.s(7705), NCVault.s(7706), NCVault.s(7707), NCVault.s(7708), NCVault.s(7709), NCVault.s(7710), NCVault.s(7711), NCVault.s(7712), NCVault.s(7713), NCVault.s(7714), NCVault.s(7715), NCVault.s(7716), NCVault.s(7717), NCVault.s(7718), NCVault.s(7719), NCVault.s(7720), NCVault.s(7721), NCVault.s(7722), NCVault.s(7723), NCVault.s(7724), NCVault.s(7725), NCVault.s(7726), NCVault.s(7727), NCVault.s(7728), NCVault.s(7729), NCVault.s(7730), NCVault.s(7731), NCVault.s(7732), NCVault.s(7733), NCVault.s(7734), NCVault.s(7735), NCVault.s(7736), NCVault.s(7737), NCVault.s(7738), NCVault.s(7739), NCVault.s(7740), NCVault.s(7741), NCVault.s(7742), NCVault.s(7743), NCVault.s(7744), NCVault.s(7745), NCVault.s(7746), NCVault.s(7747), NCVault.s(7748), NCVault.s(7749), NCVault.s(7750), NCVault.s(7751), NCVault.s(7752), NCVault.s(7753), NCVault.s(7754), NCVault.s(7755), NCVault.s(7756), NCVault.s(7757), NCVault.s(7758), NCVault.s(7759), NCVault.s(7760), NCVault.s(7761), NCVault.s(7762), NCVault.s(7763), NCVault.s(7764), NCVault.s(7765), NCVault.s(7766), NCVault.s(7767), NCVault.s(7768), NCVault.s(7769), NCVault.s(7770), NCVault.s(7771), NCVault.s(7772), NCVault.s(7773), NCVault.s(7774), NCVault.s(7775), NCVault.s(7776), NCVault.s(7777), NCVault.s(7778), NCVault.s(7779), NCVault.s(7780), NCVault.s(7781), NCVault.s(7782), NCVault.s(7783), NCVault.s(7784), NCVault.s(7785), NCVault.s(7786), NCVault.s(7787), NCVault.s(7788), NCVault.s(7789), NCVault.s(7790), NCVault.s(7791), NCVault.s(7792), NCVault.s(7793), NCVault.s(7794), NCVault.s(7795), NCVault.s(7796), NCVault.s(7797), NCVault.s(7798), NCVault.s(7799), NCVault.s(7800), NCVault.s(7801), NCVault.s(7802), NCVault.s(7803), NCVault.s(7804), NCVault.s(7805), NCVault.s(7806), NCVault.s(7807), NCVault.s(7808), NCVault.s(7809), NCVault.s(7810), NCVault.s(7811), NCVault.s(7812), NCVault.s(7813), NCVault.s(7814), NCVault.s(7815), NCVault.s(7816), NCVault.s(7817), NCVault.s(7818), NCVault.s(7819), NCVault.s(7820), NCVault.s(7821), NCVault.s(7822), NCVault.s(7823), NCVault.s(7824), NCVault.s(7825), NCVault.s(7826), NCVault.s(7827), NCVault.s(7828), NCVault.s(7829), NCVault.s(7830), NCVault.s(7831), NCVault.s(7832), NCVault.s(7833), NCVault.s(7834), NCVault.s(7835), NCVault.s(7836), NCVault.s(7837), NCVault.s(7838), NCVault.s(7839), NCVault.s(7840), NCVault.s(7841), NCVault.s(7842), NCVault.s(7843), NCVault.s(7844), NCVault.s(7845), NCVault.s(7846), NCVault.s(7847), NCVault.s(7848), NCVault.s(7849), NCVault.s(7850), NCVault.s(7851), NCVault.s(7852), NCVault.s(7853), NCVault.s(7854), NCVault.s(7855), NCVault.s(7856), NCVault.s(7857), NCVault.s(7858), NCVault.s(7859), NCVault.s(7860), NCVault.s(7861), NCVault.s(7862), NCVault.s(7863), NCVault.s(7864), NCVault.s(7865), NCVault.s(7866), NCVault.s(7867), NCVault.s(7868), NCVault.s(7869), NCVault.s(7870), NCVault.s(7871), NCVault.s(7872), NCVault.s(7873), NCVault.s(7874), NCVault.s(7875), NCVault.s(7876), NCVault.s(7877), NCVault.s(7878), NCVault.s(7879), NCVault.s(7880), NCVault.s(7881), NCVault.s(7882), NCVault.s(7883), NCVault.s(7884), NCVault.s(7885), NCVault.s(7886), NCVault.s(7887), NCVault.s(7888), NCVault.s(7889), NCVault.s(7890), NCVault.s(7891), NCVault.s(7892), NCVault.s(7893), NCVault.s(7894), NCVault.s(7895), NCVault.s(7896), NCVault.s(7897), NCVault.s(7898), NCVault.s(7899), NCVault.s(7900), NCVault.s(7901), NCVault.s(7902), NCVault.s(7903), NCVault.s(7904), NCVault.s(7905), NCVault.s(7906), NCVault.s(7907), NCVault.s(7908), NCVault.s(7909), NCVault.s(7910), NCVault.s(7911), NCVault.s(7912), NCVault.s(7913), NCVault.s(7914), NCVault.s(7915), NCVault.s(7916), NCVault.s(7917), NCVault.s(7918), NCVault.s(7919), NCVault.s(7920), NCVault.s(7921), NCVault.s(7922), NCVault.s(7923), NCVault.s(7924), NCVault.s(7925), NCVault.s(7926), NCVault.s(7927), NCVault.s(7928), NCVault.s(7929), NCVault.s(7930), NCVault.s(7931), NCVault.s(7932), NCVault.s(7933), NCVault.s(7934), NCVault.s(7935), NCVault.s(7936), NCVault.s(7937), NCVault.s(7938), NCVault.s(7939), NCVault.s(7940), NCVault.s(7941), NCVault.s(7942), NCVault.s(7943), NCVault.s(7944), NCVault.s(7945), NCVault.s(7946), NCVault.s(7947), NCVault.s(7948), NCVault.s(7949), NCVault.s(7950), NCVault.s(7951), NCVault.s(7952), NCVault.s(7953), NCVault.s(7954), NCVault.s(7955), NCVault.s(7956), NCVault.s(7957), NCVault.s(7958), NCVault.s(7959), NCVault.s(7960), NCVault.s(7961), NCVault.s(7962), NCVault.s(7963), NCVault.s(7964), NCVault.s(7965), NCVault.s(7966), NCVault.s(7967), NCVault.s(7968), NCVault.s(7969), NCVault.s(7970), NCVault.s(7971), NCVault.s(7972), NCVault.s(7973), NCVault.s(7974), NCVault.s(7975), NCVault.s(7976), NCVault.s(7977), NCVault.s(7978), NCVault.s(7979), NCVault.s(7980), NCVault.s(7981), NCVault.s(7982), NCVault.s(7983), NCVault.s(7984), NCVault.s(7985), NCVault.s(7986), NCVault.s(7987), NCVault.s(7988), NCVault.s(7989), NCVault.s(7990), NCVault.s(7991), NCVault.s(7992), NCVault.s(7993), NCVault.s(7994), NCVault.s(7995), NCVault.s(7996), NCVault.s(7997), NCVault.s(7998), NCVault.s(7999), NCVault.s(8000), NCVault.s(8001), NCVault.s(8002), NCVault.s(8003), NCVault.s(8004), NCVault.s(8005), NCVault.s(8006), NCVault.s(8007), NCVault.s(8008), NCVault.s(8009), NCVault.s(8010), NCVault.s(8011), NCVault.s(8012), NCVault.s(8013), NCVault.s(8014), NCVault.s(8015), NCVault.s(8016), NCVault.s(8017), NCVault.s(8018), NCVault.s(8019), NCVault.s(8020), NCVault.s(8021), NCVault.s(8022), NCVault.s(8023), NCVault.s(8024), NCVault.s(8025), NCVault.s(8026), NCVault.s(8027), NCVault.s(8028), NCVault.s(8029), NCVault.s(8030), NCVault.s(8031), NCVault.s(8032), NCVault.s(8033), NCVault.s(8034), NCVault.s(8035), NCVault.s(8036), NCVault.s(8037), NCVault.s(8038), NCVault.s(8039), NCVault.s(8040), NCVault.s(8041), NCVault.s(8042), NCVault.s(8043), NCVault.s(8044), NCVault.s(8045), NCVault.s(8046), NCVault.s(8047), NCVault.s(8048), NCVault.s(8049), NCVault.s(8050), NCVault.s(8051), NCVault.s(8052), NCVault.s(8053), NCVault.s(8054), NCVault.s(8055), NCVault.s(8056), NCVault.s(8057), NCVault.s(8058), NCVault.s(8059), NCVault.s(8060), NCVault.s(8061), NCVault.s(8062), NCVault.s(8063), NCVault.s(8064), NCVault.s(8065), NCVault.s(8066), NCVault.s(8067), NCVault.s(8068), NCVault.s(8069), NCVault.s(8070), NCVault.s(8071), NCVault.s(8072), NCVault.s(8073), NCVault.s(8074), NCVault.s(8075), NCVault.s(8076), NCVault.s(8077), NCVault.s(8078), NCVault.s(8079), NCVault.s(8080), NCVault.s(8081), NCVault.s(8082), NCVault.s(8083), NCVault.s(8084), NCVault.s(8085), NCVault.s(8086), NCVault.s(8087), NCVault.s(8088), NCVault.s(8089), NCVault.s(8090), NCVault.s(8091), NCVault.s(8092), NCVault.s(8093), NCVault.s(8094), NCVault.s(8095), NCVault.s(8096), NCVault.s(8097), NCVault.s(8098), NCVault.s(8099), NCVault.s(8100), NCVault.s(8101), NCVault.s(8102), NCVault.s(8103), NCVault.s(8104), NCVault.s(8105), NCVault.s(8106), NCVault.s(8107), NCVault.s(8108), NCVault.s(8109), NCVault.s(8110), NCVault.s(8111), NCVault.s(8112), NCVault.s(8113), NCVault.s(8114), NCVault.s(8115), NCVault.s(8116), NCVault.s(8117), NCVault.s(8118), NCVault.s(8119), NCVault.s(8120), NCVault.s(8121), NCVault.s(8122), NCVault.s(8123), NCVault.s(8124), NCVault.s(8125), NCVault.s(8126), NCVault.s(8127), NCVault.s(8128), NCVault.s(8129), NCVault.s(8130), NCVault.s(8131), NCVault.s(8132), NCVault.s(8133), NCVault.s(8134), NCVault.s(8135), NCVault.s(8136), NCVault.s(8137), NCVault.s(8138), NCVault.s(8139), NCVault.s(8140), NCVault.s(8141), NCVault.s(8142), NCVault.s(8143), NCVault.s(8144), NCVault.s(8145), NCVault.s(8146), NCVault.s(8147), NCVault.s(8148), NCVault.s(8149), NCVault.s(8150), NCVault.s(8151), NCVault.s(8152), NCVault.s(8153), NCVault.s(8154), NCVault.s(8155), NCVault.s(8156), NCVault.s(8157), NCVault.s(8158), NCVault.s(8159), NCVault.s(8160), NCVault.s(8161), NCVault.s(8162), NCVault.s(8163), NCVault.s(8164), NCVault.s(8165), NCVault.s(8166), NCVault.s(8167), NCVault.s(8168), NCVault.s(8169), NCVault.s(8170), NCVault.s(8171), NCVault.s(8172), NCVault.s(8173), NCVault.s(8174), NCVault.s(8175), NCVault.s(8176), NCVault.s(8177), NCVault.s(8178), NCVault.s(8179), NCVault.s(8180), NCVault.s(8181), NCVault.s(8182), NCVault.s(8183), NCVault.s(8184), NCVault.s(8185), NCVault.s(8186), NCVault.s(8187), NCVault.s(8188), NCVault.s(8189), NCVault.s(8190), NCVault.s(8191), NCVault.s(8192), NCVault.s(8193), NCVault.s(8194), NCVault.s(8195), NCVault.s(8196), NCVault.s(8197), NCVault.s(8198), NCVault.s(8199), NCVault.s(8200), NCVault.s(8201), NCVault.s(8202), NCVault.s(8203), NCVault.s(8204), NCVault.s(8205), NCVault.s(8206), NCVault.s(8207), NCVault.s(8208), NCVault.s(8209), NCVault.s(8210), NCVault.s(8211), NCVault.s(8212), NCVault.s(8213), NCVault.s(8214), NCVault.s(8215), NCVault.s(8216), NCVault.s(8217), NCVault.s(8218), NCVault.s(8219), NCVault.s(8220), NCVault.s(8221), NCVault.s(8222), NCVault.s(8223), NCVault.s(8224), NCVault.s(8225), NCVault.s(8226), NCVault.s(8227), NCVault.s(8228), NCVault.s(8229), NCVault.s(8230), NCVault.s(8231), NCVault.s(8232), NCVault.s(8233), NCVault.s(8234), NCVault.s(8235), NCVault.s(8236), NCVault.s(8237), NCVault.s(8238), NCVault.s(8239), NCVault.s(8240), NCVault.s(8241), NCVault.s(8242), NCVault.s(8243), NCVault.s(8244), NCVault.s(8245), NCVault.s(8246), NCVault.s(8247), NCVault.s(8248), NCVault.s(8249), NCVault.s(8250), NCVault.s(8251), NCVault.s(8252), NCVault.s(8253), NCVault.s(8254), NCVault.s(8255), NCVault.s(8256), NCVault.s(8257), NCVault.s(8258), NCVault.s(8259), NCVault.s(8260), NCVault.s(8261), NCVault.s(8262), NCVault.s(8263), NCVault.s(8264), NCVault.s(8265), NCVault.s(8266), NCVault.s(8267), NCVault.s(8268), NCVault.s(8269), NCVault.s(8270), NCVault.s(8271), NCVault.s(8272), NCVault.s(8273), NCVault.s(8274), NCVault.s(8275), NCVault.s(8276), NCVault.s(8277), NCVault.s(8278), NCVault.s(8279), NCVault.s(8280), NCVault.s(8281), NCVault.s(8282), NCVault.s(8283), NCVault.s(8284), NCVault.s(8285), NCVault.s(8286), NCVault.s(8287), NCVault.s(8288), NCVault.s(8289), NCVault.s(8290), NCVault.s(8291), NCVault.s(8292), NCVault.s(8293), NCVault.s(8294), NCVault.s(8295), NCVault.s(8296), NCVault.s(8297), NCVault.s(8298), NCVault.s(8299), NCVault.s(8300), NCVault.s(8301), NCVault.s(8302), NCVault.s(8303), NCVault.s(8304), NCVault.s(8305), NCVault.s(8306), NCVault.s(8307), NCVault.s(8308), NCVault.s(8309), NCVault.s(8310), NCVault.s(8311), NCVault.s(8312), NCVault.s(8313), NCVault.s(8314), NCVault.s(8315), NCVault.s(8316), NCVault.s(8317), NCVault.s(8318), NCVault.s(8319), NCVault.s(8320), NCVault.s(8321), NCVault.s(8322), NCVault.s(8323), NCVault.s(8324), NCVault.s(8325), NCVault.s(8326), NCVault.s(8327), NCVault.s(8328), NCVault.s(8329), NCVault.s(8330), NCVault.s(8331), NCVault.s(8332), NCVault.s(8333), NCVault.s(8334), NCVault.s(8335), NCVault.s(8336), NCVault.s(8337), NCVault.s(8338), NCVault.s(8339), NCVault.s(8340), NCVault.s(8341), NCVault.s(8342), NCVault.s(8343), NCVault.s(8344), NCVault.s(8345), NCVault.s(8346), NCVault.s(8347), NCVault.s(8348), NCVault.s(8349), NCVault.s(8350), NCVault.s(8351), NCVault.s(8352), NCVault.s(8353), NCVault.s(8354), NCVault.s(8355), NCVault.s(8356), NCVault.s(8357), NCVault.s(8358), NCVault.s(8359), NCVault.s(8360), NCVault.s(8361), NCVault.s(8362), NCVault.s(8363), NCVault.s(8364), NCVault.s(8365), NCVault.s(8366), NCVault.s(8367), NCVault.s(8368), NCVault.s(8369), NCVault.s(8370), NCVault.s(8371), NCVault.s(8372), NCVault.s(8373), NCVault.s(8374), NCVault.s(8375), NCVault.s(8376), NCVault.s(8377), NCVault.s(8378), NCVault.s(8379), NCVault.s(8380), NCVault.s(8381), NCVault.s(8382), NCVault.s(8383), NCVault.s(8384), NCVault.s(8385), NCVault.s(8386), NCVault.s(8387), NCVault.s(8388), NCVault.s(8389), NCVault.s(8390), NCVault.s(8391), NCVault.s(8392), NCVault.s(8393), NCVault.s(8394), NCVault.s(8395), NCVault.s(8396), NCVault.s(8397), NCVault.s(8398), NCVault.s(8399), NCVault.s(8400), NCVault.s(8401), NCVault.s(8402), NCVault.s(8403), NCVault.s(8404), NCVault.s(8405), NCVault.s(8406), NCVault.s(8407), NCVault.s(8408), NCVault.s(8409), NCVault.s(8410), NCVault.s(8411), NCVault.s(8412), NCVault.s(8413), NCVault.s(8414), NCVault.s(8415), NCVault.s(8416), NCVault.s(8417), NCVault.s(8418), NCVault.s(8419), NCVault.s(8420), NCVault.s(8421), NCVault.s(8422), NCVault.s(8423), NCVault.s(8424), NCVault.s(8425), NCVault.s(8426), NCVault.s(8427), NCVault.s(8428), NCVault.s(8429), NCVault.s(8430), NCVault.s(8431), NCVault.s(8432), NCVault.s(8433), NCVault.s(8434), NCVault.s(8435), NCVault.s(8436), NCVault.s(8437), NCVault.s(8438), NCVault.s(8439), NCVault.s(8440), NCVault.s(8441), NCVault.s(8442), NCVault.s(8443), NCVault.s(8444), NCVault.s(8445), NCVault.s(8446), NCVault.s(8447), NCVault.s(8448), NCVault.s(8449), NCVault.s(8450), NCVault.s(8451), NCVault.s(8452), NCVault.s(8453), NCVault.s(8454), NCVault.s(8455), NCVault.s(8456), NCVault.s(8457), NCVault.s(8458), NCVault.s(8459), NCVault.s(8460), NCVault.s(8461), NCVault.s(8462), NCVault.s(8463), NCVault.s(8464), NCVault.s(8465), NCVault.s(8466), NCVault.s(8467), NCVault.s(8468), NCVault.s(8469), NCVault.s(8470), NCVault.s(8471), NCVault.s(8472), NCVault.s(8473), NCVault.s(8474), NCVault.s(8475), NCVault.s(8476), NCVault.s(8477), NCVault.s(8478), NCVault.s(8479), NCVault.s(8480), NCVault.s(8481), NCVault.s(8482), NCVault.s(8483), NCVault.s(8484), NCVault.s(8485), NCVault.s(8486), NCVault.s(8487), NCVault.s(8488), NCVault.s(8489), NCVault.s(8490), NCVault.s(8491), NCVault.s(8492), NCVault.s(8493), NCVault.s(8494), NCVault.s(8495), NCVault.s(8496), NCVault.s(8497), NCVault.s(8498), NCVault.s(8499), NCVault.s(8500), NCVault.s(8501), NCVault.s(8502), NCVault.s(8503), NCVault.s(8504), NCVault.s(8505), NCVault.s(8506), NCVault.s(8507), NCVault.s(8508), NCVault.s(8509), NCVault.s(8510), NCVault.s(8511), NCVault.s(8512), NCVault.s(8513), NCVault.s(8514), NCVault.s(8515), NCVault.s(8516), NCVault.s(8517), NCVault.s(8518), NCVault.s(8519), NCVault.s(8520), NCVault.s(8521), NCVault.s(8522), NCVault.s(8523), NCVault.s(8524), NCVault.s(8525), NCVault.s(8526), NCVault.s(8527), NCVault.s(8528), NCVault.s(8529), NCVault.s(8530), NCVault.s(8531), NCVault.s(8532), NCVault.s(8533), NCVault.s(8534), NCVault.s(8535), NCVault.s(8536), NCVault.s(8537), NCVault.s(8538), NCVault.s(8539), NCVault.s(8540), NCVault.s(8541), NCVault.s(8542), NCVault.s(8543), NCVault.s(8544), NCVault.s(8545), NCVault.s(8546), NCVault.s(8547), NCVault.s(8548), NCVault.s(8549), NCVault.s(8550), NCVault.s(8551), NCVault.s(8552), NCVault.s(8553), NCVault.s(8554), NCVault.s(8555), NCVault.s(8556), NCVault.s(8557), NCVault.s(8558), NCVault.s(8559), NCVault.s(8560), NCVault.s(8561), NCVault.s(8562), NCVault.s(8563), NCVault.s(8564), NCVault.s(8565), NCVault.s(8566), NCVault.s(8567), NCVault.s(8568), NCVault.s(8569), NCVault.s(8570), NCVault.s(8571), NCVault.s(8572), NCVault.s(8573), NCVault.s(8574), NCVault.s(8575), NCVault.s(8576), NCVault.s(8577), NCVault.s(8578), NCVault.s(8579), NCVault.s(8580), NCVault.s(8581), NCVault.s(8582), NCVault.s(8583), NCVault.s(8584), NCVault.s(8585), NCVault.s(8586), NCVault.s(8587), NCVault.s(8588), NCVault.s(8589), NCVault.s(8590), NCVault.s(8591), NCVault.s(8592), NCVault.s(8593), NCVault.s(8594), NCVault.s(8595), NCVault.s(8596), NCVault.s(8597), NCVault.s(8598), NCVault.s(8599), NCVault.s(8600), NCVault.s(8601), NCVault.s(8602), NCVault.s(8603), NCVault.s(8604), NCVault.s(8605), NCVault.s(8606), NCVault.s(8607), NCVault.s(8608), NCVault.s(8609), NCVault.s(8610), NCVault.s(8611), NCVault.s(8612), NCVault.s(8613), NCVault.s(8614), NCVault.s(8615), NCVault.s(8616), NCVault.s(8617), NCVault.s(8618), NCVault.s(8619), NCVault.s(8620), NCVault.s(8621), NCVault.s(8622), NCVault.s(8623), NCVault.s(8624), NCVault.s(8625), NCVault.s(8626), NCVault.s(8627), NCVault.s(8628), NCVault.s(8629), NCVault.s(8630), NCVault.s(8631), NCVault.s(8632), NCVault.s(8633), NCVault.s(8634), NCVault.s(8635), NCVault.s(8636), NCVault.s(8637), NCVault.s(8638), NCVault.s(8639), NCVault.s(8640), NCVault.s(8641), NCVault.s(8642), NCVault.s(8643), NCVault.s(8644), NCVault.s(8645), NCVault.s(8646), NCVault.s(8647), NCVault.s(8648), NCVault.s(8649), NCVault.s(8650), NCVault.s(8651), NCVault.s(8652), NCVault.s(8653), NCVault.s(8654), NCVault.s(8655), NCVault.s(8656), NCVault.s(8657), NCVault.s(8658), NCVault.s(8659), NCVault.s(8660), NCVault.s(8661), NCVault.s(8662), NCVault.s(8663), NCVault.s(8664), NCVault.s(8665), NCVault.s(8666), NCVault.s(8667), NCVault.s(8668), NCVault.s(8669), NCVault.s(8670), NCVault.s(8671), NCVault.s(8672), NCVault.s(8673), NCVault.s(8674), NCVault.s(8675), NCVault.s(8676), NCVault.s(8677), NCVault.s(8678), NCVault.s(8679), NCVault.s(8680), NCVault.s(8681), NCVault.s(8682), NCVault.s(8683), NCVault.s(8684), NCVault.s(8685), NCVault.s(8686), NCVault.s(8687), NCVault.s(8688), NCVault.s(8689), NCVault.s(8690), NCVault.s(8691), NCVault.s(8692), NCVault.s(8693), NCVault.s(8694), NCVault.s(8695), NCVault.s(8696), NCVault.s(8697), NCVault.s(8698), NCVault.s(8699), NCVault.s(8700), NCVault.s(8701), NCVault.s(8702), NCVault.s(8703), NCVault.s(8704), NCVault.s(8705), NCVault.s(8706), NCVault.s(8707), NCVault.s(8708), NCVault.s(8709), NCVault.s(8710), NCVault.s(8711), NCVault.s(8712), NCVault.s(8713), NCVault.s(8714), NCVault.s(8715), NCVault.s(8716), NCVault.s(8717), NCVault.s(8718), NCVault.s(8719), NCVault.s(8720), NCVault.s(8721), NCVault.s(8722), NCVault.s(8723), NCVault.s(8724), NCVault.s(8725), NCVault.s(8726), NCVault.s(8727), NCVault.s(8728), NCVault.s(8729), NCVault.s(8730), NCVault.s(8731), NCVault.s(8732), NCVault.s(8733), NCVault.s(8734), NCVault.s(8735), NCVault.s(8736), NCVault.s(8737), NCVault.s(8738), NCVault.s(8739), NCVault.s(8740), NCVault.s(8741), NCVault.s(8742), NCVault.s(8743), NCVault.s(8744), NCVault.s(8745), NCVault.s(8746), NCVault.s(8747), NCVault.s(8748), NCVault.s(8749), NCVault.s(8750), NCVault.s(8751), NCVault.s(8752), NCVault.s(8753), NCVault.s(8754), NCVault.s(8755), NCVault.s(8756), NCVault.s(8757), NCVault.s(8758), NCVault.s(8759), NCVault.s(8760), NCVault.s(8761), NCVault.s(8762), NCVault.s(8763), NCVault.s(8764), NCVault.s(8765), NCVault.s(8766), NCVault.s(8767), NCVault.s(8768), NCVault.s(8769), NCVault.s(8770), NCVault.s(8771), NCVault.s(8772), NCVault.s(8773), NCVault.s(8774), NCVault.s(8775), NCVault.s(8776), NCVault.s(8777), NCVault.s(8778), NCVault.s(8779), NCVault.s(8780), NCVault.s(8781), NCVault.s(8782), NCVault.s(8783), NCVault.s(8784), NCVault.s(8785), NCVault.s(8786), NCVault.s(8787), NCVault.s(8788), NCVault.s(8789), NCVault.s(8790), NCVault.s(8791), NCVault.s(8792), NCVault.s(8793), NCVault.s(8794), NCVault.s(8795), NCVault.s(8796), NCVault.s(8797), NCVault.s(8798), NCVault.s(8799), NCVault.s(8800), NCVault.s(8801), NCVault.s(8802), NCVault.s(8803), NCVault.s(8804), NCVault.s(8805), NCVault.s(8806), NCVault.s(8807), NCVault.s(8808), NCVault.s(8809), NCVault.s(8810), NCVault.s(8811), NCVault.s(8812), NCVault.s(8813), NCVault.s(8814), NCVault.s(8815), NCVault.s(8816), NCVault.s(8817), NCVault.s(8818), NCVault.s(8819), NCVault.s(8820), NCVault.s(8821), NCVault.s(8822), NCVault.s(8823), NCVault.s(8824), NCVault.s(8825), NCVault.s(8826), NCVault.s(8827), NCVault.s(8828), NCVault.s(8829), NCVault.s(8830), NCVault.s(8831), NCVault.s(8832), NCVault.s(8833), NCVault.s(8834), NCVault.s(8835), NCVault.s(8836), NCVault.s(8837), NCVault.s(8838), NCVault.s(8839), NCVault.s(8840), NCVault.s(8841), NCVault.s(8842), NCVault.s(8843), NCVault.s(8844), NCVault.s(8845), NCVault.s(8846), NCVault.s(8847), NCVault.s(8848), NCVault.s(8849), NCVault.s(8850), NCVault.s(8851), NCVault.s(8852), NCVault.s(8853), NCVault.s(8854), NCVault.s(8855), NCVault.s(8856), NCVault.s(8857), NCVault.s(8858), NCVault.s(8859), NCVault.s(8860), NCVault.s(8861), NCVault.s(8862), NCVault.s(8863), NCVault.s(8864), NCVault.s(8865), NCVault.s(8866), NCVault.s(8867), NCVault.s(8868), NCVault.s(8869), NCVault.s(8870), NCVault.s(8871), NCVault.s(8872), NCVault.s(8873), NCVault.s(8874), NCVault.s(8875), NCVault.s(8876), NCVault.s(8877), NCVault.s(8878), NCVault.s(8879), NCVault.s(8880), NCVault.s(8881), NCVault.s(8882), NCVault.s(8883), NCVault.s(8884), NCVault.s(8885), NCVault.s(8886), NCVault.s(8887), NCVault.s(8888), NCVault.s(8889), NCVault.s(8890), NCVault.s(8891), NCVault.s(8892), NCVault.s(8893), NCVault.s(8894), NCVault.s(8895), NCVault.s(8896), NCVault.s(8897), NCVault.s(8898), NCVault.s(8899), NCVault.s(8900), NCVault.s(8901), NCVault.s(8902), NCVault.s(8903), NCVault.s(8904), NCVault.s(8905), NCVault.s(8906), NCVault.s(8907), NCVault.s(8908), NCVault.s(8909), NCVault.s(8910), NCVault.s(8911), NCVault.s(8912), NCVault.s(8913), NCVault.s(8914), NCVault.s(8915), NCVault.s(8916), NCVault.s(8917), NCVault.s(8918), NCVault.s(8919), NCVault.s(8920), NCVault.s(8921), NCVault.s(8922), NCVault.s(8923), NCVault.s(8924), NCVault.s(8925), NCVault.s(8926), NCVault.s(8927), NCVault.s(8928), NCVault.s(8929), NCVault.s(8930), "speedtest02.acessoonlineltda.com.br.", NCVault.s(8931), NCVault.s(8932), NCVault.s(8933), NCVault.s(8934), NCVault.s(8935), NCVault.s(8936), NCVault.s(8937), NCVault.s(8938), NCVault.s(8939), NCVault.s(8940), NCVault.s(8941), NCVault.s(8942), NCVault.s(8943), NCVault.s(8944), NCVault.s(8945), NCVault.s(8946), NCVault.s(8947), NCVault.s(8948), NCVault.s(8949), NCVault.s(8950), NCVault.s(8951), NCVault.s(8952), NCVault.s(8953), NCVault.s(8954), NCVault.s(8955), NCVault.s(8956), NCVault.s(8957), NCVault.s(8958), NCVault.s(8959), NCVault.s(8960), NCVault.s(8961), NCVault.s(8962), NCVault.s(8963), NCVault.s(8964), NCVault.s(8965), NCVault.s(8966), NCVault.s(8967), NCVault.s(8968), NCVault.s(8969), NCVault.s(8970), NCVault.s(8971), NCVault.s(8972), NCVault.s(8973), NCVault.s(8974), NCVault.s(8975), NCVault.s(8976), NCVault.s(8977), NCVault.s(8978), NCVault.s(8979), NCVault.s(8980), NCVault.s(8981), NCVault.s(8982), NCVault.s(8983), NCVault.s(8984), NCVault.s(8985), NCVault.s(8986), NCVault.s(8987), NCVault.s(8988), NCVault.s(8989), NCVault.s(8990), NCVault.s(8991), NCVault.s(8992), NCVault.s(8993), NCVault.s(8994), NCVault.s(8995), NCVault.s(8996), NCVault.s(8997), NCVault.s(8998), NCVault.s(8999), NCVault.s(9000), NCVault.s(9001), NCVault.s(9002), NCVault.s(9003), NCVault.s(9004), NCVault.s(9005), NCVault.s(9006), NCVault.s(9007), NCVault.s(9008), NCVault.s(9009), NCVault.s(9010), NCVault.s(9011), NCVault.s(9012), NCVault.s(9013), NCVault.s(9014), NCVault.s(9015), NCVault.s(9016), NCVault.s(9017), NCVault.s(9018), NCVault.s(9019), NCVault.s(9020), NCVault.s(9021), NCVault.s(9022), NCVault.s(9023), NCVault.s(9024), NCVault.s(9025), NCVault.s(9026), NCVault.s(9027), NCVault.s(9028), NCVault.s(9029), NCVault.s(9030), NCVault.s(9031), NCVault.s(9032), NCVault.s(9033), NCVault.s(9034), NCVault.s(9035), NCVault.s(9036), NCVault.s(9037), NCVault.s(9038), NCVault.s(9039), NCVault.s(9040), NCVault.s(9041), NCVault.s(9042), NCVault.s(9043), NCVault.s(9044), NCVault.s(9045), NCVault.s(9046), NCVault.s(9047), NCVault.s(9048), NCVault.s(9049), NCVault.s(9050), NCVault.s(9051), NCVault.s(9052), NCVault.s(9053), NCVault.s(9054), NCVault.s(9055), NCVault.s(9056), NCVault.s(9057), NCVault.s(9058), NCVault.s(9059), NCVault.s(9060), NCVault.s(9061), NCVault.s(9062), NCVault.s(9063), NCVault.s(9064), NCVault.s(9065), NCVault.s(9066), NCVault.s(9067), NCVault.s(9068), NCVault.s(9069), NCVault.s(9070), NCVault.s(9071), NCVault.s(9072), NCVault.s(9073), NCVault.s(9074), NCVault.s(9075), NCVault.s(9076), NCVault.s(9077), NCVault.s(9078), NCVault.s(9079), NCVault.s(9080), NCVault.s(9081), NCVault.s(9082), NCVault.s(9083), NCVault.s(9084), NCVault.s(9085), NCVault.s(9086), NCVault.s(9087), NCVault.s(9088), NCVault.s(9089), NCVault.s(9090), NCVault.s(9091), NCVault.s(9092), NCVault.s(9093), NCVault.s(9094), NCVault.s(9095), NCVault.s(9096), NCVault.s(9097), NCVault.s(9098), NCVault.s(9099), NCVault.s(9100), NCVault.s(9101), NCVault.s(9102), NCVault.s(9103), NCVault.s(9104), NCVault.s(9105), NCVault.s(9106), NCVault.s(9107), NCVault.s(9108), NCVault.s(9109), NCVault.s(9110), NCVault.s(9111), NCVault.s(9112), NCVault.s(9113), NCVault.s(9114), NCVault.s(9115), NCVault.s(9116), NCVault.s(9117), NCVault.s(9118), NCVault.s(9119), NCVault.s(9120), NCVault.s(9121), NCVault.s(9122), NCVault.s(9123), NCVault.s(9124), NCVault.s(9125), NCVault.s(9126), NCVault.s(9127), NCVault.s(9128), NCVault.s(9129), NCVault.s(9130), NCVault.s(9131), NCVault.s(9132), NCVault.s(9133), NCVault.s(9134), NCVault.s(9135), NCVault.s(9136), NCVault.s(9137), NCVault.s(9138), NCVault.s(9139), NCVault.s(9140), NCVault.s(9141), NCVault.s(9142), NCVault.s(9143), NCVault.s(9144), NCVault.s(9145), NCVault.s(9146), NCVault.s(9147), NCVault.s(9148), NCVault.s(9149), NCVault.s(9150), NCVault.s(9151), NCVault.s(9152), NCVault.s(9153), NCVault.s(9154), NCVault.s(9155), NCVault.s(9156), NCVault.s(9157), NCVault.s(9158), NCVault.s(9159), NCVault.s(9160), NCVault.s(9161), NCVault.s(9162), NCVault.s(9163), NCVault.s(9164), NCVault.s(9165), NCVault.s(9166), NCVault.s(9167), NCVault.s(9168), NCVault.s(9169), NCVault.s(9170), NCVault.s(9171), NCVault.s(9172), NCVault.s(9173), NCVault.s(9174), NCVault.s(9175), NCVault.s(9176), NCVault.s(9177), NCVault.s(9178), NCVault.s(9179), NCVault.s(9180), NCVault.s(9181), NCVault.s(9182), NCVault.s(9183), NCVault.s(9184), NCVault.s(9185), NCVault.s(9186), NCVault.s(9187), NCVault.s(9188), NCVault.s(9189), NCVault.s(9190), NCVault.s(9191), NCVault.s(9192), NCVault.s(9193), NCVault.s(9194), NCVault.s(9195), NCVault.s(9196), NCVault.s(9197), NCVault.s(9198), NCVault.s(9199), NCVault.s(9200), NCVault.s(9201), NCVault.s(9202), NCVault.s(9203), NCVault.s(9204), NCVault.s(9205), NCVault.s(9206), NCVault.s(9207), NCVault.s(9208), NCVault.s(9209), NCVault.s(9210), NCVault.s(9211), NCVault.s(9212), NCVault.s(9213), NCVault.s(9214), NCVault.s(9215), NCVault.s(9216), NCVault.s(9217), NCVault.s(9218), NCVault.s(9219), NCVault.s(9220), NCVault.s(9221), NCVault.s(9222), NCVault.s(9223), NCVault.s(9224), NCVault.s(9225), NCVault.s(9226), NCVault.s(9227), NCVault.s(9228), NCVault.s(9229), NCVault.s(9230), NCVault.s(9231), NCVault.s(9232), NCVault.s(9233), NCVault.s(9234), NCVault.s(9235), NCVault.s(9236), NCVault.s(9237), NCVault.s(9238), NCVault.s(9239), NCVault.s(9240), NCVault.s(9241), NCVault.s(9242), NCVault.s(9243), NCVault.s(9244), NCVault.s(9245), NCVault.s(9246), NCVault.s(9247), NCVault.s(9248), NCVault.s(9249), NCVault.s(9250), NCVault.s(9251), NCVault.s(9252), NCVault.s(9253), NCVault.s(9254), NCVault.s(9255), NCVault.s(9256), NCVault.s(9257), NCVault.s(9258), NCVault.s(9259), NCVault.s(9260), NCVault.s(9261), NCVault.s(9262), NCVault.s(9263), NCVault.s(9264), NCVault.s(9265), NCVault.s(9266), NCVault.s(9267), NCVault.s(9268), NCVault.s(9269), NCVault.s(9270), NCVault.s(9271), NCVault.s(9272), NCVault.s(9273), NCVault.s(9274), NCVault.s(9275), NCVault.s(9276), NCVault.s(9277), NCVault.s(9278), NCVault.s(9279), NCVault.s(9280), NCVault.s(9281), NCVault.s(9282), NCVault.s(9283), NCVault.s(9284), NCVault.s(9285), NCVault.s(9286), NCVault.s(9287), NCVault.s(9288), NCVault.s(9289), NCVault.s(9290), NCVault.s(9291), NCVault.s(9292), NCVault.s(9293), NCVault.s(9294), NCVault.s(9295), NCVault.s(9296), NCVault.s(9297), NCVault.s(9298), NCVault.s(9299), NCVault.s(9300), NCVault.s(9301), NCVault.s(9302), NCVault.s(9303), NCVault.s(9304), NCVault.s(9305), NCVault.s(9306), NCVault.s(9307), NCVault.s(9308), NCVault.s(9309), NCVault.s(9310), NCVault.s(9311), NCVault.s(9312), NCVault.s(9313), NCVault.s(9314), NCVault.s(9315), NCVault.s(9316), NCVault.s(9317), NCVault.s(9318), NCVault.s(9319), NCVault.s(9320), NCVault.s(9321), NCVault.s(9322), NCVault.s(9323), NCVault.s(9324), NCVault.s(9325), NCVault.s(9326), NCVault.s(9327), NCVault.s(9328), NCVault.s(9329), NCVault.s(9330), NCVault.s(9331), NCVault.s(9332), NCVault.s(9333), NCVault.s(9334), NCVault.s(9335), NCVault.s(9336), NCVault.s(9337), NCVault.s(9338), NCVault.s(9339), NCVault.s(9340), NCVault.s(9341), NCVault.s(9342), NCVault.s(9343), NCVault.s(9344), NCVault.s(9345), NCVault.s(9346), NCVault.s(9347), NCVault.s(9348), NCVault.s(9349), NCVault.s(9350), NCVault.s(9351), NCVault.s(9352), NCVault.s(9353), NCVault.s(9354), NCVault.s(9355), NCVault.s(9356), NCVault.s(9357), NCVault.s(9358), NCVault.s(9359), NCVault.s(9360), NCVault.s(9361), NCVault.s(9362), NCVault.s(9363), NCVault.s(9364), NCVault.s(9365), NCVault.s(9366), NCVault.s(9367), NCVault.s(9368), NCVault.s(9369), NCVault.s(9370), NCVault.s(9371), NCVault.s(9372), NCVault.s(9373), NCVault.s(9374), NCVault.s(9375), NCVault.s(9376), NCVault.s(9377), NCVault.s(9378), NCVault.s(9379), NCVault.s(9380), NCVault.s(9381), NCVault.s(9382), NCVault.s(9383), NCVault.s(9384), NCVault.s(9385), NCVault.s(9386), NCVault.s(9387), NCVault.s(9388), NCVault.s(9389), NCVault.s(9390), NCVault.s(9391), NCVault.s(9392), NCVault.s(9393), NCVault.s(9394), NCVault.s(9395), NCVault.s(9396), NCVault.s(9397), NCVault.s(9398), NCVault.s(9399), NCVault.s(9400), NCVault.s(9401), NCVault.s(9402), NCVault.s(9403), NCVault.s(9404), NCVault.s(9405), NCVault.s(9406), NCVault.s(9407), NCVault.s(9408), NCVault.s(9409), NCVault.s(9410), NCVault.s(9411), NCVault.s(9412), NCVault.s(9413), NCVault.s(9414), NCVault.s(9415), NCVault.s(9416), NCVault.s(9417), NCVault.s(9418), NCVault.s(9419), NCVault.s(9420), NCVault.s(9421), NCVault.s(9422), NCVault.s(9423), NCVault.s(9424), NCVault.s(9425), NCVault.s(9426), NCVault.s(9427), NCVault.s(9428), NCVault.s(9429), NCVault.s(9430), NCVault.s(9431), NCVault.s(9432), NCVault.s(9433), NCVault.s(9434), NCVault.s(9435), NCVault.s(9436), NCVault.s(9437), NCVault.s(9438), NCVault.s(9439), NCVault.s(9440), NCVault.s(9441), NCVault.s(9442), NCVault.s(9443), NCVault.s(9444), NCVault.s(9445), NCVault.s(9446), NCVault.s(9447), NCVault.s(9448), NCVault.s(9449), NCVault.s(9450), NCVault.s(9451), NCVault.s(9452), NCVault.s(9453), NCVault.s(9454), NCVault.s(9455), NCVault.s(9456), NCVault.s(9457), NCVault.s(9458), NCVault.s(9459), NCVault.s(9460), NCVault.s(9461), NCVault.s(9462), NCVault.s(9463), NCVault.s(9464), NCVault.s(9465), NCVault.s(9466), NCVault.s(9467), NCVault.s(9468), NCVault.s(9469), NCVault.s(9470), NCVault.s(9471), NCVault.s(9472), NCVault.s(9473), NCVault.s(9474), NCVault.s(9475), NCVault.s(9476), NCVault.s(9477), NCVault.s(9478), NCVault.s(9479), NCVault.s(9480), NCVault.s(9481), NCVault.s(9482), NCVault.s(9483), NCVault.s(9484), NCVault.s(9485), NCVault.s(9486), NCVault.s(9487), NCVault.s(9488), NCVault.s(9489), NCVault.s(9490), NCVault.s(9491), NCVault.s(9492), NCVault.s(9493), NCVault.s(9494), NCVault.s(9495), NCVault.s(9496), NCVault.s(9497), NCVault.s(9498), NCVault.s(9499), NCVault.s(9500), NCVault.s(9501), NCVault.s(9502), NCVault.s(9503), NCVault.s(9504), NCVault.s(9505), NCVault.s(9506), NCVault.s(9507), NCVault.s(9508), NCVault.s(9509), NCVault.s(9510), NCVault.s(9511), NCVault.s(9512), NCVault.s(9513), NCVault.s(9514), NCVault.s(9515), NCVault.s(9516), NCVault.s(9517), NCVault.s(9518), NCVault.s(9519), NCVault.s(9520), NCVault.s(9521), NCVault.s(9522), NCVault.s(9523), NCVault.s(9524), NCVault.s(9525), NCVault.s(9526), NCVault.s(9527), NCVault.s(9528), NCVault.s(9529), NCVault.s(9530), NCVault.s(9531), NCVault.s(9532), NCVault.s(9533), NCVault.s(9534), NCVault.s(9535), NCVault.s(9536), NCVault.s(9537), NCVault.s(9538), NCVault.s(9539), NCVault.s(9540), NCVault.s(9541), NCVault.s(9542), NCVault.s(9543), NCVault.s(9544), NCVault.s(9545), NCVault.s(9546), NCVault.s(9547), NCVault.s(9548), NCVault.s(9549), NCVault.s(9550), NCVault.s(9551), NCVault.s(9552), NCVault.s(9553), NCVault.s(9554), NCVault.s(9555), NCVault.s(9556), NCVault.s(9557), NCVault.s(9558), NCVault.s(9559), NCVault.s(9560), NCVault.s(9561), NCVault.s(9562), NCVault.s(9563), NCVault.s(9564), NCVault.s(9565), NCVault.s(9566), NCVault.s(9567), NCVault.s(9568), NCVault.s(9569), NCVault.s(9570), NCVault.s(9571), NCVault.s(9572), NCVault.s(9573), NCVault.s(9574), NCVault.s(9575), NCVault.s(9576), NCVault.s(9577), NCVault.s(9578), NCVault.s(9579), NCVault.s(9580), NCVault.s(9581), NCVault.s(9582), NCVault.s(9583), NCVault.s(9584), NCVault.s(9585), NCVault.s(9586), NCVault.s(9587), NCVault.s(9588), NCVault.s(9589), NCVault.s(9590), NCVault.s(9591), NCVault.s(9592), NCVault.s(9593), NCVault.s(9594), NCVault.s(9595), NCVault.s(9596), NCVault.s(9597), NCVault.s(9598), NCVault.s(9599), NCVault.s(9600), NCVault.s(9601), NCVault.s(9602), NCVault.s(9603), NCVault.s(9604), NCVault.s(9605), NCVault.s(9606), NCVault.s(9607), NCVault.s(9608), NCVault.s(9609), NCVault.s(9610), NCVault.s(9611), NCVault.s(9612), NCVault.s(9613), NCVault.s(9614), NCVault.s(9615), NCVault.s(9616), NCVault.s(9617), NCVault.s(9618), NCVault.s(9619), NCVault.s(9620), NCVault.s(9621), NCVault.s(9622), NCVault.s(9623), NCVault.s(9624), NCVault.s(9625), NCVault.s(9626), NCVault.s(9627), NCVault.s(9628), NCVault.s(9629), NCVault.s(9630), NCVault.s(9631), NCVault.s(9632), NCVault.s(9633), NCVault.s(9634), NCVault.s(9635), NCVault.s(9636), NCVault.s(9637), NCVault.s(9638), NCVault.s(9639), NCVault.s(9640), NCVault.s(9641), NCVault.s(9642), NCVault.s(9643), NCVault.s(9644), NCVault.s(9645), NCVault.s(9646), NCVault.s(9647), NCVault.s(9648), NCVault.s(9649), NCVault.s(9650), NCVault.s(9651), NCVault.s(9652), NCVault.s(9653), NCVault.s(9654), NCVault.s(9655), NCVault.s(9656), NCVault.s(9657), NCVault.s(9658), NCVault.s(9659), NCVault.s(9660), NCVault.s(9661), NCVault.s(9662), NCVault.s(9663), NCVault.s(9664), NCVault.s(9665), NCVault.s(9666), NCVault.s(9667), NCVault.s(9668), NCVault.s(9669), NCVault.s(9670), NCVault.s(9671), NCVault.s(9672), NCVault.s(9673), NCVault.s(9674), NCVault.s(9675), NCVault.s(9676), NCVault.s(9677), NCVault.s(9678), NCVault.s(9679), NCVault.s(9680), NCVault.s(9681), NCVault.s(9682), NCVault.s(9683), NCVault.s(9684), NCVault.s(9685), NCVault.s(9686), NCVault.s(9687), NCVault.s(9688), NCVault.s(9689), NCVault.s(9690), NCVault.s(9691), NCVault.s(9692), NCVault.s(9693), NCVault.s(9694), NCVault.s(9695), NCVault.s(9696), NCVault.s(9697), NCVault.s(9698), NCVault.s(9699), NCVault.s(9700), NCVault.s(9701), NCVault.s(9702), NCVault.s(9703), NCVault.s(9704), NCVault.s(9705), NCVault.s(9706), NCVault.s(9707), NCVault.s(9708), NCVault.s(9709), NCVault.s(9710), NCVault.s(9711), NCVault.s(9712), NCVault.s(9713), NCVault.s(9714), NCVault.s(9715), NCVault.s(9716), NCVault.s(9717), NCVault.s(9718), NCVault.s(9719), NCVault.s(9720), NCVault.s(9721), NCVault.s(9722), NCVault.s(9723), NCVault.s(9724), NCVault.s(9725), NCVault.s(9726), NCVault.s(9727), NCVault.s(9728), NCVault.s(9729), NCVault.s(9730), NCVault.s(9731), NCVault.s(9732), NCVault.s(9733), NCVault.s(9734), NCVault.s(9735), NCVault.s(9736), NCVault.s(9737), NCVault.s(9738), NCVault.s(9739), NCVault.s(9740), NCVault.s(9741), NCVault.s(9742), NCVault.s(9743), NCVault.s(9744), NCVault.s(9745), NCVault.s(9746), NCVault.s(9747), NCVault.s(9748), NCVault.s(9749), NCVault.s(9750), NCVault.s(9751), NCVault.s(9752), NCVault.s(9753), NCVault.s(9754), NCVault.s(9755), NCVault.s(9756), NCVault.s(9757), NCVault.s(9758), NCVault.s(9759), NCVault.s(9760), NCVault.s(9761), NCVault.s(9762), NCVault.s(9763), NCVault.s(9764), NCVault.s(9765), NCVault.s(9766), NCVault.s(9767), NCVault.s(9768), NCVault.s(9769), NCVault.s(9770), NCVault.s(9771), NCVault.s(9772), NCVault.s(9773), NCVault.s(9774), NCVault.s(9775), NCVault.s(9776), NCVault.s(9777), NCVault.s(9778), NCVault.s(9779), NCVault.s(9780), NCVault.s(9781), NCVault.s(9782), NCVault.s(9783), NCVault.s(9784), NCVault.s(9785), NCVault.s(9786), NCVault.s(9787), NCVault.s(9788), NCVault.s(9789), NCVault.s(9790), NCVault.s(9791), NCVault.s(9792), NCVault.s(9793), NCVault.s(9794), NCVault.s(9795), NCVault.s(9796), NCVault.s(9797), NCVault.s(9798), NCVault.s(9799), NCVault.s(9800), NCVault.s(9801), NCVault.s(9802), NCVault.s(9803), NCVault.s(9804), NCVault.s(9805), NCVault.s(9806), NCVault.s(9807), NCVault.s(9808), NCVault.s(9809), NCVault.s(9810), NCVault.s(9811), NCVault.s(9812), NCVault.s(9813), NCVault.s(9814), NCVault.s(9815), NCVault.s(9816), NCVault.s(9817), NCVault.s(9818), NCVault.s(9819), NCVault.s(9820), NCVault.s(9821), NCVault.s(9822), NCVault.s(9823), NCVault.s(9824), NCVault.s(9825), NCVault.s(9826), NCVault.s(9827), NCVault.s(9828), NCVault.s(9829), NCVault.s(9830), NCVault.s(9831), NCVault.s(9832), NCVault.s(9833), NCVault.s(9834), NCVault.s(9835), NCVault.s(9836), NCVault.s(9837), NCVault.s(9838), NCVault.s(9839), NCVault.s(9840), NCVault.s(9841), NCVault.s(9842), NCVault.s(9843), NCVault.s(9844), NCVault.s(9845), NCVault.s(9846), NCVault.s(9847), NCVault.s(9848), NCVault.s(9849), NCVault.s(9850), NCVault.s(9851), NCVault.s(9852), NCVault.s(9853), NCVault.s(9854), NCVault.s(9855), NCVault.s(9856), NCVault.s(9857), NCVault.s(9858), NCVault.s(9859), NCVault.s(9860), NCVault.s(9861), NCVault.s(9862), NCVault.s(9863), NCVault.s(9864), NCVault.s(9865), NCVault.s(9866), NCVault.s(9867), NCVault.s(9868), NCVault.s(9869), NCVault.s(9870), NCVault.s(9871), NCVault.s(9872), NCVault.s(9873), NCVault.s(9874), NCVault.s(9875), NCVault.s(9876), NCVault.s(9877), NCVault.s(9878), NCVault.s(9879), NCVault.s(9880), NCVault.s(9881), NCVault.s(9882), NCVault.s(9883), NCVault.s(9884), NCVault.s(9885), NCVault.s(9886), NCVault.s(9887), NCVault.s(9888), NCVault.s(9889), NCVault.s(9890), NCVault.s(9891), NCVault.s(9892), NCVault.s(9893), NCVault.s(9894), NCVault.s(9895), NCVault.s(9896), NCVault.s(9897), NCVault.s(9898), NCVault.s(9899), NCVault.s(9900), NCVault.s(9901), NCVault.s(9902), NCVault.s(9903), NCVault.s(9904), NCVault.s(9905), NCVault.s(9906), NCVault.s(9907), NCVault.s(9908), NCVault.s(9909), NCVault.s(9910), "speed3.conectivainfor.com.br.", NCVault.s(9911), NCVault.s(9912), NCVault.s(9913), NCVault.s(9914), NCVault.s(9915), NCVault.s(9916), NCVault.s(9917), NCVault.s(9918), NCVault.s(9919), NCVault.s(9920), NCVault.s(9921), NCVault.s(9922), NCVault.s(9923), NCVault.s(9924), NCVault.s(9925), NCVault.s(9926), NCVault.s(9927), NCVault.s(9928), NCVault.s(9929), NCVault.s(9930), NCVault.s(9931), NCVault.s(9932), NCVault.s(9933), NCVault.s(9934), NCVault.s(9935), NCVault.s(9936), NCVault.s(9937), NCVault.s(9938), NCVault.s(9939), NCVault.s(9940), NCVault.s(9941), NCVault.s(9942), NCVault.s(9943), NCVault.s(9944), NCVault.s(9945), NCVault.s(9946), NCVault.s(9947), NCVault.s(9948), NCVault.s(9949), NCVault.s(9950), NCVault.s(9951), NCVault.s(9952), NCVault.s(9953), NCVault.s(9954), NCVault.s(9955), NCVault.s(9956), NCVault.s(9957), NCVault.s(9958), NCVault.s(9959), NCVault.s(9960), NCVault.s(9961), NCVault.s(9962), NCVault.s(9963), NCVault.s(9964), NCVault.s(9965), NCVault.s(9966), NCVault.s(9967), NCVault.s(9968), NCVault.s(9969), NCVault.s(9970), NCVault.s(9971), NCVault.s(9972), NCVault.s(9973), NCVault.s(9974), NCVault.s(9975), NCVault.s(9976), NCVault.s(9977), NCVault.s(9978), NCVault.s(9979), NCVault.s(9980), NCVault.s(9981), NCVault.s(9982), NCVault.s(9983), NCVault.s(9984), NCVault.s(9985), NCVault.s(9986), NCVault.s(9987), NCVault.s(9988), NCVault.s(9989), NCVault.s(9990), NCVault.s(9991), NCVault.s(9992), NCVault.s(9993), NCVault.s(9994), NCVault.s(9995), NCVault.s(9996), NCVault.s(9997), NCVault.s(9998), NCVault.s(9999), NCVault.s(10000), NCVault.s(10001), NCVault.s(10002), NCVault.s(10003), NCVault.s(10004), NCVault.s(10005), NCVault.s(10006), NCVault.s(10007), NCVault.s(10008), NCVault.s(10009), NCVault.s(10010), NCVault.s(10011), NCVault.s(10012), NCVault.s(10013), NCVault.s(10014), NCVault.s(10015), NCVault.s(10016), NCVault.s(10017), NCVault.s(10018), NCVault.s(10019), NCVault.s(10020), NCVault.s(10021), NCVault.s(10022), NCVault.s(10023), NCVault.s(10024), NCVault.s(10025), NCVault.s(10026), NCVault.s(10027), NCVault.s(10028), NCVault.s(10029), NCVault.s(10030), NCVault.s(10031), NCVault.s(10032), NCVault.s(10033), NCVault.s(10034), NCVault.s(10035), NCVault.s(10036), NCVault.s(10037), NCVault.s(10038), NCVault.s(10039), NCVault.s(10040), NCVault.s(10041), NCVault.s(10042), NCVault.s(10043), NCVault.s(10044), NCVault.s(10045), NCVault.s(10046), NCVault.s(10047), NCVault.s(10048), NCVault.s(10049), NCVault.s(10050), NCVault.s(10051), NCVault.s(10052), NCVault.s(10053), NCVault.s(10054), NCVault.s(10055), NCVault.s(10056), NCVault.s(10057), NCVault.s(10058), NCVault.s(10059), NCVault.s(10060), NCVault.s(10061), NCVault.s(10062), NCVault.s(10063), NCVault.s(10064), NCVault.s(10065), NCVault.s(10066), NCVault.s(10067), NCVault.s(10068), NCVault.s(10069), NCVault.s(10070), NCVault.s(10071), NCVault.s(10072), NCVault.s(10073), NCVault.s(10074), NCVault.s(10075), NCVault.s(10076), NCVault.s(10077), NCVault.s(10078), NCVault.s(10079), NCVault.s(10080), NCVault.s(10081), NCVault.s(10082), NCVault.s(10083), NCVault.s(10084), NCVault.s(10085), NCVault.s(10086), NCVault.s(10087), NCVault.s(10088), NCVault.s(10089), NCVault.s(10090), NCVault.s(10091), NCVault.s(10092), NCVault.s(10093), NCVault.s(10094), NCVault.s(10095), NCVault.s(10096), NCVault.s(10097), NCVault.s(10098), NCVault.s(10099), NCVault.s(10100), NCVault.s(10101), NCVault.s(10102), NCVault.s(10103), NCVault.s(10104), NCVault.s(10105), NCVault.s(10106), NCVault.s(10107), NCVault.s(10108), NCVault.s(10109), NCVault.s(10110), NCVault.s(10111), NCVault.s(10112), NCVault.s(10113), NCVault.s(10114), NCVault.s(10115), NCVault.s(10116), NCVault.s(10117), NCVault.s(10118), NCVault.s(10119), NCVault.s(10120), NCVault.s(10121), NCVault.s(10122), NCVault.s(10123), NCVault.s(10124), NCVault.s(10125), NCVault.s(10126), NCVault.s(10127), NCVault.s(10128), NCVault.s(10129), NCVault.s(10130), NCVault.s(10131), NCVault.s(10132), NCVault.s(10133), NCVault.s(10134), NCVault.s(10135), NCVault.s(10136), NCVault.s(10137), NCVault.s(10138), NCVault.s(10139), NCVault.s(10140), NCVault.s(10141), NCVault.s(10142), NCVault.s(10143), NCVault.s(10144), NCVault.s(10145), NCVault.s(10146), NCVault.s(10147), NCVault.s(10148), NCVault.s(10149), NCVault.s(10150), NCVault.s(10151), NCVault.s(10152), NCVault.s(10153), NCVault.s(10154), NCVault.s(10155), NCVault.s(10156), NCVault.s(10157), NCVault.s(10158), NCVault.s(10159), NCVault.s(10160), NCVault.s(10161), NCVault.s(10162), NCVault.s(10163), NCVault.s(10164), NCVault.s(10165), NCVault.s(10166), NCVault.s(10167), NCVault.s(10168), NCVault.s(10169), NCVault.s(10170), NCVault.s(10171), NCVault.s(10172), NCVault.s(10173), NCVault.s(10174), NCVault.s(10175), NCVault.s(10176), NCVault.s(10177), NCVault.s(10178), NCVault.s(10179), NCVault.s(10180), NCVault.s(10181), NCVault.s(10182), NCVault.s(10183), NCVault.s(10184), NCVault.s(10185), NCVault.s(10186), NCVault.s(10187), NCVault.s(10188), NCVault.s(10189), NCVault.s(10190), NCVault.s(10191), NCVault.s(10192), NCVault.s(10193), NCVault.s(10194), NCVault.s(10195), NCVault.s(10196), NCVault.s(10197), NCVault.s(10198), NCVault.s(10199), NCVault.s(10200), NCVault.s(10201), NCVault.s(10202)]
                case .globalFrance: hosts = [NCVault.s(1049), NCVault.s(10203), NCVault.s(10204), NCVault.s(10205), NCVault.s(10206), NCVault.s(10207), NCVault.s(10208), NCVault.s(10209), NCVault.s(10210), NCVault.s(10211), NCVault.s(10212), NCVault.s(10213), NCVault.s(10214), NCVault.s(10215), NCVault.s(10216), NCVault.s(10217), NCVault.s(10218), NCVault.s(10219), NCVault.s(10220), NCVault.s(10221), NCVault.s(10222), NCVault.s(10223), NCVault.s(10224), NCVault.s(10225), NCVault.s(10226), NCVault.s(10227), NCVault.s(10228), NCVault.s(10229), NCVault.s(10230), NCVault.s(10231), NCVault.s(10232), NCVault.s(10233), NCVault.s(10234), NCVault.s(10235), NCVault.s(10236), NCVault.s(10237), NCVault.s(10238), NCVault.s(10239), NCVault.s(10240), NCVault.s(10241), NCVault.s(10242), NCVault.s(10243), NCVault.s(10244), NCVault.s(10245), NCVault.s(10246), NCVault.s(10247), NCVault.s(10248), NCVault.s(10249), NCVault.s(10250), NCVault.s(10251), NCVault.s(10252), NCVault.s(10253), NCVault.s(10254), NCVault.s(10255), NCVault.s(10256), NCVault.s(10257), NCVault.s(10258), NCVault.s(10259), NCVault.s(10260), NCVault.s(10261), NCVault.s(10262), NCVault.s(10263), NCVault.s(10264), NCVault.s(10265), NCVault.s(10266), NCVault.s(10267), NCVault.s(10268), NCVault.s(10269), NCVault.s(10270), NCVault.s(10271), NCVault.s(10272), NCVault.s(10273), NCVault.s(10274), NCVault.s(10275)]
                case .globalRomania: hosts = [NCVault.s(1050), NCVault.s(10276), NCVault.s(10277), NCVault.s(10278), NCVault.s(10279), NCVault.s(10280), NCVault.s(10281), NCVault.s(10282), NCVault.s(10283), NCVault.s(10284), NCVault.s(10285), NCVault.s(10286), NCVault.s(10287), NCVault.s(10288), NCVault.s(10289), NCVault.s(10290), NCVault.s(10291), NCVault.s(10292), NCVault.s(10293), NCVault.s(10294), NCVault.s(10295), NCVault.s(10296), NCVault.s(10297), NCVault.s(10298), NCVault.s(10299), NCVault.s(10300), NCVault.s(10301), NCVault.s(10302), NCVault.s(10303), NCVault.s(10304), NCVault.s(10305), NCVault.s(10306), NCVault.s(10307), NCVault.s(10308), NCVault.s(10309), NCVault.s(10310), NCVault.s(10311), NCVault.s(10312), NCVault.s(10313), NCVault.s(10314), NCVault.s(10315), NCVault.s(10316), NCVault.s(10317), NCVault.s(10318), NCVault.s(10319), NCVault.s(10320), NCVault.s(10321)]
                case .globalThailand: hosts = [NCVault.s(1051), NCVault.s(10322), NCVault.s(10323), NCVault.s(10324), NCVault.s(10325), NCVault.s(10326), NCVault.s(10327), NCVault.s(10328), NCVault.s(10329), NCVault.s(10330), NCVault.s(10331), NCVault.s(10332), NCVault.s(10333), NCVault.s(10334), NCVault.s(10335), NCVault.s(10336), NCVault.s(10337), NCVault.s(10338), NCVault.s(10339), NCVault.s(10340), NCVault.s(10341), NCVault.s(10342), NCVault.s(10343), NCVault.s(10344), NCVault.s(10345), NCVault.s(10346), NCVault.s(10347), NCVault.s(10348), NCVault.s(10349), NCVault.s(10350), NCVault.s(10351), NCVault.s(10352), NCVault.s(10353), NCVault.s(10354), NCVault.s(10355), NCVault.s(10356), NCVault.s(10357), NCVault.s(10358), NCVault.s(10359), NCVault.s(10360), NCVault.s(10361), NCVault.s(10362), NCVault.s(10363), NCVault.s(10364), NCVault.s(10365), NCVault.s(10366), NCVault.s(10367), NCVault.s(10368), NCVault.s(10369), NCVault.s(10370), NCVault.s(10371), NCVault.s(10372), NCVault.s(10373), NCVault.s(10374), NCVault.s(10375), NCVault.s(10376), NCVault.s(10377), NCVault.s(10378), NCVault.s(10379), NCVault.s(10380), NCVault.s(10381), NCVault.s(10382), NCVault.s(10383), NCVault.s(10384), NCVault.s(10385), NCVault.s(10386), NCVault.s(10387), NCVault.s(10388), NCVault.s(10389), NCVault.s(10390), NCVault.s(10391), NCVault.s(10392), NCVault.s(10393), NCVault.s(10394), NCVault.s(10395), NCVault.s(10396), NCVault.s(10397), NCVault.s(10398), NCVault.s(10399), NCVault.s(10400), NCVault.s(10401), NCVault.s(10402), NCVault.s(10403), NCVault.s(10404), NCVault.s(10405), NCVault.s(10406), NCVault.s(10407), NCVault.s(10408), NCVault.s(10409), NCVault.s(10410), NCVault.s(10411), NCVault.s(10412), NCVault.s(10413), NCVault.s(10414), NCVault.s(10415), NCVault.s(10416), NCVault.s(10417), NCVault.s(10418), NCVault.s(10419), NCVault.s(10420), NCVault.s(10421), NCVault.s(10422), NCVault.s(10423), NCVault.s(10424), NCVault.s(10425), NCVault.s(10426), NCVault.s(10427), NCVault.s(10428), NCVault.s(10429), NCVault.s(10430), NCVault.s(10431)]
                case .globalVietnam: hosts = [NCVault.s(1052), NCVault.s(10432), NCVault.s(10433), NCVault.s(10434), NCVault.s(10435), NCVault.s(10436), NCVault.s(10437), NCVault.s(10438), NCVault.s(10439), NCVault.s(10440), NCVault.s(10441), NCVault.s(10442), NCVault.s(10443), NCVault.s(10444), NCVault.s(10445), NCVault.s(10446), NCVault.s(10447), NCVault.s(10448), NCVault.s(10449), NCVault.s(10450), NCVault.s(10451), NCVault.s(10452), NCVault.s(10453), NCVault.s(10454), NCVault.s(10455), NCVault.s(10456), NCVault.s(10457), NCVault.s(10458), NCVault.s(10459), NCVault.s(10460), NCVault.s(10461), NCVault.s(10462), NCVault.s(10463), NCVault.s(10464), NCVault.s(10465), NCVault.s(10466), NCVault.s(10467), NCVault.s(10468), NCVault.s(10469), NCVault.s(10470), NCVault.s(10471), NCVault.s(10472), NCVault.s(10473), NCVault.s(10474), NCVault.s(10475), NCVault.s(10476), NCVault.s(10477)]
                case .globalSouthAfrica: hosts = [NCVault.s(1053), NCVault.s(10478), NCVault.s(10479), NCVault.s(10480), NCVault.s(10481), NCVault.s(10482), NCVault.s(10483), NCVault.s(10484), NCVault.s(10485), NCVault.s(10486), NCVault.s(10487), NCVault.s(10488), NCVault.s(10489), NCVault.s(10490), NCVault.s(10491), NCVault.s(10492), NCVault.s(10493), NCVault.s(10494), NCVault.s(10495), NCVault.s(10496), NCVault.s(10497), NCVault.s(10498), NCVault.s(10499), NCVault.s(10500), NCVault.s(10501), NCVault.s(10502), NCVault.s(10503), NCVault.s(10504), NCVault.s(10505), NCVault.s(10506), NCVault.s(10507), NCVault.s(10508), NCVault.s(10509), NCVault.s(10510), NCVault.s(10511), NCVault.s(10512), NCVault.s(10513), NCVault.s(10514), NCVault.s(10515), NCVault.s(10516), NCVault.s(10517), NCVault.s(10518), NCVault.s(10519), NCVault.s(10520), NCVault.s(10521), NCVault.s(10522), NCVault.s(10523), NCVault.s(10524), NCVault.s(10525), NCVault.s(10526), NCVault.s(10527), NCVault.s(10528), NCVault.s(10529), NCVault.s(10530), NCVault.s(10531), NCVault.s(10532), NCVault.s(10533), NCVault.s(10534), NCVault.s(10535), NCVault.s(10536), NCVault.s(10537), NCVault.s(10538), NCVault.s(10539), NCVault.s(10540), NCVault.s(10541), NCVault.s(10542), NCVault.s(10543), NCVault.s(10544), NCVault.s(10545), NCVault.s(10546), NCVault.s(10547), NCVault.s(10548), NCVault.s(10549), NCVault.s(10550), NCVault.s(10551), NCVault.s(10552), NCVault.s(10553), NCVault.s(10554), NCVault.s(10555), NCVault.s(10556), NCVault.s(10557), NCVault.s(10558), NCVault.s(10559), NCVault.s(10560), NCVault.s(10561), NCVault.s(10562), NCVault.s(10563), NCVault.s(10564), NCVault.s(10565), NCVault.s(10566), NCVault.s(10567), NCVault.s(10568), NCVault.s(10569), NCVault.s(10570), NCVault.s(10571), NCVault.s(10572), NCVault.s(10573), NCVault.s(10574), NCVault.s(10575), NCVault.s(10576), NCVault.s(10577), NCVault.s(10578), NCVault.s(10579), NCVault.s(10580), NCVault.s(10581), NCVault.s(10582), NCVault.s(10583), NCVault.s(10584), NCVault.s(10585), NCVault.s(10586), NCVault.s(10587), NCVault.s(10588), NCVault.s(10589), NCVault.s(10590), NCVault.s(10591), NCVault.s(10592), NCVault.s(10593), NCVault.s(10594), NCVault.s(10595)]
                case .globalArmenia: hosts = [NCVault.s(1054), NCVault.s(10596), NCVault.s(10597), NCVault.s(10598), NCVault.s(10599), NCVault.s(10600), NCVault.s(10601), NCVault.s(10602), NCVault.s(10603), NCVault.s(10604), NCVault.s(10605), NCVault.s(10606), NCVault.s(10607), NCVault.s(10608), NCVault.s(10609), NCVault.s(10610), NCVault.s(10611), NCVault.s(10612), NCVault.s(10613), NCVault.s(10614), NCVault.s(10615), NCVault.s(10616), NCVault.s(10617), NCVault.s(10618), NCVault.s(10619), NCVault.s(10620), NCVault.s(10621), NCVault.s(10622), NCVault.s(10623)]
                case .globalColombia: hosts = [NCVault.s(1055), NCVault.s(10624), NCVault.s(10625), NCVault.s(10626), NCVault.s(10627), NCVault.s(10628), NCVault.s(10629), NCVault.s(10630), NCVault.s(10631), NCVault.s(10632), NCVault.s(10633), NCVault.s(10634), NCVault.s(10635), NCVault.s(10636), NCVault.s(10637), NCVault.s(10638), NCVault.s(10639), NCVault.s(10640), NCVault.s(10641), NCVault.s(10642), NCVault.s(10643), NCVault.s(10644), NCVault.s(10645), NCVault.s(10646), NCVault.s(10647), NCVault.s(10648), NCVault.s(10649), NCVault.s(10650), NCVault.s(10651), NCVault.s(10652), NCVault.s(10653), NCVault.s(10654), NCVault.s(10655), NCVault.s(10656), NCVault.s(10657), NCVault.s(10658), NCVault.s(10659), NCVault.s(10660), NCVault.s(10661), NCVault.s(10662), NCVault.s(10663), NCVault.s(10664), NCVault.s(10665), NCVault.s(10666), NCVault.s(10667), NCVault.s(10668), NCVault.s(10669), NCVault.s(10670), NCVault.s(10671), NCVault.s(10672), NCVault.s(10673), NCVault.s(10674), NCVault.s(10675), NCVault.s(10676), NCVault.s(10677), NCVault.s(10678), NCVault.s(10679), NCVault.s(10680), NCVault.s(10681), NCVault.s(10682), NCVault.s(10683), NCVault.s(10684), NCVault.s(10685), NCVault.s(10686), NCVault.s(10687), NCVault.s(10688), NCVault.s(10689), NCVault.s(10690), NCVault.s(10691), NCVault.s(10692), NCVault.s(10693), NCVault.s(10694), NCVault.s(10695), NCVault.s(10696), NCVault.s(10697), NCVault.s(10698), NCVault.s(10699), NCVault.s(10700), NCVault.s(10701), NCVault.s(10702), NCVault.s(10703), NCVault.s(10704), NCVault.s(10705), NCVault.s(10706), NCVault.s(10707), NCVault.s(10708), NCVault.s(10709), NCVault.s(10710), NCVault.s(10711), NCVault.s(10712), NCVault.s(10713), NCVault.s(10714), NCVault.s(10715), NCVault.s(10716), NCVault.s(10717), NCVault.s(10718), NCVault.s(10719), NCVault.s(10720), NCVault.s(10721), NCVault.s(10722), NCVault.s(10723), NCVault.s(10724), NCVault.s(10725), NCVault.s(10726), NCVault.s(10727), NCVault.s(10728), NCVault.s(10729), NCVault.s(10730), NCVault.s(10731), NCVault.s(10732), NCVault.s(10733), NCVault.s(10734), NCVault.s(10735), NCVault.s(10736), NCVault.s(10737), NCVault.s(10738), NCVault.s(10739), NCVault.s(10740), NCVault.s(10741), NCVault.s(10742), NCVault.s(10743), NCVault.s(10744), NCVault.s(10745), NCVault.s(10746), NCVault.s(10747), NCVault.s(10748), NCVault.s(10749), NCVault.s(10750), NCVault.s(10751), NCVault.s(10752), NCVault.s(10753), NCVault.s(10754), NCVault.s(10755), NCVault.s(10756), NCVault.s(10757), NCVault.s(10758), NCVault.s(10759), NCVault.s(10760), NCVault.s(10761), NCVault.s(10762), NCVault.s(10763), NCVault.s(10764), NCVault.s(10765), NCVault.s(10766), NCVault.s(10767), NCVault.s(10768), NCVault.s(10769), NCVault.s(10770), NCVault.s(10771), NCVault.s(10772), NCVault.s(10773), NCVault.s(10774), NCVault.s(10775), NCVault.s(10776), NCVault.s(10777), NCVault.s(10778), NCVault.s(10779), NCVault.s(10780), NCVault.s(10781), NCVault.s(10782), NCVault.s(10783), NCVault.s(10784), NCVault.s(10785), NCVault.s(10786), NCVault.s(10787), NCVault.s(10788), NCVault.s(10789), NCVault.s(10790), NCVault.s(10791), NCVault.s(10792), NCVault.s(10793), NCVault.s(10794), NCVault.s(10795), NCVault.s(10796), NCVault.s(10797), NCVault.s(10798), NCVault.s(10799), NCVault.s(10800), NCVault.s(10801), NCVault.s(10802)]
                case .globalTurkmenistan: hosts = [NCVault.s(1056), NCVault.s(10803), NCVault.s(10804)]
                case .globalPhilippines: hosts = [NCVault.s(1057), NCVault.s(10805), NCVault.s(10806), NCVault.s(10807), NCVault.s(10808), NCVault.s(10809), NCVault.s(10810), NCVault.s(10811), NCVault.s(10812), NCVault.s(10813), NCVault.s(10814), NCVault.s(10815), NCVault.s(10816), NCVault.s(10817), NCVault.s(10818), NCVault.s(10819), NCVault.s(10820), NCVault.s(10821), NCVault.s(10822), NCVault.s(10823), NCVault.s(10824), NCVault.s(10825), NCVault.s(10826), NCVault.s(10827), NCVault.s(10828), NCVault.s(10829), NCVault.s(10830), NCVault.s(10831), NCVault.s(10832), NCVault.s(10833), NCVault.s(10834), NCVault.s(10835), NCVault.s(10836), NCVault.s(10837), NCVault.s(10838), NCVault.s(10839), NCVault.s(10840), NCVault.s(10841), NCVault.s(10842), NCVault.s(10843), NCVault.s(10844), NCVault.s(10845), NCVault.s(10846), NCVault.s(10847), NCVault.s(10848), NCVault.s(10849), NCVault.s(10850), NCVault.s(10851), NCVault.s(10852), NCVault.s(10853), NCVault.s(10854), NCVault.s(10855), NCVault.s(10856), NCVault.s(10857), NCVault.s(10858), NCVault.s(10859), NCVault.s(10860), NCVault.s(10861), NCVault.s(10862), NCVault.s(10863), NCVault.s(10864), NCVault.s(10865), NCVault.s(10866), NCVault.s(10867), NCVault.s(10868), NCVault.s(10869), NCVault.s(10870), NCVault.s(10871), NCVault.s(10872), NCVault.s(10873), NCVault.s(10874), NCVault.s(10875), NCVault.s(10876), NCVault.s(10877), NCVault.s(10878), NCVault.s(10879), NCVault.s(10880), NCVault.s(10881), NCVault.s(10882), NCVault.s(10883), NCVault.s(10884), NCVault.s(10885), NCVault.s(10886), NCVault.s(10887), NCVault.s(10888), NCVault.s(10889), NCVault.s(10890), NCVault.s(10891), NCVault.s(10892), NCVault.s(10893), NCVault.s(10894), NCVault.s(10895), NCVault.s(10896), NCVault.s(10897), NCVault.s(10898), NCVault.s(10899), NCVault.s(10900), NCVault.s(10901), NCVault.s(10902), NCVault.s(10903), NCVault.s(10904), NCVault.s(10905), NCVault.s(10906), NCVault.s(10907), NCVault.s(10908), NCVault.s(10909), NCVault.s(10910), NCVault.s(10911), NCVault.s(10912), NCVault.s(10913), NCVault.s(10914), NCVault.s(10915), NCVault.s(10916), NCVault.s(10917), NCVault.s(10918), NCVault.s(10919), NCVault.s(10920), NCVault.s(10921), NCVault.s(10922), NCVault.s(10923), NCVault.s(10924), NCVault.s(10925), NCVault.s(10926), NCVault.s(10927), NCVault.s(10928), NCVault.s(10929), NCVault.s(10930), NCVault.s(10931), NCVault.s(10932), NCVault.s(10933), NCVault.s(10934), NCVault.s(10935), NCVault.s(10936), NCVault.s(10937), NCVault.s(10938), NCVault.s(10939), NCVault.s(10940), NCVault.s(10941), NCVault.s(10942), NCVault.s(10943), NCVault.s(10944), NCVault.s(10945), NCVault.s(10946), NCVault.s(10947), NCVault.s(10948), NCVault.s(10949), NCVault.s(10950), NCVault.s(10951), NCVault.s(10952), NCVault.s(10953), NCVault.s(10954), NCVault.s(10955), NCVault.s(10956), NCVault.s(10957), NCVault.s(10958), NCVault.s(10959), NCVault.s(10960), NCVault.s(10961), NCVault.s(10962), NCVault.s(10963), NCVault.s(10964), NCVault.s(10965), NCVault.s(10966), NCVault.s(10967), NCVault.s(10968), NCVault.s(10969), NCVault.s(10970), NCVault.s(10971), NCVault.s(10972), NCVault.s(10973), NCVault.s(10974), NCVault.s(10975), NCVault.s(10976), NCVault.s(10977), NCVault.s(10978), NCVault.s(10979), NCVault.s(10980), NCVault.s(10981), NCVault.s(10982), NCVault.s(10983), NCVault.s(10984), NCVault.s(10985), NCVault.s(10986), NCVault.s(10987), NCVault.s(10988), NCVault.s(10989), NCVault.s(10990), NCVault.s(10991), NCVault.s(10992), NCVault.s(10993), NCVault.s(10994), NCVault.s(10995), NCVault.s(10996), NCVault.s(10997), NCVault.s(10998), NCVault.s(10999), NCVault.s(11000), NCVault.s(11001), NCVault.s(11002), NCVault.s(11003), NCVault.s(11004), NCVault.s(11005), NCVault.s(11006), NCVault.s(11007), NCVault.s(11008), NCVault.s(11009), NCVault.s(11010), NCVault.s(11011), NCVault.s(11012), NCVault.s(11013), NCVault.s(11014), NCVault.s(11015), NCVault.s(11016), NCVault.s(11017), NCVault.s(11018), NCVault.s(11019), NCVault.s(11020), NCVault.s(11021), NCVault.s(11022), NCVault.s(11023), NCVault.s(11024), NCVault.s(11025), NCVault.s(11026), NCVault.s(11027), NCVault.s(11028), NCVault.s(11029), NCVault.s(11030), NCVault.s(11031), NCVault.s(11032), NCVault.s(11033), NCVault.s(11034), NCVault.s(11035), NCVault.s(11036)]
                case .globalAfghanistan: hosts = [NCVault.s(1058), NCVault.s(11037), NCVault.s(11038), NCVault.s(11039), NCVault.s(11040), NCVault.s(11041), NCVault.s(11042), NCVault.s(11043), NCVault.s(11044), NCVault.s(11045), NCVault.s(11046), NCVault.s(11047), NCVault.s(11048), NCVault.s(11049), NCVault.s(11050), NCVault.s(11051)]
                case .globalOman: hosts = [NCVault.s(1059), NCVault.s(11052), NCVault.s(11053), NCVault.s(11054), NCVault.s(11055), NCVault.s(11056), NCVault.s(11057), NCVault.s(11058), NCVault.s(11059)]
                case .globalAzerbaijan: hosts = [NCVault.s(1060), NCVault.s(11060), NCVault.s(11061), NCVault.s(11062), NCVault.s(11063), NCVault.s(11064), NCVault.s(11065), NCVault.s(11066), NCVault.s(11067), NCVault.s(11068), NCVault.s(11069), NCVault.s(11070), NCVault.s(11071), NCVault.s(11072), NCVault.s(11073), NCVault.s(11074), NCVault.s(11075), NCVault.s(11076), NCVault.s(11077), NCVault.s(11078), NCVault.s(11079), NCVault.s(11080), NCVault.s(11081), NCVault.s(11082), NCVault.s(11083), NCVault.s(11084), NCVault.s(11085), NCVault.s(11086), NCVault.s(11087), NCVault.s(11088), NCVault.s(11089), NCVault.s(11090), NCVault.s(11091), NCVault.s(11092), NCVault.s(11093), NCVault.s(11094), NCVault.s(11095), NCVault.s(11096), NCVault.s(11097), NCVault.s(11098), NCVault.s(11099), NCVault.s(11100), NCVault.s(11101), NCVault.s(11102), NCVault.s(11103), NCVault.s(11104), NCVault.s(11105), NCVault.s(11106), NCVault.s(11107), NCVault.s(11108), NCVault.s(11109), NCVault.s(11110), NCVault.s(11111), NCVault.s(11112), NCVault.s(11113), NCVault.s(11114), NCVault.s(11115), NCVault.s(11116), NCVault.s(11117)]
                case .globalBahrain: hosts = [NCVault.s(1061), NCVault.s(11118), NCVault.s(11119), NCVault.s(11120), NCVault.s(11121), NCVault.s(11122), NCVault.s(11123), NCVault.s(11124), NCVault.s(11125), NCVault.s(11126), NCVault.s(11127), NCVault.s(11128), NCVault.s(11129), NCVault.s(11130), NCVault.s(11131), NCVault.s(11132), NCVault.s(11133)]
                case .globalBhutan: hosts = [NCVault.s(1062), NCVault.s(11134), NCVault.s(11135), NCVault.s(11136), NCVault.s(11137), NCVault.s(11138), NCVault.s(11139), NCVault.s(11140), NCVault.s(11141)]
                case .globalTimorLeste: hosts = [NCVault.s(1063), NCVault.s(11142), NCVault.s(11143), NCVault.s(11144)]
                case .globalGeorgia: hosts = [NCVault.s(1064), NCVault.s(11145), NCVault.s(11146), NCVault.s(11147), NCVault.s(11148), NCVault.s(11149), NCVault.s(11150), NCVault.s(11151), NCVault.s(11152), NCVault.s(11153), NCVault.s(11154), NCVault.s(11155), NCVault.s(11156)]
                case .globalKazakhstan: hosts = [NCVault.s(1065), NCVault.s(11157), NCVault.s(11158), NCVault.s(11159), NCVault.s(11160), NCVault.s(11161), NCVault.s(11162), NCVault.s(11163), NCVault.s(11164), NCVault.s(11165), NCVault.s(11166), NCVault.s(11167), NCVault.s(11168), NCVault.s(11169), NCVault.s(11170), NCVault.s(11171), NCVault.s(11172), NCVault.s(11173), NCVault.s(11174), NCVault.s(11175), NCVault.s(11176), NCVault.s(11177), NCVault.s(11178), NCVault.s(11179), NCVault.s(11180), NCVault.s(11181), NCVault.s(11182), NCVault.s(11183), NCVault.s(11184), NCVault.s(11185), NCVault.s(11186), NCVault.s(11187), NCVault.s(11188), NCVault.s(11189), NCVault.s(11190), NCVault.s(11191), NCVault.s(11192), NCVault.s(11193), NCVault.s(11194), NCVault.s(11195), NCVault.s(11196), NCVault.s(11197), NCVault.s(11198), NCVault.s(11199), NCVault.s(11200), NCVault.s(11201), NCVault.s(11202), NCVault.s(11203), NCVault.s(11204), NCVault.s(11205), NCVault.s(11206), NCVault.s(11207), NCVault.s(11208), NCVault.s(11209), NCVault.s(11210), NCVault.s(11211), NCVault.s(11212), NCVault.s(11213), NCVault.s(11214), NCVault.s(11215), NCVault.s(11216), NCVault.s(11217), NCVault.s(11218), NCVault.s(11219), NCVault.s(11220), NCVault.s(11221), NCVault.s(11222), NCVault.s(11223), NCVault.s(11224), NCVault.s(11225), NCVault.s(11226), NCVault.s(11227), NCVault.s(11228), NCVault.s(11229), NCVault.s(11230), NCVault.s(11231), NCVault.s(11232), NCVault.s(11233), NCVault.s(11234), NCVault.s(11235), NCVault.s(11236), NCVault.s(11237), NCVault.s(11238), NCVault.s(11239), NCVault.s(11240), NCVault.s(11241), NCVault.s(11242), NCVault.s(11243), NCVault.s(11244), NCVault.s(11245), NCVault.s(11246), NCVault.s(11247), NCVault.s(11248), NCVault.s(11249), NCVault.s(11250), NCVault.s(11251), NCVault.s(11252), NCVault.s(11253), NCVault.s(11254), NCVault.s(11255), NCVault.s(11256), NCVault.s(11257), NCVault.s(11258), NCVault.s(11259), NCVault.s(11260), NCVault.s(11261), NCVault.s(11262), NCVault.s(11263), NCVault.s(11264), NCVault.s(11265), NCVault.s(11266)]
                case .globalKyrgyzstan: hosts = [NCVault.s(1066), NCVault.s(11267), NCVault.s(11268), NCVault.s(11269), NCVault.s(11270), NCVault.s(11271), NCVault.s(11272), NCVault.s(11273), NCVault.s(11274)]
                case .globalCambodia: hosts = [NCVault.s(1067), NCVault.s(11275), NCVault.s(11276), NCVault.s(11277), NCVault.s(11278), NCVault.s(11279), NCVault.s(11280), NCVault.s(11281), NCVault.s(11282), NCVault.s(11283), NCVault.s(11284), NCVault.s(11285), NCVault.s(11286), NCVault.s(11287), NCVault.s(11288), NCVault.s(11289), NCVault.s(11290), NCVault.s(11291), NCVault.s(11292), NCVault.s(11293), NCVault.s(11294)]
                case .globalQatar: hosts = [NCVault.s(1068), NCVault.s(11295), NCVault.s(11296), NCVault.s(11297), NCVault.s(11298), NCVault.s(11299)]
                case .globalKuwait: hosts = [NCVault.s(1069), NCVault.s(11300), NCVault.s(11301), NCVault.s(11302), NCVault.s(11303), NCVault.s(11304), NCVault.s(11305), NCVault.s(11306), NCVault.s(11307), NCVault.s(11308), NCVault.s(11309), NCVault.s(11310), NCVault.s(11311), NCVault.s(11312), NCVault.s(11313), NCVault.s(11314), NCVault.s(11315), NCVault.s(11316), NCVault.s(11317), NCVault.s(11318), NCVault.s(11319), NCVault.s(11320), NCVault.s(11321), NCVault.s(11322), NCVault.s(11323), NCVault.s(11324), NCVault.s(11325)]
                case .globalLaos: hosts = [NCVault.s(1070), NCVault.s(11326), NCVault.s(11327), NCVault.s(11328), NCVault.s(11329), NCVault.s(11330), NCVault.s(11331), NCVault.s(11332), NCVault.s(11333), NCVault.s(11334), NCVault.s(11335)]
                case .globalLebanon: hosts = [NCVault.s(1071), NCVault.s(11336), NCVault.s(11337), NCVault.s(11338), NCVault.s(11339), NCVault.s(11340), NCVault.s(11341), NCVault.s(11342), NCVault.s(11343), NCVault.s(11344), NCVault.s(11345), NCVault.s(11346), NCVault.s(11347), NCVault.s(11348), NCVault.s(11349), NCVault.s(11350), NCVault.s(11351), NCVault.s(11352), NCVault.s(11353), NCVault.s(11354), NCVault.s(11355), NCVault.s(11356), NCVault.s(11357), NCVault.s(11358), NCVault.s(11359), NCVault.s(11360), NCVault.s(11361), NCVault.s(11362), NCVault.s(11363), NCVault.s(11364), NCVault.s(11365), NCVault.s(11366), NCVault.s(11367), NCVault.s(11368), NCVault.s(11369), NCVault.s(11370), NCVault.s(11371), NCVault.s(11372), NCVault.s(11373), NCVault.s(11374), NCVault.s(11375), NCVault.s(11376), NCVault.s(11377), NCVault.s(11378), NCVault.s(11379)]
                case .globalMaldives: hosts = [NCVault.s(1072), NCVault.s(11380), NCVault.s(11381), NCVault.s(11382), NCVault.s(11383), NCVault.s(11384)]
                case .globalMalaysia: hosts = [NCVault.s(1073), NCVault.s(11385), NCVault.s(11386), NCVault.s(11387), NCVault.s(11388), NCVault.s(11389), NCVault.s(11390), NCVault.s(11391), NCVault.s(11392), NCVault.s(11393), NCVault.s(11394), NCVault.s(11395), NCVault.s(11396), NCVault.s(11397), NCVault.s(11398), NCVault.s(11399), NCVault.s(11400), NCVault.s(11401), NCVault.s(11402), NCVault.s(11403), NCVault.s(11404), NCVault.s(11405), NCVault.s(11406), NCVault.s(11407), NCVault.s(11408), NCVault.s(11409), NCVault.s(11410), NCVault.s(11411), NCVault.s(11412), NCVault.s(11413), NCVault.s(11414), NCVault.s(11415), NCVault.s(11416), NCVault.s(11417), NCVault.s(11418), NCVault.s(11419), NCVault.s(11420), NCVault.s(11421), NCVault.s(11422), NCVault.s(11423), NCVault.s(11424), NCVault.s(11425), NCVault.s(11426), NCVault.s(11427), NCVault.s(11428), NCVault.s(11429), NCVault.s(11430), NCVault.s(11431), NCVault.s(11432), NCVault.s(11433), NCVault.s(11434), NCVault.s(11435), NCVault.s(11436), NCVault.s(11437), NCVault.s(11438), NCVault.s(11439), NCVault.s(11440), NCVault.s(11441), NCVault.s(11442), NCVault.s(11443), NCVault.s(11444), NCVault.s(11445), NCVault.s(11446), NCVault.s(11447), NCVault.s(11448), NCVault.s(11449), NCVault.s(11450), NCVault.s(11451), NCVault.s(11452), NCVault.s(11453), NCVault.s(11454), NCVault.s(11455), NCVault.s(11456), NCVault.s(11457), NCVault.s(11458), NCVault.s(11459), NCVault.s(11460), NCVault.s(11461), NCVault.s(11462), NCVault.s(11463), NCVault.s(11464), NCVault.s(11465), NCVault.s(11466)]
                case .globalMongolia: hosts = [NCVault.s(1074), NCVault.s(11467), NCVault.s(11468), NCVault.s(11469), NCVault.s(11470), NCVault.s(11471), NCVault.s(11472), NCVault.s(11473), NCVault.s(11474), NCVault.s(11475), NCVault.s(11476)]
                case .globalBangladesh: hosts = [NCVault.s(1075), NCVault.s(11477), NCVault.s(11478), NCVault.s(11479), NCVault.s(11480), NCVault.s(11481), NCVault.s(11482), NCVault.s(11483), NCVault.s(11484), NCVault.s(11485), NCVault.s(11486), NCVault.s(11487), NCVault.s(11488), NCVault.s(11489), NCVault.s(11490), NCVault.s(11491), NCVault.s(11492), NCVault.s(11493), NCVault.s(11494), NCVault.s(11495), NCVault.s(11496), NCVault.s(11497), NCVault.s(11498), NCVault.s(11499), NCVault.s(11500), NCVault.s(11501), NCVault.s(11502), NCVault.s(11503), NCVault.s(11504), NCVault.s(11505), NCVault.s(11506), NCVault.s(11507), NCVault.s(11508), NCVault.s(11509), NCVault.s(11510), NCVault.s(11511), NCVault.s(11512), NCVault.s(11513), NCVault.s(11514), NCVault.s(11515), NCVault.s(11516), NCVault.s(11517), NCVault.s(11518), NCVault.s(11519), NCVault.s(11520), NCVault.s(11521), NCVault.s(11522), NCVault.s(11523), NCVault.s(11524), NCVault.s(11525), NCVault.s(11526), NCVault.s(11527), NCVault.s(11528), NCVault.s(11529), NCVault.s(11530), NCVault.s(11531), NCVault.s(11532), NCVault.s(11533), NCVault.s(11534), NCVault.s(11535), NCVault.s(11536), NCVault.s(11537), NCVault.s(11538), NCVault.s(11539), NCVault.s(11540), NCVault.s(11541), NCVault.s(11542), NCVault.s(11543), NCVault.s(11544), NCVault.s(11545), NCVault.s(11546), NCVault.s(11547), NCVault.s(11548), NCVault.s(11549), NCVault.s(11550), NCVault.s(11551), NCVault.s(11552), NCVault.s(11553), NCVault.s(11554), NCVault.s(11555), NCVault.s(11556), NCVault.s(11557), NCVault.s(11558), NCVault.s(11559), NCVault.s(11560), NCVault.s(11561), NCVault.s(11562), NCVault.s(11563), NCVault.s(11564), NCVault.s(11565), NCVault.s(11566), NCVault.s(11567), NCVault.s(11568), NCVault.s(11569), NCVault.s(11570), NCVault.s(11571), NCVault.s(11572), NCVault.s(11573), NCVault.s(11574), NCVault.s(11575), NCVault.s(11576), NCVault.s(11577), NCVault.s(11578), NCVault.s(11579), NCVault.s(11580), NCVault.s(11581), NCVault.s(11582), NCVault.s(11583), NCVault.s(11584), NCVault.s(11585), NCVault.s(11586), NCVault.s(11587), NCVault.s(11588), NCVault.s(11589), NCVault.s(11590), NCVault.s(11591), NCVault.s(11592), NCVault.s(11593), NCVault.s(11594), NCVault.s(11595), NCVault.s(11596), NCVault.s(11597), NCVault.s(11598), NCVault.s(11599), NCVault.s(11600), NCVault.s(11601), NCVault.s(11602), NCVault.s(11603)]
                case .globalMyanmar: hosts = [NCVault.s(1076), NCVault.s(11604), NCVault.s(11605), NCVault.s(11606), NCVault.s(11607), NCVault.s(11608), NCVault.s(11609), NCVault.s(11610), NCVault.s(11611), NCVault.s(11612), NCVault.s(11613), NCVault.s(11614), NCVault.s(11615), NCVault.s(11616), NCVault.s(11617), NCVault.s(11618), NCVault.s(11619), NCVault.s(11620), NCVault.s(11621)]
                case .globalNepal: hosts = [NCVault.s(1077), NCVault.s(11622), NCVault.s(11623), NCVault.s(11624), NCVault.s(11625), NCVault.s(11626), NCVault.s(11627), NCVault.s(11628), NCVault.s(11629), NCVault.s(11630), NCVault.s(11631), NCVault.s(11632), NCVault.s(11633), NCVault.s(11634), NCVault.s(11635), NCVault.s(11636), NCVault.s(11637), NCVault.s(11638), NCVault.s(11639), NCVault.s(11640), NCVault.s(11641), NCVault.s(11642), NCVault.s(11643), NCVault.s(11644), NCVault.s(11645), NCVault.s(11646), NCVault.s(11647), NCVault.s(11648), NCVault.s(11649), NCVault.s(11650), NCVault.s(11651), NCVault.s(11652), NCVault.s(11653), NCVault.s(11654), NCVault.s(11655), NCVault.s(11656), NCVault.s(11657)]
                case .globalSaudiArabia: hosts = [NCVault.s(1078), NCVault.s(11658), NCVault.s(11659), NCVault.s(11660), NCVault.s(11661), NCVault.s(11662), NCVault.s(11663), NCVault.s(11664), NCVault.s(11665), NCVault.s(11666), NCVault.s(11667), NCVault.s(11668), NCVault.s(11669), NCVault.s(11670), NCVault.s(11671), NCVault.s(11672), NCVault.s(11673), NCVault.s(11674), NCVault.s(11675), NCVault.s(11676), NCVault.s(11677), NCVault.s(11678), NCVault.s(11679), NCVault.s(11680), NCVault.s(11681), NCVault.s(11682), NCVault.s(11683), NCVault.s(11684), NCVault.s(11685), NCVault.s(11686), NCVault.s(11687), NCVault.s(11688), NCVault.s(11689), NCVault.s(11690), NCVault.s(11691), NCVault.s(11692), NCVault.s(11693), NCVault.s(11694), NCVault.s(11695), NCVault.s(11696), NCVault.s(11697), NCVault.s(11698), NCVault.s(11699), NCVault.s(11700), NCVault.s(11701), NCVault.s(11702), NCVault.s(11703), NCVault.s(11704), NCVault.s(11705), NCVault.s(11706), NCVault.s(11707), NCVault.s(11708), NCVault.s(11709), NCVault.s(11710), NCVault.s(11711), NCVault.s(11712), NCVault.s(11713), NCVault.s(11714), NCVault.s(11715), NCVault.s(11716), NCVault.s(11717), NCVault.s(11718), NCVault.s(11719), NCVault.s(11720), NCVault.s(11721), NCVault.s(11722), NCVault.s(11723), NCVault.s(11724), NCVault.s(11725), NCVault.s(11726), NCVault.s(11727), NCVault.s(11728), NCVault.s(11729), NCVault.s(11730), NCVault.s(11731), NCVault.s(11732), NCVault.s(11733)]
                case .globalSriLanka: hosts = [NCVault.s(1079), NCVault.s(11734), NCVault.s(11735), NCVault.s(11736), NCVault.s(11737), NCVault.s(11738), NCVault.s(11739), NCVault.s(11740), NCVault.s(11741), NCVault.s(11742), NCVault.s(11743), NCVault.s(11744), NCVault.s(11745)]
                case .globalTajikistan: hosts = [NCVault.s(1080), NCVault.s(11746), NCVault.s(11747), NCVault.s(11748), NCVault.s(11749), NCVault.s(11750), NCVault.s(11751), NCVault.s(11752), NCVault.s(11753), NCVault.s(11754)]
                case .globalBrunei: hosts = [NCVault.s(1081), NCVault.s(11755), NCVault.s(11756), NCVault.s(11757), NCVault.s(11758), NCVault.s(11759), NCVault.s(11760)]
                case .globalUzbekistan: hosts = [NCVault.s(1082), NCVault.s(11761), NCVault.s(11762), NCVault.s(11763), NCVault.s(11764), NCVault.s(11765), NCVault.s(11766), NCVault.s(11767), NCVault.s(11768), NCVault.s(11769), NCVault.s(11770), NCVault.s(11771), NCVault.s(11772), NCVault.s(11773), NCVault.s(11774), NCVault.s(11775), NCVault.s(11776)]
                case .globalSyria: hosts = [NCVault.s(1083), NCVault.s(11777), NCVault.s(11778), NCVault.s(11779), NCVault.s(11780), NCVault.s(11781), NCVault.s(11782), NCVault.s(11783), NCVault.s(11784), NCVault.s(11785), NCVault.s(11786), NCVault.s(11787), NCVault.s(11788), NCVault.s(11789), NCVault.s(11790), NCVault.s(11791), NCVault.s(11792), NCVault.s(11793), NCVault.s(11794), NCVault.s(11795), NCVault.s(11796), NCVault.s(11797), NCVault.s(11798), NCVault.s(11799), NCVault.s(11800), NCVault.s(11801), NCVault.s(11802), NCVault.s(11803), NCVault.s(11804), NCVault.s(11805), NCVault.s(11806), NCVault.s(11807)]
                case .globalYemen: hosts = [NCVault.s(1084), NCVault.s(11808)]
                case .globalIraq: hosts = [NCVault.s(1085), NCVault.s(11809), NCVault.s(11810), NCVault.s(11811), NCVault.s(11812), NCVault.s(11813), NCVault.s(11814), NCVault.s(11815), NCVault.s(11816), NCVault.s(11817), NCVault.s(11818), NCVault.s(11819), NCVault.s(11820), NCVault.s(11821), NCVault.s(11822), NCVault.s(11823), NCVault.s(11824), NCVault.s(11825), NCVault.s(11826), NCVault.s(11827), NCVault.s(11828), NCVault.s(11829), NCVault.s(11830), NCVault.s(11831), NCVault.s(11832), NCVault.s(11833), NCVault.s(11834), NCVault.s(11835), NCVault.s(11836), NCVault.s(11837), NCVault.s(11838), NCVault.s(11839), NCVault.s(11840), NCVault.s(11841), NCVault.s(11842), NCVault.s(11843), NCVault.s(11844), NCVault.s(11845), NCVault.s(11846), NCVault.s(11847), NCVault.s(11848), NCVault.s(11849), NCVault.s(11850), NCVault.s(11851), NCVault.s(11852), NCVault.s(11853), NCVault.s(11854), NCVault.s(11855), NCVault.s(11856), NCVault.s(11857), NCVault.s(11858), NCVault.s(11859)]
                case .globalIran: hosts = [NCVault.s(1086), NCVault.s(11860), NCVault.s(11861), NCVault.s(11862), NCVault.s(11863), NCVault.s(11864), NCVault.s(11865), NCVault.s(11866)]
                case .globalIndonesia: hosts = [NCVault.s(11867), NCVault.s(11868), NCVault.s(11869), NCVault.s(11870), NCVault.s(11871), NCVault.s(11872), NCVault.s(11873), NCVault.s(1087), NCVault.s(11874), NCVault.s(11875), NCVault.s(11876), NCVault.s(11877), NCVault.s(11878), NCVault.s(11879), NCVault.s(11880), NCVault.s(11881), NCVault.s(11882), NCVault.s(11883), NCVault.s(11884), NCVault.s(11885), NCVault.s(11886), NCVault.s(11887), NCVault.s(11888), NCVault.s(11889), NCVault.s(11890), NCVault.s(11891), NCVault.s(11892), NCVault.s(11893), NCVault.s(11894), NCVault.s(11895), NCVault.s(11896), NCVault.s(11897), NCVault.s(11898), NCVault.s(11899), NCVault.s(11900), NCVault.s(11901), NCVault.s(11902), NCVault.s(11903), NCVault.s(11904), NCVault.s(11905), NCVault.s(11906), NCVault.s(11907), NCVault.s(11908), NCVault.s(11909), NCVault.s(11910), NCVault.s(11911), NCVault.s(11912), NCVault.s(11913), NCVault.s(11914), NCVault.s(11915), NCVault.s(11916), NCVault.s(11917), NCVault.s(11918), NCVault.s(11919), NCVault.s(11920), NCVault.s(11921), NCVault.s(11922), NCVault.s(11923), NCVault.s(11924), NCVault.s(11925), NCVault.s(11926), NCVault.s(11927), NCVault.s(11928), NCVault.s(11929), NCVault.s(11930), NCVault.s(11931), NCVault.s(11932), NCVault.s(11933), NCVault.s(11934), NCVault.s(11935), NCVault.s(11936), NCVault.s(11937), NCVault.s(11938), NCVault.s(11939), NCVault.s(11940), NCVault.s(11941), NCVault.s(11942), NCVault.s(11943), NCVault.s(11944), NCVault.s(11945), NCVault.s(11946), NCVault.s(11947), NCVault.s(11948), NCVault.s(11949), NCVault.s(11950), NCVault.s(11951), NCVault.s(11952), NCVault.s(11953), NCVault.s(11954), NCVault.s(11955), NCVault.s(11956), NCVault.s(11957), NCVault.s(11958), NCVault.s(11959), NCVault.s(11960), NCVault.s(11961), NCVault.s(11962), NCVault.s(11963), NCVault.s(11964), NCVault.s(11965), NCVault.s(11966), NCVault.s(11967), NCVault.s(11968), NCVault.s(11969), NCVault.s(11970), NCVault.s(11971), NCVault.s(11972), NCVault.s(11973), NCVault.s(11974), NCVault.s(11975), NCVault.s(11976), NCVault.s(11977), NCVault.s(11978), NCVault.s(11979), NCVault.s(11980), NCVault.s(11981), NCVault.s(11982), NCVault.s(11983), NCVault.s(11984), NCVault.s(11985), NCVault.s(11986), NCVault.s(11987), NCVault.s(11988), NCVault.s(11989), NCVault.s(11990), NCVault.s(11991), NCVault.s(11992), NCVault.s(11993), NCVault.s(11994), NCVault.s(11995), NCVault.s(11996), NCVault.s(11997), NCVault.s(11998), NCVault.s(11999), NCVault.s(12000), NCVault.s(12001), NCVault.s(12002), NCVault.s(12003), NCVault.s(12004), NCVault.s(12005), NCVault.s(12006), NCVault.s(12007), NCVault.s(12008), NCVault.s(12009), NCVault.s(12010), NCVault.s(12011), NCVault.s(12012), NCVault.s(12013), NCVault.s(12014), NCVault.s(12015), NCVault.s(12016), NCVault.s(12017), NCVault.s(12018), NCVault.s(12019), NCVault.s(12020), NCVault.s(12021), NCVault.s(12022), NCVault.s(12023), NCVault.s(12024), NCVault.s(12025), NCVault.s(12026), NCVault.s(12027), NCVault.s(12028), NCVault.s(12029), NCVault.s(12030), NCVault.s(12031), NCVault.s(12032), NCVault.s(12033), NCVault.s(12034), NCVault.s(12035), NCVault.s(12036), NCVault.s(12037), NCVault.s(12038), NCVault.s(12039), NCVault.s(12040), NCVault.s(12041), NCVault.s(12042), NCVault.s(12043), NCVault.s(12044), NCVault.s(12045), NCVault.s(12046), NCVault.s(12047), NCVault.s(12048), NCVault.s(12049), NCVault.s(12050), NCVault.s(12051), NCVault.s(12052), NCVault.s(12053), NCVault.s(12054), NCVault.s(12055), NCVault.s(12056), NCVault.s(12057), NCVault.s(12058), NCVault.s(12059), NCVault.s(12060), NCVault.s(12061), NCVault.s(12062), NCVault.s(12063), NCVault.s(12064), NCVault.s(12065), NCVault.s(12066), NCVault.s(12067), NCVault.s(12068), NCVault.s(12069), NCVault.s(12070), NCVault.s(12071), NCVault.s(12072), NCVault.s(12073), NCVault.s(12074), NCVault.s(12075), NCVault.s(12076), NCVault.s(12077), NCVault.s(12078), NCVault.s(12079), NCVault.s(12080), NCVault.s(12081), NCVault.s(12082), NCVault.s(12083), NCVault.s(12084), NCVault.s(12085), NCVault.s(12086), NCVault.s(12087), NCVault.s(12088), NCVault.s(12089), NCVault.s(12090), NCVault.s(12091), NCVault.s(12092), NCVault.s(12093), NCVault.s(12094), NCVault.s(12095), NCVault.s(12096), NCVault.s(12097), NCVault.s(12098), NCVault.s(12099), NCVault.s(12100), NCVault.s(12101), NCVault.s(12102), NCVault.s(12103), NCVault.s(12104), NCVault.s(12105), NCVault.s(12106), NCVault.s(12107), NCVault.s(12108), NCVault.s(12109), NCVault.s(12110), NCVault.s(12111), NCVault.s(12112), NCVault.s(12113), NCVault.s(12114), NCVault.s(12115), NCVault.s(12116), NCVault.s(12117), NCVault.s(12118), NCVault.s(12119), NCVault.s(12120), NCVault.s(12121), NCVault.s(12122), NCVault.s(12123), NCVault.s(12124), NCVault.s(12125), NCVault.s(12126), NCVault.s(12127), NCVault.s(12128), NCVault.s(12129), NCVault.s(12130), NCVault.s(12131), NCVault.s(12132), NCVault.s(12133), NCVault.s(12134), NCVault.s(12135), NCVault.s(12136), NCVault.s(12137), NCVault.s(12138), NCVault.s(12139), NCVault.s(12140), NCVault.s(12141), NCVault.s(12142), NCVault.s(12143), NCVault.s(12144), NCVault.s(12145), NCVault.s(12146), NCVault.s(12147), NCVault.s(12148), NCVault.s(12149), NCVault.s(12150), NCVault.s(12151), NCVault.s(12152), NCVault.s(12153), NCVault.s(12154), NCVault.s(12155), NCVault.s(12156), NCVault.s(12157), NCVault.s(12158), NCVault.s(12159), NCVault.s(12160), NCVault.s(12161), NCVault.s(12162), NCVault.s(12163), NCVault.s(12164), NCVault.s(12165), NCVault.s(12166), NCVault.s(12167), NCVault.s(12168), NCVault.s(12169), NCVault.s(12170), NCVault.s(12171), NCVault.s(12172), NCVault.s(12173), NCVault.s(12174), NCVault.s(12175), NCVault.s(12176), NCVault.s(12177), NCVault.s(12178), NCVault.s(12179), NCVault.s(12180), NCVault.s(12181), NCVault.s(12182), NCVault.s(12183), NCVault.s(12184), NCVault.s(12185), NCVault.s(12186), NCVault.s(12187), NCVault.s(12188), NCVault.s(12189), NCVault.s(12190), NCVault.s(12191), NCVault.s(12192), NCVault.s(12193), NCVault.s(12194), NCVault.s(12195), NCVault.s(12196), NCVault.s(12197), NCVault.s(12198), NCVault.s(12199), NCVault.s(12200), NCVault.s(12201), NCVault.s(12202), NCVault.s(12203), NCVault.s(12204), NCVault.s(12205), NCVault.s(12206), NCVault.s(12207), NCVault.s(12208), NCVault.s(12209), NCVault.s(12210), NCVault.s(12211), NCVault.s(12212), NCVault.s(12213), NCVault.s(12214), NCVault.s(12215), NCVault.s(12216), NCVault.s(12217), NCVault.s(12218), NCVault.s(12219), NCVault.s(12220), NCVault.s(12221), NCVault.s(12222), NCVault.s(12223), NCVault.s(12224), NCVault.s(12225), NCVault.s(12226), NCVault.s(12227), NCVault.s(12228), NCVault.s(12229), NCVault.s(12230), NCVault.s(12231), NCVault.s(12232), NCVault.s(12233), NCVault.s(12234), NCVault.s(12235), NCVault.s(12236), NCVault.s(12237), NCVault.s(12238), NCVault.s(12239), NCVault.s(12240), NCVault.s(12241), NCVault.s(12242), NCVault.s(12243), NCVault.s(12244), NCVault.s(12245), NCVault.s(12246), NCVault.s(12247), NCVault.s(12248), NCVault.s(12249), NCVault.s(12250), NCVault.s(12251), NCVault.s(12252), NCVault.s(12253), NCVault.s(12254), NCVault.s(12255), NCVault.s(12256), NCVault.s(12257), NCVault.s(12258), NCVault.s(12259), NCVault.s(12260), NCVault.s(12261), NCVault.s(12262), NCVault.s(12263), NCVault.s(12264), NCVault.s(12265), NCVault.s(12266), NCVault.s(12267), NCVault.s(12268), NCVault.s(12269), NCVault.s(12270), NCVault.s(12271), NCVault.s(12272), NCVault.s(12273), NCVault.s(12274), NCVault.s(12275), NCVault.s(12276), NCVault.s(12277), NCVault.s(12278), NCVault.s(12279), NCVault.s(12280), NCVault.s(12281), NCVault.s(12282), NCVault.s(12283), NCVault.s(12284), NCVault.s(12285), NCVault.s(12286), NCVault.s(12287), NCVault.s(12288), NCVault.s(12289), NCVault.s(12290), NCVault.s(12291), NCVault.s(12292), NCVault.s(12293), NCVault.s(12294), NCVault.s(12295), NCVault.s(12296), NCVault.s(12297), NCVault.s(12298), NCVault.s(12299), NCVault.s(12300), NCVault.s(12301), NCVault.s(12302), NCVault.s(12303), NCVault.s(12304), NCVault.s(12305), NCVault.s(12306), NCVault.s(12307), NCVault.s(12308), NCVault.s(12309), NCVault.s(12310), NCVault.s(12311), NCVault.s(12312), NCVault.s(12313), NCVault.s(12314), NCVault.s(12315), NCVault.s(12316), NCVault.s(12317), NCVault.s(12318), NCVault.s(12319), NCVault.s(12320), NCVault.s(12321), NCVault.s(12322), NCVault.s(12323), NCVault.s(12324), NCVault.s(12325), NCVault.s(12326), NCVault.s(12327), NCVault.s(12328), NCVault.s(12329), NCVault.s(12330), NCVault.s(12331), NCVault.s(12332), NCVault.s(12333), NCVault.s(12334), NCVault.s(12335), NCVault.s(12336), NCVault.s(12337), NCVault.s(12338), NCVault.s(12339), NCVault.s(12340), NCVault.s(12341), NCVault.s(12342), NCVault.s(12343), NCVault.s(12344), NCVault.s(12345), NCVault.s(12346), NCVault.s(12347), NCVault.s(12348), NCVault.s(12349), NCVault.s(12350), NCVault.s(12351), NCVault.s(12352), NCVault.s(12353), NCVault.s(12354), NCVault.s(12355), NCVault.s(12356), NCVault.s(12357), NCVault.s(12358), NCVault.s(12359), NCVault.s(12360), NCVault.s(12361), NCVault.s(12362), NCVault.s(12363), NCVault.s(12364), NCVault.s(12365), NCVault.s(12366), NCVault.s(12367), NCVault.s(12368), NCVault.s(12369), NCVault.s(12370), NCVault.s(12371), NCVault.s(12372), NCVault.s(12373), NCVault.s(12374), NCVault.s(12375), NCVault.s(12376), NCVault.s(12377), NCVault.s(12378), NCVault.s(12379), NCVault.s(12380), NCVault.s(12381), NCVault.s(12382), NCVault.s(12383), NCVault.s(12384), NCVault.s(12385), NCVault.s(12386), NCVault.s(12387), NCVault.s(12388), NCVault.s(12389), NCVault.s(12390), NCVault.s(12391), NCVault.s(12392), NCVault.s(12393), NCVault.s(12394), NCVault.s(12395), NCVault.s(12396), NCVault.s(12397), NCVault.s(12398), NCVault.s(12399), NCVault.s(12400), NCVault.s(12401), NCVault.s(12402), NCVault.s(12403), NCVault.s(12404), NCVault.s(12405), NCVault.s(12406), NCVault.s(12407), NCVault.s(12408), NCVault.s(12409), NCVault.s(12410), NCVault.s(12411), NCVault.s(12412), NCVault.s(12413), NCVault.s(12414), NCVault.s(12415), NCVault.s(12416), NCVault.s(12417), NCVault.s(12418), NCVault.s(12419), NCVault.s(12420), NCVault.s(12421), NCVault.s(12422), NCVault.s(12423), NCVault.s(12424), NCVault.s(12425), NCVault.s(12426), NCVault.s(12427), NCVault.s(12428), NCVault.s(12429), NCVault.s(12430), NCVault.s(12431), NCVault.s(12432), NCVault.s(12433), NCVault.s(12434), NCVault.s(12435), NCVault.s(12436), NCVault.s(12437), NCVault.s(12438), NCVault.s(12439), NCVault.s(12440), NCVault.s(12441), NCVault.s(12442), NCVault.s(12443), NCVault.s(12444), NCVault.s(12445), NCVault.s(12446), NCVault.s(12447), NCVault.s(12448), NCVault.s(12449), NCVault.s(12450), NCVault.s(12451), NCVault.s(12452), NCVault.s(12453), NCVault.s(12454), NCVault.s(12455), NCVault.s(12456), NCVault.s(12457), NCVault.s(12458), NCVault.s(12459), NCVault.s(12460), NCVault.s(12461), NCVault.s(12462), NCVault.s(12463), NCVault.s(12464), NCVault.s(12465), NCVault.s(12466), NCVault.s(12467), NCVault.s(12468), NCVault.s(12469), NCVault.s(12470), NCVault.s(12471), NCVault.s(12472), NCVault.s(12473), NCVault.s(12474), NCVault.s(12475), NCVault.s(12476), NCVault.s(12477), NCVault.s(12478), NCVault.s(12479), NCVault.s(12480), NCVault.s(12481), NCVault.s(12482), NCVault.s(12483), NCVault.s(12484), NCVault.s(12485), NCVault.s(12486), NCVault.s(12487), NCVault.s(12488), NCVault.s(12489), NCVault.s(12490), NCVault.s(12491), NCVault.s(12492), NCVault.s(12493), NCVault.s(12494), NCVault.s(12495), NCVault.s(12496), NCVault.s(12497), NCVault.s(12498), NCVault.s(12499), NCVault.s(12500), NCVault.s(12501), NCVault.s(12502), NCVault.s(12503), NCVault.s(12504), NCVault.s(12505), NCVault.s(12506), NCVault.s(12507), NCVault.s(12508), NCVault.s(12509), NCVault.s(12510), NCVault.s(12511), NCVault.s(12512), NCVault.s(12513), NCVault.s(12514), NCVault.s(12515), NCVault.s(12516), NCVault.s(12517), NCVault.s(12518), NCVault.s(12519), NCVault.s(12520), NCVault.s(12521), NCVault.s(12522), NCVault.s(12523), NCVault.s(12524), NCVault.s(12525), NCVault.s(12526), NCVault.s(12527), NCVault.s(12528), NCVault.s(12529), NCVault.s(12530), NCVault.s(12531), NCVault.s(12532), NCVault.s(12533), NCVault.s(12534), NCVault.s(12535), NCVault.s(12536), NCVault.s(12537), NCVault.s(12538), NCVault.s(12539), NCVault.s(12540), NCVault.s(12541), NCVault.s(12542), NCVault.s(12543), NCVault.s(12544), NCVault.s(12545), NCVault.s(12546), NCVault.s(12547), NCVault.s(12548), NCVault.s(12549), NCVault.s(12550), NCVault.s(12551), NCVault.s(12552), NCVault.s(12553), NCVault.s(12554), NCVault.s(12555), NCVault.s(12556), NCVault.s(12557), NCVault.s(12558), NCVault.s(12559), NCVault.s(12560), NCVault.s(12561), NCVault.s(12562), NCVault.s(12563), NCVault.s(12564), NCVault.s(12565), NCVault.s(12566), NCVault.s(12567), NCVault.s(12568), NCVault.s(12569), NCVault.s(12570), NCVault.s(12571), NCVault.s(12572), NCVault.s(12573), NCVault.s(12574), NCVault.s(12575), NCVault.s(12576), NCVault.s(12577), NCVault.s(12578), NCVault.s(12579), NCVault.s(12580), NCVault.s(12581), NCVault.s(12582), NCVault.s(12583), NCVault.s(12584), NCVault.s(12585), NCVault.s(12586), NCVault.s(12587), NCVault.s(12588), NCVault.s(12589), NCVault.s(12590), NCVault.s(12591), NCVault.s(12592), NCVault.s(12593), NCVault.s(12594), NCVault.s(12595), NCVault.s(12596), NCVault.s(12597), NCVault.s(12598), NCVault.s(12599), NCVault.s(12600), NCVault.s(12601), NCVault.s(12602), NCVault.s(12603), NCVault.s(12604), NCVault.s(12605), NCVault.s(12606), NCVault.s(12607), NCVault.s(12608), NCVault.s(12609), NCVault.s(12610), NCVault.s(12611), NCVault.s(12612), NCVault.s(12613), NCVault.s(12614), NCVault.s(12615), NCVault.s(12616), NCVault.s(12617), NCVault.s(12618), NCVault.s(12619), NCVault.s(12620), NCVault.s(12621), NCVault.s(12622), NCVault.s(12623), NCVault.s(12624), NCVault.s(12625), NCVault.s(12626), NCVault.s(12627), NCVault.s(12628), NCVault.s(12629), NCVault.s(12630), NCVault.s(12631), NCVault.s(12632), NCVault.s(12633), NCVault.s(12634), NCVault.s(12635), NCVault.s(12636), NCVault.s(12637), NCVault.s(12638), NCVault.s(12639), NCVault.s(12640), NCVault.s(12641), NCVault.s(12642), NCVault.s(12643), NCVault.s(12644), NCVault.s(12645), NCVault.s(12646), NCVault.s(12647), NCVault.s(12648), NCVault.s(12649), NCVault.s(12650), NCVault.s(12651), NCVault.s(12652), NCVault.s(12653), NCVault.s(12654), NCVault.s(12655), NCVault.s(12656), NCVault.s(12657), NCVault.s(12658), NCVault.s(12659), NCVault.s(12660), NCVault.s(12661), NCVault.s(12662), NCVault.s(12663), NCVault.s(12664), NCVault.s(12665), NCVault.s(12666), NCVault.s(12667), NCVault.s(12668), NCVault.s(12669), NCVault.s(12670), NCVault.s(12671), NCVault.s(12672), NCVault.s(12673), NCVault.s(12674), NCVault.s(12675), NCVault.s(12676), NCVault.s(12677), NCVault.s(12678), NCVault.s(12679), NCVault.s(12680), NCVault.s(12681), NCVault.s(12682), NCVault.s(12683), NCVault.s(12684), NCVault.s(12685), NCVault.s(12686), NCVault.s(12687), NCVault.s(12688), NCVault.s(12689), NCVault.s(12690), NCVault.s(12691), NCVault.s(12692), NCVault.s(12693), NCVault.s(12694), NCVault.s(12695), NCVault.s(12696), NCVault.s(12697), NCVault.s(12698), NCVault.s(12699), NCVault.s(12700), NCVault.s(12701), NCVault.s(12702), NCVault.s(12703), NCVault.s(12704), NCVault.s(12705), NCVault.s(12706), NCVault.s(12707), NCVault.s(12708), NCVault.s(12709), NCVault.s(12710), NCVault.s(12711), NCVault.s(12712), NCVault.s(12713), NCVault.s(12714), NCVault.s(12715), NCVault.s(12716), NCVault.s(12717), NCVault.s(12718), NCVault.s(12719), NCVault.s(12720), NCVault.s(12721), NCVault.s(12722), NCVault.s(12723), NCVault.s(12724), NCVault.s(12725), NCVault.s(12726), NCVault.s(12727), NCVault.s(12728), NCVault.s(12729), NCVault.s(12730), NCVault.s(12731), NCVault.s(12732), NCVault.s(12733), NCVault.s(12734), NCVault.s(12735), NCVault.s(12736), NCVault.s(12737), NCVault.s(12738), NCVault.s(12739), NCVault.s(12740), NCVault.s(12741), NCVault.s(12742), NCVault.s(12743), NCVault.s(12744), NCVault.s(12745), NCVault.s(12746), NCVault.s(12747), NCVault.s(12748), NCVault.s(12749), NCVault.s(12750), NCVault.s(12751), NCVault.s(12752), NCVault.s(12753), NCVault.s(12754), NCVault.s(12755), NCVault.s(12756), NCVault.s(12757), NCVault.s(12758), NCVault.s(12759), NCVault.s(12760), NCVault.s(12761), NCVault.s(12762), NCVault.s(12763), NCVault.s(12764), NCVault.s(12765), NCVault.s(12766), NCVault.s(12767), NCVault.s(12768), NCVault.s(12769), NCVault.s(12770), NCVault.s(12771), NCVault.s(12772), NCVault.s(12773), NCVault.s(12774), NCVault.s(12775), NCVault.s(12776), NCVault.s(12777), NCVault.s(12778), NCVault.s(12779), NCVault.s(12780), NCVault.s(12781), NCVault.s(12782), NCVault.s(12783), NCVault.s(12784), NCVault.s(12785), NCVault.s(12786), NCVault.s(12787), NCVault.s(12788), NCVault.s(12789), NCVault.s(12790), NCVault.s(12791), NCVault.s(12792), NCVault.s(12793), NCVault.s(12794), NCVault.s(12795), NCVault.s(12796), NCVault.s(12797), NCVault.s(12798), NCVault.s(12799), NCVault.s(12800), NCVault.s(12801), NCVault.s(12802), NCVault.s(12803), NCVault.s(12804), NCVault.s(12805), NCVault.s(12806), NCVault.s(12807), NCVault.s(12808), NCVault.s(12809), NCVault.s(12810), NCVault.s(12811), NCVault.s(12812), NCVault.s(12813), NCVault.s(12814), NCVault.s(12815), NCVault.s(12816), NCVault.s(12817), NCVault.s(12818), NCVault.s(12819), NCVault.s(12820), NCVault.s(12821), NCVault.s(12822), NCVault.s(12823), NCVault.s(12824), NCVault.s(12825), NCVault.s(12826), NCVault.s(12827), NCVault.s(12828), NCVault.s(12829), NCVault.s(12830), NCVault.s(12831), NCVault.s(12832), NCVault.s(12833), NCVault.s(12834), NCVault.s(12835), NCVault.s(12836), NCVault.s(12837), NCVault.s(12838), NCVault.s(12839), NCVault.s(12840), NCVault.s(12841), NCVault.s(12842), NCVault.s(12843), NCVault.s(12844), NCVault.s(12845), NCVault.s(12846), NCVault.s(12847), NCVault.s(12848), NCVault.s(12849), NCVault.s(12850), NCVault.s(12851), NCVault.s(12852), NCVault.s(12853), NCVault.s(12854), NCVault.s(12855), NCVault.s(12856), NCVault.s(12857), NCVault.s(12858), NCVault.s(12859), NCVault.s(12860), NCVault.s(12861), NCVault.s(12862), NCVault.s(12863), NCVault.s(12864), NCVault.s(12865), NCVault.s(12866), NCVault.s(12867), NCVault.s(12868), NCVault.s(12869), NCVault.s(12870), NCVault.s(12871), NCVault.s(12872), NCVault.s(12873), NCVault.s(12874), NCVault.s(12875), NCVault.s(12876), NCVault.s(12877), NCVault.s(12878), NCVault.s(12879), NCVault.s(12880), NCVault.s(12881)]
                case .globalJordan: hosts = [NCVault.s(1088), NCVault.s(12882), NCVault.s(12883), NCVault.s(12884), NCVault.s(12885), NCVault.s(12886), NCVault.s(12887), NCVault.s(12888), NCVault.s(12889), NCVault.s(12890), NCVault.s(12891), NCVault.s(12892), NCVault.s(12893), NCVault.s(12894), NCVault.s(12895), NCVault.s(12896), NCVault.s(12897), NCVault.s(12898), NCVault.s(12899), NCVault.s(12900), NCVault.s(12901), NCVault.s(12902)]
                case .globalCyprus: hosts = [NCVault.s(1089), NCVault.s(12903), NCVault.s(12904), NCVault.s(12905), NCVault.s(12906), NCVault.s(12907), NCVault.s(12908), NCVault.s(12909), NCVault.s(12910), NCVault.s(12911), NCVault.s(12912), NCVault.s(12913), NCVault.s(12914), NCVault.s(12915), NCVault.s(12916), NCVault.s(12917), NCVault.s(12918), NCVault.s(12919), NCVault.s(12920), NCVault.s(12921), NCVault.s(12922), NCVault.s(12923), NCVault.s(12924), NCVault.s(12925)]
                case .globalAlbania: hosts = [NCVault.s(1090), NCVault.s(12926), NCVault.s(12927), NCVault.s(12928), NCVault.s(12929), NCVault.s(12930), NCVault.s(12931), NCVault.s(12932), NCVault.s(12933), NCVault.s(12934), NCVault.s(12935), NCVault.s(12936), NCVault.s(12937), NCVault.s(12938), NCVault.s(12939), NCVault.s(12940), NCVault.s(12941), NCVault.s(12942), NCVault.s(12943), NCVault.s(12944), NCVault.s(12945), NCVault.s(12946), NCVault.s(12947), NCVault.s(12948), NCVault.s(12949), NCVault.s(12950), NCVault.s(12951), NCVault.s(12952), NCVault.s(12953), NCVault.s(12954), NCVault.s(12955), NCVault.s(12956), NCVault.s(12957), NCVault.s(12958), NCVault.s(12959), NCVault.s(12960), NCVault.s(12961), NCVault.s(12962), NCVault.s(12963), NCVault.s(12964)]
                case .globalAndorra: hosts = [NCVault.s(1091), NCVault.s(12965)]
                case .globalAustria: hosts = [NCVault.s(1092), NCVault.s(12966), NCVault.s(12967), NCVault.s(12968), NCVault.s(12969), NCVault.s(12970), NCVault.s(12971), NCVault.s(12972), NCVault.s(12973), NCVault.s(12974), NCVault.s(12975), NCVault.s(12976), NCVault.s(12977), NCVault.s(12978), NCVault.s(12979), NCVault.s(12980), NCVault.s(12981), NCVault.s(12982), NCVault.s(12983), NCVault.s(12984), NCVault.s(12985), NCVault.s(12986), NCVault.s(12987), NCVault.s(12988), NCVault.s(12989), NCVault.s(12990), NCVault.s(12991), NCVault.s(12992), NCVault.s(12993), NCVault.s(12994), NCVault.s(12995), NCVault.s(12996), NCVault.s(12997), NCVault.s(12998), NCVault.s(12999), NCVault.s(13000), NCVault.s(13001), NCVault.s(13002), NCVault.s(13003), NCVault.s(13004), NCVault.s(13005), NCVault.s(13006), NCVault.s(13007), NCVault.s(13008), NCVault.s(13009), NCVault.s(13010), NCVault.s(13011), NCVault.s(13012)]
                case .globalBelarus: hosts = [NCVault.s(1093), NCVault.s(13013), NCVault.s(13014), NCVault.s(13015), NCVault.s(13016), NCVault.s(13017), NCVault.s(13018), NCVault.s(13019), NCVault.s(13020), NCVault.s(13021), NCVault.s(13022), NCVault.s(13023), NCVault.s(13024), NCVault.s(13025), NCVault.s(13026), NCVault.s(13027), NCVault.s(13028), NCVault.s(13029), NCVault.s(13030), NCVault.s(13031), NCVault.s(13032), NCVault.s(13033), NCVault.s(13034), NCVault.s(13035), NCVault.s(13036)]
                case .globalBulgaria: hosts = [NCVault.s(1094), NCVault.s(13037), NCVault.s(13038), NCVault.s(13039), NCVault.s(13040), NCVault.s(13041), NCVault.s(13042), NCVault.s(13043), NCVault.s(13044), NCVault.s(13045), NCVault.s(13046), NCVault.s(13047), NCVault.s(13048), NCVault.s(13049), NCVault.s(13050), NCVault.s(13051), NCVault.s(13052), NCVault.s(13053), NCVault.s(13054), NCVault.s(13055), NCVault.s(13056), NCVault.s(13057), NCVault.s(13058), NCVault.s(13059), NCVault.s(13060), NCVault.s(13061), NCVault.s(13062), NCVault.s(13063), NCVault.s(13064), NCVault.s(13065), NCVault.s(13066), NCVault.s(13067), NCVault.s(13068), NCVault.s(13069), NCVault.s(13070), NCVault.s(13071), NCVault.s(13072), NCVault.s(13073), NCVault.s(13074), NCVault.s(13075), NCVault.s(13076), NCVault.s(13077), NCVault.s(13078), NCVault.s(13079), NCVault.s(13080), NCVault.s(13081), NCVault.s(13082)]
                case .globalNorthMacedonia: hosts = [NCVault.s(1095), NCVault.s(13083), NCVault.s(13084), NCVault.s(13085), NCVault.s(13086), NCVault.s(13087), NCVault.s(13088), NCVault.s(13089), NCVault.s(13090), NCVault.s(13091), NCVault.s(13092), NCVault.s(13093), NCVault.s(13094), NCVault.s(13095), NCVault.s(13096), NCVault.s(13097), NCVault.s(13098), NCVault.s(13099), NCVault.s(13100), NCVault.s(13101), NCVault.s(13102), NCVault.s(13103)]
                case .globalIceland: hosts = [NCVault.s(1096), NCVault.s(13104), NCVault.s(13105), NCVault.s(13106), NCVault.s(13107), NCVault.s(13108), NCVault.s(13109), NCVault.s(13110), NCVault.s(13111), NCVault.s(13112), NCVault.s(13113), NCVault.s(13114), NCVault.s(13115), NCVault.s(13116)]
                case .globalBosnia: hosts = [NCVault.s(1097), NCVault.s(13117), NCVault.s(13118), NCVault.s(13119), NCVault.s(13120), NCVault.s(13121)]
                case .globalDenmark: hosts = [NCVault.s(1098), NCVault.s(13122), NCVault.s(13123), NCVault.s(13124), NCVault.s(13125), NCVault.s(13126), NCVault.s(13127), NCVault.s(13128), NCVault.s(13129), NCVault.s(13130), NCVault.s(13131), NCVault.s(13132), NCVault.s(13133), NCVault.s(13134), NCVault.s(13135), NCVault.s(13136), NCVault.s(13137), NCVault.s(13138), NCVault.s(13139), NCVault.s(13140), NCVault.s(13141), NCVault.s(13142), NCVault.s(13143), NCVault.s(13144), NCVault.s(13145), NCVault.s(13146)]
                case .globalMontenegro: hosts = [NCVault.s(1099), NCVault.s(13147), NCVault.s(13148), NCVault.s(13149), NCVault.s(13150), NCVault.s(13151)]
                case .globalCzechia: hosts = [NCVault.s(1100), NCVault.s(13152), NCVault.s(13153), NCVault.s(13154), NCVault.s(13155), NCVault.s(13156), NCVault.s(13157), NCVault.s(13158), NCVault.s(13159), NCVault.s(13160), NCVault.s(13161), NCVault.s(13162), NCVault.s(13163), NCVault.s(13164), NCVault.s(13165), NCVault.s(13166), NCVault.s(13167), NCVault.s(13168), NCVault.s(13169), NCVault.s(13170), NCVault.s(13171), NCVault.s(13172), NCVault.s(13173), NCVault.s(13174), NCVault.s(13175), NCVault.s(13176), NCVault.s(13177), NCVault.s(13178), NCVault.s(13179), NCVault.s(13180), NCVault.s(13181), NCVault.s(13182), NCVault.s(13183), NCVault.s(13184), NCVault.s(13185), NCVault.s(13186), NCVault.s(13187), NCVault.s(13188), NCVault.s(13189), NCVault.s(13190), NCVault.s(13191), NCVault.s(13192), NCVault.s(13193), NCVault.s(13194), NCVault.s(13195), NCVault.s(13196), NCVault.s(13197), NCVault.s(13198), NCVault.s(13199), NCVault.s(13200), NCVault.s(13201), NCVault.s(13202), NCVault.s(13203), NCVault.s(13204), NCVault.s(13205), NCVault.s(13206), NCVault.s(13207), NCVault.s(13208), NCVault.s(13209), NCVault.s(13210), NCVault.s(13211), NCVault.s(13212), NCVault.s(13213), NCVault.s(13214), NCVault.s(13215), NCVault.s(13216), NCVault.s(13217), NCVault.s(13218), NCVault.s(13219), NCVault.s(13220), NCVault.s(13221), NCVault.s(13222), NCVault.s(13223), NCVault.s(13224)]
                case .globalCroatia: hosts = [NCVault.s(1101), NCVault.s(13225), NCVault.s(13226), NCVault.s(13227), NCVault.s(13228), NCVault.s(13229), NCVault.s(13230), NCVault.s(13231), NCVault.s(13232), NCVault.s(13233), NCVault.s(13234), NCVault.s(13235), NCVault.s(13236), NCVault.s(13237), NCVault.s(13238), NCVault.s(13239), NCVault.s(13240), NCVault.s(13241)]
                case .globalLatvia: hosts = [NCVault.s(1102), NCVault.s(13242), NCVault.s(13243), NCVault.s(13244), NCVault.s(13245), NCVault.s(13246), NCVault.s(13247), NCVault.s(13248), NCVault.s(13249), NCVault.s(13250), NCVault.s(13251), NCVault.s(13252), NCVault.s(13253), NCVault.s(13254), NCVault.s(13255), NCVault.s(13256), NCVault.s(13257), NCVault.s(13258), NCVault.s(13259), NCVault.s(13260), NCVault.s(13261), NCVault.s(13262), NCVault.s(13263)]
                case .globalLithuania: hosts = [NCVault.s(1103), NCVault.s(13264), NCVault.s(13265), NCVault.s(13266), NCVault.s(13267), NCVault.s(13268), NCVault.s(13269), NCVault.s(13270), NCVault.s(13271), NCVault.s(13272), NCVault.s(13273), NCVault.s(13274), NCVault.s(13275), NCVault.s(13276), NCVault.s(13277), NCVault.s(13278), NCVault.s(13279), NCVault.s(13280), NCVault.s(13281), NCVault.s(13282), NCVault.s(13283), NCVault.s(13284), NCVault.s(13285), NCVault.s(13286), NCVault.s(13287)]
                case .globalLiechtenstein: hosts = [NCVault.s(1104), NCVault.s(13288), NCVault.s(13289), NCVault.s(13290), NCVault.s(13291), NCVault.s(13292), NCVault.s(13293), NCVault.s(13294), NCVault.s(13295), NCVault.s(13296), NCVault.s(13297)]
                case .globalLuxembourg: hosts = [NCVault.s(1105), NCVault.s(13298), NCVault.s(13299), NCVault.s(13300), NCVault.s(13301), NCVault.s(13302), NCVault.s(13303), NCVault.s(13304), NCVault.s(13305), NCVault.s(13306), NCVault.s(13307), NCVault.s(13308)]
                case .globalMalta: hosts = [NCVault.s(1106), NCVault.s(13309), NCVault.s(13310), NCVault.s(13311), NCVault.s(13312), NCVault.s(13313), NCVault.s(13314), NCVault.s(13315), NCVault.s(13316), NCVault.s(13317), NCVault.s(13318)]
                case .globalMoldova: hosts = [NCVault.s(1107), NCVault.s(13319), NCVault.s(13320), NCVault.s(13321), NCVault.s(13322), NCVault.s(13323), NCVault.s(13324), NCVault.s(13325), NCVault.s(13326), NCVault.s(13327), NCVault.s(13328), NCVault.s(13329), NCVault.s(13330), NCVault.s(13331), NCVault.s(13332), NCVault.s(13333), NCVault.s(13334), NCVault.s(13335), NCVault.s(13336), NCVault.s(13337)]
                case .globalNorway: hosts = [NCVault.s(1108), NCVault.s(13338), NCVault.s(13339), NCVault.s(13340), NCVault.s(13341), NCVault.s(13342), NCVault.s(13343), NCVault.s(13344), NCVault.s(13345), NCVault.s(13346), NCVault.s(13347), NCVault.s(13348), NCVault.s(13349), NCVault.s(13350), NCVault.s(13351), NCVault.s(13352), NCVault.s(13353), NCVault.s(13354), NCVault.s(13355), NCVault.s(13356), NCVault.s(13357), NCVault.s(13358), NCVault.s(13359), NCVault.s(13360), NCVault.s(13361), NCVault.s(13362), NCVault.s(13363), NCVault.s(13364), NCVault.s(13365), NCVault.s(13366), NCVault.s(13367), NCVault.s(13368), NCVault.s(13369), NCVault.s(13370), NCVault.s(13371), NCVault.s(13372), NCVault.s(13373), NCVault.s(13374), NCVault.s(13375), NCVault.s(13376), NCVault.s(13377)]
                case .globalPortugal: hosts = [NCVault.s(1109), NCVault.s(13378), NCVault.s(13379), NCVault.s(13380), NCVault.s(13381), NCVault.s(13382), NCVault.s(13383), NCVault.s(13384), NCVault.s(13385), NCVault.s(13386), NCVault.s(13387), NCVault.s(13388), NCVault.s(13389), NCVault.s(13390), NCVault.s(13391), NCVault.s(13392), NCVault.s(13393), NCVault.s(13394), NCVault.s(13395), NCVault.s(13396), NCVault.s(13397), NCVault.s(13398), NCVault.s(13399), NCVault.s(13400), NCVault.s(13401), NCVault.s(13402), NCVault.s(13403), NCVault.s(13404), NCVault.s(13405), NCVault.s(13406), NCVault.s(13407), NCVault.s(13408), NCVault.s(13409), NCVault.s(13410), NCVault.s(13411), NCVault.s(13412), NCVault.s(13413), NCVault.s(13414), NCVault.s(13415)]
                case .globalSerbia: hosts = [NCVault.s(1110), NCVault.s(13416), NCVault.s(13417), NCVault.s(13418), NCVault.s(13419), NCVault.s(13420), NCVault.s(13421), NCVault.s(13422), NCVault.s(13423), NCVault.s(13424), NCVault.s(13425), NCVault.s(13426), NCVault.s(13427), NCVault.s(13428), NCVault.s(13429), NCVault.s(13430), NCVault.s(13431), NCVault.s(13432), NCVault.s(13433), NCVault.s(13434), NCVault.s(13435), NCVault.s(13436), NCVault.s(13437), NCVault.s(13438), NCVault.s(13439), NCVault.s(13440), NCVault.s(13441), NCVault.s(13442), NCVault.s(13443), NCVault.s(13444)]
                case .globalSlovakia: hosts = [NCVault.s(1111), NCVault.s(13445), NCVault.s(13446), NCVault.s(13447), NCVault.s(13448), NCVault.s(13449), NCVault.s(13450), NCVault.s(13451), NCVault.s(13452), NCVault.s(13453), NCVault.s(13454), NCVault.s(13455), NCVault.s(13456), NCVault.s(13457), NCVault.s(13458), NCVault.s(13459), NCVault.s(13460), NCVault.s(13461), NCVault.s(13462), NCVault.s(13463), NCVault.s(13464), NCVault.s(13465), NCVault.s(13466), NCVault.s(13467), NCVault.s(13468), NCVault.s(13469), NCVault.s(13470), NCVault.s(13471), NCVault.s(13472), NCVault.s(13473), NCVault.s(13474), NCVault.s(13475), NCVault.s(13476), NCVault.s(13477), NCVault.s(13478), NCVault.s(13479), NCVault.s(13480), NCVault.s(13481), NCVault.s(13482), NCVault.s(13483), NCVault.s(13484), NCVault.s(13485), NCVault.s(13486), NCVault.s(13487), NCVault.s(13488), NCVault.s(13489), NCVault.s(13490), NCVault.s(13491), NCVault.s(13492), NCVault.s(13493), NCVault.s(13494), NCVault.s(13495), NCVault.s(13496), NCVault.s(13497), NCVault.s(13498), NCVault.s(13499), NCVault.s(13500), NCVault.s(13501), NCVault.s(13502), NCVault.s(13503), NCVault.s(13504), NCVault.s(13505)]
                case .globalSlovenia: hosts = [NCVault.s(1112), NCVault.s(13506), NCVault.s(13507), NCVault.s(13508), NCVault.s(13509), NCVault.s(13510), NCVault.s(13511), NCVault.s(13512), NCVault.s(13513), NCVault.s(13514), NCVault.s(13515), NCVault.s(13516), NCVault.s(13517), NCVault.s(13518), NCVault.s(13519)]
                case .globalGreece: hosts = [NCVault.s(1113), NCVault.s(13520), NCVault.s(13521), NCVault.s(13522), NCVault.s(13523), NCVault.s(13524), NCVault.s(13525), NCVault.s(13526), NCVault.s(13527), NCVault.s(13528), NCVault.s(13529), NCVault.s(13530), NCVault.s(13531), NCVault.s(13532), NCVault.s(13533), NCVault.s(13534), NCVault.s(13535), NCVault.s(13536), NCVault.s(13537), NCVault.s(13538), NCVault.s(13539), NCVault.s(13540), NCVault.s(13541), NCVault.s(13542), NCVault.s(13543), NCVault.s(13544), NCVault.s(13545), NCVault.s(13546), NCVault.s(13547), NCVault.s(13548), NCVault.s(13549), NCVault.s(13550), NCVault.s(13551), NCVault.s(13552), NCVault.s(13553)]
                case .globalHungary: hosts = [NCVault.s(1114), NCVault.s(13554), NCVault.s(13555), NCVault.s(13556), NCVault.s(13557), NCVault.s(13558), NCVault.s(13559), NCVault.s(13560), NCVault.s(13561), NCVault.s(13562), NCVault.s(13563), NCVault.s(13564), NCVault.s(13565), NCVault.s(13566), NCVault.s(13567), NCVault.s(13568), NCVault.s(13569), NCVault.s(13570), NCVault.s(13571), NCVault.s(13572), NCVault.s(13573), NCVault.s(13574), NCVault.s(13575), NCVault.s(13576), NCVault.s(13577), NCVault.s(13578), NCVault.s(13579), NCVault.s(13580), NCVault.s(13581), NCVault.s(13582), NCVault.s(13583), NCVault.s(13584), NCVault.s(13585), NCVault.s(13586), NCVault.s(13587), NCVault.s(13588), NCVault.s(13589), NCVault.s(13590), NCVault.s(13591), NCVault.s(13592), NCVault.s(13593), NCVault.s(13594), NCVault.s(13595), NCVault.s(13596), NCVault.s(13597)]
                case .globalEstonia: hosts = [NCVault.s(1115), NCVault.s(13598), NCVault.s(13599), NCVault.s(13600), NCVault.s(13601), NCVault.s(13602), NCVault.s(13603), NCVault.s(13604), NCVault.s(13605), NCVault.s(13606), NCVault.s(13607)]
                case .globalIreland: hosts = [NCVault.s(1116), NCVault.s(13608), NCVault.s(13609), NCVault.s(13610), NCVault.s(13611), NCVault.s(13612), NCVault.s(13613), NCVault.s(13614), NCVault.s(13615), NCVault.s(13616), NCVault.s(13617), NCVault.s(13618), NCVault.s(13619), NCVault.s(13620)]
                case .globalAlgeria: hosts = [NCVault.s(1117), NCVault.s(13621), NCVault.s(13622), NCVault.s(13623), NCVault.s(13624), NCVault.s(13625), NCVault.s(13626), NCVault.s(13627), NCVault.s(13628), NCVault.s(13629), NCVault.s(13630), NCVault.s(13631), NCVault.s(13632), NCVault.s(13633), NCVault.s(13634), NCVault.s(13635), NCVault.s(13636), NCVault.s(13637), NCVault.s(13638), NCVault.s(13639), NCVault.s(13640), NCVault.s(13641), NCVault.s(13642), NCVault.s(13643)]
                case .globalEgypt: hosts = [NCVault.s(1118), NCVault.s(13644), NCVault.s(13645), NCVault.s(13646), NCVault.s(13647), NCVault.s(13648), NCVault.s(13649), NCVault.s(13650), NCVault.s(13651), NCVault.s(13652), NCVault.s(13653), NCVault.s(13654), NCVault.s(13655), NCVault.s(13656), NCVault.s(13657), NCVault.s(13658), NCVault.s(13659), NCVault.s(13660), NCVault.s(13661), NCVault.s(13662), NCVault.s(13663), NCVault.s(13664), NCVault.s(13665), NCVault.s(13666), NCVault.s(13667), NCVault.s(13668), NCVault.s(13669), NCVault.s(13670), NCVault.s(13671), NCVault.s(13672), NCVault.s(13673), NCVault.s(13674), NCVault.s(13675), NCVault.s(13676), NCVault.s(13677), NCVault.s(13678), NCVault.s(13679), NCVault.s(13680), NCVault.s(13681), NCVault.s(13682), NCVault.s(13683), NCVault.s(13684), NCVault.s(13685), NCVault.s(13686), NCVault.s(13687), NCVault.s(13688), NCVault.s(13689), NCVault.s(13690), NCVault.s(13691), NCVault.s(13692), NCVault.s(13693), NCVault.s(13694), NCVault.s(13695)]
                case .globalEthiopia: hosts = [NCVault.s(1119), NCVault.s(13696), NCVault.s(13697)]
                case .globalAngola: hosts = [NCVault.s(1120), NCVault.s(13698), NCVault.s(13699), NCVault.s(13700), NCVault.s(13701), NCVault.s(13702), NCVault.s(13703), NCVault.s(13704), NCVault.s(13705), NCVault.s(13706), NCVault.s(13707), NCVault.s(13708), NCVault.s(13709), NCVault.s(13710), NCVault.s(13711)]
                case .globalBenin: hosts = [NCVault.s(1121), NCVault.s(13712), NCVault.s(13713), NCVault.s(13714), NCVault.s(13715), NCVault.s(13716), NCVault.s(13717), NCVault.s(13718), NCVault.s(13719), NCVault.s(13720)]
                case .globalBotswana: hosts = [NCVault.s(1122), NCVault.s(13721), NCVault.s(13722), NCVault.s(13723), NCVault.s(13724), NCVault.s(13725), NCVault.s(13726), NCVault.s(13727)]
                case .globalBurkinaFaso: hosts = [NCVault.s(1123), NCVault.s(13728), NCVault.s(13729), NCVault.s(13730), NCVault.s(13731), NCVault.s(13732), NCVault.s(13733), NCVault.s(13734)]
                case .globalBurundi: hosts = [NCVault.s(1124), NCVault.s(13735), NCVault.s(13736), NCVault.s(13737), NCVault.s(13738), NCVault.s(13739)]
                case .globalEquatorialGuinea: hosts = [NCVault.s(1125), NCVault.s(13740), NCVault.s(13741), NCVault.s(13742)]
                case .globalTogo: hosts = [NCVault.s(1126), NCVault.s(13743), NCVault.s(13744), NCVault.s(13745), NCVault.s(13746), NCVault.s(13747)]
                case .globalGambia: hosts = [NCVault.s(1127), NCVault.s(13748), NCVault.s(13749), NCVault.s(13750), NCVault.s(13751), NCVault.s(13752), NCVault.s(13753), NCVault.s(13754)]
                case .globalDRCongo: hosts = [NCVault.s(1128), NCVault.s(13755), NCVault.s(13756), NCVault.s(13757), NCVault.s(13758)]
                case .globalGhana: hosts = [NCVault.s(1129), NCVault.s(13759), NCVault.s(13760), NCVault.s(13761), NCVault.s(13762), NCVault.s(13763), NCVault.s(13764), NCVault.s(13765), NCVault.s(13766), NCVault.s(13767), NCVault.s(13768), NCVault.s(13769), NCVault.s(13770)]
                case .globalGabon: hosts = [NCVault.s(1130), NCVault.s(13771), NCVault.s(13772), NCVault.s(13773), NCVault.s(13774), NCVault.s(13775), NCVault.s(13776), NCVault.s(13777)]
                case .globalDjibouti: hosts = [NCVault.s(1131), NCVault.s(13778)]
                case .globalGuinea: hosts = [NCVault.s(1132), NCVault.s(13779), NCVault.s(13780), NCVault.s(13781), NCVault.s(13782), NCVault.s(13783)]
                case .globalZimbabwe: hosts = [NCVault.s(1133), NCVault.s(13784), NCVault.s(13785), NCVault.s(13786), NCVault.s(13787), NCVault.s(13788), NCVault.s(13789)]
                case .globalCameroon: hosts = [NCVault.s(1134), NCVault.s(13790), NCVault.s(13791), NCVault.s(13792)]
                case .globalComoros: hosts = [NCVault.s(1135), NCVault.s(13793)]
                case .globalCoteDIvoire: hosts = [NCVault.s(1136), NCVault.s(13794), NCVault.s(13795), NCVault.s(13796), NCVault.s(13797)]
                case .globalKenya: hosts = [NCVault.s(1137), NCVault.s(13798), NCVault.s(13799), NCVault.s(13800), NCVault.s(13801), NCVault.s(13802), NCVault.s(13803), NCVault.s(13804), NCVault.s(13805), NCVault.s(13806), NCVault.s(13807), NCVault.s(13808), NCVault.s(13809), NCVault.s(13810), NCVault.s(13811), NCVault.s(13812), NCVault.s(13813), NCVault.s(13814), NCVault.s(13815), NCVault.s(13816), NCVault.s(13817), NCVault.s(13818), NCVault.s(13819), NCVault.s(13820), NCVault.s(13821), NCVault.s(13822), NCVault.s(13823), NCVault.s(13824), NCVault.s(13825), NCVault.s(13826), NCVault.s(13827), NCVault.s(13828), NCVault.s(13829), NCVault.s(13830), NCVault.s(13831), NCVault.s(13832), NCVault.s(13833), NCVault.s(13834), NCVault.s(13835), NCVault.s(13836), NCVault.s(13837)]
                case .globalLesotho: hosts = [NCVault.s(1138), NCVault.s(13838), NCVault.s(13839), NCVault.s(13840)]
                case .globalLiberia: hosts = [NCVault.s(1139), NCVault.s(13841), NCVault.s(13842), NCVault.s(13843), NCVault.s(13844), NCVault.s(13845), NCVault.s(13846), NCVault.s(13847), NCVault.s(13848), NCVault.s(13849)]
                case .globalLibya: hosts = [NCVault.s(1140), NCVault.s(13850), NCVault.s(13851), NCVault.s(13852), NCVault.s(13853), NCVault.s(13854), NCVault.s(13855), NCVault.s(13856), NCVault.s(13857), NCVault.s(13858), NCVault.s(13859), NCVault.s(13860), NCVault.s(13861), NCVault.s(13862), NCVault.s(13863), NCVault.s(13864), NCVault.s(13865), NCVault.s(13866), NCVault.s(13867), NCVault.s(13868)]
                case .globalRwanda: hosts = [NCVault.s(1141), NCVault.s(13869), NCVault.s(13870), NCVault.s(13871), NCVault.s(13872), NCVault.s(13873)]
                case .globalMadagascar: hosts = [NCVault.s(1142), NCVault.s(13874), NCVault.s(13875), NCVault.s(13876), NCVault.s(13877)]
                case .globalMalawi: hosts = [NCVault.s(1143), NCVault.s(13878), NCVault.s(13879), NCVault.s(13880), NCVault.s(13881), NCVault.s(13882), NCVault.s(13883), NCVault.s(13884), NCVault.s(13885)]
                case .globalMali: hosts = [NCVault.s(1144), NCVault.s(13886), NCVault.s(13887), NCVault.s(13888), NCVault.s(13889)]
                case .globalMauritius: hosts = [NCVault.s(1145), NCVault.s(13890), NCVault.s(13891), NCVault.s(13892), NCVault.s(13893), NCVault.s(13894), NCVault.s(13895), NCVault.s(13896), NCVault.s(13897), NCVault.s(13898), NCVault.s(13899)]
                case .globalMauritania: hosts = [NCVault.s(1146), NCVault.s(13900), NCVault.s(13901), NCVault.s(13902), NCVault.s(13903), NCVault.s(13904), NCVault.s(13905), NCVault.s(13906), NCVault.s(13907)]
                case .globalMorocco: hosts = [NCVault.s(1147), NCVault.s(13908), NCVault.s(13909), NCVault.s(13910), NCVault.s(13911), NCVault.s(13912), NCVault.s(13913), NCVault.s(13914), NCVault.s(13915), NCVault.s(13916), NCVault.s(13917), NCVault.s(13918), NCVault.s(13919), NCVault.s(13920)]
                case .globalMozambique: hosts = [NCVault.s(1148), NCVault.s(13921), NCVault.s(13922), NCVault.s(13923), NCVault.s(13924), NCVault.s(13925), NCVault.s(13926), NCVault.s(13927), NCVault.s(13928), NCVault.s(13929), NCVault.s(13930), NCVault.s(13931)]
                case .globalNamibia: hosts = [NCVault.s(1149), NCVault.s(13932), NCVault.s(13933), NCVault.s(13934), NCVault.s(13935)]
                case .globalNiger: hosts = [NCVault.s(1150), NCVault.s(13936), NCVault.s(13937)]
                case .globalNigeria: hosts = [NCVault.s(1151), NCVault.s(13938), NCVault.s(13939), NCVault.s(13940), NCVault.s(13941), NCVault.s(13942), NCVault.s(13943), NCVault.s(13944), NCVault.s(13945), NCVault.s(13946), NCVault.s(13947), NCVault.s(13948), NCVault.s(13949), NCVault.s(13950), NCVault.s(13951), NCVault.s(13952), NCVault.s(13953), NCVault.s(13954), NCVault.s(13955), NCVault.s(13956), NCVault.s(13957), NCVault.s(13958), NCVault.s(13959), NCVault.s(13960), NCVault.s(13961), NCVault.s(13962)]
                case .globalSierraLeone: hosts = [NCVault.s(1152), NCVault.s(13963), NCVault.s(13964), NCVault.s(13965), NCVault.s(13966), NCVault.s(13967), NCVault.s(13968), NCVault.s(13969), NCVault.s(13970), NCVault.s(13971), NCVault.s(13972)]
                case .globalSenegal: hosts = [NCVault.s(1153), NCVault.s(13973), NCVault.s(13974), NCVault.s(13975), NCVault.s(13976), NCVault.s(13977), NCVault.s(13978), NCVault.s(13979), NCVault.s(13980)]
                case .globalSeychelles: hosts = [NCVault.s(1154), NCVault.s(13981), NCVault.s(13982)]
                case .globalSaoTome: hosts = [NCVault.s(1155), NCVault.s(13983)]
                case .globalEswatini: hosts = [NCVault.s(1156)]
                case .globalSomalia: hosts = [NCVault.s(1157), NCVault.s(13984), NCVault.s(13985), NCVault.s(13986), NCVault.s(13987), NCVault.s(13988), NCVault.s(13989), NCVault.s(13990), NCVault.s(13991), NCVault.s(13992), NCVault.s(13993)]
                case .globalTanzania: hosts = [NCVault.s(1158), NCVault.s(13994), NCVault.s(13995), NCVault.s(13996), NCVault.s(13997), NCVault.s(13998), NCVault.s(13999), NCVault.s(14000), NCVault.s(14001), NCVault.s(14002), NCVault.s(14003), NCVault.s(14004), NCVault.s(14005), NCVault.s(14006), NCVault.s(14007), NCVault.s(14008)]
                case .globalTunisia: hosts = [NCVault.s(1159), NCVault.s(14009), NCVault.s(14010), NCVault.s(14011), NCVault.s(14012), NCVault.s(14013), NCVault.s(14014), NCVault.s(14015), NCVault.s(14016), NCVault.s(14017)]
                case .globalUganda: hosts = [NCVault.s(1160), NCVault.s(14018), NCVault.s(14019), NCVault.s(14020), NCVault.s(14021), NCVault.s(14022), NCVault.s(14023), NCVault.s(14024), NCVault.s(14025), NCVault.s(14026), NCVault.s(14027), NCVault.s(14028)]
                case .globalChad: hosts = [NCVault.s(1161), NCVault.s(14029), NCVault.s(14030)]
                case .globalCentralAfricanRepublic: hosts = [NCVault.s(1162), NCVault.s(14031), NCVault.s(14032), NCVault.s(14033)]
                case .globalAntiguaBarbuda: hosts = [NCVault.s(1163), NCVault.s(14034), NCVault.s(14035)]
                case .globalBarbados: hosts = [NCVault.s(1164), NCVault.s(14036), NCVault.s(14037), NCVault.s(14038)]
                case .globalBahamas: hosts = [NCVault.s(1165), NCVault.s(14039)]
                case .globalPanama: hosts = [NCVault.s(1166), NCVault.s(14040), NCVault.s(14041), NCVault.s(14042), NCVault.s(14043), NCVault.s(14044), NCVault.s(14045), NCVault.s(14046), NCVault.s(14047), NCVault.s(14048), NCVault.s(14049), NCVault.s(14050), NCVault.s(14051), NCVault.s(14052), NCVault.s(14053), NCVault.s(14054), NCVault.s(14055), NCVault.s(14056)]
                case .globalBelize: hosts = [NCVault.s(1167), NCVault.s(14057), NCVault.s(14058), NCVault.s(14059), NCVault.s(14060), NCVault.s(14061), NCVault.s(14062), NCVault.s(14063), NCVault.s(14064)]
                case .globalDominicanRepublic: hosts = [NCVault.s(1168), NCVault.s(14065), NCVault.s(14066), NCVault.s(14067), NCVault.s(14068), NCVault.s(14069), NCVault.s(14070), NCVault.s(14071), NCVault.s(14072), NCVault.s(14073), NCVault.s(14074), NCVault.s(14075), NCVault.s(14076), NCVault.s(14077), NCVault.s(14078), NCVault.s(14079), NCVault.s(14080), NCVault.s(14081), NCVault.s(14082), NCVault.s(14083), NCVault.s(14084), NCVault.s(14085), NCVault.s(14086), NCVault.s(14087), NCVault.s(14088), NCVault.s(14089), NCVault.s(14090), NCVault.s(14091), NCVault.s(14092), NCVault.s(14093), NCVault.s(14094), NCVault.s(14095), NCVault.s(14096), NCVault.s(14097), NCVault.s(14098), NCVault.s(14099), NCVault.s(14100), NCVault.s(14101), NCVault.s(14102), NCVault.s(14103), NCVault.s(14104), NCVault.s(14105), NCVault.s(14106), NCVault.s(14107), NCVault.s(14108), NCVault.s(14109), NCVault.s(14110), NCVault.s(14111), NCVault.s(14112), NCVault.s(14113), NCVault.s(14114), NCVault.s(14115), NCVault.s(14116), NCVault.s(14117), NCVault.s(14118), NCVault.s(14119), NCVault.s(14120), NCVault.s(14121), NCVault.s(14122), NCVault.s(14123), NCVault.s(14124), NCVault.s(14125), NCVault.s(14126), NCVault.s(14127), NCVault.s(14128), NCVault.s(14129), NCVault.s(14130), NCVault.s(14131), NCVault.s(14132), NCVault.s(14133), NCVault.s(14134), NCVault.s(14135), NCVault.s(14136), NCVault.s(14137), NCVault.s(14138), NCVault.s(14139), NCVault.s(14140), NCVault.s(14141), NCVault.s(14142), NCVault.s(14143), NCVault.s(14144), NCVault.s(14145), NCVault.s(14146), NCVault.s(14147), NCVault.s(14148), NCVault.s(14149), NCVault.s(14150), NCVault.s(14151), NCVault.s(14152), NCVault.s(14153), NCVault.s(14154), NCVault.s(14155), NCVault.s(14156), NCVault.s(14157), NCVault.s(14158), NCVault.s(14159), NCVault.s(14160), NCVault.s(14161), NCVault.s(14162), NCVault.s(14163), NCVault.s(14164), NCVault.s(14165), NCVault.s(14166), NCVault.s(14167), NCVault.s(14168), NCVault.s(14169), NCVault.s(14170), NCVault.s(14171), NCVault.s(14172), NCVault.s(14173), NCVault.s(14174), NCVault.s(14175), NCVault.s(14176), NCVault.s(14177), NCVault.s(14178), NCVault.s(14179), NCVault.s(14180), NCVault.s(14181), NCVault.s(14182), NCVault.s(14183), NCVault.s(14184)]
                case .globalDominica: hosts = [NCVault.s(1169), NCVault.s(14185)]
                case .globalGrenada: hosts = [NCVault.s(1170), NCVault.s(14186), NCVault.s(14187), NCVault.s(14188), NCVault.s(14189)]
                case .globalCostaRica: hosts = [NCVault.s(1171), NCVault.s(14190), NCVault.s(14191), NCVault.s(14192), NCVault.s(14193), NCVault.s(14194), NCVault.s(14195), NCVault.s(14196), NCVault.s(14197), NCVault.s(14198), NCVault.s(14199), NCVault.s(14200), NCVault.s(14201), NCVault.s(14202), NCVault.s(14203), NCVault.s(14204), NCVault.s(14205), NCVault.s(14206), NCVault.s(14207), NCVault.s(14208), NCVault.s(14209), NCVault.s(14210), NCVault.s(14211), NCVault.s(14212), NCVault.s(14213), NCVault.s(14214), NCVault.s(14215), NCVault.s(14216)]
                case .globalHaiti: hosts = [NCVault.s(1172), NCVault.s(14217), NCVault.s(14218), NCVault.s(14219), NCVault.s(14220), NCVault.s(14221)]
                case .globalHonduras: hosts = [NCVault.s(1173), NCVault.s(14222), NCVault.s(14223), NCVault.s(14224), NCVault.s(14225), NCVault.s(14226), NCVault.s(14227), NCVault.s(14228), NCVault.s(14229), NCVault.s(14230), NCVault.s(14231), NCVault.s(14232), NCVault.s(14233), NCVault.s(14234), NCVault.s(14235), NCVault.s(14236), NCVault.s(14237), NCVault.s(14238), NCVault.s(14239), NCVault.s(14240), NCVault.s(14241), NCVault.s(14242), NCVault.s(14243), NCVault.s(14244), NCVault.s(14245), NCVault.s(14246), NCVault.s(14247), NCVault.s(14248), NCVault.s(14249), NCVault.s(14250), NCVault.s(14251), NCVault.s(14252), NCVault.s(14253), NCVault.s(14254)]
                case .globalMexico: hosts = [NCVault.s(1174), NCVault.s(14255), NCVault.s(14256), NCVault.s(14257), NCVault.s(14258), NCVault.s(14259), NCVault.s(14260), NCVault.s(14261), NCVault.s(14262), NCVault.s(14263), NCVault.s(14264), NCVault.s(14265), NCVault.s(14266), NCVault.s(14267), NCVault.s(14268), NCVault.s(14269), NCVault.s(14270), NCVault.s(14271), NCVault.s(14272), NCVault.s(14273), NCVault.s(14274), NCVault.s(14275), NCVault.s(14276), NCVault.s(14277), NCVault.s(14278), NCVault.s(14279), NCVault.s(14280), NCVault.s(14281), NCVault.s(14282), NCVault.s(14283), NCVault.s(14284), NCVault.s(14285), NCVault.s(14286), NCVault.s(14287), NCVault.s(14288), NCVault.s(14289), NCVault.s(14290), NCVault.s(14291), NCVault.s(14292), NCVault.s(14293), NCVault.s(14294), NCVault.s(14295), NCVault.s(14296), NCVault.s(14297), NCVault.s(14298), NCVault.s(14299), NCVault.s(14300), NCVault.s(14301), NCVault.s(14302), NCVault.s(14303), NCVault.s(14304), NCVault.s(14305), NCVault.s(14306), NCVault.s(14307), NCVault.s(14308), NCVault.s(14309), NCVault.s(14310), NCVault.s(14311), NCVault.s(14312), NCVault.s(14313), NCVault.s(14314), NCVault.s(14315), NCVault.s(14316), NCVault.s(14317), NCVault.s(14318), NCVault.s(14319), NCVault.s(14320), NCVault.s(14321), NCVault.s(14322), NCVault.s(14323), NCVault.s(14324), NCVault.s(14325), NCVault.s(14326), NCVault.s(14327), NCVault.s(14328), NCVault.s(14329), NCVault.s(14330), NCVault.s(14331), NCVault.s(14332), NCVault.s(14333), NCVault.s(14334), NCVault.s(14335), NCVault.s(14336), NCVault.s(14337), NCVault.s(14338), NCVault.s(14339), NCVault.s(14340), NCVault.s(14341), NCVault.s(14342), NCVault.s(14343), NCVault.s(14344), NCVault.s(14345), NCVault.s(14346), NCVault.s(14347), NCVault.s(14348), NCVault.s(14349), NCVault.s(14350), NCVault.s(14351), NCVault.s(14352), NCVault.s(14353), NCVault.s(14354), NCVault.s(14355), NCVault.s(14356), NCVault.s(14357), NCVault.s(14358), NCVault.s(14359), NCVault.s(14360), NCVault.s(14361), NCVault.s(14362), NCVault.s(14363), NCVault.s(14364), NCVault.s(14365), NCVault.s(14366), NCVault.s(14367), NCVault.s(14368), NCVault.s(14369), NCVault.s(14370), NCVault.s(14371), NCVault.s(14372), NCVault.s(14373), NCVault.s(14374), NCVault.s(14375), NCVault.s(14376), NCVault.s(14377), NCVault.s(14378), NCVault.s(14379), NCVault.s(14380), NCVault.s(14381), NCVault.s(14382), NCVault.s(14383), NCVault.s(14384), NCVault.s(14385), NCVault.s(14386), NCVault.s(14387), NCVault.s(14388), NCVault.s(14389), NCVault.s(14390), NCVault.s(14391), NCVault.s(14392), NCVault.s(14393), NCVault.s(14394), NCVault.s(14395), NCVault.s(14396), NCVault.s(14397), NCVault.s(14398), NCVault.s(14399), NCVault.s(14400), NCVault.s(14401), NCVault.s(14402), NCVault.s(14403), NCVault.s(14404), NCVault.s(14405), NCVault.s(14406), NCVault.s(14407), NCVault.s(14408), NCVault.s(14409), NCVault.s(14410), NCVault.s(14411), NCVault.s(14412), NCVault.s(14413), NCVault.s(14414), NCVault.s(14415), NCVault.s(14416), NCVault.s(14417), NCVault.s(14418), NCVault.s(14419), NCVault.s(14420), NCVault.s(14421), NCVault.s(14422), NCVault.s(14423), NCVault.s(14424), NCVault.s(14425), NCVault.s(14426), NCVault.s(14427), NCVault.s(14428), NCVault.s(14429), NCVault.s(14430), NCVault.s(14431), NCVault.s(14432), NCVault.s(14433), NCVault.s(14434), NCVault.s(14435), NCVault.s(14436), NCVault.s(14437), NCVault.s(14438), NCVault.s(14439), NCVault.s(14440), NCVault.s(14441), NCVault.s(14442), NCVault.s(14443), NCVault.s(14444), NCVault.s(14445), NCVault.s(14446), NCVault.s(14447), NCVault.s(14448), NCVault.s(14449), NCVault.s(14450), NCVault.s(14451), NCVault.s(14452), NCVault.s(14453), NCVault.s(14454), NCVault.s(14455), NCVault.s(14456), NCVault.s(14457), NCVault.s(14458), NCVault.s(14459), NCVault.s(14460), NCVault.s(14461), NCVault.s(14462), NCVault.s(14463), NCVault.s(14464), NCVault.s(14465), NCVault.s(14466), NCVault.s(14467), NCVault.s(14468), NCVault.s(14469), NCVault.s(14470), NCVault.s(14471), NCVault.s(14472), NCVault.s(14473), NCVault.s(14474), NCVault.s(14475), NCVault.s(14476), NCVault.s(14477), NCVault.s(14478), NCVault.s(14479), NCVault.s(14480), NCVault.s(14481), NCVault.s(14482), NCVault.s(14483), NCVault.s(14484), NCVault.s(14485), NCVault.s(14486), NCVault.s(14487), NCVault.s(14488), NCVault.s(14489), NCVault.s(14490), NCVault.s(14491), NCVault.s(14492), NCVault.s(14493), NCVault.s(14494), NCVault.s(14495), NCVault.s(14496), NCVault.s(14497), NCVault.s(14498), NCVault.s(14499), NCVault.s(14500), NCVault.s(14501), NCVault.s(14502), NCVault.s(14503), NCVault.s(14504), NCVault.s(14505), NCVault.s(14506), NCVault.s(14507), NCVault.s(14508), NCVault.s(14509), NCVault.s(14510), NCVault.s(14511), NCVault.s(14512), NCVault.s(14513), NCVault.s(14514), NCVault.s(14515), NCVault.s(14516), NCVault.s(14517), NCVault.s(14518), NCVault.s(14519), NCVault.s(14520), NCVault.s(14521), NCVault.s(14522), NCVault.s(14523), NCVault.s(14524), NCVault.s(14525), NCVault.s(14526), NCVault.s(14527), NCVault.s(14528), NCVault.s(14529), NCVault.s(14530), NCVault.s(14531), NCVault.s(14532), NCVault.s(14533), NCVault.s(14534), NCVault.s(14535), NCVault.s(14536), NCVault.s(14537), NCVault.s(14538), NCVault.s(14539), NCVault.s(14540), NCVault.s(14541), NCVault.s(14542), NCVault.s(14543), NCVault.s(14544), NCVault.s(14545), NCVault.s(14546), NCVault.s(14547), NCVault.s(14548), NCVault.s(14549), NCVault.s(14550), NCVault.s(14551), NCVault.s(14552), NCVault.s(14553), NCVault.s(14554), NCVault.s(14555), NCVault.s(14556), NCVault.s(14557), NCVault.s(14558), NCVault.s(14559), NCVault.s(14560), NCVault.s(14561), NCVault.s(14562), NCVault.s(14563), NCVault.s(14564), NCVault.s(14565), NCVault.s(14566), NCVault.s(14567), NCVault.s(14568), NCVault.s(14569), NCVault.s(14570), NCVault.s(14571), NCVault.s(14572), NCVault.s(14573), NCVault.s(14574), NCVault.s(14575), NCVault.s(14576), NCVault.s(14577), NCVault.s(14578), NCVault.s(14579), NCVault.s(14580), NCVault.s(14581), NCVault.s(14582), NCVault.s(14583), NCVault.s(14584), NCVault.s(14585), NCVault.s(14586), NCVault.s(14587), NCVault.s(14588), NCVault.s(14589), NCVault.s(14590), NCVault.s(14591), NCVault.s(14592), NCVault.s(14593), NCVault.s(14594), NCVault.s(14595), NCVault.s(14596), NCVault.s(14597), NCVault.s(14598), NCVault.s(14599), NCVault.s(14600), NCVault.s(14601), NCVault.s(14602), NCVault.s(14603), NCVault.s(14604), NCVault.s(14605), NCVault.s(14606), NCVault.s(14607), NCVault.s(14608), NCVault.s(14609), NCVault.s(14610), NCVault.s(14611), NCVault.s(14612)]
                case .globalNicaragua: hosts = [NCVault.s(1175), NCVault.s(14613), NCVault.s(14614), NCVault.s(14615), NCVault.s(14616), NCVault.s(14617), NCVault.s(14618), NCVault.s(14619), NCVault.s(14620), NCVault.s(14621)]
                case .globalElSalvador: hosts = [NCVault.s(1176), NCVault.s(14622), NCVault.s(14623), NCVault.s(14624), NCVault.s(14625), NCVault.s(14626), NCVault.s(14627), NCVault.s(14628), NCVault.s(14629), NCVault.s(14630), NCVault.s(14631), NCVault.s(14632), NCVault.s(14633), NCVault.s(14634), NCVault.s(14635), NCVault.s(14636), NCVault.s(14637), NCVault.s(14638), NCVault.s(14639), NCVault.s(14640)]
                case .globalSaintKittsNevis: hosts = [NCVault.s(1177), NCVault.s(14641), NCVault.s(14642)]
                case .globalSaintLucia: hosts = [NCVault.s(1178), NCVault.s(14643), NCVault.s(14644)]
                case .globalSaintVincentGrenadines: hosts = [NCVault.s(1179)]
                case .globalTrinidadTobago: hosts = [NCVault.s(1180), NCVault.s(14645), NCVault.s(14646), NCVault.s(14647), NCVault.s(14648), NCVault.s(14649)]
                case .globalGuatemala: hosts = [NCVault.s(1181), NCVault.s(14650), NCVault.s(14651), NCVault.s(14652), NCVault.s(14653), NCVault.s(14654), NCVault.s(14655), NCVault.s(14656), NCVault.s(14657), NCVault.s(14658), NCVault.s(14659), NCVault.s(14660), NCVault.s(14661), NCVault.s(14662), NCVault.s(14663), NCVault.s(14664), NCVault.s(14665), NCVault.s(14666), NCVault.s(14667), NCVault.s(14668), NCVault.s(14669), NCVault.s(14670), NCVault.s(14671), NCVault.s(14672), NCVault.s(14673), NCVault.s(14674), NCVault.s(14675)]
                case .globalJamaica: hosts = [NCVault.s(1182), NCVault.s(14676), NCVault.s(14677), NCVault.s(14678), NCVault.s(14679), NCVault.s(14680), NCVault.s(14681), NCVault.s(14682), NCVault.s(14683)]
                case .globalMonaco: hosts = [NCVault.s(1183), NCVault.s(14684)]
                case .globalSudan: hosts = [NCVault.s(1184), NCVault.s(14685)]
                case .globalSouthSudan: hosts = [NCVault.s(1185), NCVault.s(14686), NCVault.s(14687), NCVault.s(14688), NCVault.s(14689)]
                case .globalZambia: hosts = [NCVault.s(1186), NCVault.s(14690), NCVault.s(14691), NCVault.s(14692)]
                case .globalCapeVerde: hosts = [NCVault.s(1187), NCVault.s(14693), NCVault.s(14694)]
                case .globalArgentina: hosts = [NCVault.s(1188), NCVault.s(14695), NCVault.s(14696), NCVault.s(14697), NCVault.s(14698), NCVault.s(14699), NCVault.s(14700), NCVault.s(14701), NCVault.s(14702), NCVault.s(14703), NCVault.s(14704), NCVault.s(14705), NCVault.s(14706), NCVault.s(14707), NCVault.s(14708), NCVault.s(14709), NCVault.s(14710), NCVault.s(14711), NCVault.s(14712), NCVault.s(14713), NCVault.s(14714), NCVault.s(14715), NCVault.s(14716), NCVault.s(14717), NCVault.s(14718), NCVault.s(14719), NCVault.s(14720), NCVault.s(14721), NCVault.s(14722), NCVault.s(14723), NCVault.s(14724), NCVault.s(14725), NCVault.s(14726), NCVault.s(14727), NCVault.s(14728), NCVault.s(14729), NCVault.s(14730), NCVault.s(14731), NCVault.s(14732), NCVault.s(14733), NCVault.s(14734), NCVault.s(14735), NCVault.s(14736), NCVault.s(14737), NCVault.s(14738), NCVault.s(14739), NCVault.s(14740), NCVault.s(14741), NCVault.s(14742), NCVault.s(14743), NCVault.s(14744), NCVault.s(14745), NCVault.s(14746), NCVault.s(14747), NCVault.s(14748), NCVault.s(14749), NCVault.s(14750), NCVault.s(14751), NCVault.s(14752), NCVault.s(14753), NCVault.s(14754), NCVault.s(14755), NCVault.s(14756), NCVault.s(14757), NCVault.s(14758), NCVault.s(14759), NCVault.s(14760), NCVault.s(14761), NCVault.s(14762), NCVault.s(14763), NCVault.s(14764), NCVault.s(14765), NCVault.s(14766), NCVault.s(14767), NCVault.s(14768), NCVault.s(14769), NCVault.s(14770), NCVault.s(14771), NCVault.s(14772), NCVault.s(14773), NCVault.s(14774), NCVault.s(14775), NCVault.s(14776), NCVault.s(14777), NCVault.s(14778), NCVault.s(14779), NCVault.s(14780), NCVault.s(14781), NCVault.s(14782), NCVault.s(14783), NCVault.s(14784), NCVault.s(14785), NCVault.s(14786), NCVault.s(14787), NCVault.s(14788), NCVault.s(14789), NCVault.s(14790), NCVault.s(14791), NCVault.s(14792), NCVault.s(14793), NCVault.s(14794), NCVault.s(14795), NCVault.s(14796), NCVault.s(14797), NCVault.s(14798), NCVault.s(14799), NCVault.s(14800), NCVault.s(14801), NCVault.s(14802), NCVault.s(14803), NCVault.s(14804), NCVault.s(14805), NCVault.s(14806), NCVault.s(14807), NCVault.s(14808), NCVault.s(14809), NCVault.s(14810), NCVault.s(14811), NCVault.s(14812), NCVault.s(14813), NCVault.s(14814), NCVault.s(14815), NCVault.s(14816), NCVault.s(14817), NCVault.s(14818), NCVault.s(14819), NCVault.s(14820), NCVault.s(14821), NCVault.s(14822), NCVault.s(14823), NCVault.s(14824), NCVault.s(14825), NCVault.s(14826), NCVault.s(14827), NCVault.s(14828), NCVault.s(14829), NCVault.s(14830), NCVault.s(14831), NCVault.s(14832), NCVault.s(14833), NCVault.s(14834), NCVault.s(14835), NCVault.s(14836), NCVault.s(14837), NCVault.s(14838), NCVault.s(14839), NCVault.s(14840), NCVault.s(14841), NCVault.s(14842), NCVault.s(14843), NCVault.s(14844), NCVault.s(14845), NCVault.s(14846), NCVault.s(14847), NCVault.s(14848), NCVault.s(14849), NCVault.s(14850), NCVault.s(14851), NCVault.s(14852), NCVault.s(14853), NCVault.s(14854), NCVault.s(14855), NCVault.s(14856), NCVault.s(14857), NCVault.s(14858), NCVault.s(14859), NCVault.s(14860), NCVault.s(14861), NCVault.s(14862), NCVault.s(14863), NCVault.s(14864), NCVault.s(14865), NCVault.s(14866), NCVault.s(14867), NCVault.s(14868), NCVault.s(14869), NCVault.s(14870), NCVault.s(14871), NCVault.s(14872), NCVault.s(14873), NCVault.s(14874), NCVault.s(14875), NCVault.s(14876), NCVault.s(14877), NCVault.s(14878), NCVault.s(14879), NCVault.s(14880), NCVault.s(14881), NCVault.s(14882)]
                case .globalParaguay: hosts = [NCVault.s(1189), NCVault.s(14883), NCVault.s(14884), NCVault.s(14885), NCVault.s(14886), NCVault.s(14887), NCVault.s(14888), NCVault.s(14889), NCVault.s(14890), NCVault.s(14891), NCVault.s(14892), NCVault.s(14893), NCVault.s(14894), NCVault.s(14895), NCVault.s(14896), NCVault.s(14897), NCVault.s(14898), NCVault.s(14899), NCVault.s(14900), NCVault.s(14901), NCVault.s(14902), NCVault.s(14903), NCVault.s(14904), NCVault.s(14905), NCVault.s(14906), NCVault.s(14907), NCVault.s(14908), NCVault.s(14909), NCVault.s(14910), NCVault.s(14911), NCVault.s(14912), NCVault.s(14913), NCVault.s(14914), NCVault.s(14915), NCVault.s(14916), NCVault.s(14917), NCVault.s(14918), NCVault.s(14919), NCVault.s(14920), NCVault.s(14921), NCVault.s(14922), NCVault.s(14923), NCVault.s(14924), NCVault.s(14925)]
                case .globalPeru: hosts = [NCVault.s(1190), NCVault.s(14926), NCVault.s(14927), NCVault.s(14928), NCVault.s(14929), NCVault.s(14930), NCVault.s(14931), NCVault.s(14932), NCVault.s(14933), NCVault.s(14934), NCVault.s(14935), NCVault.s(14936), NCVault.s(14937), NCVault.s(14938), NCVault.s(14939), NCVault.s(14940), NCVault.s(14941), NCVault.s(14942), NCVault.s(14943), NCVault.s(14944), NCVault.s(14945), NCVault.s(14946), NCVault.s(14947), NCVault.s(14948), NCVault.s(14949), NCVault.s(14950), NCVault.s(14951), NCVault.s(14952), NCVault.s(14953), NCVault.s(14954), NCVault.s(14955), NCVault.s(14956), NCVault.s(14957), NCVault.s(14958), NCVault.s(14959), NCVault.s(14960), NCVault.s(14961), NCVault.s(14962), NCVault.s(14963), NCVault.s(14964), NCVault.s(14965), NCVault.s(14966), NCVault.s(14967), NCVault.s(14968), NCVault.s(14969), NCVault.s(14970), NCVault.s(14971), NCVault.s(14972), NCVault.s(14973), NCVault.s(14974), NCVault.s(14975), NCVault.s(14976), NCVault.s(14977), NCVault.s(14978), NCVault.s(14979), NCVault.s(14980), NCVault.s(14981), NCVault.s(14982), NCVault.s(14983), NCVault.s(14984), NCVault.s(14985), NCVault.s(14986), NCVault.s(14987), NCVault.s(14988), NCVault.s(14989), NCVault.s(14990), NCVault.s(14991), NCVault.s(14992), NCVault.s(14993), NCVault.s(14994), NCVault.s(14995), NCVault.s(14996), NCVault.s(14997), NCVault.s(14998), NCVault.s(14999), NCVault.s(15000), NCVault.s(15001), NCVault.s(15002), NCVault.s(15003), NCVault.s(15004), NCVault.s(15005), NCVault.s(15006), NCVault.s(15007), NCVault.s(15008), NCVault.s(15009), NCVault.s(15010), NCVault.s(15011), NCVault.s(15012), NCVault.s(15013), NCVault.s(15014), NCVault.s(15015), NCVault.s(15016), NCVault.s(15017), NCVault.s(15018), NCVault.s(15019), NCVault.s(15020), NCVault.s(15021), NCVault.s(15022), NCVault.s(15023), NCVault.s(15024), NCVault.s(15025), NCVault.s(15026), NCVault.s(15027), NCVault.s(15028), NCVault.s(15029), NCVault.s(15030), NCVault.s(15031), NCVault.s(15032), NCVault.s(15033), NCVault.s(15034), NCVault.s(15035), NCVault.s(15036), NCVault.s(15037), NCVault.s(15038), NCVault.s(15039), NCVault.s(15040), NCVault.s(15041), NCVault.s(15042), NCVault.s(15043), NCVault.s(15044), NCVault.s(15045), NCVault.s(15046), NCVault.s(15047), NCVault.s(15048), NCVault.s(15049), NCVault.s(15050), NCVault.s(15051), NCVault.s(15052), NCVault.s(15053), NCVault.s(15054), NCVault.s(15055), NCVault.s(15056), NCVault.s(15057), NCVault.s(15058), NCVault.s(15059), NCVault.s(15060), NCVault.s(15061), NCVault.s(15062), NCVault.s(15063), NCVault.s(15064), NCVault.s(15065), NCVault.s(15066), NCVault.s(15067), NCVault.s(15068), NCVault.s(15069), NCVault.s(15070), NCVault.s(15071), NCVault.s(15072), NCVault.s(15073), NCVault.s(15074), NCVault.s(15075), NCVault.s(15076), NCVault.s(15077), NCVault.s(15078), NCVault.s(15079), NCVault.s(15080), NCVault.s(15081), NCVault.s(15082), NCVault.s(15083), NCVault.s(15084), NCVault.s(15085), NCVault.s(15086), NCVault.s(15087), NCVault.s(15088), NCVault.s(15089), NCVault.s(15090), NCVault.s(15091), NCVault.s(15092), NCVault.s(15093), NCVault.s(15094), NCVault.s(15095), NCVault.s(15096), NCVault.s(15097), NCVault.s(15098), NCVault.s(15099), NCVault.s(15100), NCVault.s(15101), NCVault.s(15102), NCVault.s(15103), NCVault.s(15104), NCVault.s(15105), NCVault.s(15106), NCVault.s(15107), NCVault.s(15108), NCVault.s(15109), NCVault.s(15110), NCVault.s(15111), NCVault.s(15112), NCVault.s(15113), NCVault.s(15114), NCVault.s(15115), NCVault.s(15116), NCVault.s(15117)]
                case .globalBolivia: hosts = [NCVault.s(1191), NCVault.s(15118), NCVault.s(15119), NCVault.s(15120), NCVault.s(15121), NCVault.s(15122), NCVault.s(15123), NCVault.s(15124), NCVault.s(15125), NCVault.s(15126), NCVault.s(15127), NCVault.s(15128), NCVault.s(15129), NCVault.s(15130), NCVault.s(15131), NCVault.s(15132), NCVault.s(15133), NCVault.s(15134), NCVault.s(15135), NCVault.s(15136), NCVault.s(15137), NCVault.s(15138)]
                case .globalEcuador: hosts = [NCVault.s(1192), NCVault.s(15139), NCVault.s(15140), NCVault.s(15141), NCVault.s(15142), NCVault.s(15143), NCVault.s(15144), NCVault.s(15145), NCVault.s(15146), NCVault.s(15147), NCVault.s(15148), NCVault.s(15149), NCVault.s(15150), NCVault.s(15151), NCVault.s(15152), NCVault.s(15153), NCVault.s(15154), NCVault.s(15155), NCVault.s(15156), NCVault.s(15157), NCVault.s(15158), NCVault.s(15159), NCVault.s(15160), NCVault.s(15161), NCVault.s(15162), NCVault.s(15163), NCVault.s(15164), NCVault.s(15165), NCVault.s(15166), NCVault.s(15167), NCVault.s(15168), NCVault.s(15169), NCVault.s(15170), NCVault.s(15171), NCVault.s(15172), NCVault.s(15173), NCVault.s(15174), NCVault.s(15175), NCVault.s(15176), NCVault.s(15177), NCVault.s(15178), NCVault.s(15179), NCVault.s(15180), NCVault.s(15181), NCVault.s(15182), NCVault.s(15183), NCVault.s(15184), NCVault.s(15185), NCVault.s(15186), NCVault.s(15187), NCVault.s(15188), NCVault.s(15189), NCVault.s(15190), NCVault.s(15191), NCVault.s(15192), NCVault.s(15193), NCVault.s(15194), NCVault.s(15195), NCVault.s(15196), NCVault.s(15197), NCVault.s(15198), NCVault.s(15199), NCVault.s(15200), NCVault.s(15201), NCVault.s(15202), NCVault.s(15203), NCVault.s(15204), NCVault.s(15205), NCVault.s(15206), NCVault.s(15207), NCVault.s(15208), NCVault.s(15209), NCVault.s(15210), NCVault.s(15211), NCVault.s(15212), NCVault.s(15213), NCVault.s(15214), NCVault.s(15215), NCVault.s(15216), NCVault.s(15217), NCVault.s(15218), NCVault.s(15219), NCVault.s(15220), NCVault.s(15221), NCVault.s(15222), NCVault.s(15223), NCVault.s(15224), NCVault.s(15225), NCVault.s(15226), NCVault.s(15227), NCVault.s(15228), NCVault.s(15229), NCVault.s(15230), NCVault.s(15231), NCVault.s(15232), NCVault.s(15233), NCVault.s(15234), NCVault.s(15235), NCVault.s(15236), NCVault.s(15237), NCVault.s(15238), NCVault.s(15239), NCVault.s(15240), NCVault.s(15241), NCVault.s(15242), NCVault.s(15243), NCVault.s(15244), NCVault.s(15245), NCVault.s(15246), NCVault.s(15247), NCVault.s(15248), NCVault.s(15249), NCVault.s(15250), NCVault.s(15251), NCVault.s(15252), NCVault.s(15253), NCVault.s(15254), NCVault.s(15255), NCVault.s(15256), NCVault.s(15257), NCVault.s(15258), NCVault.s(15259), NCVault.s(15260), NCVault.s(15261), NCVault.s(15262), NCVault.s(15263), NCVault.s(15264), NCVault.s(15265), NCVault.s(15266), NCVault.s(15267), NCVault.s(15268), NCVault.s(15269), NCVault.s(15270), NCVault.s(15271), NCVault.s(15272), NCVault.s(15273), NCVault.s(15274), NCVault.s(15275), NCVault.s(15276), NCVault.s(15277), NCVault.s(15278), NCVault.s(15279)]
                case .globalGuyana: hosts = [NCVault.s(1193), NCVault.s(15280), NCVault.s(15281), NCVault.s(15282), NCVault.s(15283), NCVault.s(15284)]
                case .globalSuriname: hosts = [NCVault.s(1194), NCVault.s(15285), NCVault.s(15286), NCVault.s(15287), NCVault.s(15288), NCVault.s(15289)]
                case .globalVenezuela: hosts = [NCVault.s(1195), NCVault.s(15290), NCVault.s(15291), NCVault.s(15292), NCVault.s(15293), NCVault.s(15294), NCVault.s(15295), NCVault.s(15296), NCVault.s(15297), NCVault.s(15298), NCVault.s(15299), NCVault.s(15300), NCVault.s(15301), NCVault.s(15302), NCVault.s(15303), NCVault.s(15304), NCVault.s(15305), NCVault.s(15306), NCVault.s(15307), NCVault.s(15308), NCVault.s(15309), NCVault.s(15310), NCVault.s(15311), NCVault.s(15312), NCVault.s(15313), NCVault.s(15314), NCVault.s(15315), NCVault.s(15316), NCVault.s(15317), NCVault.s(15318), NCVault.s(15319), NCVault.s(15320), NCVault.s(15321), NCVault.s(15322), NCVault.s(15323), NCVault.s(15324), NCVault.s(15325), NCVault.s(15326), NCVault.s(15327), NCVault.s(15328), NCVault.s(15329), NCVault.s(15330), NCVault.s(15331), NCVault.s(15332), NCVault.s(15333), NCVault.s(15334), NCVault.s(15335), NCVault.s(15336), NCVault.s(15337), NCVault.s(15338), NCVault.s(15339), NCVault.s(15340), NCVault.s(15341), NCVault.s(15342), NCVault.s(15343), NCVault.s(15344), NCVault.s(15345), NCVault.s(15346), NCVault.s(15347), NCVault.s(15348), NCVault.s(15349), NCVault.s(15350), NCVault.s(15351), NCVault.s(15352), NCVault.s(15353), NCVault.s(15354), NCVault.s(15355), NCVault.s(15356), NCVault.s(15357), NCVault.s(15358), NCVault.s(15359), NCVault.s(15360), NCVault.s(15361), NCVault.s(15362), NCVault.s(15363), NCVault.s(15364), NCVault.s(15365), NCVault.s(15366), NCVault.s(15367), NCVault.s(15368), NCVault.s(15369), NCVault.s(15370), NCVault.s(15371), NCVault.s(15372), NCVault.s(15373), NCVault.s(15374), NCVault.s(15375), NCVault.s(15376), NCVault.s(15377), NCVault.s(15378), NCVault.s(15379), NCVault.s(15380), NCVault.s(15381), NCVault.s(15382), NCVault.s(15383), NCVault.s(15384), NCVault.s(15385), NCVault.s(15386), NCVault.s(15387), NCVault.s(15388), NCVault.s(15389), NCVault.s(15390), NCVault.s(15391), NCVault.s(15392), NCVault.s(15393), NCVault.s(15394), NCVault.s(15395), NCVault.s(15396), NCVault.s(15397), NCVault.s(15398), NCVault.s(15399), NCVault.s(15400), NCVault.s(15401), NCVault.s(15402), NCVault.s(15403), NCVault.s(15404), NCVault.s(15405), NCVault.s(15406), NCVault.s(15407), NCVault.s(15408), NCVault.s(15409), NCVault.s(15410), NCVault.s(15411), NCVault.s(15412), NCVault.s(15413), NCVault.s(15414), NCVault.s(15415), NCVault.s(15416), NCVault.s(15417), NCVault.s(15418), NCVault.s(15419), NCVault.s(15420), NCVault.s(15421), NCVault.s(15422), NCVault.s(15423), NCVault.s(15424), NCVault.s(15425), NCVault.s(15426), NCVault.s(15427), NCVault.s(15428), NCVault.s(15429), NCVault.s(15430), NCVault.s(15431), NCVault.s(15432), NCVault.s(15433), NCVault.s(15434), NCVault.s(15435), NCVault.s(15436), NCVault.s(15437), NCVault.s(15438), NCVault.s(15439), NCVault.s(15440), NCVault.s(15441), NCVault.s(15442), NCVault.s(15443), NCVault.s(15444), NCVault.s(15445), NCVault.s(15446), NCVault.s(15447), NCVault.s(15448), NCVault.s(15449), NCVault.s(15450), NCVault.s(15451), NCVault.s(15452), NCVault.s(15453), NCVault.s(15454), NCVault.s(15455), NCVault.s(15456), NCVault.s(15457), NCVault.s(15458), NCVault.s(15459), NCVault.s(15460), NCVault.s(15461), NCVault.s(15462), NCVault.s(15463), NCVault.s(15464), NCVault.s(15465), NCVault.s(15466), NCVault.s(15467), NCVault.s(15468), NCVault.s(15469), NCVault.s(15470), NCVault.s(15471), NCVault.s(15472), NCVault.s(15473), NCVault.s(15474), NCVault.s(15475), NCVault.s(15476), NCVault.s(15477), NCVault.s(15478), NCVault.s(15479), NCVault.s(15480), NCVault.s(15481), NCVault.s(15482), NCVault.s(15483), NCVault.s(15484), NCVault.s(15485), NCVault.s(15486), NCVault.s(15487), NCVault.s(15488), NCVault.s(15489), NCVault.s(15490), NCVault.s(15491), NCVault.s(15492), NCVault.s(15493), NCVault.s(15494), NCVault.s(15495), NCVault.s(15496), NCVault.s(15497), NCVault.s(15498), NCVault.s(15499), NCVault.s(15500), NCVault.s(15501), NCVault.s(15502), NCVault.s(15503), NCVault.s(15504), NCVault.s(15505), NCVault.s(15506), NCVault.s(15507), NCVault.s(15508), NCVault.s(15509), NCVault.s(15510), NCVault.s(15511), NCVault.s(15512), NCVault.s(15513), NCVault.s(15514), NCVault.s(15515), NCVault.s(15516), NCVault.s(15517), NCVault.s(15518), NCVault.s(15519), NCVault.s(15520), NCVault.s(15521), NCVault.s(15522), NCVault.s(15523), NCVault.s(15524), NCVault.s(15525)]
                case .globalUruguay: hosts = [NCVault.s(1196), NCVault.s(15526), NCVault.s(15527), NCVault.s(15528), NCVault.s(15529), NCVault.s(15530), NCVault.s(15531), NCVault.s(15532), NCVault.s(15533), NCVault.s(15534), NCVault.s(15535)]
                case .globalChile: hosts = [NCVault.s(1197), NCVault.s(15536), NCVault.s(15537), NCVault.s(15538), NCVault.s(15539), NCVault.s(15540), NCVault.s(15541), NCVault.s(15542), NCVault.s(15543), NCVault.s(15544), NCVault.s(15545), NCVault.s(15546), NCVault.s(15547), NCVault.s(15548), NCVault.s(15549), NCVault.s(15550), NCVault.s(15551), NCVault.s(15552), NCVault.s(15553), NCVault.s(15554), NCVault.s(15555), NCVault.s(15556), NCVault.s(15557), NCVault.s(15558), NCVault.s(15559), NCVault.s(15560), NCVault.s(15561), NCVault.s(15562), NCVault.s(15563), NCVault.s(15564), NCVault.s(15565), NCVault.s(15566), NCVault.s(15567), NCVault.s(15568), NCVault.s(15569), NCVault.s(15570), NCVault.s(15571), NCVault.s(15572), NCVault.s(15573), NCVault.s(15574), NCVault.s(15575), NCVault.s(15576), NCVault.s(15577), NCVault.s(15578), NCVault.s(15579), NCVault.s(15580), NCVault.s(15581), NCVault.s(15582), NCVault.s(15583), NCVault.s(15584), NCVault.s(15585), NCVault.s(15586), NCVault.s(15587), NCVault.s(15588), NCVault.s(15589), NCVault.s(15590), NCVault.s(15591), NCVault.s(15592), NCVault.s(15593), NCVault.s(15594), NCVault.s(15595), NCVault.s(15596), NCVault.s(15597), NCVault.s(15598), NCVault.s(15599), NCVault.s(15600), NCVault.s(15601), NCVault.s(15602), NCVault.s(15603), NCVault.s(15604), NCVault.s(15605), NCVault.s(15606), NCVault.s(15607), NCVault.s(15608), NCVault.s(15609), NCVault.s(15610), NCVault.s(15611), NCVault.s(15612), NCVault.s(15613), NCVault.s(15614), NCVault.s(15615), NCVault.s(15616), NCVault.s(15617), NCVault.s(15618), NCVault.s(15619), NCVault.s(15620), NCVault.s(15621), NCVault.s(15622), NCVault.s(15623), NCVault.s(15624), NCVault.s(15625), NCVault.s(15626), NCVault.s(15627), NCVault.s(15628), NCVault.s(15629), NCVault.s(15630), NCVault.s(15631), NCVault.s(15632), NCVault.s(15633), NCVault.s(15634), NCVault.s(15635), NCVault.s(15636), NCVault.s(15637), NCVault.s(15638), NCVault.s(15639), NCVault.s(15640), NCVault.s(15641), NCVault.s(15642), NCVault.s(15643), NCVault.s(15644), NCVault.s(15645), NCVault.s(15646), NCVault.s(15647), NCVault.s(15648), NCVault.s(15649), NCVault.s(15650), NCVault.s(15651), NCVault.s(15652), NCVault.s(15653), NCVault.s(15654), NCVault.s(15655), NCVault.s(15656), NCVault.s(15657), NCVault.s(15658), NCVault.s(15659), NCVault.s(15660), NCVault.s(15661), NCVault.s(15662), NCVault.s(15663), NCVault.s(15664), NCVault.s(15665), NCVault.s(15666), NCVault.s(15667), NCVault.s(15668), NCVault.s(15669), NCVault.s(15670), NCVault.s(15671), NCVault.s(15672), NCVault.s(15673), NCVault.s(15674), NCVault.s(15675), NCVault.s(15676), NCVault.s(15677), NCVault.s(15678), NCVault.s(15679), NCVault.s(15680), NCVault.s(15681), NCVault.s(15682), NCVault.s(15683), NCVault.s(15684), NCVault.s(15685), NCVault.s(15686), NCVault.s(15687), NCVault.s(15688), NCVault.s(15689), NCVault.s(15690), NCVault.s(15691), NCVault.s(15692), NCVault.s(15693), NCVault.s(15694)]
                case .globalPapuaNewGuinea: hosts = [NCVault.s(1198), NCVault.s(15695), NCVault.s(15696), NCVault.s(15697), NCVault.s(15698), NCVault.s(15699), NCVault.s(15700), NCVault.s(15701)]
                case .globalFiji: hosts = [NCVault.s(1199), NCVault.s(15702), NCVault.s(15703), NCVault.s(15704), NCVault.s(15705), NCVault.s(15706), NCVault.s(15707), NCVault.s(15708), NCVault.s(15709), NCVault.s(15710), NCVault.s(15711), NCVault.s(15712)]
                case .globalKiribati: hosts = [NCVault.s(1200), NCVault.s(15713), NCVault.s(15714)]
                case .globalMarshallIslands: hosts = [NCVault.s(1201), NCVault.s(15715)]
                case .globalMicronesia: hosts = [NCVault.s(1202), NCVault.s(15716)]
                case .globalNauru: hosts = [NCVault.s(1203), NCVault.s(15717), NCVault.s(15718)]
                case .globalPalau: hosts = [NCVault.s(1204), NCVault.s(15719), NCVault.s(15720)]
                case .globalSamoa: hosts = [NCVault.s(1205), NCVault.s(15721), NCVault.s(15722)]
                case .globalSolomonIslands: hosts = [NCVault.s(1206), NCVault.s(15723), NCVault.s(15724), NCVault.s(15725), NCVault.s(15726), NCVault.s(15727)]
                case .globalTonga: hosts = [NCVault.s(1207), NCVault.s(15728), NCVault.s(15729)]
                case .globalTuvalu: hosts = [NCVault.s(1208), NCVault.s(15730)]
                case .globalVanuatu: hosts = [NCVault.s(1209), NCVault.s(15731), NCVault.s(15732), NCVault.s(15733)]
                case .globalNewZealand: hosts = [NCVault.s(1210), NCVault.s(15734), NCVault.s(15735), NCVault.s(15736), NCVault.s(15737), NCVault.s(15738), NCVault.s(15739), NCVault.s(15740), NCVault.s(15741), NCVault.s(15742), NCVault.s(15743), NCVault.s(15744), NCVault.s(15745), NCVault.s(15746), NCVault.s(15747), NCVault.s(15748), NCVault.s(15749), NCVault.s(15750), NCVault.s(15751), NCVault.s(15752), NCVault.s(15753), NCVault.s(15754), NCVault.s(15755), NCVault.s(15756), NCVault.s(15757), NCVault.s(15758), NCVault.s(15759), NCVault.s(15760), NCVault.s(15761), NCVault.s(15762), NCVault.s(15763), NCVault.s(15764), NCVault.s(15765), NCVault.s(15766), NCVault.s(15767), NCVault.s(15768), NCVault.s(15769), NCVault.s(15770), NCVault.s(15771), NCVault.s(15772), NCVault.s(15773), NCVault.s(15774), NCVault.s(15775), NCVault.s(15776), NCVault.s(15777), NCVault.s(15778), NCVault.s(15779), NCVault.s(15780), NCVault.s(15781), NCVault.s(15782), NCVault.s(15783), NCVault.s(15784), NCVault.s(15785), NCVault.s(15786), NCVault.s(15787), NCVault.s(15788), NCVault.s(15789), NCVault.s(15790), NCVault.s(15791), NCVault.s(15792), NCVault.s(15793)]
                default: hosts = [NCVault.s(1397)]
                }
            }
            var bestHost = hosts[0]
            var best = Double.greatestFiniteMagnitude

            let firstProbed = await withTaskGroup(of: (String, Double).self) { group in
                for host in hosts {
                    group.addTask {
                        let ms = await self.tcpPing(host: host, timeout: 1.2)
                        return (host, ms ?? Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            let topHosts = firstProbed.filter { $0.1 < .greatestFiniteMagnitude }
                .sorted { $0.1 < $1.1 }.prefix(30).map { $0.0 }
            let confirmed = await withTaskGroup(of: (String, Double).self) { group in
                for host in topHosts {
                    group.addTask {
                        var total = 0.0
                        var bestMs = Double.greatestFiniteMagnitude
                        var ok = 0
                        for _ in 0..<3 {
                            if let ms = await self.tcpPing(host: host, timeout: 1.2) {
                                total += ms
                                bestMs = min(bestMs, ms)
                                ok += 1
                            }
                        }
                        if ok == 0 { return (host, Double.greatestFiniteMagnitude) }

                        return (host, bestMs * 0.5 + total / Double(ok) * 0.5 + Double(3 - ok) * 150)
                    }
                }
                var results: [(String, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            let confirmedDict = Dictionary(confirmed, uniquingKeysWith: { first, _ in first })
            let probed = firstProbed.map { (host, ms) in (host, confirmedDict[host] ?? ms) }
            if gen != runGeneration { return }
            for (host, ms) in probed where ms < best {
                best = ms
                bestHost = host
            }

            var bestPort: UInt16? = nil
            let latencyNodes: [String] = node.isChina ? [NCVault.s(15794), NCVault.s(15795), NCVault.s(15796), NCVault.s(15797), NCVault.s(15798), NCVault.s(15799), NCVault.s(15800), NCVault.s(15801), NCVault.s(15802), NCVault.s(15803), NCVault.s(15804), NCVault.s(15805), NCVault.s(15806), NCVault.s(15807), NCVault.s(15808), NCVault.s(15809), NCVault.s(15810), NCVault.s(15811), NCVault.s(15812), NCVault.s(15813), NCVault.s(15814), NCVault.s(15815), NCVault.s(15816), NCVault.s(15817), NCVault.s(15818), NCVault.s(15819), NCVault.s(15820), NCVault.s(15821), NCVault.s(15822), NCVault.s(15823), NCVault.s(15824), NCVault.s(15825), NCVault.s(15826), NCVault.s(15827), NCVault.s(15828), NCVault.s(15829), NCVault.s(15830), NCVault.s(15831), NCVault.s(15832), NCVault.s(15833), NCVault.s(15834), NCVault.s(15835), NCVault.s(15836), NCVault.s(15837), NCVault.s(15838), NCVault.s(15839), NCVault.s(15840), NCVault.s(15841), NCVault.s(15842), NCVault.s(15843), NCVault.s(15844), NCVault.s(15845), NCVault.s(15846), NCVault.s(15847), NCVault.s(15848), NCVault.s(15849), NCVault.s(15850), NCVault.s(15851), NCVault.s(15852), NCVault.s(15853), NCVault.s(15854), NCVault.s(15855), NCVault.s(15856), NCVault.s(15857), NCVault.s(15858), NCVault.s(15859), NCVault.s(15860), NCVault.s(15861), NCVault.s(15862), NCVault.s(15863), NCVault.s(15864), NCVault.s(15865), NCVault.s(15866), NCVault.s(15867), NCVault.s(15868), NCVault.s(15869), NCVault.s(15870), NCVault.s(15871), NCVault.s(15872), NCVault.s(15873), NCVault.s(15874), NCVault.s(15875), NCVault.s(15876), NCVault.s(15877), NCVault.s(15878), NCVault.s(15879), NCVault.s(15880), NCVault.s(15881), NCVault.s(15882), NCVault.s(15883), NCVault.s(15884), NCVault.s(15885), NCVault.s(15886), NCVault.s(15887), NCVault.s(15888), NCVault.s(15811), NCVault.s(15889), NCVault.s(15890), NCVault.s(15835), NCVault.s(15891), NCVault.s(15892)] : [NCVault.s(15794), NCVault.s(15795), NCVault.s(15796), NCVault.s(15797), NCVault.s(15798), NCVault.s(15799), NCVault.s(15800), NCVault.s(15801), NCVault.s(15802), NCVault.s(15803), NCVault.s(15804), NCVault.s(15805), NCVault.s(15806), NCVault.s(15807), NCVault.s(15808), NCVault.s(15809), NCVault.s(15810), NCVault.s(15811), NCVault.s(15812), NCVault.s(15813), NCVault.s(15814), NCVault.s(15815), NCVault.s(15816), NCVault.s(15817), NCVault.s(15818), NCVault.s(15819), NCVault.s(15820), NCVault.s(15821), NCVault.s(15822), NCVault.s(15823), NCVault.s(15824), NCVault.s(15825), NCVault.s(15826), NCVault.s(15827), NCVault.s(15828), NCVault.s(15829), NCVault.s(15830), NCVault.s(15831), NCVault.s(15832), NCVault.s(15833), NCVault.s(15834), NCVault.s(15835), NCVault.s(15836), NCVault.s(15837), NCVault.s(15838), NCVault.s(15839), NCVault.s(15840), NCVault.s(15841), NCVault.s(15842), NCVault.s(15843), NCVault.s(15844), NCVault.s(15845), NCVault.s(15846), NCVault.s(15847), NCVault.s(15848), NCVault.s(15849), NCVault.s(15850), NCVault.s(15851), NCVault.s(15852), NCVault.s(15853), NCVault.s(15854), NCVault.s(15855), NCVault.s(15856), NCVault.s(15857), NCVault.s(15858), NCVault.s(15859), NCVault.s(15860), NCVault.s(15861), NCVault.s(15862), NCVault.s(15863), NCVault.s(15864), NCVault.s(15865), NCVault.s(15866), NCVault.s(15867), NCVault.s(15868), NCVault.s(15869), NCVault.s(15870), NCVault.s(15871), NCVault.s(15872), NCVault.s(15873), NCVault.s(15874), NCVault.s(15875), NCVault.s(15876), NCVault.s(15877), NCVault.s(15878), NCVault.s(15879), NCVault.s(15880), NCVault.s(15881), NCVault.s(15882), NCVault.s(15883), NCVault.s(15884), NCVault.s(15885), NCVault.s(15886), NCVault.s(15887), NCVault.s(15888), NCVault.s(15811), NCVault.s(15889), NCVault.s(15890), NCVault.s(15835), NCVault.s(15891), NCVault.s(15892), NCVault.s(15893), NCVault.s(15894), NCVault.s(15895), NCVault.s(15896), NCVault.s(15897), NCVault.s(15898), NCVault.s(15899), NCVault.s(15900), NCVault.s(15901), NCVault.s(15902), NCVault.s(15903), NCVault.s(15904), NCVault.s(15905), NCVault.s(15906), NCVault.s(15907), NCVault.s(15908), NCVault.s(15909), NCVault.s(15910), NCVault.s(15911), NCVault.s(15912), NCVault.s(15913), NCVault.s(15914), NCVault.s(15915), NCVault.s(15916), NCVault.s(15917), NCVault.s(15918), NCVault.s(15919), NCVault.s(15920), NCVault.s(15921), NCVault.s(15922), NCVault.s(15923), NCVault.s(15924), NCVault.s(15925), NCVault.s(15926), NCVault.s(15927), NCVault.s(15928), NCVault.s(15929), NCVault.s(15930), NCVault.s(15931), NCVault.s(15932), NCVault.s(15933), NCVault.s(15934), NCVault.s(15935), NCVault.s(15936), NCVault.s(15937), NCVault.s(15938), NCVault.s(15939), NCVault.s(15940), NCVault.s(15941), NCVault.s(15942), NCVault.s(15943), NCVault.s(15944), NCVault.s(15945), NCVault.s(15946), NCVault.s(15947), NCVault.s(15948), NCVault.s(15949), NCVault.s(15950), NCVault.s(15951), NCVault.s(15952), NCVault.s(15953), NCVault.s(15954), NCVault.s(15955), NCVault.s(15956), NCVault.s(15957), NCVault.s(15958), NCVault.s(15959), NCVault.s(15960), NCVault.s(15961), NCVault.s(15962), NCVault.s(15963), NCVault.s(15964), NCVault.s(15965), NCVault.s(15966), NCVault.s(15967), NCVault.s(15968), NCVault.s(15969), NCVault.s(15970), NCVault.s(15971), NCVault.s(15972), NCVault.s(15973), NCVault.s(15974), NCVault.s(15975), NCVault.s(15976), NCVault.s(15977), NCVault.s(15978), NCVault.s(15979), NCVault.s(15980), NCVault.s(15981), NCVault.s(15982), NCVault.s(15983), NCVault.s(15984), NCVault.s(15985), NCVault.s(15986), NCVault.s(15987), NCVault.s(15988), NCVault.s(15989), NCVault.s(15990), NCVault.s(15991), NCVault.s(15992), NCVault.s(15993), NCVault.s(15994), NCVault.s(15995), NCVault.s(15996), NCVault.s(15997), NCVault.s(15998), NCVault.s(15999), NCVault.s(16000), NCVault.s(16001), NCVault.s(16002), NCVault.s(16003), NCVault.s(16004), NCVault.s(16005), NCVault.s(16006)]
            let latencyProbed = await withTaskGroup(of: (String, UInt16, Double).self) { group in
                for entry in latencyNodes {
                    group.addTask {
                        let parts = entry.split(separator: ":")
                        guard parts.count == 2, let port = UInt16(parts[1]) else { return (entry, 0, Double.greatestFiniteMagnitude) }
                        let ms = await self.tcpPing(host: String(parts[0]), port: port, timeout: 1.2)
                        return (String(parts[0]), port, ms ?? Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, UInt16, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            let latTop: [(String, UInt16, Double)] = Array(latencyProbed.filter { $0.2 < Double.greatestFiniteMagnitude }.sorted { $0.2 < $1.2 }.prefix(20))
            let latConfirmed = await withTaskGroup(of: (String, UInt16, Double).self) { group in
                for (host, port, _) in latTop {
                    group.addTask {
                        var total = 0.0
                        var ok = 0
                        for _ in 0..<5 {
                            if let ms = await self.tcpPing(host: host, port: port, timeout: 1.2) { total += ms; ok += 1 }
                        }
                        return (host, port, ok > 0 ? total / Double(ok) + Double(5 - ok) * 100 : Double.greatestFiniteMagnitude)
                    }
                }
                var results: [(String, UInt16, Double)] = []
                for await r in group { results.append(r) }
                return results
            }
            if gen != runGeneration { return }
            let latBest = latConfirmed.filter { $0.2 < Double.greatestFiniteMagnitude }.min { $0.2 < $1.2 }
            if let latBest {
                best = latBest.2
                bestHost = latBest.0
                bestPort = latBest.1
            }
            lastLatencyNode = bestHost

            if node == .cloudflare {
                var routeURL: [String: String] = [
                    NCVault.s(1386): NCVault.s(16007),
                    NCVault.s(1387): NCVault.s(16008),
                    NCVault.s(1388): NCVault.s(16009),
                    NCVault.s(1389): NCVault.s(16010),
                    NCVault.s(1390): NCVault.s(16011),
                    NCVault.s(1391): NCVault.s(16012),
                    NCVault.s(1392): NCVault.s(16013),
                    NCVault.s(1393): NCVault.s(16014),
                    NCVault.s(1394): NCVault.s(16015),
                    NCVault.s(1395): NCVault.s(16016),
                    NCVault.s(1396): NCVault.s(16017),
                    NCVault.s(1397): NCVault.s(51),
                    NCVault.s(1398): NCVault.s(52),
                    NCVault.s(1399): NCVault.s(63),
                    NCVault.s(1400): NCVault.s(67),
                    NCVault.s(1401): NCVault.s(73),
                    NCVault.s(1402): NCVault.s(89),
                    NCVault.s(1403): NCVault.s(100),
                    NCVault.s(1404): NCVault.s(109),
                    NCVault.s(1405): NCVault.s(117),
                    NCVault.s(1406): NCVault.s(53),
                    NCVault.s(1407): NCVault.s(68),
                    NCVault.s(1408): NCVault.s(74),
                    NCVault.s(1409): NCVault.s(90),
                    NCVault.s(1410): NCVault.s(118),
                    NCVault.s(1430): NCVault.s(206),
                    NCVault.s(1431): NCVault.s(207),
                    NCVault.s(1435): NCVault.s(200),
                    NCVault.s(1370): NCVault.s(45),
                    NCVault.s(1371): NCVault.s(30),
                    NCVault.s(1372): NCVault.s(46),
                    NCVault.s(1373): NCVault.s(32),
                    NCVault.s(1374): NCVault.s(33),
                    NCVault.s(1375): NCVault.s(18),
                    NCVault.s(1376): NCVault.s(31),
                ]
                for h in hosts where routeURL[h] == nil { routeURL[h] = NCVault.f(16018, ["\(h)"]) }
                var routeUpload: [String: String] = [
                    NCVault.s(1386): NCVault.s(16019),
                    NCVault.s(1387): NCVault.s(16020),
                    NCVault.s(1388): NCVault.s(16021),
                    NCVault.s(1389): NCVault.s(16022),
                    NCVault.s(1390): NCVault.s(16023),
                    NCVault.s(1391): NCVault.s(16024),
                    NCVault.s(1392): NCVault.s(16025),
                    NCVault.s(1393): NCVault.s(16026),
                    NCVault.s(1394): NCVault.s(16027),
                    NCVault.s(1395): NCVault.s(16028),
                    NCVault.s(1396): NCVault.s(16029),
                    NCVault.s(1370): NCVault.s(623),
                    NCVault.s(1371): NCVault.s(608),
                    NCVault.s(1372): NCVault.s(624),
                    NCVault.s(1373): NCVault.s(610),
                    NCVault.s(1374): NCVault.s(611),
                    NCVault.s(1375): NCVault.s(596),
                    NCVault.s(1376): NCVault.s(609),
                ]
                for h in hosts where routeUpload[h] == nil { routeUpload[h] = NCVault.f(16030, ["\(h)"]) }
                let ranked = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }
                let gdl = Array(ranked.prefix(8).compactMap { routeURL[$0.0] })
                autoDownloadURLs = gdl.isEmpty
                    ? [NCVault.s(51)]
                    : gdl + [NCVault.s(51)] + Array(gdl.prefix(6)) + Array(gdl.prefix(3)) + Array(gdl.prefix(3)) + Array(gdl.prefix(1))
                let cfUp = NCVault.s(585)
                let gul = Array(ranked.prefix(8).compactMap { routeUpload[$0.0] })
                autoUploadURLs = gul.isEmpty ? [cfUp] : gul + Array(gul.prefix(6)) + Array(gul.prefix(3)) + Array(gul.prefix(3)) + Array(gul.prefix(1))
            }

            if node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan || node == .globalUAE || node == .globalUkraine || node == .globalRussia || node == .globalSwitzerland || node == .globalBelgium || node == .globalBrazil || node == .globalFrance || node == .globalRomania || node == .globalThailand || node == .globalVietnam || node == .globalSouthAfrica || node == .globalArmenia || node == .globalColombia || node == .globalTurkmenistan || node == .globalPhilippines || node == .globalAfghanistan || node == .globalOman || node == .globalAzerbaijan || node == .globalBahrain || node == .globalBhutan || node == .globalTimorLeste || node == .globalGeorgia || node == .globalKazakhstan || node == .globalKyrgyzstan || node == .globalCambodia || node == .globalQatar || node == .globalKuwait || node == .globalLaos || node == .globalLebanon || node == .globalMaldives || node == .globalMalaysia || node == .globalMongolia || node == .globalBangladesh || node == .globalMyanmar || node == .globalNepal || node == .globalSaudiArabia || node == .globalSriLanka || node == .globalTajikistan || node == .globalBrunei || node == .globalUzbekistan || node == .globalSyria || node == .globalYemen || node == .globalIraq || node == .globalIran || node == .globalIndonesia || node == .globalJordan || node == .globalCyprus || node == .globalAlbania || node == .globalAndorra || node == .globalAustria || node == .globalBelarus || node == .globalBulgaria || node == .globalNorthMacedonia || node == .globalIceland || node == .globalBosnia || node == .globalDenmark || node == .globalMontenegro || node == .globalCzechia || node == .globalCroatia || node == .globalLatvia || node == .globalLithuania || node == .globalLiechtenstein || node == .globalLuxembourg || node == .globalMalta || node == .globalMoldova || node == .globalNorway || node == .globalPortugal || node == .globalSerbia || node == .globalSlovakia || node == .globalSlovenia || node == .globalGreece || node == .globalHungary || node == .globalEstonia || node == .globalIreland || node == .globalAlgeria || node == .globalEgypt || node == .globalEthiopia || node == .globalAngola || node == .globalBenin || node == .globalBotswana || node == .globalBurkinaFaso || node == .globalBurundi || node == .globalEquatorialGuinea || node == .globalTogo || node == .globalGambia || node == .globalDRCongo || node == .globalGhana || node == .globalGabon || node == .globalDjibouti || node == .globalGuinea || node == .globalZimbabwe || node == .globalCameroon || node == .globalComoros || node == .globalCoteDIvoire || node == .globalKenya || node == .globalLesotho || node == .globalLiberia || node == .globalLibya || node == .globalRwanda || node == .globalMadagascar || node == .globalMalawi || node == .globalMali || node == .globalMauritius || node == .globalMauritania || node == .globalMorocco || node == .globalMozambique || node == .globalNamibia || node == .globalNiger || node == .globalNigeria || node == .globalSierraLeone || node == .globalSenegal || node == .globalSeychelles || node == .globalSaoTome || node == .globalEswatini || node == .globalSomalia || node == .globalTanzania || node == .globalTunisia || node == .globalUganda || node == .globalChad || node == .globalCentralAfricanRepublic || node == .globalAntiguaBarbuda || node == .globalBarbados || node == .globalBahamas || node == .globalPanama || node == .globalBelize || node == .globalDominicanRepublic || node == .globalDominica || node == .globalGrenada || node == .globalCostaRica || node == .globalHaiti || node == .globalHonduras || node == .globalMexico || node == .globalNicaragua || node == .globalElSalvador || node == .globalSaintKittsNevis || node == .globalSaintLucia || node == .globalSaintVincentGrenadines || node == .globalTrinidadTobago || node == .globalGuatemala || node == .globalJamaica || node == .globalMonaco || node == .globalSudan || node == .globalSouthSudan || node == .globalZambia || node == .globalCapeVerde || node == .globalArgentina || node == .globalParaguay || node == .globalPeru || node == .globalBolivia || node == .globalEcuador || node == .globalGuyana || node == .globalSuriname || node == .globalVenezuela || node == .globalUruguay || node == .globalChile || node == .globalPapuaNewGuinea || node == .globalFiji || node == .globalKiribati || node == .globalMarshallIslands || node == .globalMicronesia || node == .globalNauru || node == .globalPalau || node == .globalSamoa || node == .globalSolomonIslands || node == .globalTonga || node == .globalTuvalu || node == .globalVanuatu || node == .globalNewZealand {
                let jpDownload: [String: String] = [
                    NCVault.s(1403): NCVault.s(100),
                    NCVault.s(1404): NCVault.s(109),
                    NCVault.s(1430): NCVault.s(206),
                    NCVault.s(1431): NCVault.s(207),
                    NCVault.s(1435): NCVault.s(200),
                    NCVault.s(1439): NCVault.s(194),
                    NCVault.s(1443): NCVault.s(189),
                    NCVault.s(1446): NCVault.s(183),
                    NCVault.s(1450): NCVault.s(177),
                    NCVault.s(1454): NCVault.s(170),
                    NCVault.s(1458): NCVault.s(161),
                    NCVault.s(1459): NCVault.s(162),
                    NCVault.s(1463): NCVault.s(155),
                    NCVault.s(1467): NCVault.s(136),
                    NCVault.s(1468): NCVault.s(137),
                    NCVault.s(1472): NCVault.s(127),
                    NCVault.s(1473): NCVault.s(128),
                    NCVault.s(1405): NCVault.s(117),
                    NCVault.s(1410): NCVault.s(118),
                    NCVault.s(1402): NCVault.s(89),
                    NCVault.s(1409): NCVault.s(90),
                    NCVault.s(1401): NCVault.s(73),
                    NCVault.s(1408): NCVault.s(74),
                    NCVault.s(1400): NCVault.s(67),
                    NCVault.s(1407): NCVault.s(68),
                    NCVault.s(1399): NCVault.s(63),
                    NCVault.s(1398): NCVault.s(52),
                    NCVault.s(1406): NCVault.s(53),
                ]
                let jpUpload: [String: String] = [:]
                let sorted = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }

                let dlURLs = Array(sorted.prefix(8).map { jpDownload[$0.0] ?? NCVault.f(16031, ["\($0.0)"]) })
                let ulURLs = Array(sorted.prefix(8).map { jpUpload[$0.0] ?? NCVault.f(16032, ["\($0.0)"]) })
                autoDownloadURLs = dlURLs.isEmpty
                    ? [NCVault.s(51)]
                    : dlURLs + Array(dlURLs.prefix(6)) + Array(dlURLs.prefix(3)) + Array(dlURLs.prefix(3)) + Array(dlURLs.prefix(1))
                autoUploadURLs = ulURLs.isEmpty
                    ? [NCVault.s(585)]
                    : ulURLs + Array(ulURLs.prefix(6)) + Array(ulURLs.prefix(3)) + Array(ulURLs.prefix(3)) + Array(ulURLs.prefix(1))
            }

            if node.isChina {
                let mirrorURL: [String: String] = [
                    NCVault.s(1384): NCVault.s(16033),
                    NCVault.s(1385): NCVault.s(16034),
                    NCVault.s(1377): NCVault.s(16035),
                    NCVault.s(1378): NCVault.s(16036),
                    NCVault.s(1379): NCVault.s(16037),
                    NCVault.s(1380): NCVault.s(16038),
                    NCVault.s(1381): NCVault.s(16039),
                    NCVault.s(1382): NCVault.s(16040),
                    NCVault.s(1383): NCVault.s(16041),
                    NCVault.s(1392): NCVault.s(16013),
                    NCVault.s(1393): NCVault.s(16014),
                    NCVault.s(1394): NCVault.s(16015),
                    NCVault.s(1395): NCVault.s(16016),
                    NCVault.s(1396): NCVault.s(16017),
                    NCVault.s(1391): NCVault.s(16012),
                    NCVault.s(1386): NCVault.s(16007),
                    NCVault.s(1387): NCVault.s(16008),
                    NCVault.s(1388): NCVault.s(16009),
                    NCVault.s(1389): NCVault.s(16010),
                    NCVault.s(1390): NCVault.s(16011),
                    NCVault.s(1248): NCVault.s(2),
                    NCVault.s(1249): NCVault.s(3),
                    NCVault.s(1250): NCVault.s(4),
                    NCVault.s(1251): NCVault.s(5),
                    NCVault.s(1252): NCVault.s(6),
                    NCVault.s(1253): NCVault.s(7),
                    NCVault.s(1254): NCVault.s(8),
                    NCVault.s(1255): NCVault.s(9),
                    NCVault.s(1256): NCVault.s(10),
                    NCVault.s(1257): NCVault.s(11),
                    NCVault.s(1258): NCVault.s(12),
                    NCVault.s(1259): NCVault.s(13),
                    NCVault.s(1260): NCVault.s(19),
                    NCVault.s(1261): NCVault.s(20),
                    NCVault.s(1262): NCVault.s(21),
                    NCVault.s(1263): NCVault.s(22),
                    NCVault.s(1264): NCVault.s(23),
                    NCVault.s(1265): NCVault.s(24),
                    NCVault.s(1266): NCVault.s(25),
                    NCVault.s(1267): NCVault.s(26),
                    NCVault.s(1268): NCVault.s(27),
                    NCVault.s(1269): NCVault.s(28),
                    NCVault.s(1270): NCVault.s(29),
                    NCVault.s(1271): NCVault.s(34),
                    NCVault.s(1272): NCVault.s(35),
                    NCVault.s(1273): NCVault.s(36),
                    NCVault.s(1274): NCVault.s(37),
                    NCVault.s(1275): NCVault.s(38),
                    NCVault.s(1276): NCVault.s(39),
                    NCVault.s(1277): NCVault.s(40),
                    NCVault.s(1278): NCVault.s(41),
                    NCVault.s(1279): NCVault.s(42),
                    NCVault.s(1280): NCVault.s(43),
                    NCVault.s(1281): NCVault.s(44),
                    NCVault.s(1282): NCVault.s(50),
                    NCVault.s(1288): NCVault.s(16042),
                    NCVault.s(1370): NCVault.s(45),
                    NCVault.s(1371): NCVault.s(30),
                    NCVault.s(1372): NCVault.s(46),
                    NCVault.s(1373): NCVault.s(32),
                    NCVault.s(1374): NCVault.s(33),
                    NCVault.s(1375): NCVault.s(18),
                    NCVault.s(1376): NCVault.s(31),
                    NCVault.s(1289): NCVault.s(47),
                    NCVault.s(1290): NCVault.s(48),
                    NCVault.s(1291): NCVault.s(49),
                    NCVault.s(1292): NCVault.s(15),
                    NCVault.s(1293): NCVault.s(16),
                    NCVault.s(1294): NCVault.s(17),
                    NCVault.s(1295): NCVault.s(16043),
                    NCVault.s(1296): NCVault.s(16044),
                    NCVault.s(1297): NCVault.s(16045),
                    NCVault.s(1298): NCVault.s(16046),
                    NCVault.s(1299): NCVault.s(16047),
                    NCVault.s(1300): NCVault.s(16048),
                    NCVault.s(1301): NCVault.s(16049),
                    NCVault.s(1302): NCVault.s(16050),
                    NCVault.s(1303): NCVault.s(16051),
                    NCVault.s(1304): NCVault.s(16052),
                    NCVault.s(1305): NCVault.s(16053),
                    NCVault.s(1306): NCVault.s(16054),
                    NCVault.s(1307): NCVault.s(16055),
                    NCVault.s(1308): NCVault.s(16056),
                    NCVault.s(1309): NCVault.s(16057),
                    NCVault.s(1310): NCVault.s(16058),
                    NCVault.s(1311): NCVault.s(16059),
                    NCVault.s(1312): NCVault.s(16060),
                    NCVault.s(1313): NCVault.s(16061),
                    NCVault.s(1314): NCVault.s(16062),
                    NCVault.s(1315): NCVault.s(16063),
                    NCVault.s(1316): NCVault.s(16064),
                    NCVault.s(1317): NCVault.s(16065),
                    NCVault.s(1318): NCVault.s(16066),
                    NCVault.s(1319): NCVault.s(16067),
                    NCVault.s(1320): NCVault.s(16068),
                    NCVault.s(1321): NCVault.s(16069),
                    NCVault.s(1322): NCVault.s(16070),
                    NCVault.s(1323): NCVault.s(16071),
                    NCVault.s(1324): NCVault.s(16072),
                    NCVault.s(1325): NCVault.s(16073),
                    NCVault.s(1326): NCVault.s(16074),
                    NCVault.s(1327): NCVault.s(16075),
                    NCVault.s(1328): NCVault.s(16076),
                    NCVault.s(1329): NCVault.s(16077),
                    NCVault.s(1330): NCVault.s(16078),
                    NCVault.s(1331): NCVault.s(16079),
                    NCVault.s(1332): NCVault.s(16080),
                    NCVault.s(1333): NCVault.s(16081),
                    NCVault.s(1334): NCVault.s(16082),
                    NCVault.s(1335): NCVault.s(16083),
                    NCVault.s(1336): NCVault.s(16084),
                    NCVault.s(1337): NCVault.s(16085),
                    NCVault.s(1338): NCVault.s(16086),
                    NCVault.s(1339): NCVault.s(16087),
                    NCVault.s(1340): NCVault.s(16088),
                    NCVault.s(1341): NCVault.s(16089),
                    NCVault.s(1342): NCVault.s(16090),
                    NCVault.s(1343): NCVault.s(16091),
                    NCVault.s(1344): NCVault.s(16092),
                    NCVault.s(1345): NCVault.s(16093),
                    NCVault.s(1346): NCVault.s(16094),
                    NCVault.s(1347): NCVault.s(16095),
                    NCVault.s(1348): NCVault.s(16096),
                    NCVault.s(1349): NCVault.s(16097),
                    NCVault.s(1350): NCVault.s(16098),
                    NCVault.s(1351): NCVault.s(16099),
                    NCVault.s(1352): NCVault.s(16100),
                    NCVault.s(1353): NCVault.s(16101),
                    NCVault.s(1354): NCVault.s(16102),
                    NCVault.s(1355): NCVault.s(16103),
                    NCVault.s(1356): NCVault.s(16104),
                    NCVault.s(1357): NCVault.s(16105),
                    NCVault.s(1358): NCVault.s(16106),
                    NCVault.s(1359): NCVault.s(16107),
                    NCVault.s(1360): NCVault.s(16108),
                    NCVault.s(1361): NCVault.s(16109),
                    NCVault.s(1362): NCVault.s(16110),
                    NCVault.s(1363): NCVault.s(16111),
                    NCVault.s(1364): NCVault.s(16112),
                    NCVault.s(1365): NCVault.s(16113),
                    NCVault.s(1366): NCVault.s(16114),
                    NCVault.s(1367): NCVault.s(16115),
                    NCVault.s(1368): NCVault.s(16116),
                    NCVault.s(1369): NCVault.s(16117),
                ]
                let uploadURL: [String: String] = [
                    NCVault.s(1384): NCVault.s(16118),
                    NCVault.s(1385): NCVault.s(16119),
                    NCVault.s(1377): NCVault.s(16120),
                    NCVault.s(1378): NCVault.s(16121),
                    NCVault.s(1379): NCVault.s(16122),
                    NCVault.s(1380): NCVault.s(16123),
                    NCVault.s(1381): NCVault.s(16124),
                    NCVault.s(1382): NCVault.s(16125),
                    NCVault.s(1383): NCVault.s(16126),
                    NCVault.s(1392): NCVault.s(16025),
                    NCVault.s(1393): NCVault.s(16026),
                    NCVault.s(1394): NCVault.s(16027),
                    NCVault.s(1395): NCVault.s(16028),
                    NCVault.s(1396): NCVault.s(16029),
                    NCVault.s(1391): NCVault.s(16024),
                    NCVault.s(1386): NCVault.s(16019),
                    NCVault.s(1387): NCVault.s(16020),
                    NCVault.s(1388): NCVault.s(16021),
                    NCVault.s(1389): NCVault.s(16022),
                    NCVault.s(1390): NCVault.s(16023),
                    NCVault.s(1253): NCVault.s(586),
                    NCVault.s(1254): NCVault.s(587),
                    NCVault.s(1255): NCVault.s(588),
                    NCVault.s(1256): NCVault.s(589),
                    NCVault.s(1257): NCVault.s(590),
                    NCVault.s(1258): NCVault.s(591),
                    NCVault.s(1259): NCVault.s(592),
                    NCVault.s(1260): NCVault.s(597),
                    NCVault.s(1261): NCVault.s(598),
                    NCVault.s(1262): NCVault.s(599),
                    NCVault.s(1263): NCVault.s(600),
                    NCVault.s(1264): NCVault.s(601),
                    NCVault.s(1265): NCVault.s(602),
                    NCVault.s(1266): NCVault.s(603),
                    NCVault.s(1267): NCVault.s(604),
                    NCVault.s(1268): NCVault.s(605),
                    NCVault.s(1269): NCVault.s(606),
                    NCVault.s(1270): NCVault.s(607),
                    NCVault.s(1271): NCVault.s(612),
                    NCVault.s(1272): NCVault.s(613),
                    NCVault.s(1273): NCVault.s(614),
                    NCVault.s(1274): NCVault.s(615),
                    NCVault.s(1275): NCVault.s(616),
                    NCVault.s(1276): NCVault.s(617),
                    NCVault.s(1277): NCVault.s(618),
                    NCVault.s(1278): NCVault.s(619),
                    NCVault.s(1279): NCVault.s(620),
                    NCVault.s(1280): NCVault.s(621),
                    NCVault.s(1281): NCVault.s(622),
                    NCVault.s(1282): NCVault.s(628),
                    NCVault.s(1283): NCVault.s(629),
                    NCVault.s(1288): NCVault.s(16127),
                    NCVault.s(1370): NCVault.s(623),
                    NCVault.s(1371): NCVault.s(608),
                    NCVault.s(1372): NCVault.s(624),
                    NCVault.s(1373): NCVault.s(610),
                    NCVault.s(1374): NCVault.s(611),
                    NCVault.s(1375): NCVault.s(596),
                    NCVault.s(1376): NCVault.s(609),
                    NCVault.s(1289): NCVault.s(625),
                    NCVault.s(1290): NCVault.s(626),
                    NCVault.s(1291): NCVault.s(627),
                    NCVault.s(1292): NCVault.s(593),
                    NCVault.s(1293): NCVault.s(594),
                    NCVault.s(1294): NCVault.s(595),
                    NCVault.s(1295): NCVault.s(16128),
                    NCVault.s(1296): NCVault.s(16129),
                    NCVault.s(1297): NCVault.s(16130),
                    NCVault.s(1298): NCVault.s(16131),
                    NCVault.s(1299): NCVault.s(16132),
                    NCVault.s(1300): NCVault.s(16133),
                    NCVault.s(1301): NCVault.s(16134),
                    NCVault.s(1302): NCVault.s(16135),
                    NCVault.s(1303): NCVault.s(16136),
                    NCVault.s(1304): NCVault.s(16137),
                    NCVault.s(1305): NCVault.s(16138),
                    NCVault.s(1306): NCVault.s(16139),
                    NCVault.s(1307): NCVault.s(16140),
                    NCVault.s(1308): NCVault.s(16141),
                    NCVault.s(1309): NCVault.s(16142),
                    NCVault.s(1310): NCVault.s(16143),
                    NCVault.s(1311): NCVault.s(16144),
                    NCVault.s(1312): NCVault.s(16145),
                    NCVault.s(1313): NCVault.s(16146),
                    NCVault.s(1314): NCVault.s(16147),
                    NCVault.s(1315): NCVault.s(16148),
                    NCVault.s(1316): NCVault.s(16149),
                    NCVault.s(1317): NCVault.s(16150),
                    NCVault.s(1318): NCVault.s(16151),
                    NCVault.s(1319): NCVault.s(16152),
                    NCVault.s(1320): NCVault.s(16153),
                    NCVault.s(1321): NCVault.s(16154),
                    NCVault.s(1322): NCVault.s(16155),
                    NCVault.s(1323): NCVault.s(16156),
                    NCVault.s(1324): NCVault.s(16157),
                    NCVault.s(1325): NCVault.s(16158),
                    NCVault.s(1326): NCVault.s(16159),
                    NCVault.s(1327): NCVault.s(16160),
                    NCVault.s(1328): NCVault.s(16161),
                    NCVault.s(1329): NCVault.s(16162),
                    NCVault.s(1330): NCVault.s(16163),
                    NCVault.s(1331): NCVault.s(16164),
                    NCVault.s(1332): NCVault.s(16165),
                    NCVault.s(1333): NCVault.s(16166),
                    NCVault.s(1334): NCVault.s(16167),
                    NCVault.s(1335): NCVault.s(16168),
                    NCVault.s(1336): NCVault.s(16169),
                    NCVault.s(1337): NCVault.s(16170),
                    NCVault.s(1338): NCVault.s(16171),
                    NCVault.s(1339): NCVault.s(16172),
                    NCVault.s(1340): NCVault.s(16173),
                    NCVault.s(1341): NCVault.s(16174),
                    NCVault.s(1342): NCVault.s(16175),
                    NCVault.s(1343): NCVault.s(16176),
                    NCVault.s(1344): NCVault.s(16177),
                    NCVault.s(1345): NCVault.s(16178),
                    NCVault.s(1346): NCVault.s(16179),
                    NCVault.s(1347): NCVault.s(16180),
                    NCVault.s(1348): NCVault.s(16181),
                    NCVault.s(1349): NCVault.s(16182),
                    NCVault.s(1350): NCVault.s(16183),
                    NCVault.s(1351): NCVault.s(16184),
                    NCVault.s(1352): NCVault.s(16185),
                    NCVault.s(1353): NCVault.s(16186),
                    NCVault.s(1354): NCVault.s(16187),
                    NCVault.s(1355): NCVault.s(16188),
                    NCVault.s(1356): NCVault.s(16189),
                    NCVault.s(1357): NCVault.s(16190),
                    NCVault.s(1358): NCVault.s(16191),
                    NCVault.s(1359): NCVault.s(16192),
                    NCVault.s(1360): NCVault.s(16193),
                    NCVault.s(1361): NCVault.s(16194),
                    NCVault.s(1362): NCVault.s(16195),
                    NCVault.s(1363): NCVault.s(16196),
                    NCVault.s(1364): NCVault.s(16197),
                    NCVault.s(1365): NCVault.s(16198),
                    NCVault.s(1366): NCVault.s(16199),
                    NCVault.s(1367): NCVault.s(16200),
                    NCVault.s(1368): NCVault.s(16201),
                    NCVault.s(1369): NCVault.s(16202),
                ]
                let sorted = probed
                    .filter { $0.1 < .greatestFiniteMagnitude }
                    .sorted { $0.1 < $1.1 }
                let ddl = Array(sorted.compactMap { mirrorURL[$0.0] }.prefix(8))
                autoDownloadURLs = ddl.isEmpty
                    ? [NCVault.s(51)]
                    : ddl + Array(ddl.prefix(6)) + Array(ddl.prefix(3)) + Array(ddl.prefix(3)) + Array(ddl.prefix(1))
                let cf = NCVault.s(585)
                let dul = Array(sorted.prefix(8).compactMap { uploadURL[$0.0] })
                autoUploadURLs = dul.isEmpty ? [cf] : dul + Array(dul.prefix(6)) + Array(dul.prefix(3)) + Array(dul.prefix(3)) + Array(dul.prefix(1))
            }
            guard best < .greatestFiniteMagnitude else {
                throw URLError(.cannotConnectToHost)
            }
            var samples: [Double] = []
            var failures = 0
            let total = 100
            for i in 0..<total {
                if gen != runGeneration { return }
                var sample = await tcpPing(host: bestHost, port: bestPort)
                if sample == nil {

                    try? await Task.sleep(nanoseconds: 100_000_000)
                    sample = await tcpPing(host: bestHost, port: bestPort)
                }
                if let ms = sample {
                    samples.append(ms)
                    if gen == runGeneration { ping = samples.reduce(0, +) / Double(samples.count) }
                } else {
                    failures += 1
                    if gen == runGeneration { loss = Double(failures) / Double(total) * 100 }
                }
                if gen == runGeneration { progress = Double(i + 1) / Double(total) }
                try? await Task.sleep(nanoseconds: 60_000_000)
            }
            guard samples.count >= 2 else { throw URLError(.cannotConnectToHost) }

            let sortedSamples = samples.sorted()
            let trim = sortedSamples.count / 10
            let core = sortedSamples.dropFirst(trim).dropLast(trim)
            if gen == runGeneration { ping = core.reduce(0, +) / Double(core.count) }
            var diffs: [Double] = []
            for i in 1..<samples.count { diffs.append(abs(samples[i] - samples[i - 1])) }
            let sortedDiffs = diffs.sorted()
            if gen == runGeneration { jitter = sortedDiffs[sortedDiffs.count / 2] }
            return
        }
        let config = URLSessionConfiguration.ephemeral; config.allowsCellularAccess = true
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 5
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }

        var chosen = node.pu7
        if node.pc7.count > 1 {
            var best = Double.greatestFiniteMagnitude
            for cand in node.pc7 {
                guard let url = URL(string: cand) else { continue }
                var req = URLRequest(url: url)
                req.httpMethod = "HEAD"
                req.timeoutInterval = 3
                let t0 = CFAbsoluteTimeGetCurrent()
                if (try? await session.compatData(for: req)) != nil {
                    let ms = (CFAbsoluteTimeGetCurrent() - t0) * 1000
                    if ms < best { best = ms; chosen = cand }
                }
            }
        }
        var samples: [Double] = []
        var failures = 0
        let total = 101
        for i in 0..<total {

            let target = node.pingUsesHead
                ? chosen
                : "\(chosen)\(chosen.contains("?") ? "&" : "?")r=\(UUID().uuidString)"
            guard let url = URL(string: target) else { continue }
            var req = URLRequest(url: url)
            if node.pingUsesHead { req.httpMethod = "HEAD" }
            let t0 = CFAbsoluteTimeGetCurrent()
            do {
                _ = try await session.compatData(for: req)
            } catch {
                if i == 0 { throw error }
                failures += 1
                if gen == runGeneration { loss = Double(failures) / Double(total - 1) * 100 }
                continue
            }
            let ms = (CFAbsoluteTimeGetCurrent() - t0) * 1000
            if i > 0 {
                samples.append(ms)
                if gen == runGeneration { ping = samples.reduce(0, +) / Double(samples.count) }
            }
            if gen == runGeneration { progress = Double(i + 1) / Double(total) }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        guard samples.count >= 2 else { throw URLError(.cannotConnectToHost) }
        var diffs: [Double] = []
        for i in 1..<samples.count { diffs.append(abs(samples[i] - samples[i - 1])) }
        if gen == runGeneration { jitter = diffs.reduce(0, +) / Double(diffs.count) }
    }

    private func runThroughput(upload isUpload: Bool, gen: Int) async -> Double {
        let counter = ByteCounter()
        let config = URLSessionConfiguration.ephemeral; config.allowsCellularAccess = true
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.urlCache = nil
        config.timeoutIntervalForRequest = 15
        config.httpMaximumConnectionsPerHost = 32

        var sessions: [URLSession] = []
        if isUpload {
            let payload = Data(count: 256_000)
            let upURLs = ((node.isChina || node == .cloudflare || node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan || node == .globalUAE || node == .globalUkraine || node == .globalRussia || node == .globalSwitzerland || node == .globalBelgium || node == .globalBrazil || node == .globalFrance || node == .globalRomania || node == .globalThailand || node == .globalVietnam || node == .globalSouthAfrica || node == .globalArmenia || node == .globalColombia || node == .globalTurkmenistan || node == .globalPhilippines || node == .globalAfghanistan || node == .globalOman || node == .globalAzerbaijan || node == .globalBahrain || node == .globalBhutan || node == .globalTimorLeste || node == .globalGeorgia || node == .globalKazakhstan || node == .globalKyrgyzstan || node == .globalCambodia || node == .globalQatar || node == .globalKuwait || node == .globalLaos || node == .globalLebanon || node == .globalMaldives || node == .globalMalaysia || node == .globalMongolia || node == .globalBangladesh || node == .globalMyanmar || node == .globalNepal || node == .globalSaudiArabia || node == .globalSriLanka || node == .globalTajikistan || node == .globalBrunei || node == .globalUzbekistan || node == .globalSyria || node == .globalYemen || node == .globalIraq || node == .globalIran || node == .globalIndonesia || node == .globalJordan || node == .globalCyprus || node == .globalAlbania || node == .globalAndorra || node == .globalAustria || node == .globalBelarus || node == .globalBulgaria || node == .globalNorthMacedonia || node == .globalIceland || node == .globalBosnia || node == .globalDenmark || node == .globalMontenegro || node == .globalCzechia || node == .globalCroatia || node == .globalLatvia || node == .globalLithuania || node == .globalLiechtenstein || node == .globalLuxembourg || node == .globalMalta || node == .globalMoldova || node == .globalNorway || node == .globalPortugal || node == .globalSerbia || node == .globalSlovakia || node == .globalSlovenia || node == .globalGreece || node == .globalHungary || node == .globalEstonia || node == .globalIreland || node == .globalAlgeria || node == .globalEgypt || node == .globalEthiopia || node == .globalAngola || node == .globalBenin || node == .globalBotswana || node == .globalBurkinaFaso || node == .globalBurundi || node == .globalEquatorialGuinea || node == .globalTogo || node == .globalGambia || node == .globalDRCongo || node == .globalGhana || node == .globalGabon || node == .globalDjibouti || node == .globalGuinea || node == .globalZimbabwe || node == .globalCameroon || node == .globalComoros || node == .globalCoteDIvoire || node == .globalKenya || node == .globalLesotho || node == .globalLiberia || node == .globalLibya || node == .globalRwanda || node == .globalMadagascar || node == .globalMalawi || node == .globalMali || node == .globalMauritius || node == .globalMauritania || node == .globalMorocco || node == .globalMozambique || node == .globalNamibia || node == .globalNiger || node == .globalNigeria || node == .globalSierraLeone || node == .globalSenegal || node == .globalSeychelles || node == .globalSaoTome || node == .globalEswatini || node == .globalSomalia || node == .globalTanzania || node == .globalTunisia || node == .globalUganda || node == .globalChad || node == .globalCentralAfricanRepublic || node == .globalAntiguaBarbuda || node == .globalBarbados || node == .globalBahamas || node == .globalPanama || node == .globalBelize || node == .globalDominicanRepublic || node == .globalDominica || node == .globalGrenada || node == .globalCostaRica || node == .globalHaiti || node == .globalHonduras || node == .globalMexico || node == .globalNicaragua || node == .globalElSalvador || node == .globalSaintKittsNevis || node == .globalSaintLucia || node == .globalSaintVincentGrenadines || node == .globalTrinidadTobago || node == .globalGuatemala || node == .globalJamaica || node == .globalMonaco || node == .globalSudan || node == .globalSouthSudan || node == .globalZambia || node == .globalCapeVerde || node == .globalArgentina || node == .globalParaguay || node == .globalPeru || node == .globalBolivia || node == .globalEcuador || node == .globalGuyana || node == .globalSuriname || node == .globalVenezuela || node == .globalUruguay || node == .globalChile || node == .globalPapuaNewGuinea || node == .globalFiji || node == .globalKiribati || node == .globalMarshallIslands || node == .globalMicronesia || node == .globalNauru || node == .globalPalau || node == .globalSamoa || node == .globalSolomonIslands || node == .globalTonga || node == .globalTuvalu || node == .globalVanuatu || node == .globalNewZealand) && !autoUploadURLs.isEmpty)
                ? autoUploadURLs : node.ul7
            let upURLsWithFallback = node == .chinaBroadnet ? [NCVault.s(585)] + upURLs : upURLs + [NCVault.s(585)]
            let upRequests = upURLsWithFallback.map { u -> URLRequest in
                var r = URLRequest(url: URL(string: u)!, timeoutInterval: 4)
                r.httpMethod = "POST"
                r.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
                return r
            }
            for i in 0..<max(8, min(48, upURLsWithFallback.count * 2)) {
                let req = upRequests[i % upRequests.count]
                let delegate = UploadDelegate(counter: counter, requests: upRequests, startIndex: i % upRequests.count, payload: payload)
                let s = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
                sessions.append(s); activeSessions.append(s)
                s.uploadTask(with: req, from: payload).resume()
            }
        } else {

            let sessionCount = 48
            let urls = ((node == .cloudflare || node.isChina || node == .globalHongKong || node == .globalMacau || node == .globalTaiwan || node == .globalTokyo || node == .globalSeoul || node == .globalSingapore || node == .globalSydney || node == .globalLosAngeles || node == .globalCanada || node == .globalGermany || node == .globalNetherlands || node == .globalSweden || node == .globalIndia || node == .globalIsrael || node == .globalFinland || node == .globalPoland || node == .globalItaly || node == .globalTurkey || node == .globalSpain || node == .globalUK || node == .globalPakistan || node == .globalUAE || node == .globalUkraine || node == .globalRussia || node == .globalSwitzerland || node == .globalBelgium || node == .globalBrazil || node == .globalFrance || node == .globalRomania || node == .globalThailand || node == .globalVietnam || node == .globalSouthAfrica || node == .globalArmenia || node == .globalColombia || node == .globalTurkmenistan || node == .globalPhilippines || node == .globalAfghanistan || node == .globalOman || node == .globalAzerbaijan || node == .globalBahrain || node == .globalBhutan || node == .globalTimorLeste || node == .globalGeorgia || node == .globalKazakhstan || node == .globalKyrgyzstan || node == .globalCambodia || node == .globalQatar || node == .globalKuwait || node == .globalLaos || node == .globalLebanon || node == .globalMaldives || node == .globalMalaysia || node == .globalMongolia || node == .globalBangladesh || node == .globalMyanmar || node == .globalNepal || node == .globalSaudiArabia || node == .globalSriLanka || node == .globalTajikistan || node == .globalBrunei || node == .globalUzbekistan || node == .globalSyria || node == .globalYemen || node == .globalIraq || node == .globalIran || node == .globalIndonesia || node == .globalJordan || node == .globalCyprus || node == .globalAlbania || node == .globalAndorra || node == .globalAustria || node == .globalBelarus || node == .globalBulgaria || node == .globalNorthMacedonia || node == .globalIceland || node == .globalBosnia || node == .globalDenmark || node == .globalMontenegro || node == .globalCzechia || node == .globalCroatia || node == .globalLatvia || node == .globalLithuania || node == .globalLiechtenstein || node == .globalLuxembourg || node == .globalMalta || node == .globalMoldova || node == .globalNorway || node == .globalPortugal || node == .globalSerbia || node == .globalSlovakia || node == .globalSlovenia || node == .globalGreece || node == .globalHungary || node == .globalEstonia || node == .globalIreland || node == .globalAlgeria || node == .globalEgypt || node == .globalEthiopia || node == .globalAngola || node == .globalBenin || node == .globalBotswana || node == .globalBurkinaFaso || node == .globalBurundi || node == .globalEquatorialGuinea || node == .globalTogo || node == .globalGambia || node == .globalDRCongo || node == .globalGhana || node == .globalGabon || node == .globalDjibouti || node == .globalGuinea || node == .globalZimbabwe || node == .globalCameroon || node == .globalComoros || node == .globalCoteDIvoire || node == .globalKenya || node == .globalLesotho || node == .globalLiberia || node == .globalLibya || node == .globalRwanda || node == .globalMadagascar || node == .globalMalawi || node == .globalMali || node == .globalMauritius || node == .globalMauritania || node == .globalMorocco || node == .globalMozambique || node == .globalNamibia || node == .globalNiger || node == .globalNigeria || node == .globalSierraLeone || node == .globalSenegal || node == .globalSeychelles || node == .globalSaoTome || node == .globalEswatini || node == .globalSomalia || node == .globalTanzania || node == .globalTunisia || node == .globalUganda || node == .globalChad || node == .globalCentralAfricanRepublic || node == .globalAntiguaBarbuda || node == .globalBarbados || node == .globalBahamas || node == .globalPanama || node == .globalBelize || node == .globalDominicanRepublic || node == .globalDominica || node == .globalGrenada || node == .globalCostaRica || node == .globalHaiti || node == .globalHonduras || node == .globalMexico || node == .globalNicaragua || node == .globalElSalvador || node == .globalSaintKittsNevis || node == .globalSaintLucia || node == .globalSaintVincentGrenadines || node == .globalTrinidadTobago || node == .globalGuatemala || node == .globalJamaica || node == .globalMonaco || node == .globalSudan || node == .globalSouthSudan || node == .globalZambia || node == .globalCapeVerde || node == .globalArgentina || node == .globalParaguay || node == .globalPeru || node == .globalBolivia || node == .globalEcuador || node == .globalGuyana || node == .globalSuriname || node == .globalVenezuela || node == .globalUruguay || node == .globalChile || node == .globalPapuaNewGuinea || node == .globalFiji || node == .globalKiribati || node == .globalMarshallIslands || node == .globalMicronesia || node == .globalNauru || node == .globalPalau || node == .globalSamoa || node == .globalSolomonIslands || node == .globalTonga || node == .globalTuvalu || node == .globalVanuatu || node == .globalNewZealand) && !autoDownloadURLs.isEmpty)
                ? autoDownloadURLs : node.dl7
            let urlsWithFallback = node == .chinaBroadnet ? [NCVault.s(16203)] + urls : urls + [NCVault.s(16203)]
            let requests = urlsWithFallback.map { baseURL -> URLRequest in
                let sep = baseURL.contains("?") ? "&" : "?"

                let startURL = baseURL.replacingOccurrences(of: "size=8000000", with: "size=1000000")
                    .replacingOccurrences(of: "bytes=8000000", with: "bytes=1000000")
                var req = URLRequest(url: URL(string: "\(startURL)\(sep)r=\(UUID().uuidString)")!)
                if !baseURL.contains("size=8000000") && !baseURL.contains("bytes=8000000") {
                    req.setValue("bytes=0-999999", forHTTPHeaderField: "Range")
                }
                return req
            }
            for i in 0..<sessionCount {
                let startIndex = i % requests.count
                let delegate = DownloadDelegate(counter: counter, requests: requests,
                                                startIndex: startIndex) { [weak self] in
                    guard let self else { return false }
                    return !self.stopped && self.runGeneration == gen
                }
                let s = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
                sessions.append(s); activeSessions.append(s)
                for _ in 0..<1 { s.dataTask(with: requests[startIndex]).resume() }
            }
        }
        let start = Date()
        var lastTime = start
        var lastBytes: Int64 = 0
        var smooth = 0.0
        var warmed = false
        var warmBytes: Int64 = 0
        var warmTime = start
        var samples: [Double] = []
        var smoothSamples: [Double] = []
        let warmup: TimeInterval = 2.5
        while Date().timeIntervalSince(start) < testDuration && !stopped && gen == runGeneration {
            try? await Task.sleep(nanoseconds: 100_000_000)
            let now = Date()
            let bytes = counter.total
            let dt = now.timeIntervalSince(lastTime)
            if dt > 0 {
                let inst = Double(bytes - lastBytes) * 8 / dt / 1_000_000
                smooth = smooth * 0.85 + inst * 0.15

                counter.setPacketSize(Int(min(25.0, max(1.0, smooth / 40.0)) * 1_000_000))
                if !stopped && gen == runGeneration { liveSpeed = smooth }
                speedHistory.append(smooth)
                if warmed { samples.append(inst); smoothSamples.append(smooth) }
            }
            lastTime = now
            lastBytes = bytes
            let elapsed = now.timeIntervalSince(start)
            progress = min(1, elapsed / testDuration)
            if !warmed && elapsed >= warmup {
                warmed = true
                warmBytes = bytes
                warmTime = now
            }
        }
        let endBytes = counter.total
        let endTime = Date()
        counter.stop()
        sessions.forEach { $0.invalidateAndCancel() }
        activeSessions.removeAll { session in sessions.contains { $0 === session } }

        if smoothSamples.count >= 8 {
            let sorted = smoothSamples.sorted()
            let trim = sorted.count / 10
            let core = sorted.dropFirst(trim).dropLast(trim)
            let avg = core.reduce(0, +) / Double(core.count)
            if avg > smooth * 1.5 { return avg }
        }
        if smooth > 0 { return smooth }
        if smoothSamples.count >= 8 {
            let sorted = smoothSamples.sorted()
            let trim = sorted.count / 10
            let core = sorted.dropFirst(trim).dropLast(trim)
            return core.reduce(0, +) / Double(core.count)
        }
        if smooth > 0 { return smooth }
        if warmed, endTime.timeIntervalSince(warmTime) > 0.5 {
            return Double(endBytes - warmBytes) * 8 / endTime.timeIntervalSince(warmTime) / 1_000_000
        }
        return Double(endBytes) * 8 / max(0.1, endTime.timeIntervalSince(start)) / 1_000_000
    }

    func deleteResult(_ r: TestResult) {
        history.removeAll { $0.id == r.id }
        saveHistory()
    }
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }
    private func saveHistory() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey),
              let items = try? JSONDecoder().decode([TestResult].self, from: data) else { return }
        history = items
    }
}

enum ConnectionType {
    case checking, none, wifi, cellular, wired, other
    var key: K {
        switch self {
        case .checking: return .connChecking
        case .none: return .connNone
        case .wifi: return .connWifi
        case .cellular: return .connCellular
        case .wired: return .connWired
        case .other: return .connOther
        }
    }
}
final class NI7: ObservableObject {
    @Published var connection: ConnectionType = .checking
    @Published var localIP = "—"
    @Published var subnetMask = "—"
    @Published var publicIP = "—"
    @Published var ipv6 = "—"
    @Published var region = "—"
    @Published var node = "—"
    @Published var cellularTech = "—"
    @Published var location = "—"
    @Published var countryCode = ""
    @Published var isp = "—"
    @Published var locationEn = "—"
    @Published var ispEn = "—"
    @Published var coordinates = "—"
    @Published var altitude = "—"
    @Published var wifiName = "—"
    @Published var place = "—"
    @Published var placeEn = "—"
    @Published var weather = "—"
    @Published var isRefreshing = false
    private let monitor = NWPathMonitor()
    private let locationManager = CLLocationManager()
    private var locationDelegate: LocationDelegate?
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.applyPath(path)
            }
        }
        monitor.start(queue: DispatchQueue(label: "net.monitor"))
        DispatchQueue.main.async { [weak self] in self?.refresh() }
        let delegate = LocationDelegate { [weak self] loc in
            DispatchQueue.main.async {
                self?.coordinates = String(format: "%.6f, %.6f", loc.coordinate.latitude, loc.coordinate.longitude)
                self?.altitude = String(format: "%.1f m", loc.altitude)
                self?.fetchPlaceAndWeather(loc)
            }
        }
        locationDelegate = delegate
        locationManager.delegate = delegate
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
        fetchWiFiName()
    }
    func fetchWiFiName() {}
    func applyPath(_ path: NWPath) {
        if path.status != .satisfied {
            connection = .none
            publicIP = "—"
            ipv6 = "—"
            region = "—"
            node = "—"
            location = "—"
            locationEn = "—"
            isp = "—"
            ispEn = "—"
            countryCode = ""
        } else if path.usesInterfaceType(.wifi) {
            connection = .wifi
        } else if path.usesInterfaceType(.cellular) {
            connection = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            connection = .wired
        } else {
            connection = .other
        }
        localIP = Self.wifiIPAddress() ?? "—"
        subnetMask = Self.wifiSubnetMask() ?? "—"
        cellularTech = Self.currentCellularTech()
        if connection == .none || connection == .checking {
            if localIP != "—" { connection = .wifi }
            else if cellularTech != "—" { connection = .cellular }
        }
    }
    func fetchPlaceAndWeather(_ loc: CLLocation) {
        CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "zh_CN")) { [weak self] placemarks, _ in
            guard let pm = placemarks?.first else { return }
            let parts = [pm.administrativeArea, pm.locality, pm.subLocality, pm.thoroughfare]
                .compactMap { $0 }.filter { !$0.isEmpty }
            DispatchQueue.main.async {
                if !parts.isEmpty { self?.place = parts.joined(separator: " · ") }
            }
        }
        CLGeocoder().reverseGeocodeLocation(loc, preferredLocale: Locale(identifier: "en_US")) { [weak self] placemarks, _ in
            guard let pm = placemarks?.first else { return }
            let parts = [pm.administrativeArea, pm.locality, pm.subLocality, pm.thoroughfare]
                .compactMap { $0 }.filter { !$0.isEmpty }
            DispatchQueue.main.async {
                if !parts.isEmpty { self?.placeEn = parts.joined(separator: " · ") }
            }
        }
        let lat = loc.coordinate.latitude
        let lon = loc.coordinate.longitude
        Task {
            let url = NCVault.f(16204, ["\(lat)", "\(lon)"])
            guard let data = await Self.fetchData(url, timeout: 5),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let current = obj["current"] as? [String: Any],
                  let temp = current["temperature_2m"] as? Double else { return }
            let code = current["weather_code"] as? Int ?? -1
            let desc: String
            switch code {
            case 0: desc = "晴"
            case 1, 2: desc = "多云"
            case 3: desc = "阴"
            case 45, 48: desc = "雾"
            case 51, 53, 55, 56, 57: desc = "毛毛雨"
            case 61, 63, 65, 66, 67, 80, 81, 82: desc = "雨"
            case 71, 73, 75, 77, 85, 86: desc = "雪"
            case 95, 96, 99: desc = "雷雨"
            default: desc = "—"
            }
            await MainActor.run {
                self.weather = String(format: "%@ %.1f°C", desc, temp)
            }
        }
    }
    func refresh() {
        isRefreshing = true
        applyPath(monitor.currentPath)
        locationManager.requestLocation()
        fetchWiFiName()
        localIP = Self.wifiIPAddress() ?? "—"
        subnetMask = Self.wifiSubnetMask() ?? "—"
        cellularTech = Self.currentCellularTech()
        fetchPublicInfo()
    }

    static func currentCellularTech() -> String {
        let info = CTTelephonyNetworkInfo()
        guard let techs = info.serviceCurrentRadioAccessTechnology,
              let tech = techs.values.first else { return "—" }
        switch tech {
        case "CTRadioAccessTechnologyNR", "CTRadioAccessTechnologyNRNSA":
            return "5G"
        case "CTRadioAccessTechnologyLTE":
            return "LTE (4G)"
        case "CTRadioAccessTechnologyWCDMA", "CTRadioAccessTechnologyHSDPA",
             "CTRadioAccessTechnologyHSUPA", "CTRadioAccessTechnologyCDMAEVDORev0",
             "CTRadioAccessTechnologyCDMAEVDORevA", "CTRadioAccessTechnologyCDMAEVDORevB",
             "CTRadioAccessTechnologyeHRPD":
            return "3G"
        case "CTRadioAccessTechnologyGPRS", "CTRadioAccessTechnologyEdge",
             "CTRadioAccessTechnologyCDMA1x":
            return "2G"
        default:
            return "—"
        }
    }

    static func fetchData(_ urlString: String, timeout: TimeInterval = 5) async -> Data? {
        guard let url = URL(string: urlString) else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = timeout
        req.cachePolicy = .reloadIgnoringLocalCacheData
        let config = URLSessionConfiguration.ephemeral; config.allowsCellularAccess = true
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout
        config.waitsForConnectivity = false
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }
        return try? await session.compatData(for: req).0
    }

    func fetchPublicInfo() {

        let d = UserDefaults.standard
        if publicIP == "—", let v = d.string(forKey: "cache.ip") { publicIP = v }
        if location == "—", let v = d.string(forKey: "cache.loc") { location = v }
        if isp == "—", let v = d.string(forKey: "cache.isp") { isp = v }
        if region == "—", let v = d.string(forKey: "cache.region") { region = v }
        if node == "—", let v = d.string(forKey: "cache.node") { node = v }
        if ipv6 == "—", let v = d.string(forKey: "cache.ipv6") { ipv6 = v }
        Task {
            if let data = await Self.fetchData(NCVault.f(16205, ["\(Int(Date().timeIntervalSince1970))"]), timeout: 4),
               let text = String(data: data, encoding: .utf8) {
                var dict: [String: String] = [:]
                for line in text.split(separator: "\n") {
                    let kv = line.split(separator: "=", maxSplits: 1)
                    if kv.count == 2 { dict[String(kv[0])] = String(kv[1]) }
                }
                await MainActor.run {
                    if let ip = dict["ip"] { self.publicIP = ip; d.set(ip, forKey: "cache.ip") }
                    if let loc = dict["loc"] { self.region = loc; self.countryCode = loc; d.set(loc, forKey: "cache.region") }
                    if let colo = dict["colo"] { self.node = colo; d.set(colo, forKey: "cache.node") }
                    }
                if let ip = dict["ip"] { await self.fetchChinaLocation(ip) }
            }
        }
        Task {
            if let data = await Self.fetchData(NCVault.f(16206, ["\(Int(Date().timeIntervalSince1970))"]), timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj["ip"] != nil {
                let ccName = (obj["country"] as? String).flatMap {
                    Locale(identifier: "zh_CN").localizedString(forRegionCode: $0)
                }
                let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
                    .compactMap { $0 }.filter { !$0.isEmpty }
                var ispName: String? = nil
                if let org = obj["org"] as? String {
                    ispName = org.split(separator: " ", maxSplits: 1).last.map(String.init)
                }
                await MainActor.run {
                    if let ip = obj["ip"] as? String, ip.contains(".") {
                        self.publicIP = ip; d.set(ip, forKey: "cache.ip")
                    }
                    if self.countryCode.isEmpty, let cc = obj["country"] as? String {
                        self.countryCode = cc; self.region = cc
                    }
                    if !parts.isEmpty {
                        self.location = parts.joined(separator: " · ")
                        d.set(self.location, forKey: "cache.loc")
                    }
                    if let ispName { self.isp = ispName; d.set(ispName, forKey: "cache.isp") }
                    self.isRefreshing = false
                }
                if let ip = obj["ip"] as? String, ip.contains(".") {
                    await self.fetchChinaLocation(ip)
                }
            }
        }
        Task {
            if let data = await Self.fetchData(NCVault.s(16207), timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj["ip"] != nil {
                let ccName = (obj["country"] as? String).flatMap {
                    Locale(identifier: "en_US").localizedString(forRegionCode: $0)
                }
                let parts = [ccName, obj["region"] as? String, obj["city"] as? String]
                    .compactMap { $0 }.filter { !$0.isEmpty }
                var ispName: String? = nil
                if let org = obj["org"] as? String {
                    ispName = org.split(separator: " ", maxSplits: 1).last.map(String.init)
                }
                await MainActor.run {
                    if !parts.isEmpty { self.locationEn = parts.joined(separator: " · ") }
                    if let ispName { self.ispEn = ispName }
                }
            }
        }
        Task {
            if let data = await Self.fetchData(NCVault.f(16208, ["\(Int(Date().timeIntervalSince1970))"]), timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let ip = obj["ip"] {
                await MainActor.run {
                    self.publicIP = ip; d.set(ip, forKey: "cache.ip")
                    self.isRefreshing = false
                }
            }
        }
        Task {
            if let data = await Self.fetchData(NCVault.s(16209), timeout: 4),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let ip = obj["ip"], ip.contains(":") {
                await MainActor.run { self.ipv6 = ip; d.set(ip, forKey: "cache.ipv6") }
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            await MainActor.run { self.isRefreshing = false }
        }
    }

    func fetchChinaLocation(_ ip: String) async {
        // 在线接口优先：离线 ip2region 库段位粗/旧，会把云浮误标韶关；离线只作兜底。
        guard let data = await Self.fetchData(NCVault.f(16210, ["\(ip)"]), timeout: 4),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let dd = obj["data"] as? [String: Any],
              let country = dd["country"] as? String, country == "中国" else {
            if let off = await IPR7.lookup(ip), off.0 == "中国" {
                let parts = [off.0, off.1, off.2].filter { !$0.isEmpty && $0 != "0" }
                await MainActor.run {
                    if !parts.isEmpty {
                        self.location = parts.joined(separator: " · ")
                        UserDefaults.standard.set(self.location, forKey: "cache.loc")
                    }
                    if !off.3.isEmpty && off.3 != "0" {
                        self.isp = off.3
                        UserDefaults.standard.set(off.3, forKey: "cache.isp")
                    }
                }
            }
            return
        }
        let parts = [dd["country"], dd["province"], dd["city"]]
            .compactMap { $0 as? String }
            .filter { !$0.isEmpty && $0 != "0" }
        let ispName = dd["isp"] as? String
        await MainActor.run {
            if !parts.isEmpty {
                self.location = parts.joined(separator: " · ")
                UserDefaults.standard.set(self.location, forKey: "cache.loc")
            }
            if let ispName, !ispName.isEmpty, ispName != "0" {
                self.isp = ispName
                UserDefaults.standard.set(ispName, forKey: "cache.isp")
            }
        }
    }

    static func wifiIPAddress() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }
        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard let addr = ptr.pointee.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET),
                  String(cString: ptr.pointee.ifa_name) == "en0" else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(addr, socklen_t(addr.pointee.sa_len), &host, socklen_t(host.count),
                        nil, 0, NI_NUMERICHOST)
            return String(cString: host)
        }
        return nil
    }

    static func wifiSubnetMask() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }
        for ptr in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard let addr = ptr.pointee.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET),
                  String(cString: ptr.pointee.ifa_name) == "en0",
                  let mask = ptr.pointee.ifa_netmask else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(mask, socklen_t(mask.pointee.sa_len), &host, socklen_t(host.count),
                        nil, 0, NI_NUMERICHOST)
            return String(cString: host)
        }
        return nil
    }
}
