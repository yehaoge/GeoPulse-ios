// LocationData.swift
// Extracted from GeoPulse.swift: lines 7959-11465
// Module: 城市与位置数据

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

enum GN7 {
    static var cities: [(lat: Double, lon: Double, zh: String, en: String, cc: String)] = []
    static var loading = false
    static let ec7 = """
25.790|55.943|Ras Al Khaimah|Ras Al Khaimah|AE
25.077|55.309|杜拜|Dubai|AE
25.271|55.302|Dayrah|Dayrah|AE
25.334|55.412|夏尔迦|Sharjah|AE
24.192|55.761|艾因|Al Ain City|AE
25.402|55.479|Ajman|Ajman|AE
24.451|54.397|阿布扎比|Abu Dhabi|AE
25.003|55.108|Jebel Ali|Jebel Ali|AE
24.359|54.483|Musaffah|Musaffah|AE
36.709|67.111|Mazar-e Sharif|Mazar-e Sharif|AF
31.613|65.710|坎大哈|Kandahar|AF
34.528|69.172|喀布尔|Kabul|AF
34.426|70.452|Jalalabad|Jalalabad|AF
34.348|62.200|赫拉特|Herat|AF
41.327|19.819|地拉那|Tirana|AL
40.178|44.513|葉里溫|Yerevan|AM
-9.661|20.392|Saurimo|Saurimo|AO
-7.300|20.733|Chitato|Chitato|AO
-8.906|13.375|Viana|Viana|AO
-7.609|15.061|Uige|Uige|AO
-6.135|12.369|Soyo|Soyo|AO
-9.540|16.341|Malanje|Malanje|AO
-8.847|13.237|Maianga|Maianga|AO
-8.837|13.234|盧安達|Luanda|AO
-9.147|13.419|Calumbo|Calumbo|AO
-5.562|12.195|Cabinda|Cabinda|AO
-8.838|13.284|Cazenga|Cazenga|AO
-8.866|13.262|Golfe|Golfe|AO
-8.936|13.265|Camama|Camama|AO
-8.918|13.186|Talatona|Talatona|AO
-11.206|13.844|孫貝|Sumbe|AO
-15.196|12.152|納米貝|Mossamedes|AO
-14.659|17.691|梅農蓋|Menongue|AO
-11.783|19.917|盧埃納|Luena|AO
-14.917|13.492|盧班戈|Lubango|AO
-12.364|13.536|洛比托|Lobito|AO
-12.383|16.933|Cuito|Cuito|AO
-12.776|15.739|万博|Huambo|AO
-12.577|13.403|本吉拉|Benguela|AO
-8.781|13.334|Kikolo|Kikolo|AO
-8.867|13.334|Mulenvos|Mulenvos|AO
-8.849|13.275|Kilamba|Kilamba|AO
-8.906|13.222|Nova Vida|Nova Vida|AO
-8.980|13.308|Vila Flor|Vila Flor|AO
-8.880|13.196|Samba|Samba|AO
-12.590|13.391|Navegantes|Navegantes|AO
-8.834|13.295|Kima Kieza|Kima Kieza|AO
-9.063|13.046|Ramiros|Ramiros|AO
-8.805|13.290|Hoji ya Henda|Hoji ya Henda|AO
-27.464|-58.987|雷西斯滕西亚|Resistencia|AR
-34.721|-58.255|基尔梅斯|Quilmes|AR
-27.392|-55.924|波萨达斯|Posadas|AR
-34.589|-58.431|巴勒莫|Palermo|AR
-34.665|-58.727|梅洛|Merlo|AR
-38.000|-57.556|马德普拉塔|Mar del Plata|AR
-34.708|-58.391|拉努斯|Lanus|AR
-34.750|-58.585|Laferrere|Laferrere|AR
-26.185|-58.173|福莫萨|Formosa|AR
-27.468|-58.834|科连特斯|Corrientes|AR
-34.613|-58.377|布宜諾斯艾利斯|Buenos Aires|AR
-27.800|-64.263|圣地亚哥-德尔埃斯特罗|Santiago del Estero|AR
-31.649|-60.709|Santa Fe|Santa Fe|AR
-24.193|-65.293|圣萨尔瓦多-德胡胡伊|San Salvador de Jujuy|AR
-26.816|-65.211|圣米格尔-德图库曼|San Miguel de Tucuman|AR
-24.806|-65.420|萨尔塔|Salta|AR
-32.947|-60.639|罗萨里奥|Rosario|AR
-31.733|-60.529|巴拉那|Parana|AR
-38.951|-68.059|内乌肯|Neuquen|AR
-31.406|-64.189|科尔多瓦|Cordoba|AR
-38.718|-62.265|布兰卡港|Bahia Blanca|AR
-34.660|-58.367|阿韦亚内达|Avellaneda|AR
-34.515|-58.768|Jose C. Paz|Jose C. Paz|AR
48.208|16.372|維也納|Vienna|AT
48.306|14.286|林茨|Linz|AT
47.067|15.442|格拉茨|Graz|AT
48.161|16.382|Favoriten|Favoriten|AT
-31.952|115.861|珀斯|Perth|AU
-34.929|138.599|阿德来得|Adelaide|AU
-19.266|146.806|汤斯维尔|Townsville|AU
-33.868|151.207|悉尼|Sydney|AU
-32.930|151.780|纽卡斯尔|Newcastle|AU
-37.814|144.963|墨尔本|Melbourne|AU
-42.879|147.329|荷巴特|Hobart|AU
-28.000|153.431|黃金海岸|Gold Coast|AU
-38.147|144.361|吉朗|Geelong|AU
-34.424|150.893|卧龙岗|Wollongong|AU
-35.283|149.128|坎培拉|Canberra|AU
-27.468|153.028|布里司班|Brisbane|AU
-27.639|153.109|洛根市|Logan City|AU
-33.430|151.371|Central Coast|Central Coast|AU
-26.657|153.080|Sunshine Coast|Sunshine Coast|AU
40.590|49.669|Sumgayit|Sumgayit|AZ
40.682|46.361|占贾|Ganja|AZ
40.378|49.892|巴库|Baku|AZ
43.849|18.356|塞拉耶佛|Sarajevo|BA
44.779|17.206|巴尼亚卢卡|Banja Luka|BA
23.892|90.402|Tungi|Tungi|BD
24.899|91.872|錫爾赫特市|Sylhet|BD
25.001|89.323|Shibganj|Shibganj|BD
23.923|90.718|Narsingdi|Narsingdi|BD
24.374|88.601|Rajshahi|Rajshahi|BD
23.614|90.503|Narayanganj|Narayanganj|BD
24.058|89.877|Nagarpur|Nagarpur|BD
24.756|90.406|Mymensingh|Mymensingh|BD
23.462|91.185|Comilla|Comilla|BD
25.747|89.252|朗布尔市|Rangpur|BD
23.710|90.407|达卡|Dhaka|BD
22.657|89.791|Bagerhat|Bagerhat|BD
24.156|90.773|Nagar Naluakot|Nagar Naluakot|BD
24.898|88.528|Mohammadpur|Mohammadpur|BD
23.788|90.374|Kafrul|Kafrul|BD
23.998|90.422|Gazipur|Gazipur|BD
25.627|88.638|Dinajpur|Dinajpur|BD
22.338|91.832|吉大港|Chattogram|BD
23.227|90.654|Chandpur|Chandpur|BD
23.800|90.450|Bhatara|Bhatara|BD
24.040|91.012|Ashuganj City|Ashuganj City|BD
21.440|92.010|Cox's Bazar|Cox's Bazar|BD
22.810|89.564|库尔纳市|Khulna|BD
22.705|90.370|Barishal|Barishal|BD
23.170|89.214|Jessore|Jessore|BD
23.975|91.112|Brahmanbaria|Brahmanbaria|BD
24.851|89.371|Bogura|Bogura|BD
24.590|88.274|Nawabganj|Nawabganj|BD
23.849|90.250|Savar|Savar|BD
22.505|91.813|Hathazari|Hathazari|BD
24.411|88.987|Natore|Natore|BD
23.825|90.370|Pallabi|Pallabi|BD
23.710|90.482|Demra|Demra|BD
22.691|92.235|Karnaphuli|Karnaphuli|BD
24.200|90.473|Sripur|Sripur|BD
24.070|90.222|Kaliakair|Kaliakair|BD
23.809|90.361|Mirpur Model Thana|Mirpur Model Thana|BD
23.728|90.419|Motijheel|Motijheel|BD
51.050|3.717|根特|Gent|BE
50.411|4.444|沙勒罗瓦|Charleroi|BE
50.850|4.349|布魯塞爾|Brussels|BE
51.220|4.400|安特卫普|Antwerp|BE
12.366|-1.534|瓦加杜古|Ouagadougou|BF
11.181|-4.295|博博迪乌拉索|Bobo-Dioulasso|BF
43.219|27.910|瓦爾納|Varna|BG
42.698|23.324|索菲亞|Sofia|BG
42.154|24.750|普罗夫迪夫|Plovdiv|BG
42.507|27.469|布爾加斯|Burgas|BG
-3.382|29.361|布松布拉|Bujumbura|BI
6.496|2.604|新港|Porto-Novo|BJ
9.337|2.630|帕拉庫|Parakou|BJ
6.389|2.346|Godome|Godome|BJ
6.365|2.418|吉大奴|Cotonou|BJ
6.449|2.356|Abomey-Calavi|Abomey-Calavi|BJ
-19.033|-65.263|苏克雷|Sucre|BO
-17.786|-63.181|Santa Cruz de la Sierra|Santa Cruz de la Sierra|BO
-17.972|-67.093|奥鲁罗|Oruro|BO
-16.500|-68.150|拉巴斯|La Paz|BO
-17.382|-66.160|科恰班巴|Cochabamba|BO
-16.504|-68.161|埃爾阿爾托|El Alto|BO
-5.089|-42.802|特雷西納|Teresina|BR
-3.686|-40.350|Sobral|Sobral|BR
-2.530|-44.303|圣路易斯|Sao Luis|BR
-2.556|-44.060|Sao Jose de Ribamar|Sao Jose de Ribamar|BR
-2.443|-54.708|聖塔倫|Santarem|BR
-8.054|-34.881|李斯腓|Recife|BR
-9.399|-40.501|彼得羅利納|Petrolina|BR
-7.941|-34.873|Paulista|Paulista|BR
-5.916|-35.263|Parnamirim|Parnamirim|BR
-8.009|-34.855|奧林達|Olinda|BR
-5.795|-35.209|Natal|Natal|BR
-5.188|-37.344|莫索罗|Mossoro|BR
-3.877|-38.626|Maracanau|Maracanau|BR
-5.381|-49.132|马拉巴|Maraba|BR
-9.666|-35.735|马塞约|Maceio|BR
0.039|-51.066|馬卡帕|Macapa|BR
-7.213|-39.315|北茹阿澤魯|Juazeiro do Norte|BR
-9.412|-40.499|Juazeiro|Juazeiro|BR
-7.115|-34.863|若昂佩索阿|Joao Pessoa|BR
-5.526|-47.492|因佩拉特里斯|Imperatriz|BR
-3.717|-38.543|福塔雷萨|Fortaleza|BR
-3.736|-38.653|Caucaia|Caucaia|BR
-8.283|-35.976|Caruaru|Caruaru|BR
-7.231|-35.881|大坎皮納|Campina Grande|BR
-8.288|-35.029|Cabo de Santo Agostinho|Cabo de Santo Agostinho|BR
-1.456|-48.504|贝伦|Belem|BR
-9.752|-36.661|Arapiraca|Arapiraca|BR
-1.366|-48.372|阿納寧德瓦|Ananindeua|BR
-22.523|-44.104|沃尔塔雷东达|Volta Redonda|BR
-14.866|-40.839|维多利亚-达孔基斯塔|Vitoria da Conquista|BR
-20.319|-40.338|Vitoria|Vitoria|BR
-20.330|-40.292|韦利亚镇|Vila Velha|BR
-30.081|-51.023|维亚芒|Viamao|BR
-15.647|-56.133|Varzea Grande|Varzea Grande|BR
-18.919|-48.277|烏貝蘭迪亞|Uberlandia|BR
-19.748|-47.932|烏貝拉巴|Uberaba|BR
-23.026|-45.555|陶巴特|Taubate|BR
-23.626|-46.792|Taboao da Serra|Taboao da Serra|BR
-23.543|-46.311|蘇扎諾|Suzano|BR
-22.822|-47.267|蘇馬雷|Sumare|BR
-23.502|-47.458|索羅卡巴|Sorocaba|BR
-19.466|-44.247|Sete Lagoas|Sete Lagoas|BR
-20.129|-40.308|Serra|Serra|BR
-23.963|-46.392|聖維森特市|Sao Vicente|BR
-23.547|-46.636|圣保罗|Sao Paulo|BR
-29.760|-51.147|圣利奥波尔杜|Sao Leopoldo|BR
-25.530|-49.208|聖若澤杜斯皮尼艾斯|Sao Jose dos Pinhais|BR
-23.179|-45.887|聖若澤多斯坎波斯|Sao Jose dos Campos|BR
-20.820|-49.379|普雷图河畔圣若泽|Sao Jose do Rio Preto|BR
-28.213|-49.164|Sao Jose|Sao Jose|BR
-27.615|-48.627|圣若泽|Sao Jose|BR
-22.804|-43.372|聖若昂迪梅里蒂|Sao Joao de Meriti|BR
-22.827|-43.054|聖貢薩洛|Sao Goncalo|BR
-22.017|-47.891|聖卡洛斯|Sao Carlos|BR
-23.694|-46.565|Sao Bernardo do Campo|Sao Bernardo do Campo|BR
-23.961|-46.334|桑托斯|Santos|BR
-23.664|-46.538|Santo Andre|Santo Andre|BR
-29.684|-53.807|聖瑪麗亞|Santa Maria|BR
-19.770|-43.851|聖盧西亞|Santa Luzia|BR
-12.976|-38.491|萨尔瓦多|Salvador|BR
-16.471|-54.636|Rondonopolis|Rondonopolis|BR
-17.798|-50.928|里奥韦尔迪|Rio Verde|BR
-22.906|-43.182|里約熱內盧|Rio de Janeiro|BR
-22.411|-47.561|Rio Claro|Rio Claro|BR
-21.177|-47.810|里貝朗普雷圖|Ribeirao Preto|BR
-19.767|-44.087|Ribeirao das Neves|Ribeirao das Neves|BR
-22.126|-51.389|普鲁登特总统城|Presidente Prudente|BR
-24.006|-46.403|大普拉亚|Praia Grande|BR
-30.033|-51.230|阿雷格里港|Porto Alegre|BR
-25.095|-50.162|蓬塔格羅薩|Ponta Grossa|BR
-22.725|-47.649|皮拉西卡巴|Piracicaba|BR
-22.505|-43.179|彼得罗波利斯|Petropolis|BR
-31.770|-52.341|佩洛塔斯|Pelotas|BR
-28.263|-52.407|帕苏丰杜|Passo Fundo|BR
-27.645|-48.668|帕略萨|Palhoca|BR
-23.532|-46.792|Osasco|Osasco|BR
-29.678|-51.131|新漢堡|Novo Hamburgo|BR
-22.759|-43.451|新伊瓜蘇|Nova Iguacu|BR
-10.855|-37.126|Nossa Senhora do Socorro|Nossa Senhora do Socorro|BR
-22.883|-43.104|Niteroi|Niteroi|BR
-16.735|-43.862|蒙蒂斯克拉鲁斯|Montes Claros|BR
-23.523|-46.188|Mogi das Cruzes|Mogi das Cruzes|BR
-23.668|-46.461|毛阿|Maua|BR
-23.425|-51.939|馬林加|Maringa|BR
-22.214|-49.946|馬里利亞|Marilia|BR
-22.919|-42.819|Marica|Marica|BR
-22.653|-43.041|马热|Mage|BR
-22.385|-41.783|马卡埃|Macae|BR
-16.253|-47.950|Luziania|Luziania|BR
-23.310|-51.163|隆德里納|Londrina|BR
-22.565|-47.402|利梅拉|Limeira|BR
-23.186|-46.884|容迪亞伊|Jundiai|BR
-21.764|-43.350|茹伊斯迪福拉|Juiz de Fora|BR
-26.304|-48.846|若茵维莱|Joinville|BR
-23.441|-46.738|Jaragua|Jaragua|BR
-23.305|-45.966|雅卡雷伊|Jacarei|BR
-23.532|-46.444|Itaquera|Itaquera|BR
-23.486|-46.348|Itaquaquecetuba|Itaquaquecetuba|BR
-23.549|-46.934|Itapevi|Itapevi|BR
-26.908|-48.662|伊達賈伊|Itajai|BR
-22.744|-42.859|伊塔博拉伊|Itaborai|BR
-19.468|-42.537|伊帕廷加|Ipatinga|BR
-23.088|-47.212|因达亚图巴|Indaiatuba|BR
-22.858|-47.220|奥托兰迪亚|Hortolandia|BR
-23.463|-46.533|Guarulhos|Guarulhos|BR
-23.993|-46.256|瓜魯雅|Guaruja|BR
-29.942|-50.993|格拉瓦塔伊|Gravatai|BR
-18.851|-41.949|瓦拉達里斯州長市|Governador Valadares|BR
-16.679|-49.254|戈亚尼亚|Goiania|BR
-20.539|-47.401|弗朗卡|Franca|BR
-25.548|-54.588|伊瓜苏|Foz do Iguacu|BR
-27.597|-48.549|弗洛里亚诺波利斯|Florianopolis|BR
-12.267|-38.967|費拉迪聖安娜|Feira de Santana|BR
-23.649|-46.852|Embu das Artes|Embu das Artes|BR
-22.786|-43.312|卡希亞斯公爵城|Duque de Caxias|BR
-22.221|-54.806|多拉杜斯|Dourados|BR
-20.144|-44.891|迪维诺波利斯|Divinopolis|BR
-23.686|-46.623|Diadema|Diadema|BR
-25.428|-49.273|古里提巴|Curitiba|BR
-15.596|-56.097|库亚巴|Cuiaba|BR
-28.677|-49.370|克里西烏馬|Criciuma|BR
-23.604|-46.919|Cotia|Cotia|BR
-19.932|-44.054|孔塔任|Contagem|BR
-25.292|-49.224|哥伦布|Colombo|BR
-27.096|-52.618|沙佩科|Chapeco|BR
-15.809|-48.131|Ceilandia|Ceilandia|BR
-29.168|-51.179|南卡希亞斯|Caxias do Sul|BR
-24.956|-53.455|卡斯卡韋爾|Cascavel|BR
-20.264|-40.420|Cariacica|Cariacica|BR
-23.523|-46.835|Carapicuiba|Carapicuiba|BR
-29.918|-51.184|卡諾阿斯|Canoas|BR
-21.752|-41.330|坎普斯戈伊塔卡濟斯|Campos dos Goytacazes|BR
-23.636|-46.766|Campo Limpo|Campo Limpo|BR
-20.443|-54.646|格蘭德營|Campo Grande|BR
-22.906|-47.061|坎皮纳斯|Campinas|BR
-12.697|-38.324|卡馬薩里|Camacari|BR
-22.887|-42.026|卡波弗里奧|Cabo Frio|BR
-15.780|-47.930|巴西利亚|Brasilia|BR
-26.919|-49.066|布盧梅瑙|Blumenau|BR
-19.968|-44.198|貝廷|Betim|BR
-19.921|-43.938|貝洛奥里藏特|Belo Horizonte|BR
-22.764|-43.399|貝爾福羅舒|Belford Roxo|BR
-22.315|-49.061|巴烏魯|Bauru|BR
-23.511|-46.876|巴魯埃里|Barueri|BR
-21.209|-50.433|阿拉萨图巴|Aracatuba|BR
-10.911|-37.072|阿拉卡茹|Aracaju|BR
-16.327|-48.953|阿纳波利斯|Anapolis|BR
-22.739|-47.331|亚美利加纳|Americana|BR
-10.167|-48.328|Palmas|Palmas|BR
-9.975|-67.810|里約布蘭科|Rio Branco|BR
-8.762|-63.904|韋柳港|Porto Velho|BR
-3.102|-60.025|马瑙斯|Manaus|BR
2.820|-60.673|Boa Vista|Boa Vista|BR
-15.762|-48.282|Aguas Lindas de Goias|Aguas Lindas de Goias|BR
-16.823|-49.244|阿帕雷西達迪戈亞尼亞|Aparecida de Goiania|BR
-23.503|-46.386|Itaim Paulista|Itaim Paulista|BR
-8.113|-35.015|熱博阿陶|Jaboatao dos Guararapes|BR
-23.431|-46.426|Jardim Presidente Dutra|Jardim Presidente Dutra|BR
-12.894|-38.327|Lauro de Freitas|Lauro de Freitas|BR
-6.067|-49.902|Parauapebas|Parauapebas|BR
-23.596|-46.525|Sapopemba|Sapopemba|BR
-11.864|-55.502|Sinop|Sinop|BR
-16.066|-47.979|Valparaiso de Goias|Valparaiso de Goias|BR
-22.998|-43.365|巴拉达蒂茹卡|Barra da Tijuca|BR
-23.770|-46.671|Grajau|Grajau|BR
-23.669|-46.781|Capao Redondo|Capao Redondo|BR
-23.651|-46.646|Jabaquara|Jabaquara|BR
-23.674|-46.657|Cidade Ademar|Cidade Ademar|BR
-23.449|-46.688|Brasilandia|Brasilandia|BR
-23.716|-46.769|Jardim Angela|Jardim Angela|BR
-23.681|-46.739|Jardim Sao Luis|Jardim Sao Luis|BR
-23.631|-46.598|Sacoma|Sacoma|BR
-15.882|-48.104|Samambaia|Samambaia|BR
25.058|-77.343|拿騷|Nassau|BS
-24.655|25.909|嘉柏隆里|Gaborone|BW
55.190|30.205|维捷布斯克|Viciebsk|BY
53.900|27.567|明斯克|Minsk|BY
53.909|30.340|Mahiliou|Mahiliou|BY
53.676|23.829|格罗德诺|Hrodna|BY
52.434|30.975|戈梅利|Homyel'|BY
52.109|23.717|布列斯特|Brest|BY
53.147|29.205|Bobruysk|Bobruysk|BY
43.683|-79.766|布兰普顿|Brampton|CA
49.266|-122.953|バーナビー市|Burnaby|CA
51.050|-114.085|卡加利|Calgary|CA
53.550|-113.469|埃德蒙顿|Edmonton|CA
43.644|-79.570|Etobicoke|Etobicoke|CA
45.477|-75.702|加蒂諾|Gatineau|CA
43.250|-79.850|哈密尔顿|Hamilton|CA
43.425|-80.511|基秦拿|Kitchener|CA
45.570|-73.692|拉瓦勒|Laval|CA
42.983|-81.233|伦敦|London|CA
45.515|-73.468|朗基爾|Longueuil|CA
43.867|-79.266|萬錦市|Markham|CA
43.579|-79.658|密西沙加|Mississauga|CA
45.509|-73.588|蒙特利尔|Montreal|CA
43.450|-79.683|奥克维尔|Oakville|CA
45.411|-75.698|渥太華|Ottawa|CA
50.450|-104.618|里賈納|Regina|CA
49.170|-123.137|列治文|Richmond|CA
43.871|-79.437|列治文山|Richmond Hill|CA
52.132|-106.669|萨斯卡通|Saskatoon|CA
49.106|-122.825|素里|Surrey|CA
43.653|-79.384|多伦多|Toronto|CA
49.250|-123.119|バンクーバー市|Vancouver|CA
43.836|-79.498|旺市|Vaughan|CA
48.436|-123.352|維多利亞|Victoria|CA
42.300|-83.017|温莎|Windsor|CA
49.884|-97.147|温尼伯|Winnipeg|CA
44.643|-63.577|Halifax|Halifax|CA
46.812|-71.215|魁北克市|Quebec|CA
-3.395|29.138|Uvira|Uvira|CD
-6.416|20.800|奇卡帕|Tshikapa|CD
-6.136|23.590|姆布吉马伊|Mbuji-Mayi|CD
0.515|25.191|基桑加尼|Kisangani|CD
-2.944|25.922|金杜|Kindu|CD
-5.896|22.417|卡南加|Kananga|CD
-8.735|24.998|Kamina|Kamina|CD
-6.138|24.482|卡宾达|Kabinda|CD
2.774|27.616|Isiro|Isiro|CD
-6.745|23.953|Gandajika|Gandajika|CD
0.142|29.291|Butembo|Butembo|CD
1.559|30.252|布尼亞|Bunia|CD
-2.491|28.843|Bukavu|Bukavu|CD
-11.661|27.479|盧本巴希|Lubumbashi|CD
-10.983|26.738|利卡西|Likasi|CD
-10.715|25.467|Kolwezi|Kolwezi|CD
0.049|18.260|姆班达卡|Mbandaka|CD
-5.839|13.463|马塔迪|Matadi|CD
-4.328|15.314|金夏沙|Kinshasa|CD
-5.041|18.816|基奎特|Kikwit|CD
-5.851|13.054|博馬|Boma|CD
-3.317|17.381|バンドゥンドゥ州|Bandundu Province|CD
-4.384|15.391|Masina|Masina|CD
-9.817|22.870|Mwene|Mwene|CD
4.257|18.416|Bimbo|Bimbo|CF
4.454|18.535|Begoua|Begoua|CF
4.361|18.555|班基|Bangui|CF
-4.776|11.864|Pointe-Noire|Pointe-Noire|CG
-4.266|15.283|布拉柴维尔|Brazzaville|CG
47.367|8.550|苏黎世|Zuerich|CH
46.202|6.146|日内瓦|Geneva|CH
6.821|-5.277|亚穆苏克罗|Yamoussoukro|CI
6.621|-5.911|Sinfra|Sinfra|CI
4.749|-6.636|聖佩德羅|San-Pedro|CI
7.413|-7.554|Man|Man|CI
5.297|-3.968|Koumassi|Koumassi|CI
9.458|-5.630|科霍戈|Korhogo|CI
6.132|-5.951|加尼奧阿|Gagnoa|CI
6.877|-6.450|達洛亞|Daloa|CI
7.694|-5.030|布瓦凯|Bouake|CI
5.416|-4.016|Abobo|Abobo|CI
5.354|-4.002|阿必仁|Abidjan|CI
5.312|-3.994|Marcory|Marcory|CI
-33.025|-71.552|比尼亚德尔马|Vina del Mar|CL
-33.036|-71.630|瓦尔帕莱索|Valparaiso|CL
-38.736|-72.597|特木科|Temuco|CL
-33.457|-70.648|圣地亚哥|Santiago|CL
-33.592|-70.700|聖貝爾納多|San Bernardo|CL
-34.169|-70.741|兰卡瓜|Rancagua|CL
-33.368|-70.714|基利库拉|Quilicura|CL
-41.469|-72.942|蒙特港|Puerto Montt|CL
-33.612|-70.576|上普恩特|Puente Alto|CL
-33.468|-70.534|佩尼亞洛倫|Penalolen|CL
-33.447|-70.583|紐尼奧阿|Nunoa|CL
-33.514|-70.765|Maipu|Maipu|CL
-36.827|-73.050|康塞普西翁|Concepcion|CL
-18.476|-70.301|阿列卡|Arica|CL
-23.651|-70.398|安托法加斯塔|Antofagasta|CL
-33.583|-70.634|拉平塔納|La Pintana|CL
3.867|11.517|耶溫得|Yaounde|CM
7.328|13.585|恩冈代雷|Ngaoundere|CM
10.591|14.316|马鲁阿|Maroua|CM
4.636|9.447|Kumba|Kumba|CM
4.048|9.704|杜阿拉|Douala|CM
5.960|10.146|巴门达|Bamenda|CM
5.478|10.418|巴富薩姆|Bafoussam|CM
24.995|98.513|腾越|Tengyue|CN
39.743|98.517|肃州|Jiuquan|CN
38.417|77.241|Shache|Shache|CN
24.001|97.865|勐卯|Mengmao|CN
29.650|91.100|ラサ市|Lhasa|CN
39.467|75.987|カシュガル市|Kashgar|CN
39.811|98.286|嘉峪关市|Jiayuguan|CN
37.109|79.934|ホータン市|Gujangbagh|CN
33.001|97.009|玉树市|Yushu|CN
25.116|99.164|保山|Baoshan|CN
39.708|76.180|阿图什|Artux|CN
43.426|83.250|新源|Xinyuan|CN
44.163|87.522|五家渠|Wujiaqu|CN
43.801|87.600|ウルムチ市|UEruemqi|CN
42.948|89.179|トルファン市|Turpan|CN
46.745|82.958|塔城|Tacheng|CN
44.302|86.037|石河子|Shihezi|CN
41.715|82.932|库车|Xincheng|CN
41.761|86.152|コルラ市|Korla|CN
45.585|84.887|カラマイ市|Karamay|CN
43.915|81.322|伊宁|Ghulja|CN
42.834|93.506|クムル市|Hami|CN
40.167|94.683|敦煌|Dunhuang|CN
44.008|87.305|延安北路|Changji|CN
40.542|81.266|阿拉尔|Ala'er|CN
47.850|88.133|金山路|Jinshanlu|CN
41.184|80.279|アクス市|Aqsu|CN
27.687|106.907|遵义|Zunyi|CN
35.401|116.966|邹城市|Zoucheng|CN
30.121|104.648|资阳市|Ziyang|CN
30.178|105.830|梓潼|Zitong|CN
29.342|104.777|自貢|Zigong|CN
27.833|113.150|株洲|Zhuzhou|CN
32.984|114.026|驻马店|Zhumadian|CN
30.901|121.160|朱泾|Zhujing|CN
29.719|120.242|诸暨|Zhuji|CN
35.995|119.397|密州|Zhucheng|CN
39.701|122.991|Zhuanghe|Zhuanghe|CN
33.615|114.650|周口|Zhoukou|CN
36.817|117.817|Zhoucun|Zhoucun|CN
24.355|102.542|玉渓市|Yuxi|CN
37.511|105.191|中卫|Zhongwei|CN
28.450|108.989|中和|Zhonghe|CN
30.296|111.505|枝城|Zhicheng|CN
32.280|119.170|仪征市|Zhenzhou|CN
33.035|112.228|镇平|Zhenping|CN
32.211|119.455|鎮江|Zhenjiang|CN
34.758|113.649|郑州|Zhengzhou|CN
38.145|114.566|正定|Zhengding|CN
34.866|110.440|永济|Yongji|CN
32.939|119.834|Xinghua|Xinghua|CN
27.317|103.717|昭通|Zhaotong|CN
23.049|112.461|肇庆|Zhaoqing|CN
37.365|120.410|招远市|Zhaoyuan|CN
21.234|110.387|湛江|Zhanjiang|CN
24.513|117.656|ショウ州市|Zhangzhou|CN
38.934|100.452|张掖|Zhangye|CN
36.791|118.063|シ博市|Zibo|CN
36.096|114.383|安阳市|Anyang|CN
31.259|121.460|闸北|Zhabei|CN
34.865|117.554|枣庄市|Zaozhuang|CN
32.127|112.754|Zaoyang|Zaoyang|CN
30.050|121.149|余姚|Yuyao|CN
31.378|120.954|崑山|Kunshan|CN
22.015|100.798|允景洪|Yunjinghong|CN
34.311|117.950|Pizhou|Pizhou|CN
22.928|112.038|云浮|Yunfu|CN
35.023|110.993|安邑|Yuncheng|CN
22.631|110.147|玉林|Yulin|CN
31.427|121.421|月浦|Yuepu|CN
37.680|112.732|榆次|Yuci|CN
38.715|112.757|原平|Yuanping|CN
30.421|112.892|园林|Qianjiang|CN
23.733|114.683|河源|Heyuan|CN
26.424|111.613|永州|Yongzhou|CN
29.354|105.894|永川|Yongchuan|CN
31.019|109.459|奉节县|Yong'an|CN
35.785|118.628|Yishui|Yishui|CN
31.166|112.583|Zhongxiang|Zhongxiang|CN
28.233|117.000|鷹潭|Yingtan|CN
30.945|113.553|城中|Chengzhong|CN
38.468|106.273|銀川|Yinchuan|CN
34.738|111.884|Yima|Yima|CN
36.697|118.480|Qingzhou|Qingzhou|CN
27.833|114.400|宜春|Yichun|CN
31.361|119.820|宜兴市|Yixing|CN
30.714|111.285|宜昌|Yichang|CN
28.759|104.640|叙州城|Yibin|CN
30.604|109.723|业州|Yezhou|CN
35.553|116.829|Yanzhou|Yanzhou|CN
37.476|121.441|烟台|Yantai|CN
29.828|106.997|晏家|Yanjia|CN
32.397|119.436|扬州|Yangzhou|CN
24.781|110.490|阳朔|Yangshuo|CN
31.865|120.539|张家港|Zhangjiagang|CN
37.858|113.563|阳泉|Yangquan|CN
31.262|121.519|杨浦|Yangpu|CN
31.370|121.437|杨行|Yanghang|CN
33.358|120.157|塩城市|Yancheng|CN
36.599|109.492|延安|Yan'an|CN
29.985|102.999|雅安市|Ya'an|CN
34.180|117.157|徐州|Tongshan|CN
28.170|105.435|叙永|Xuyong|CN
28.452|117.943|上饒|Shangrao|CN
28.454|104.715|巡场|Xunchang|CN
31.196|121.447|徐汇|Xuhui|CN
34.032|113.863|将官池|Xuchang|CN
30.953|118.755|宣城市|Xuancheng|CN
20.001|110.294|秀英|Xiuying|CN
29.717|112.400|Xiulin|Xiulin|CN
38.409|112.733|忻州|Xinzhou|CN
36.400|118.617|Xinzhai|Xinzhai|CN
27.804|114.933|新余|Xinyu|CN
32.123|114.066|信阳|Xinyang|CN
35.190|113.802|南干道|Xinxiang|CN
35.901|117.752|Xintai|Xintai|CN
31.065|121.308|新桥|Xinqiao|CN
37.926|115.219|辛集|Xinji|CN
36.626|101.757|西宁|Xining|CN
37.062|114.493|ケイ台市|Xingtai|CN
32.680|109.017|安康|Ankang|CN
29.817|113.467|Xindi|Xindi|CN
36.249|116.766|Feicheng|Feicheng|CN
34.384|118.346|新安|Xinyi|CN
23.155|112.892|三水|Sanshui|CN
38.553|106.348|习岗|Xigang|CN
27.896|102.263|西昌|Xichang|CN
34.802|117.112|Xiazhen|Xiazhen|CN
28.238|116.601|金峰|Jinfeng|CN
30.927|113.922|孝感|Xiaogan|CN
34.338|108.703|咸阳|Xianyang|CN
30.371|113.443|Xiantao|Xiantao|CN
29.843|114.322|咸宁市|Xianning|CN
22.277|113.568|珠海|Zhuhai|CN
25.467|100.562|祥城|Xiangcheng|CN
27.733|112.533|湘乡|Xiangxiang|CN
27.850|112.900|湘潭|Xiangtan|CN
32.042|112.145|樊城|Xiangyang|CN
34.258|108.929|西安|Xi'an|CN
24.480|118.082|厦门|Xiamen|CN
23.481|111.288|梧州|Wuzhou|CN
37.987|106.201|吴忠|Wuzhong|CN
29.851|115.552|武穴|Wuxue|CN
31.077|109.876|巫山县|Wushan|CN
31.569|120.289|无锡|Wuxi|CN
29.268|120.225|东阳|Dongyang|CN
29.032|111.698|常徳|Changde|CN
31.353|118.429|芜湖|Wuhu|CN
30.583|114.267|武汉|Wuhan|CN
39.684|106.816|乌海|Wuhai|CN
26.728|110.632|武冈|Wugang|CN
39.499|106.712|乌达|Wuda|CN
30.543|114.301|Wuchang|Wuchang|CN
27.999|120.667|温州|Wenzhou|CN
37.264|122.052|天福|Tianfu|CN
19.552|110.803|文城|Wenchang|CN
34.504|109.509|渭南|Weinan|CN
37.509|122.114|威海|Weihai|CN
36.710|119.102|イ坊市|Weifang|CN
37.136|109.660|Wayaobu|Wayaobu|CN
30.816|108.374|万州|Wanxian|CN
28.963|106.928|万盛|Wansheng|CN
18.799|110.384|万城|Wanning|CN
39.618|122.008|Wafangdian|Wafangdian|CN
29.711|118.312|屯溪|Huangshan|CN
39.904|116.662|通州|Tongzhou|CN
27.327|120.214|福鼎|Fuding|CN
30.950|117.783|五松|Tongling|CN
34.580|105.742|天水|Tianshui|CN
39.142|117.177|天津|Tianjin|CN
35.084|117.191|滕县|Chengtangcun|CN
30.906|119.409|广德|Taozhou|CN
39.644|118.183|唐山|Tangshan|CN
32.685|112.832|唐河|Tanghe|CN
39.021|117.647|塘沽|Tanggu|CN
32.491|119.908|泰州|Taizhou|CN
37.869|112.560|太原|Taiyuan|CN
22.251|112.780|台城|Taishan|CN
31.448|121.094|城厢|Taicang|CN
36.185|117.120|泰安市|Tai'an|CN
33.636|116.979|宿州市|Suzhou|CN
33.949|118.296|宿迁市|Suqian|CN
31.711|113.363|随州市|Suizhou|CN
33.896|117.933|Suicheng|Suicheng|CN
30.508|105.573|遂宁|Suining|CN
31.350|121.482|淞南|Songnan|CN
31.034|121.223|松江|Songjiang|CN
26.882|120.001|松城|Songcheng|CN
35.649|117.276|Sishui|Sishui|CN
22.789|100.975|思茅|Pu'er|CN
39.316|112.422|朔州|Shuozhou|CN
23.930|115.765|水寨|Shuizhai|CN
36.859|120.527|Laixi|Laixi|CN
36.880|118.737|Shouguang|Shouguang|CN
39.233|106.769|惠农区|Huinong|CN
32.648|110.778|十堰|Shiyan|CN
22.946|113.358|市桥|Shiqiao|CN
22.517|113.385|石岐|Shiqi|CN
23.114|113.847|石龙|Shilong|CN
35.075|109.085|銅川|Tongchuanshi|CN
38.041|114.479|石家庄|Shijiazhuang|CN
22.546|114.068|宝安|Shenzhen|CN
22.770|112.958|沙坪|Shaping|CN
30.002|120.579|紹興|Shaoxing|CN
27.341|117.483|邵武|Shaowu|CN
27.917|112.517|韶山|Shaoshan|CN
24.800|113.583|韶关|Shaoguan|CN
22.782|115.347|汕尾|Shanwei|CN
23.355|116.679|汕头|Shantou|CN
33.867|109.931|商洛市|Shangluo|CN
34.414|115.656|商丘|Shangqiu|CN
31.222|121.458|上海|Shanghai|CN
22.746|113.819|沙井|Shajing|CN
36.938|114.506|Shahecheng|Shahecheng|CN
18.254|109.509|三亚|Sanya|CN
26.249|117.619|三明|Sanming|CN
34.781|111.193|三門峡市|Sanmenxia|CN
39.980|117.069|三河|Sanhe|CN
22.381|112.685|开平|Changsha|CN
27.776|120.659|瑞安|Rui'an|CN
35.515|102.016|同仁|Tongren|CN
23.542|116.366|掲陽市|Jieyang|CN
28.959|118.869|衢州|Quzhou|CN
25.483|103.783|曲靖|Qujing|CN
24.914|118.586|泉州|Quanzhou|CN
21.982|108.651|欽州|Qinzhou|CN
39.941|119.589|秦皇岛|Qinhuangdao|CN
24.500|108.667|宜州|Yizhou|CN
24.820|118.574|晉江|Jinjiang|CN
31.154|121.114|青浦|Qingpu|CN
33.589|119.019|淮安|Huai'an|CN
36.065|120.380|青岛|Qingdao|CN
23.700|113.033|清远|Qingyuan|CN
31.153|121.357|七宝|Qibao|CN
36.935|101.674|大通回族土族自治县|Qiaotou|CN
35.706|115.028|濮阳|Puyang Chengguanzhen|CN
29.457|119.889|浦阳|Puyang|CN
31.251|121.390|普陀|Putuo|CN
25.439|119.010|ホ田|Putian|CN
29.717|113.883|Puqi|Puqi|CN
39.395|121.967|普兰店|Pulandian|CN
31.240|121.501|上海浦东|Pudong|CN
36.283|116.445|Pingyin|Pingyin|CN
27.617|113.854|萍乡|Pingxiang|CN
22.097|106.757|萍乡|Pingxiang|CN
22.994|114.713|平山|Pingshan|CN
35.539|106.686|平凉|Pingliang|CN
36.784|119.946|平度|Pingdu|CN
33.731|113.316|平頂山|Pingdingshan|CN
29.899|116.546|Pengze|Pengze|CN
31.285|121.437|彭浦|Pengpu|CN
34.736|116.925|Peicheng|Peicheng|CN
30.474|106.637|广安市|Guang'an|CN
23.041|101.037|宁洱|Ning'er|CN
29.878|121.549|宁波|Ningbo|CN
36.480|102.416|海东市|Nianbo|CN
29.584|105.062|內江|Neijiang|CN
33.005|112.547|南阳|Nanyang|CN
32.030|120.875|南通|Nantong|CN
30.916|121.449|Nanqiao|Nanqiao|CN
26.645|118.174|南平|Nanping|CN
22.817|108.317|南宁|Nanning|CN
32.062|118.778|南京|Nanjing|CN
36.533|120.134|南村|Nancun|CN
30.795|106.085|南充|Nanchong|CN
28.684|115.853|南昌|Nanchang|CN
29.999|108.109|南宾|Nanbin|CN
19.521|109.579|儋州市|Nada|CN
31.109|121.375|闵行|Minhang|CN
36.717|117.500|Mingshui|Mingshui|CN
32.780|117.964|Mingguang|Mingguang|CN
31.468|104.682|綿陽|Mianyang|CN
39.938|116.093|门头沟|Mentougou|CN
24.289|116.118|梅州|Meizhou|CN
30.044|103.837|眉山|Meishan|CN
21.457|110.766|吴川|Wuchuan|CN
21.666|110.914|茂名|Maoming|CN
25.032|102.638|马街|Majie|CN
30.421|111.753|Zhijiang|Zhijiang|CN
31.180|115.022|麻城|Macheng|CN
24.684|113.598|马坝|Maba|CN
31.686|118.510|马鞍山|Ma'anshan|CN
28.890|105.426|泸州|Luzhou|CN
34.673|112.437|河南府|Luoyang|CN
23.162|114.273|罗阳|Luoyang|CN
31.305|104.505|罗江|Luojiang|CN
33.574|114.033|ラク河市|Luohe|CN
31.416|121.334|罗店|Luodian|CN
30.002|101.957|康定市|Kangding|CN
37.885|114.646|栾城|Luancheng|CN
31.736|116.517|六安|Lu'an|CN
27.734|111.994|娄底市|Loudi|CN
25.075|117.018|竜岩|Longyan|CN
29.566|105.762|龙水|Longshui|CN
22.723|114.263|竜崗区|Longgang|CN
28.159|113.627|关口|Guankou|CN
23.311|116.169|普宁|Puning|CN
28.460|119.910|丽水|Lishui|CN
24.324|109.407|柳州|Liuzhou|CN
35.063|118.343|临沂|Linyi|CN
35.600|103.206|临夏城关镇|Linxia Chengguanzhen|CN
39.712|118.450|林西|Linxi|CN
36.425|114.205|Linshui|Linshui|CN
36.516|118.540|Linqu|Linqu|CN
36.841|115.711|临青|Qingnian|CN
22.707|110.349|Beiliu|Beiliu|CN
36.089|111.519|临汾|Linfen|CN
23.880|100.095|临沧市|Lincang|CN
30.300|108.850|Lichuan|Lichuan|CN
23.295|113.825|曾城|Licheng|CN
36.451|116.002|聊城|Liaocheng|CN
21.659|109.200|合浦|Hepu|CN
24.923|102.485|安宁|Anning|CN
37.927|102.632|武威|Wuwei|CN
21.647|110.282|廉江|Lianjiang|CN
29.562|103.764|乐山|Leshan|CN
27.688|111.429|冷水江|Lengshuijiang|CN
26.402|112.859|耒阳|Leiyang|CN
25.128|113.350|乐城|Lecheng|CN
32.386|111.668|老河口|Laohekou|CN
36.057|103.840|兰州|Lanzhou|CN
39.521|116.715|廊坊|Langfang|CN
37.181|119.942|掖县|Laizhou|CN
36.976|120.714|Laiyang|Laiyang|CN
36.193|117.657|莱芜市|Laiwu|CN
23.747|109.222|來賓|Laibin|CN
25.039|102.718|昆明|Kunming|CN
23.698|103.304|开远|Kaiyuan|CN
26.586|107.980|凯里|Kaili|CN
34.799|114.307|开封|Kaifeng|CN
35.089|112.588|双桥|Jiyuan|CN
37.551|115.569|冀州|Jizhou|CN
29.705|116.002|九江|Jiujiang|CN
28.319|109.733|乾州|Jishou|CN
39.100|121.717|Jinzhou|Jinzhou|CN
35.405|116.581|济宁|Jining|CN
29.107|119.644|金华|Jinhua|CN
30.350|112.190|荆州市|Jingzhou|CN
36.310|119.388|Jingzhi|Jingzhi|CN
31.034|112.205|荆门市|Jingmen|CN
30.650|113.100|Jingling|Jingling|CN
29.295|117.208|景徳鎮|Jingdezhen|CN
31.220|121.416|静安|Jing'an|CN
22.211|113.292|井岸|Jing'an|CN
38.501|102.194|金昌|Jinchang|CN
35.502|112.833|晉城|Jincheng|CN
36.668|116.997|济南|Jinan|CN
29.290|106.250|几江|Jijiang|CN
37.024|111.912|介休|Jiexiu|CN
33.263|115.361|界首|Jieshou|CN
22.810|115.831|碣石|Jieshi|CN
22.879|116.073|甲子|Jiazi|CN
30.752|120.750|嘉兴|Jiaxing|CN
34.433|117.442|Jiawang|Jiawang|CN
35.239|113.239|焦作|Jiaozuo|CN
36.284|120.003|Jiaozhou|Jiaozhou|CN
26.662|119.523|宁德|Ningde|CN
22.583|113.083|江門|Jiangmen|CN
21.856|111.963|阳江|Yangjiang|CN
27.558|116.640|南城县|Jianchang|CN
27.117|114.979|吉安|Ji'an|CN
32.442|105.823|广元|Guangyuan|CN
19.242|110.464|嘉积|Qionghai|CN
31.386|121.245|嘉定|Jiading|CN
30.870|120.093|吴兴|Huzhou|CN
30.176|121.246|慈溪|Cixi|CN
22.819|113.673|虎门|Humen|CN
23.111|114.415|恵州|Huizhou|CN
23.038|116.290|惠城|Huicheng|CN
34.565|110.066|Huayin|Huayin|CN
30.450|114.800|Huangzhou|Huangzhou|CN
30.247|115.048|黃石市|Huangshi|CN
23.110|113.442|大沙|Dasha|CN
23.677|117.000|黄冈|Huanggang|CN
39.740|116.327|大兴|Daxing|CN
25.096|104.906|兴义|Xingyi|CN
32.626|116.997|淮南市|Huainan|CN
27.563|110.004|怀化市|Huaihua|CN
33.974|116.792|淮北|Huaibei|CN
24.067|115.613|华城|Huacheng|CN
31.250|121.489|虹口|Hongkou|CN
27.110|109.996|Hongjiang|Hongjiang|CN
35.239|115.474|カ沢市|Heze|CN
29.992|106.265|合川|Hechuan|CN
28.569|112.347|益阳|Heshan|CN
23.431|115.830|河婆|Hepo|CN
26.889|112.619|衡阳市|Hengyang|CN
37.739|115.683|衡水|Hengshui|CN
28.812|105.834|合江|Hejiang|CN
31.864|117.281|合肥|Hefei|CN
36.533|114.111|Hecun|Hecun|CN
35.732|114.286|鶴壁|Hebi|CN
33.075|107.022|汉中|Hanzhong|CN
27.091|119.644|城阳|Fu'an|CN
29.295|108.161|彭水|Hanjia|CN
30.294|120.161|杭州|Hangzhou|CN
39.249|117.789|Hangu|Hangu|CN
31.169|108.403|开县|Hanfeng|CN
36.184|113.105|潞安|Changzhi|CN
36.610|114.488|邯郸|Handan|CN
35.460|110.429|Hancheng|Hancheng|CN
28.698|121.473|椒江村|Jiaojiang|CN
23.193|116.612|海门|Haimen|CN
24.780|102.575|海口|Haikou|CN
20.034|110.347|海口|Haikou|CN
36.007|106.281|固原|Guyuan|CN
29.023|106.648|古南|Gunan|CN
28.042|105.810|古蔺|Gulin|CN
28.882|120.033|Guli|Guli|CN
26.583|106.717|貴陽|Guiyang|CN
30.334|107.345|垫江县|Guixi|CN
25.280|110.296|桂林|Guilin|CN
23.116|109.595|貴港|Guigang|CN
31.349|121.393|顾村|Gucun|CN
23.117|113.250|广州|Guangzhou|CN
31.620|113.998|广水|Guangshui|CN
23.361|103.154|个旧市|Gejiu|CN
21.920|110.857|高州|Gaozhou|CN
30.776|106.103|高坪|Gaoping|CN
36.383|119.753|Gaomi|Gaomi|CN
25.847|114.933|カン州|Ganzhou|CN
34.736|105.326|甘古城关镇|Gangu Chengguanzhen|CN
27.960|116.333|抚州|Fuzhou|CN
26.061|119.306|福州|Fuzhou|CN
32.900|115.817|阜阳市|Fuyang|CN
29.710|107.394|涪陵|Fuling|CN
29.148|105.374|福集|Fuji|CN
23.027|113.131|仏山市|Foshan|CN
34.704|116.587|Fengcheng|Fengcheng|CN
30.400|114.833|Ezhou|Ezhou|CN
30.300|109.483|恩施|Enshi|CN
22.187|112.304|思城|Encheng|CN
26.267|107.517|都勻|Duyun|CN
22.373|110.947|信宜|Xinyi|CN
37.463|118.492|东营市|Dongying|CN
21.550|107.967|Dongxing|Dongxing|CN
32.852|120.309|东台|Dongtai|CN
39.816|109.978|东胜|Dongsheng|CN
22.946|115.642|东海|Donghai|CN
23.018|113.749|东莞|Dongguan|CN
36.777|121.160|Dongcun|Dongcun|CN
38.515|114.987|定州|Dingzhou|CN
35.571|104.623|定西|Dingxi|CN
37.447|116.367|徳州市|Dezhou|CN
31.130|104.382|徳陽市|Deyang|CN
32.683|112.089|花洲|Dengzhou|CN
29.129|110.478|张家界|Zhangjiajie|CN
30.083|114.950|Daye|Daye|CN
26.869|100.221|丽江市|Lijiang|CN
31.211|107.463|达州|Dazhou|CN
39.042|106.396|Dawukou|Dawukou|CN
34.809|116.902|Datun|Datun|CN
22.798|114.467|惠阳区|Danshui|CN
22.841|113.250|大良|Daliang|CN
38.912|121.602|大连|Dalian|CN
25.585|100.212|大理|Dali|CN
31.309|121.415|大场|Dachang|CN
32.322|118.298|ジョ州市|Chuzhou|CN
25.036|101.546|楚雄|Chuxiong|CN
22.167|111.783|阳春|Yangchun|CN
29.315|120.077|义乌|Yiwu|CN
29.560|106.558|重庆|Chongqing|CN
31.631|121.393|城桥|Chengqiao|CN
30.531|120.431|崇福|Chongfu|CN
30.661|117.478|池州|Chizhou|CN
25.800|113.033|郴州|Chenzhou|CN
31.911|120.263|江阴市|Jiangyin|CN
33.149|107.326|Chenggu|Chenggu|CN
30.667|104.067|天府|Chengdu|CN
23.461|116.770|澄华|Chenghua|CN
23.654|116.623|潮州|Chaozhou|CN
31.600|117.867|巢湖市|Chaohu|CN
31.774|119.954|常州|Changzhou|CN
35.209|111.739|Changzhi|Changzhi|CN
29.405|105.588|昌元|Changyuan|CN
36.854|119.391|奎聚|Changyi|CN
28.199|112.971|長沙|Changsha|CN
31.217|121.421|长宁|Changning|CN
36.706|118.828|Changle|Changle|CN
38.311|116.853|沧州|Cangzhou|CN
30.288|112.230|埠河|Buhe|CN
33.877|115.770|亳州|Bozhou|CN
36.483|117.833|Boshan|Boshan|CN
23.890|106.627|百城|Baise|CN
29.595|106.225|璧城|Bishan|CN
37.367|118.017|浜州市|Binzhou|CN
27.302|105.286|毕节|Bijie|CN
32.941|117.361|蚌埠|Bengbu|CN
39.907|116.397|北京|Beijing|CN
21.483|109.115|北海|Beihai|CN
29.827|106.436|北碚|Beibei|CN
19.103|108.666|东方市|Basuo|CN
27.768|116.050|崇仁县|Bashan|CN
31.408|121.490|宝山|Baoshan|CN
27.238|111.462|邵阳市|Shaoyang|CN
38.873|115.462|保定|Baoding|CN
36.547|104.170|白銀|Baiyin|CN
29.062|106.119|白沙|Baisha|CN
30.016|120.871|上虞|Shangyu|CN
29.849|106.050|巴川|Bachuan|CN
26.250|105.933|安順|Anshun|CN
36.434|119.192|Anqiu|Anqiu|CN
30.514|117.047|安庆|Anqing|CN
23.698|115.680|安流|Anliu|CN
23.449|116.681|庵埠|Anbu|CN
31.767|104.717|Jiangyou|Jiangyou|CN
31.304|120.595|苏州|Suzhou|CN
29.989|122.205|定海|Zhoushan|CN
29.379|106.540|巴南区|Banan|CN
23.022|113.143|南海|Nanhai|CN
22.722|113.293|南头|Nantou|CN
22.255|113.467|坦洲|Tanzhou|CN
18.782|109.501|五指山市|Wuzhishan|CN
23.095|113.792|石碣|Shijie|CN
29.992|120.898|梁湖|Lianghu|CN
27.760|118.031|武夷山|Wuyishan|CN
29.375|113.095|岳阳市|Yueyang|CN
23.920|115.780|河东|Hedong|CN
45.706|125.266|肇州|Zhaozhou|CN
46.052|125.955|肇东|Zhaodong|CN
40.783|114.871|张家口|Zhangjiakou|CN
48.009|122.737|兴华|Zhalantun|CN
44.828|126.541|榆树|Yushu|CN
40.665|122.232|営口|Yingkou|CN
47.721|128.875|伊春|Yichun|CN
42.888|129.502|延吉|Yanji|CN
49.283|120.733|喜桂图旗|Yakeshi|CN
40.612|115.065|宣化|Xuanhua|CN
41.991|122.825|Xinmin|Xinmin|CN
43.967|116.033|锡林浩特|Xilin Hot|CN
42.934|119.024|乌丹|Wudan|CN
46.083|122.083|乌兰浩特|Ulanhot|CN
43.612|122.265|巴彦塔拉|Tongliao|CN
41.720|125.926|通化|Tonghua|CN
42.293|123.841|鉄嶺市|Tieling|CN
46.975|128.048|铁力|Tieli|CN
45.333|122.785|光明|Taonan|CN
41.659|123.339|Sujiatun|Sujiatun|CN
46.648|126.967|綏化|Suihua|CN
44.400|131.148|綏芬河|Suifenhe|CN
43.161|124.378|四平|Siping|CN
40.122|116.648|顺义|Shunyi|CN
46.677|131.133|双鴨山市|Shuangyashan|CN
45.380|126.307|双城|Shuangcheng|CN
41.792|123.433|沈阳|Shenyang|CN
40.001|119.754|山海关|Shanhaiguan|CN
45.206|128.002|尚志|Shangzhi|CN
40.541|110.511|土默特右旗|Salaqi|CN
46.641|124.863|奋斗|Fendou|CN
45.768|130.995|七台河|Qitaihe|CN
47.339|123.962|チチハル市|Qiqihar|CN
45.129|124.828|松原|Songyuan|CN
41.188|122.049|Panshan|Panshan|CN
48.479|124.870|讷河|Nehe|CN
41.098|120.748|南票|Nanpiao|CN
47.133|129.274|南岔|Lianhe|CN
44.548|129.626|牡丹江|Mudanjiang|CN
42.771|129.423|龙井|Longjing|CN
47.336|123.196|龙江|Longjiang|CN
46.532|125.104|龙凤|Longfeng|CN
41.240|119.401|Lingyuan|Lingyuan|CN
41.506|122.724|Liaozhong|Liaozhong|CN
42.885|125.137|辽源|Longshan|CN
41.272|123.173|辽阳市|Liaoyang|CN
42.533|124.040|Kaiyuan|Kaiyuan|CN
45.293|130.962|鶏西|Jixi|CN
44.151|125.830|九台|Jiutai|CN
41.067|122.950|Jiupu|Jiupu|CN
44.317|126.800|Jishu|Jishu|CN
41.108|121.142|錦州|Jinzhou|CN
40.764|120.853|连山|Lianshan|CN
41.028|113.106|平地泉镇|Jining|CN
43.847|126.561|吉林|Jilin|CN
43.721|127.335|民主|Jiaohe|CN
46.797|130.311|ジャムス市|Jiamusi|CN
49.450|117.700|扎赉诺尔|Jalai Nur|CN
50.417|124.117|加格达奇区|Jiagedaqi|CN
40.752|120.836|葫芦岛|Huludao|CN
47.204|123.633|Hulan Ergi|Hulan Ergi|CN
45.893|126.578|呼兰|Hulan|CN
41.265|125.367|Huanren|Huanren|CN
42.972|126.741|桦甸|Huadian|CN
46.397|124.884|红岗|Honggang|CN
40.811|111.652|フフホト市|Hohhot|CN
45.208|130.898|奋斗|Hengshan|CN
50.244|127.490|黑河|Heihe|CN
47.347|130.290|鶴崗|Hegang|CN
45.750|126.650|ハルビン市|Harbin|CN
47.447|126.925|海伦|Hailun|CN
44.571|129.385|海林|Hailin|CN
49.200|119.700|ハイラル区|Hailar|CN
40.852|122.748|海城|Haicheng|CN
41.596|121.793|Beining|Beining|CN
43.501|124.820|Gongzhuling|Gongzhuling|CN
45.183|124.817|Fuyu|Fuyu|CN
42.016|121.659|阜新|Fuxin|CN
41.887|123.944|抚顺市|Fushun|CN
40.454|124.072|Fengcheng|Fengcheng|CN
43.370|128.229|敦化|Dunhua|CN
41.814|123.576|Dongling|Dongling|CN
40.566|110.020|东河|Donghe|CN
45.347|130.837|东兴|Didao|CN
44.537|125.694|德惠|Dehui|CN
40.094|113.291|大同市|Datong|CN
46.583|125.000|大庆|Daqing|CN
40.129|124.395|丹东市|Dandong|CN
42.268|118.964|红山区|Chifeng|CN
40.952|117.959|承徳市|Chengde|CN
41.570|120.459|朝阳市|Chaoyang|CN
43.880|125.323|長春|Changchun|CN
41.289|123.765|本渓|Benxi|CN
41.792|120.779|Beipiao|Beipiao|CN
48.267|126.600|Bei'an|Bei'an|CN
40.652|109.844|包头|Baotou|CN
46.575|131.393|宝山|Baoshan|CN
45.618|122.833|白城|Baicheng|CN
41.939|126.420|八道江|Baishan|CN
41.124|122.990|鞍山|Anshan|CN
46.449|125.302|安达|Anda|CN
49.979|127.481|爱辉|Aihui|CN
45.546|126.952|阿城|Acheng|CN
40.648|109.794|Hondlon|Hondlon|CN
40.663|109.882|Qingshan|Qingshan|CN
29.655|90.992|东嘎|Doilungdeqen|CN
30.396|114.887|鄂州|E'zhou|CN
28.632|104.408|向家坝|Shuifu|CN
26.585|101.713|攀枝花|Panzhihua|CN
22.759|113.795|共和涌|Gongheyong|CN
22.751|113.835|潭头|Tantou|CN
22.523|113.379|中山|Zhongshan|CN
34.899|108.951|铜官|Tongchuan|CN
31.646|120.742|Changshu|Changshu|CN
30.849|120.926|Jiashan|Jiashan|CN
27.936|109.600|Fenghuang|Fenghuang|CN
24.404|111.567|賀州|Hezhou|CN
35.995|119.403|Zhu Cheng City|Zhu Cheng City|CN
31.322|121.475|高境|Gaojing|CN
31.239|121.368|长征|Changzheng|CN
31.150|121.116|夏阳|Xiayang|CN
27.825|99.708|香格里拉|Shangri-La|CN
43.939|116.070|希日塔拉|Xilinhot|CN
29.243|91.772|山南市|Lhoka|CN
31.238|121.478|黄浦|Huangpu|CN
40.993|113.133|乌兰察布市|Ulanqab|CN
39.609|109.782|オルドス市|Ordos|CN
28.663|121.433|台州|Taizhou|CN
30.825|108.358|太白|Taibai|CN
30.796|108.386|牌楼|Pailou|CN
29.869|107.730|三合|Sanhe|CN
29.533|108.775|城西|Qianjiang|CN
29.703|107.395|涪陵区|Lizhi|CN
29.826|107.060|凤城|Fengcheng|CN
29.684|106.615|回兴|Huixing|CN
30.000|106.256|合阳城|Yangcheng|CN
29.985|106.265|南津|Nanjin|CN
29.350|105.877|胜利路|Shenglilu|CN
23.363|104.250|文山|Wenshan City|CN
44.893|82.070|博乐|Bole|CN
26.594|104.833|六盘水市|Liupanshui|CN
30.451|114.870|黃岡|Huanggang|CN
29.152|107.103|东城|Nanchuan|CN
24.148|115.723|兴城|Xingning|CN
35.414|119.529|日照|Rizhao|CN
35.756|115.044|濮阳|Puyang|CN
24.277|101.224|碱水|Jianshui|CN
26.234|105.426|六枝|Liuzhi|CN
34.204|117.284|徐州|Xuzhou|CN
41.121|122.074|盘锦市|Panjin|CN
34.598|119.216|连云港|Lianyungang|CN
32.370|120.576|Rugao|Rugao|CN
37.684|112.755|晋中市|Jinzhong|CN
34.368|107.237|宝鶏市|Baoji|CN
31.244|121.466|浦西|Puxi|CN
39.153|117.784|Sino-Singapore Tianjin Eco-city|Sino-Singapore Tianjin Eco-city|CN
44.053|80.872|霍城|Huocheng|CN
40.741|107.386|巴彦淖尔市|Bayan Nur|CN
31.869|106.744|巴中|Bazhong|CN
39.870|79.061|图木舒克|Tumxuk|CN
22.382|107.368|崇左|Chongzuo|CN
21.769|108.357|防城港|Fangchenggang|CN
34.253|117.252|Yunlong|Yunlong|CN
36.771|118.425|Yidu|Yidu|CN
38.981|106.389|石嘴山市|Shizuishan|CN
24.693|108.084|河池市|Hechi|CN
30.765|108.396|万州区|Wanzhou|CN
35.115|109.097|Yintai|Yintai|CN
35.710|107.645|庆阳|Qingyang|CN
52.334|124.712|大兴安岭|Daxing'anling|CN
29.716|106.607|双龙湖|Shuanglonghu|CN
30.661|107.766|梁平|Liangping|CN
24.587|98.689|Longling County|Longling County|CN
31.338|104.221|Mianzhu, Deyang, Sichuan|Mianzhu, Deyang, Sichuan|CN
32.407|104.527|Pingwu County|Pingwu County|CN
49.211|119.756|呼伦贝尔|Hulunbuir|CN
22.552|113.883|Bao'an|Bao'an|CN
22.580|113.916|Bao'an Centre|Bao'an Centre|CN
22.547|114.131|Luohu District|Luohu District|CN
23.368|103.382|蒙自市|Mengzi|CN
25.823|98.859|泸水市|Lushui|CN
37.519|111.144|吕梁市|Lueliang|CN
29.649|94.355|林芝|Nyingchi|CN
29.638|91.044|Chengguan Qu|Chengguan Qu|CN
22.208|113.548|花地瑪堂區|Nossa Senhora de Fatima|CN
22.202|113.544|聖安多尼堂區|Santo Antonio|CN
30.836|121.294|金山|Jinshan|CN
30.858|121.468|奉贤|Fengxiang|CN
31.619|121.696|崇明|Chongming|CN
4.132|-73.626|比亚维森西奥|Villavicencio|CO
10.465|-73.253|巴耶杜帕尔|Valledupar|CO
4.085|-76.195|图卢阿|Tulua|CO
10.918|-74.765|Soledad|Soledad|CO
4.579|-74.217|Soacha|Soacha|CO
9.305|-75.391|辛塞萊霍|Sincelejo|CO
11.239|-74.194|Santa Marta|Santa Marta|CO
2.438|-76.613|波帕扬|Popayan|CO
4.814|-75.695|Pereira|Pereira|CO
1.215|-77.278|Pasto|Pasto|CO
3.535|-76.298|Palmira|Palmira|CO
2.930|-75.280|Neiva|Neiva|CO
8.751|-75.878|Monteria|Monteria|CO
6.245|-75.572|麦德林|Medellin|CO
5.067|-75.507|馬尼薩萊斯|Manizales|CO
6.185|-75.599|伊塔圭|Itaguei|CO
4.436|-75.203|伊瓦格|Ibague|CO
7.062|-73.086|Floridablanca|Floridablanca|CO
4.837|-75.669|Dosquebradas|Dosquebradas|CO
7.907|-72.505|库库塔|Cucuta|CO
10.398|-75.493|卡塔赫纳|Cartagena|CO
3.431|-76.520|卡利|Cali|CO
3.880|-77.031|布埃納文圖拉|Buenaventura|CO
3.583|-77.000|Buenaventura|Buenaventura|CO
7.125|-73.119|布卡拉曼加|Bucaramanga|CO
4.610|-74.082|波哥大|Bogota|CO
6.337|-75.558|貝約|Bello|CO
10.969|-74.781|巴兰基亚|Barranquilla|CO
4.537|-75.673|Armenia|Armenia|CO
4.617|-74.146|Kennedy|Kennedy|CO
9.934|-84.085|聖荷西|San Jose|CR
20.023|-75.822|圣地亚哥-德古巴|Santiago de Cuba|CU
22.407|-79.966|圣克拉拉|Santa Clara|CU
23.068|-82.341|Mantilla|Mantilla|CU
20.961|-76.952|维多利亚-德拉斯图纳斯|Las Tunas|CU
23.133|-82.383|哈瓦那|Havana|CU
20.887|-76.263|奧爾金|Holguin|CU
20.144|-75.209|Guantanamo|Guantanamo|CU
21.381|-77.917|Camagueey|Camagueey|CU
23.038|-82.377|Arroyo Naranjo|Arroyo Naranjo|CU
23.110|-82.423|Almendares|Almendares|CU
23.088|-82.360|Diez de Octubre|Diez de Octubre|CU
35.173|33.354|尼科西亚|Nicosia|CY
50.088|14.421|布拉格|Prague|CZ
49.835|18.282|俄斯特拉發|Ostrava|CZ
49.195|16.608|布爾諾|Brno|CZ
51.256|7.148|伍珀塔尔|Wuppertal|DE
50.086|8.244|威斯巴登|Wiesbaden|DE
48.782|9.177|斯图加特|Stuttgart|DE
51.478|6.862|奥伯豪森|Oberhausen|DE
49.454|11.078|纽伦堡|Nuremberg|DE
52.150|11.633|Neue Neustadt|Neue Neustadt|DE
51.962|7.626|明斯特|Muenster|DE
48.137|11.575|慕尼黑|Munich|DE
51.185|6.442|门兴格拉德巴赫|Moenchengladbach|DE
49.489|8.467|曼海姆|Mannheim|DE
49.982|8.280|美因茨|Mainz|DE
52.131|11.632|马格德堡|Magdeburg|DE
53.869|10.687|吕贝克|Luebeck|DE
51.340|12.371|莱比锡|Leipzig|DE
51.336|6.554|克雷费尔德|Krefeld|DE
50.933|6.950|古龍|Koeln|DE
54.321|10.135|基尔|Kiel|DE
49.009|8.404|卡尔斯鲁厄|Karlsruhe|DE
52.371|9.733|汉诺威|Hannover|DE
53.583|10.083|Wandsbek|Wandsbek|DE
53.567|10.083|Marienthal|Marienthal|DE
53.550|10.017|汉堡中区|Hamburg-Mitte|DE
53.574|9.957|艾姆斯比特尔区|Eimsbuettel|DE
53.550|9.933|阿尔托纳区|Altona|DE
53.551|9.993|汉堡|Hamburg|DE
51.482|11.979|Halle (Saale)|Halle (Saale)|DE
51.505|7.097|盖尔森基兴|Gelsenkirchen|DE
47.996|7.852|弗莱堡|Freiburg|DE
50.116|8.684|法兰克福|Frankfurt am Main|DE
51.457|7.012|埃森|Essen|DE
50.977|11.035|埃尔福特|Erfurt|DE
51.223|6.779|杜塞尔多夫|Duesseldorf|DE
51.432|6.765|杜伊斯堡|Duisburg|DE
51.051|13.738|德累斯顿|Dresden|DE
51.515|7.466|多特蒙德|Dortmund|DE
50.836|12.929|开姆尼茨|Chemnitz|DE
53.076|8.807|不来梅|Bremen|DE
52.266|10.527|不伦瑞克|Braunschweig|DE
50.734|7.095|波恩|Bonn|DE
51.482|7.216|波鸿|Bochum|DE
52.033|8.533|比勒费尔德|Bielefeld|DE
52.524|13.411|柏林|Berlin|DE
48.372|10.899|奥格斯堡|Augsburg|DE
50.777|6.083|亚琛|Aachen|DE
53.589|9.984|汉堡北区|Hamburg-Nord|DE
11.589|43.145|ジブチ市|Djibouti|DJ
11.562|43.107|Balbala|Balbala|DJ
55.676|12.566|哥本哈根|Copenhagen|DK
56.157|10.211|奥胡斯|Arhus|DK
18.472|-69.892|聖多明哥|Santo Domingo|DO
19.450|-70.691|聖地牙哥|Santiago de los Caballeros|DO
18.454|-69.309|San Pedro de Macoris|San Pedro de Macoris|DO
18.423|-68.966|羅馬納|La Romana|DO
18.500|-70.000|Santo Domingo Oeste|Santo Domingo Oeste|DO
18.485|-69.848|Santo Domingo Este|Santo Domingo Este|DO
35.190|-0.631|西迪贝勒阿巴斯|Sidi Bel Abbes|DZ
36.191|5.414|塞提夫|Setif|DZ
35.699|-0.636|瓦赫蘭|Oran|DZ
34.673|3.263|Djelfa|Djelfa|DZ
36.365|6.615|君士坦丁|Constantine|DZ
36.470|2.828|卜利达|Blida|DZ
34.850|5.728|比斯克拉|Biskra|DZ
35.556|6.174|巴特纳|Batna|DZ
36.726|3.183|Bab Ezzouar|Bab Ezzouar|DZ
36.900|7.767|安纳巴|Annaba|DZ
36.732|3.087|阿爾及爾|Algiers|DZ
-0.254|-79.176|Santo Domingo de los Colorados|Santo Domingo de los Colorados|EC
-1.665|-78.659|里奧班巴|Riobamba|EC
-0.230|-78.525|基多|Quito|EC
-1.029|-79.463|克韋多|Quevedo|EC
-1.058|-80.451|波托維耶霍|Portoviejo|EC
-0.949|-80.731|曼塔|Manta|EC
-3.259|-79.959|馬查拉|Machala|EC
-3.993|-79.204|洛哈|Loja|EC
-0.934|-78.615|拉塔昆加|Latacunga|EC
0.349|-78.125|Ibarra|Ibarra|EC
-2.196|-79.886|瓜亞基爾|Guayaquil|EC
0.959|-79.654|Esmeraldas|Esmeraldas|EC
-2.169|-79.840|Eloy Alfaro|Eloy Alfaro|EC
-2.895|-78.996|昆卡|Cuenca|EC
-1.249|-78.617|安巴托|Ambato|EC
59.437|24.754|塔林|Tallinn|EE
30.788|31.002|Tanta|Tanta|EG
26.557|31.695|索哈傑|Sohag|EG
30.125|31.251|Shubra al Khaymah|Shubra al Khaymah|EG
30.553|31.009|Shibin al Kawm|Shibin al Kawm|EG
31.400|30.417|罗塞塔|Rosetta|EG
26.164|32.727|Qina|Qina|EG
30.109|31.379|Heliopolis|Heliopolis|EG
27.733|30.841|Mallawi|Mallawi|EG
29.817|31.050|6th of October City|6th of October City|EG
30.067|31.300|Madinat an Nasr|Madinat an Nasr|EG
30.296|31.746|ラマダーン10日シティ|Al 'Ashir min Ramadan|EG
24.477|32.946|Kom Ombo|Kom Ombo|EG
25.293|32.554|Esna|Esna|EG
29.841|31.301|Halwan|Halwan|EG
30.088|31.284|Hada'iq al Qubbah|Hada'iq al Qubbah|EG
31.416|31.813|杜姆亚特|Damietta|EG
31.034|30.468|Damanhur|Damanhur|EG
31.265|32.302|塞德港|Port Said|EG
29.074|31.098|Bani Suwayf|Bani Suwayf|EG
30.588|31.502|宰加济格|Zagazig|EG
27.181|31.184|Assiut|Assiut|EG
24.091|32.899|阿斯旺|Aswan|EG
29.974|32.526|苏伊士|Suez|EG
25.699|32.642|樂蜀|Luxor|EG
30.063|31.250|开罗|Cairo|EG
28.092|30.758|Minya|Minya|EG
31.036|31.381|Al Mansurah|Al Mansurah|EG
30.971|31.167|Al Mahallah al Kubra|Al Mahallah al Kubra|EG
30.153|31.315|Al Khusus|Al Khusus|EG
30.009|31.209|Giza|Giza|EG
30.604|32.272|伊斯梅利亚|Ismailia|EG
31.202|29.916|亚历山大港|Alexandria|EG
27.257|33.813|洪加達|Hurghada|EG
29.310|30.842|Al Fayyum|Al Fayyum|EG
30.030|31.470|New Cairo|New Cairo|EG
30.042|31.444|Al Qahirah al Jadidah|Al Qahirah al Jadidah|EG
31.265|32.264|Az-Zuhur|Az-Zuhur|EG
15.338|38.932|阿斯馬拉|Asmara|ER
39.474|-0.380|巴倫西亞|Valencia|ES
37.383|-5.973|塞維亞|Sevilla|ES
28.468|-16.255|圣克鲁斯-德特内里费|Santa Cruz de Tenerife|ES
39.569|2.650|帕爾馬|Palma|ES
37.987|-1.130|穆尔西亚|Murcia|ES
36.720|-4.420|馬拉加|Malaga|ES
28.102|-15.416|拉斯帕尔马斯|Las Palmas de Gran Canaria|ES
36.686|-6.136|赫雷斯-德拉弗龙特拉|Jerez de la Frontera|ES
37.188|-3.607|格拉纳达|Granada|ES
38.262|-0.701|埃爾切|Elche|ES
37.892|-4.773|哥多華|Cordoba|ES
37.602|-0.984|卡塔赫纳|Cartagena|ES
38.345|-0.481|阿利坎特|Alicante|ES
41.656|-0.877|萨拉戈萨|Zaragoza|ES
42.850|-2.673|Gasteiz / Vitoria|Gasteiz / Vitoria|ES
42.233|-8.723|維戈|Vigo|ES
41.655|-4.724|巴利亚多利德|Valladolid|ES
41.567|2.017|Terrassa|Terrassa|ES
41.543|2.109|Sabadell|Sabadell|ES
40.394|-3.662|Puente de Vallecas|Puente de Vallecas|ES
42.817|-1.643|潘普洛納|Pamplona|ES
43.360|-5.845|奥维耶多|Oviedo|ES
40.322|-3.865|莫斯托莱斯|Mostoles|ES
40.416|-3.703|マドリード市|Madrid|ES
43.371|-8.396|拉科魯尼亞|A Coruna|ES
41.360|2.100|L'Hospitalet de Llobregat|L'Hospitalet de Llobregat|ES
43.536|-5.662|希洪|Gijon|ES
40.500|-3.683|Fuencarral|Fuencarral|ES
40.445|-3.651|休达利内亚尔区|Ciudad Lineal|ES
43.263|-2.925|毕尔巴鄂|Bilbao|ES
41.389|2.159|巴塞罗那|Barcelona|ES
41.450|2.247|巴达洛纳|Badalona|ES
41.389|2.162|扩展区|Eixample|ES
41.418|2.199|Sant Marti|Sant Marti|ES
40.389|-3.746|Latina|Latina|ES
40.391|-3.724|Carabanchel|Carabanchel|ES
40.498|-3.731|Fuencarral-El Pardo|Fuencarral-El Pardo|ES
6.974|45.341|Warder|Warder|ET
7.200|38.600|Shashamane|Shashamane|ET
8.550|39.267|Nazret|Nazret|ET
13.497|39.475|默克萊|Mek'ele|ET
7.673|36.834|吉馬|Jimma|ET
9.350|42.800|吉吉加|Jijiga|ET
12.600|37.467|貢德爾|Gonder|ET
9.593|41.866|Dire Dawa|Dire Dawa|ET
11.133|39.633|德西|Dessie|ET
8.752|38.978|Bishoftu|Bishoftu|ET
11.594|37.391|巴赫達爾|Bahir Dar|ET
7.062|38.476|Awasa|Awasa|ET
6.033|37.550|Arba Minch|Arba Minch|ET
9.025|38.747|阿迪斯阿貝巴|Addis Ababa|ET
6.860|37.762|Sodo|Sodo|ET
60.294|25.041|万塔|Vantaa|FI
60.451|22.269|图尔库|Turku|FI
61.499|23.787|坦佩雷|Tampere|FI
65.012|25.468|奥卢|Oulu|FI
60.170|24.935|赫尔辛基|Helsinki|FI
60.205|24.652|埃斯波|Espoo|FI
48.841|2.300|Paris 15 Vaugirard|Paris 15 Vaugirard|FR
43.604|1.444|圖盧茲|Toulouse|FR
48.584|7.746|斯特拉斯堡|Strasbourg|FR
48.111|-1.674|雷恩|Rennes|FR
48.853|2.349|巴黎|Paris|FR
43.703|7.266|尼斯|Nice|FR
47.217|-1.553|南特|Nantes|FR
43.611|3.876|夢比利耶|Montpellier|FR
43.297|5.381|马赛|Marseille|FR
45.749|4.848|里昂|Lyon|FR
50.634|3.055|里尔|Lille|FR
44.841|-0.580|波尔多|Bordeaux|FR
48.836|2.642|Marne La Vallee|Marne La Vallee|FR
0.392|9.454|利伯維爾|Libreville|GA
52.585|-2.123|伍爾弗漢普頓|Wolverhampton|GB
51.498|-0.136|City of Westminster|City of Westminster|GB
51.558|-1.781|斯温顿|Swindon|GB
51.621|-3.943|斯旺西|Swansea|GB
53.004|-2.185|特倫特河畔斯托克|Stoke-on-Trent|GB
51.538|0.714|Southend-on-Sea|Southend-on-Sea|GB
50.904|-1.404|南安普敦|Southampton|GB
53.383|-1.466|谢菲尔德|Sheffield|GB
51.456|-0.971|Reading|Reading|GB
53.763|-2.705|普雷斯顿|Preston|GB
50.799|-1.091|朴次茅斯|Portsmouth|GB
50.372|-4.143|普利茅斯|Plymouth|GB
53.541|-2.118|奧爾德姆|Oldham|GB
52.954|-1.150|諾定咸|Nottingham|GB
52.250|-0.883|北安普顿|Northampton|GB
54.973|-1.614|泰恩河畔纽卡斯尔|Newcastle upon Tyne|GB
52.042|-0.756|米尔顿凯恩斯|Milton Keynes|GB
53.481|-2.237|曼彻斯特|Manchester|GB
51.880|-0.417|卢顿|Luton|GB
51.509|-0.126|伦敦|London|GB
53.411|-2.978|利物浦|Liverpool|GB
52.639|-1.132|莱斯特|Leicester|GB
53.796|-1.548|列斯|Leeds|GB
53.745|-0.335|赫爾河畔京士頓|Kingston upon Hull|GB
51.536|-0.103|伊斯靈頓|Islington|GB
55.865|-4.258|格拉斯哥|Glasgow|GB
55.952|-3.196|愛丁堡|Edinburgh|GB
52.923|-1.477|德比|Derby|GB
52.407|-1.512|考文垂|Coventry|GB
51.480|-3.180|加的夫|Cardiff|GB
51.455|-2.597|布里斯托尔|Bristol|GB
50.828|-0.139|布赖顿|Brighton|GB
51.553|-0.302|Brent|Brent|GB
53.794|-1.752|巴拉福特|Bradford|GB
52.481|-1.900|伯明翰|Birmingham|GB
53.393|-3.015|Birkenhead|Birkenhead|GB
51.442|0.149|Bexley|Bexley|GB
54.597|-5.925|貝爾法斯特|Belfast|GB
51.533|0.083|Barking|Barking|GB
51.567|-0.134|Archway|Archway|GB
41.691|44.834|第比利斯|Tbilisi|GE
41.641|41.631|巴统|Batumi|GE
9.401|-0.839|Tamale|Tamale|GH
4.898|-1.760|Takoradi|Takoradi|GH
6.688|-1.624|库马西|Kumasi|GH
5.105|-1.247|海岸角|Cape Coast|GH
5.698|-0.328|Atsiaman|Atsiaman|GH
5.556|-0.197|阿克拉|Accra|GH
4.934|-1.715|Sekondi|Sekondi|GH
13.438|-16.678|Serekunda|Serekunda|GM
7.756|-8.818|Nzerekore|Nzerekore|GN
10.385|-9.306|Kankan|Kankan|GN
9.538|-13.677|科納克里|Conakry|GN
9.535|-13.688|Camayenne|Camayenne|GN
37.984|23.728|雅典|Athens|GR
40.641|22.935|塞萨洛尼基|Thessaloniki|GR
14.525|-90.585|比亞努埃瓦|Villa Nueva|GT
14.631|-90.607|Mixco|Mixco|GT
15.470|-90.375|科萬|Coban|GT
14.641|-90.513|瓜地馬拉市|Guatemala City|GT
11.864|-15.598|比紹|Bissau|GW
6.804|-58.155|乔治敦|Georgetown|GY
22.371|114.113|荃灣|Tsuen Wan|HK
22.433|114.033|元朗|Yuen Long San Hui|HK
22.445|114.026|元朗|Yuen Long|HK
22.350|114.183|黃大仙|Wong Tai Sin|HK
22.392|113.972|屯門|Tuen Mun|HK
22.328|114.250|Tseung Kwan O|Tseung Kwan O|HK
22.457|114.002|天水囲|Tin Shui Wai|HK
22.450|114.169|大埔|Tai Po|HK
22.383|114.183|沙田|Sha Tin|HK
22.330|114.159|深水埗區|Sham Shui Po|HK
22.406|114.241|馬鞍山|Ma On Shan|HK
22.368|114.139|葵涌|Kwai Chung|HK
22.330|114.192|九龍城|Kowloon City|HK
22.317|114.183|九龍|Kowloon|HK
22.278|114.175|香港|Hong Kong|HK
22.495|114.139|Fanling|Fanling|HK
22.288|114.144|Victoria|Victoria|HK
22.424|114.111|新界|New Territories|HK
22.263|114.184|香港岛|Hong Kong Island|HK
14.082|-87.207|德古斯加巴|Tegucigalpa|HN
15.506|-88.026|圣佩德罗苏拉|San Pedro Sula|HN
15.760|-86.782|拉塞瓦|La Ceiba|HN
14.033|-86.583|Danli|Danli|HN
15.767|-86.833|拉塞瓦|La Ceiba|HN
45.814|15.978|萨格勒布|Zagreb|HR
19.111|-72.701|Saint-Marc|Saint-Marc|HT
19.940|-72.830|和平港|Port-de-Paix|HT
18.543|-72.339|太子港|Port-au-Prince|HT
18.512|-72.285|Petionville|Petionville|HT
18.545|-72.300|Delmas|Delmas|HT
18.577|-72.226|Croix-des-Bouquets|Croix-des-Bouquets|HT
18.580|-72.338|Cite Soleil|Cite Soleil|HT
18.533|-72.400|Carrefour|Carrefour|HT
47.532|21.624|德布勒森|Debrecen|HU
47.500|19.083|佩斯|Pest|HU
47.498|19.040|布达佩斯|Budapest|HU
47.500|19.033|布达|Buda|HU
3.625|98.864|Percut|Percut|ID
2.959|99.069|Pematangsiantar|Pematangsiantar|ID
1.380|99.271|Padangsidempuan|Padangsidempuan|ID
3.583|98.667|棉蘭|Medan|ID
5.180|97.151|Lhokseumawe|Lhokseumawe|ID
3.600|98.485|民禮|Binjai|ID
5.542|95.333|班達亞齊|Banda Aceh|ID
-7.801|110.365|ジョグジャカルタ市|Yogyakarta|ID
-5.149|119.432|Makassar|Makassar|ID
1.040|120.818|Toli-Toli|Toli-Toli|ID
0.791|127.384|テルナテ島|Ternate|ID
-6.869|109.140|直葛|Tegal|ID
-7.327|108.221|Tasikmalaya|Tasikmalaya|ID
3.313|117.592|塔拉卡恩|Tarakan|ID
0.917|104.458|丹戎檳榔|Tanjung Pinang|ID
-5.429|105.261|班達楠榜|Bandar Lampung|ID
-6.178|106.630|坦格朗|Tangerang|ID
-7.556|110.832|梭罗市|Surakarta|ID
-7.249|112.751|泗水|Surabaya|ID
-6.859|107.916|Sumedang|Sumedang|ID
-6.918|106.927|蘇加武眉|Sukabumi|ID
-0.880|131.261|Sorong|Sorong|ID
-7.706|114.010|Situbondo|Situbondo|ID
0.909|108.985|Singkawang|Singkawang|ID
-6.115|106.154|Serang|Serang|ID
-6.993|110.421|三孖冷|Semarang|ID
-0.492|117.146|沙馬林達|Samarinda|ID
-6.159|107.298|Rengasdengklok|Rengasdengklok|ID
-7.421|109.234|Purwokerto|Purwokerto|ID
-7.754|113.216|Probolinggo|Probolinggo|ID
-0.032|109.325|坤甸|Pontianak|ID
0.517|101.442|北干巴魯|Pekanbaru|ID
-6.889|109.675|Pekalongan|Pekalongan|ID
-7.645|112.907|Pasuruan|Pasuruan|ID
-6.170|106.530|Pasarkemis|Pasarkemis|ID
-2.129|106.114|Pangkalpinang|Pangkalpinang|ID
-0.908|119.871|Palu|Palu|ID
-2.917|104.746|巨港|Palembang|ID
-2.208|113.917|帕朗卡拉亚|Palangkaraya|ID
-0.949|100.354|巴東|Padang|ID
-8.583|116.117|馬塔蘭|Mataram|ID
1.482|124.849|万鸦老|Manado|ID
-7.980|112.630|瑪琅|Malang|ID
-7.630|111.524|Madiun|Madiun|ID
-3.295|102.861|Lubuklinggau|Lubuklinggau|ID
-0.583|117.095|Loa Janan|Loa Janan|ID
-8.533|115.400|Klungkung|Klungkung|ID
-3.978|122.515|肯達里|Kendari|ID
-7.817|112.017|諫義里|Kediri|ID
-6.305|107.320|Karawang|Karawang|ID
-6.592|110.671|Jepara|Jepara|ID
-8.172|113.700|Jember|Jember|ID
-1.600|103.617|Jambi City|Jambi City|ID
-6.215|106.845|勿礁維|Jakarta|ID
0.537|123.062|Gorontalo|Gorontalo|ID
1.667|101.443|Dumai|Dumai|ID
-6.400|106.819|德博|Depok|ID
-8.650|115.217|丹帕沙|Denpasar|ID
-6.486|106.882|Citeureup|Citeureup|ID
-6.706|108.557|井裡汶|Cirebon|ID
-6.237|106.696|Ciputat|Ciputat|ID
-6.872|107.543|Cimahi|Cimahi|ID
-6.395|106.959|Cileungsi|Cileungsi|ID
-6.014|106.054|Cilegon|Cilegon|ID
-7.726|109.009|Cilacap|Cilacap|ID
-6.482|106.854|Cibinong|Cibinong|ID
-6.555|106.701|Ciampea|Ciampea|ID
-6.594|106.789|茂物|Bogor|ID
1.441|125.128|比通|Bitung|ID
-3.800|102.266|明古魯市|Bengkulu|ID
-6.235|106.990|勿加泗|Bekasi|ID
-7.870|112.528|Batu|Batu|ID
-3.320|114.591|Banjarmasin|Banjarmasin|ID
-3.441|114.837|Banjarbaru|Banjarbaru|ID
-7.196|107.431|Banjar|Banjar|ID
-6.922|107.607|万隆|Bandung|ID
-1.268|116.829|巴厘巴板|Balikpapan|ID
-3.696|128.183|安汶|Ambon|ID
-10.171|123.607|古邦|Kupang|ID
-2.534|140.718|查雅普拉|Jayapura|ID
1.149|104.025|バタム島|Batam|ID
-6.289|106.718|South Tangerang|South Tangerang|ID
53.333|-6.249|都柏林|Dublin|IE
51.898|-8.471|科克|Cork|IE
53.290|-6.342|南都柏林郡|South Dublin|IE
31.769|35.216|耶路撒冷|Jerusalem|IL
32.081|34.781|特拉維夫|Tel Aviv|IL
31.971|34.789|Rishon LeTsiyyon|Rishon LeTsiyyon|IL
32.089|34.887|佩塔提克瓦|Petah Tiqva|IL
32.333|34.859|內坦亞|Netanya|IL
32.813|34.999|海法|Haifa|IL
32.081|34.834|貝內貝拉克|Bnei Brak|IL
31.792|34.650|阿什杜德|Ashdod|IL
31.782|35.220|West Jerusalem|West Jerusalem|IL
30.128|77.284|Yamuna Nagar|Yamuna Nagar|IN
18.000|79.583|瓦朗加尔|Warangal|IN
18.117|83.411|维济亚讷格勒姆|Vizianagaram|IN
17.680|83.202|维沙卡帕特南|Visakhapatnam|IN
19.456|72.811|Virar|Virar|IN
16.507|80.647|维杰亚瓦达|Vijayawada|IN
12.918|79.133|韦洛尔|Vellore|IN
25.317|83.010|瓦臘納西|Varanasi|IN
22.299|73.208|巴罗达|Vadodara|IN
22.476|88.099|Uluberiya|Uluberiya|IN
19.217|73.150|乌尔哈斯讷格尔|Ulhasnagar|IN
23.182|75.776|乌贾因|Ujjain|IN
24.586|73.713|烏代浦|Udaipur|IN
11.413|76.695|Ooty|Ooty|IN
13.341|77.102|Tumkur|Tumkur|IN
8.486|76.949|特里凡得琅|Thiruvananthapuram|IN
10.517|76.217|Thrissur|Thrissur|IN
13.158|80.302|Tiruvottiyur|Tiruvottiyur|IN
11.115|77.355|蒂魯普|Tiruppur|IN
13.636|79.420|蒂鲁帕蒂|Tirupati|IN
8.727|77.684|蒂魯內爾維利|Tirunelveli|IN
10.816|78.697|蒂魯吉拉帕利|Tiruchirappalli|IN
10.785|79.139|坦賈武爾|Thanjavur|IN
19.197|72.964|塔那|Thane|IN
21.196|72.830|苏拉特|Surat|IN
34.086|74.806|斯利那加|Srinagar|IN
28.995|77.019|Sonipat|Sonipat|IN
22.438|88.432|Rajpur Sonarpur|Rajpur Sonarpur|IN
9.450|77.798|西瓦卡西|Sivakasi|IN
27.612|75.140|Sikar|Sikar|IN
22.833|88.367|Shyamnagar|Shyamnagar|IN
22.753|88.342|Shrirampur|Shrirampur|IN
17.672|75.910|Sholapur|Sholapur|IN
13.932|75.568|希莫加|Shivamogga|IN
26.710|88.429|西里古里|Siliguri|IN
27.882|79.909|Shahjanpur|Shahjanpur|IN
17.504|78.543|塞康德拉巴德|Secunderabad|IN
24.577|80.827|Satna|Satna|IN
16.854|74.564|Sangli|Sangli|IN
11.654|78.155|塞勒姆|Salem|IN
29.968|77.545|Saharanpur|Saharanpur|IN
23.839|78.739|Saugor|Saugor|IN
28.894|76.589|罗赫塔克|Rohtak|IN
24.533|81.292|雷瓦|Rewa|IN
22.225|84.864|魯吉拉|Rourkela|IN
23.330|75.040|Ratlam|Ratlam|IN
17.733|83.316|Rasapudipalem|Rasapudipalem|IN
12.925|79.333|Ranipet|Ranipet|IN
23.343|85.309|蘭契|Ranchi|IN
28.810|79.027|Rampur|Rampur|IN
18.801|79.452|Ramgundam|Ramgundam|IN
22.292|70.793|Rajkot|Rajkot|IN
17.005|81.778|Rajamahendravaram|Rajamahendravaram|IN
21.233|81.633|賴布爾|Raipur|IN
16.205|77.356|Raichur|Raichur|IN
8.881|76.585|奎隆|Kollam|IN
25.779|87.474|普尔尼亚|Purnia|IN
19.798|85.825|Puri|Puri|IN
18.520|73.855|浦納|Pune|IN
22.235|76.393|Punasa|Punasa|IN
11.934|79.830|本地治里|Puducherry|IN
18.623|73.807|Pimpri|Pimpri|IN
25.594|85.136|巴特那|Patna|IN
30.336|76.392|Patiala|Patiala|IN
19.269|76.771|帕尔巴尼|Parbhani|IN
29.387|76.968|Panipat|Panipat|IN
22.691|88.374|Panihati|Panihati|IN
12.968|80.150|Pallavaram|Pallavaram|IN
25.773|73.323|Pali|Pali|IN
15.504|80.045|奥恩戈莱|Ongole|IN
19.231|82.548|Nowrangapur|Nowrangapur|IN
18.672|78.099|Nizamabad|Nizamabad|IN
28.621|77.215|新德里|New Delhi|IN
14.450|79.987|內洛爾|Nellore|IN
19.997|73.791|纳西克|Nashik|IN
28.853|77.093|Narela|Narela|IN
28.680|77.068|Nangloi Jat|Nangloi Jat|IN
15.478|78.484|Nandyal|Nandyal|IN
19.160|77.315|楠代德|Nanded|IN
28.609|76.980|納嘉夫嘎爾|Najafgarh|IN
22.894|88.415|Naihati|Naihati|IN
21.146|79.085|那格浦尔|Nagpur|IN
8.179|77.432|Nagercoil|Nagercoil|IN
22.694|72.862|Nadiad|Nadiad|IN
12.298|76.639|迈索尔|Mysuru|IN
26.123|85.391|穆扎夫法尔普尔|Muzaffarpur|IN
29.471|77.703|穆扎法尔纳加尔|Muzaffarnagar|IN
23.838|80.394|Murwara|Murwara|IN
25.375|86.475|Munger|Munger|IN
26.499|77.995|莫雷納|Morena|IN
22.817|70.838|Morvi|Morvi|IN
28.839|78.777|Moradabad|Moradabad|IN
25.145|82.565|Mirzapur|Mirzapur|IN
28.980|77.706|密拉特|Meerut|IN
25.942|83.561|毛纳特班詹|Mau|IN
27.503|77.672|马图拉|Mathura|IN
12.917|74.856|门格洛尔|Mangaluru|IN
20.550|74.535|Malegaon|Malegaon|IN
9.919|78.120|马杜赖|Madurai|IN
13.088|80.278|清奈|Chennai|IN
30.912|75.854|卢迪亚纳|Ludhiana|IN
26.839|80.923|勒克瑙|Lucknow|IN
28.751|77.290|Loni|Loni|IN
18.397|76.568|拉杜爾|Latur|IN
15.829|78.036|卡努尔|Kurnool|IN
23.732|86.844|Kulti|Kulti|IN
17.485|78.414|库卡特帕尔莱|Kukatpally|IN
11.248|75.780|科泽科德|Kozhikode|IN
25.183|75.839|科塔|Kota|IN
22.346|82.696|Korba|Korba|IN
16.696|74.232|Kolhapur|Kolhapur|IN
22.340|87.325|克勒格布爾|Kharagpur|IN
21.824|76.351|坎德瓦|Khandwa|IN
25.539|87.570|Katihar|Katihar|IN
10.958|78.081|卡魯爾|Karur|IN
28.651|77.191|Karol Bagh|Karol Bagh|IN
29.692|76.984|Karnal|Karnal|IN
18.439|79.129|Karimnagar|Karimnagar|IN
26.465|80.350|Kanpur|Kanpur|IN
12.835|79.700|建志補羅|Kanchipuram|IN
22.671|88.375|Kamarhati|Kamarhati|IN
19.244|73.136|Kalyan|Kalyan|IN
16.960|82.238|Kakinada|Kakinada|IN
21.520|70.460|Junagadh|Junagadh|IN
31.326|75.579|賈朗達爾|Jalandhar|IN
26.268|73.006|焦特布尔|Jodhpur|IN
25.459|78.580|Jhansi|Jhansi|IN
22.803|86.185|哲雪舖|Jamshedpur|IN
22.473|70.067|賈姆訥格爾|Jamnagar|IN
32.735|74.862|贾姆穆|Jammu|IN
19.841|75.886|Jalna|Jalna|IN
21.003|75.566|加爾岡|Jalgaon|IN
26.920|75.788|齋浦爾|Jaipur|IN
23.167|79.950|贾巴尔普尔|Jabalpur|IN
22.718|75.833|印多尔|Indore|IN
24.808|93.944|Imphal|Imphal|IN
16.691|74.461|伊切尔格伦吉|Ichalkaranji|IN
17.384|78.456|海得拉巴|Hyderabad|IN
15.348|75.134|Hubballi|Hubballi|IN
12.736|77.833|Hosur|Hosur|IN
15.270|76.387|霍斯佩特|Hosapete|IN
29.154|75.723|希萨尔|Hisar|IN
28.730|77.781|Hapur|Hapur|IN
22.577|88.319|Howrah|Howrah|IN
25.333|82.466|Gyanpur|Gyanpur|IN
26.230|78.173|瓜廖尔|Gwalior|IN
28.460|77.026|古尔冈|Gurugram|IN
16.300|80.457|貢土爾|Guntur|IN
17.336|76.838|古尔伯加|Kalaburagi|IN
26.766|83.369|戈勒克布尔|Gorakhpur|IN
28.665|77.439|加濟阿巴德|Ghaziabad|IN
24.797|85.004|Gaya|Gaya|IN
26.208|81.693|高利甘尼|Gauriganj|IN
26.184|91.746|古瓦哈提|Guwahati|IN
29.920|73.875|Sri Ganganagar|Sri Ganganagar|IN
23.217|72.683|Gandhinagar|Gandhinagar|IN
23.083|70.133|Gandhidham|Gandhidham|IN
27.151|78.398|Firozabad|Firozabad|IN
27.391|79.579|Farrukhabad|Farrukhabad|IN
28.411|77.313|Faridabad|Faridabad|IN
26.776|79.021|Etawah|Etawah|IN
11.343|77.727|埃罗德|Erode|IN
16.713|81.104|埃卢鲁|Eluru|IN
23.516|87.308|杜爾加布爾|Durgapur|IN
21.191|81.276|杜尔格|Durg|IN
19.217|73.083|東比夫里|Dombivali|IN
10.369|77.980|ティンドゥッカル県|Dindigul|IN
20.901|74.777|圖萊|Dhule|IN
19.050|72.867|Dharavi|Dharavi|IN
23.798|86.430|Dhanbad|Dhanbad|IN
22.966|76.055|德瓦斯|Dewas|IN
24.490|86.699|德奥加尔|Deoghar|IN
28.652|77.231|德里|Delhi|IN
30.324|78.034|德拉敦|Dehradun|IN
14.467|75.927|Davangere|Davangere|IN
26.152|85.897|达尔邦格阿|Darbhanga|IN
20.465|85.879|克塔克|Cuttack|IN
14.480|78.823|Kadapa|Kadapa|IN
11.006|76.966|哥印拜陀|Coimbatore|IN
9.940|76.260|柯枝|Kochi|IN
25.780|84.747|恰普拉|Chapra|IN
19.951|79.295|錢德拉布爾|Chanda|IN
30.736|76.788|昌迪加尔|Chandigarh|IN
22.563|88.363|加尔各答|Kolkata|IN
21.309|76.230|Burhanpur|Burhanpur|IN
19.312|84.793|布拉赫马普尔|Brahmapur|IN
19.235|72.860|包里瓦利|Borivli|IN
19.073|72.883|孟买|Mumbai|IN
23.669|86.152|Bokaro|Bokaro|IN
20.770|72.961|Bilimora|Bilimora|IN
22.080|82.155|Bilaspur|Bilaspur|IN
28.018|73.315|Bikaner|Bikaner|IN
16.824|75.715|比贾布尔|Vijayapura|IN
25.201|85.524|Bihar Sharif|Bihar Sharif|IN
17.908|77.515|比德爾|Bidar|IN
20.272|85.834|Bhubaneswar|Bhubaneswar|IN
23.255|77.403|博帕尔|Bhopal|IN
19.300|73.059|皮文迪|Bhiwandi|IN
25.347|74.641|Bhilwara|Bhilwara|IN
21.209|81.428|比萊|Bhilai|IN
19.302|72.851|Bhayandar|Bhayandar|IN
21.763|72.153|巴夫那加尔|Bhavnagar|IN
22.866|88.401|Bhatpara|Bhatpara|IN
30.207|74.939|巴廷達|Bathinda|IN
27.217|77.490|婆罗多布尔|Bharatpur|IN
25.244|86.972|Bhagalpur|Bhagalpur|IN
15.142|76.924|贝拉里|Ballari|IN
15.852|74.504|贝尔高姆|Belagavi|IN
25.419|86.134|貝古薩萊|Begusarai|IN
28.367|79.432|巴雷利|Bareilly|IN
23.256|87.857|Barddhaman|Barddhaman|IN
22.722|88.482|Barasat|Barasat|IN
22.641|88.377|巴拉纳加尔|Baranagar|IN
12.972|77.594|班加罗尔|Bengaluru|IN
22.649|88.341|Bali|Bali|IN
13.115|80.110|Avadi|Avadi|IN
19.878|75.342|Aurangabad|Aurangabad|IN
23.683|86.983|Asansol|Asansol|IN
25.556|84.663|阿拉|Arrah|IN
14.678|77.608|阿纳恩塔普尔|Anantapur|IN
22.553|72.955|阿嫩德|Anand|IN
31.622|74.875|阿姆利则|Amritsar|IN
20.933|77.750|Amravati|Amravati|IN
13.098|80.162|Ambattur|Ambattur|IN
19.200|73.167|Ambarnath|Ambarnath|IN
27.562|76.625|阿尔瓦尔|Alwar|IN
9.490|76.326|Alappuzha|Alappuzha|IN
25.445|81.843|安拉阿巴德|Prayagraj|IN
27.881|78.075|Aligarh|Aligarh|IN
20.710|76.998|阿科拉|Akola|IN
26.452|74.639|阿杰梅尔|Ajmer|IN
23.729|92.718|艾藻尔|Aizawl|IN
19.095|74.738|Ahilyanagar|Ahilyanagar|IN
23.026|72.587|亞美達巴德|Ahmedabad|IN
27.183|78.017|阿格拉|Agra|IN
23.836|91.279|阿加尔塔拉|Agartala|IN
22.509|88.253|Maheshtala|Maheshtala|IN
19.037|73.016|新孟買|Navi Mumbai|IN
30.695|76.850|Panchkula|Panchkula|IN
18.530|73.853|Shivaji Nagar|Shivaji Nagar|IN
28.496|77.536|大諾伊達|Greater Noida|IN
28.580|77.330|诺伊达|Noida|IN
24.200|82.675|辛格劳利|Singrauli|IN
17.348|78.558|Lal Bahadur Nagar|Lal Bahadur Nagar|IN
17.700|83.217|加久瓦卡|Gajuwaka|IN
17.501|78.458|库特布尔拉普尔|Quthbullapur|IN
18.619|73.804|賓布里金傑沃德|Pimpri-Chinchwad|IN
18.755|79.474|拉马古恩达姆|Ramagundam|IN
28.831|77.573|Modinagar|Modinagar|IN
8.767|78.134|杜蒂戈林|Thoothukudi|IN
28.697|77.065|Kirari Sulemannagar|Kirari Sulemannagar|IN
28.727|77.270|Karawalnagar|Karawalnagar|IN
17.428|78.494|Raniganj|Raniganj|IN
26.430|80.409|Jajmau|Jajmau|IN
11.941|79.803|Gundupalaiyam|Gundupalaiyam|IN
26.741|83.887|Kushinagar|Kushinagar|IN
28.743|77.068|Rohini|Rohini|IN
18.191|79.943|Mulugu|Mulugu|IN
11.734|78.959|Kallakurichi|Kallakurichi|IN
9.967|76.267|Kanayannur|Kanayannur|IN
22.200|84.862|Raurkela Industrial Township|Raurkela Industrial Township|IN
22.828|86.216|Mango|Mango|IN
37.149|42.686|扎胡|Zaxo|IQ
35.468|44.392|基爾庫克|Kirkuk|IQ
32.616|44.025|卡爾巴拉|Karbala|IQ
34.628|45.319|Kelar|Kelar|IQ
36.191|44.009|アルビール県|Erbil|IQ
36.866|42.988|達霍克|Dihok|IQ
33.341|44.401|巴格达|Baghdad|IQ
35.565|45.433|Sulaymaniyah|Sulaymaniyah|IQ
33.421|43.308|拉馬迪|Ramadi|IQ
31.058|46.257|Nasiriyah|Nasiriyah|IQ
32.026|44.346|納杰夫|Najaf|IQ
36.333|43.106|Al Mawsil al Jadidah|Al Mawsil al Jadidah|IQ
36.335|43.119|摩苏尔|Mosul|IQ
30.963|47.270|Al Madinah|Al Madinah|IQ
32.513|45.818|Al-Kut|Al-Kut|IQ
32.464|44.420|希拉|Al Hillah|IQ
30.509|47.780|巴士拉|Basrah|IQ
31.836|47.145|Al 'Amarah|Al 'Amarah|IQ
31.993|44.926|Al Diwaniyah|Al Diwaniyah|IQ
33.306|44.185|Abu Ghurayb|Abu Ghurayb|IQ
33.389|44.458|Sadr City|Sadr City|IQ
30.443|47.878|Abu al-Kahsib|Abu al-Kahsib|IQ
35.429|51.578|Qarchak|Qarchak|IR
35.518|51.182|Golestan|Golestan|IR
36.676|48.496|Zanjan|Zanjan|IR
31.897|54.367|亚兹德|Yazd|IR
35.324|51.646|Varamin|Varamin|IR
35.694|51.422|德黑兰|Tehran|IR
38.080|46.292|大不里士|Tabriz|IR
29.610|52.531|設拉子|Shiraz|IR
35.021|50.357|Saveh|Saveh|IR
36.563|53.060|薩里市|Sari|IR
35.315|46.999|萨南达季|Sanandaj|IR
36.213|57.682|薩卜澤瓦爾|Sabzevar|IR
37.276|49.589|拉什特|Rasht|IR
34.640|50.876|库姆|Qom|IR
36.269|50.004|加兹温|Qazvin|IR
35.721|51.109|Qods|Qods|IR
36.467|52.868|Qa'em Shahr|Qa'em Shahr|IR
37.553|45.076|Orumiyeh|Orumiyeh|IR
36.213|58.796|Neyshabur|Neyshabur|IR
35.954|50.606|Nazarabad|Nazarabad|IR
36.298|59.606|馬什哈德|Mashhad|IR
37.392|46.239|Maragheh|Maragheh|IR
35.829|59.633|Maragheh|Maragheh|IR
30.441|48.184|霍拉姆沙赫尔|Khorramshahr|IR
33.488|48.356|Khorramabad|Khorramabad|IR
34.314|47.065|克尔曼沙赫|Kermanshah|IR
30.283|57.079|克尔曼|Kerman|IR
33.982|51.428|Kashan|Kashan|IR
35.833|50.992|卡拉季|Karaj|IR
34.799|48.515|Hamadan|Hamadan|IR
36.843|54.444|Gorgan|Gorgan|IR
32.381|48.406|迪茲富勒|Dezful|IR
33.897|48.752|Borujerd|Borujerd|IR
27.186|56.281|阿巴斯港|Bandar Abbas|IR
36.551|52.679|Babol|Babol|IR
38.250|48.293|Ardabil|Ardabil|IR
34.095|49.698|Arak|Arak|IR
36.470|52.351|Amol|Amol|IR
35.659|51.058|Shahriar|Shahriar|IR
31.319|48.684|阿瓦士|Ahvaz|IR
30.339|48.304|阿巴丹|Abadan|IR
32.635|51.365|Najafabad|Najafabad|IR
32.686|51.536|Khomeyni Shahr|Khomeyni Shahr|IR
32.652|51.675|伊斯法罕|Isfahan|IR
35.552|51.235|Eslamshahr|Eslamshahr|IR
29.496|60.863|扎黑丹|Zahedan|IR
35.565|51.163|Nasim Shahr|Nasim Shahr|IR
34.002|51.439|Kashan|Kashan|IR
35.479|51.683|Pakdasht|Pakdasht|IR
35.565|51.158|Nasimshahr|Nasimshahr|IR
38.117|13.364|巴勒莫市|Palermo|IT
38.194|15.553|墨西拿|Messina|IT
37.492|15.070|Catania|Catania|IT
45.439|10.994|维罗纳|Verona|IT
45.650|13.777|的里雅斯特|Trieste|IT
45.070|7.687|都灵|Turin|IT
41.892|12.511|罗马市|Rome|IT
45.408|11.886|帕多瓦|Padua|IT
40.852|14.268|那不勒斯|Naples|IT
45.464|9.190|米蘭|Milan|IT
44.405|8.944|热那亚|Genoa|IT
43.779|11.246|佛罗伦萨|Florence|IT
45.536|10.215|布雷西亚|Brescia|IT
44.494|11.339|博洛尼亚|Bologna|IT
41.121|16.870|巴里|Bari|IT
18.007|-76.783|New Kingston|New Kingston|JM
17.997|-76.794|京斯敦|Kingston|JM
31.992|35.840|Hayy Khilda|Hayy Khilda|JO
32.556|35.850|伊爾比德|Irbid|JO
32.073|36.088|扎尔卡|Zarqa|JO
31.955|35.945|安曼|Amman|JO
32.018|36.046|Russeifa|Russeifa|JO
35.443|139.369|厚木|Atsugi|JP
34.655|135.007|明石|Akashi|JP
35.284|139.667|横須賀|Yokosuka|JP
35.433|139.650|横浜|Yokohama|JP
34.967|136.617|四日|Yokkaichi|JP
34.617|135.600|八尾|Yao|JP
36.567|139.883|宇都宮|Utsunomiya|JP
34.733|136.517|津|Tsu|JP
35.083|137.150|丰田市|Toyota|JP
34.782|135.469|豊中|Toyonaka|JP
34.767|137.383|豊橋|Toyohashi|JP
36.700|137.217|富山|Toyama|JP
35.690|139.692|东京|Tokyo|JP
34.067|134.567|徳島|Tokushima|JP
35.799|139.469|所沢|Tokorozawa|JP
35.725|139.538|保谷市|Nishi-Tokyo-shi|JP
34.848|135.617|高槻|Takatsuki|JP
36.333|139.017|高崎|Takasaki|JP
34.799|135.357|宝塚|Takarazuka|JP
34.333|134.050|高松|Takamatsu|JP
35.733|139.821|墨田|Sumida|JP
34.761|135.516|吹田|Suita|JP
35.836|139.800|草加|Soka|JP
34.983|138.383|静岡|Shizuoka|JP
33.636|133.006|品川区|Shinagawa|JP
33.955|130.937|下关市|Shimonoseki|JP
34.215|135.150|湊|Minato|JP
33.168|129.725|佐世保|Sasebo|JP
34.582|135.467|堺|Sakai|JP
33.233|130.300|佐賀|Saga|JP
35.000|135.867|大津|Otsu|JP
36.300|139.367|太田|Ota|JP
34.694|135.501|大阪|Osaka|JP
34.950|137.167|岡崎|Okazaki|JP
34.650|133.933|岡山|Okayama|JP
33.233|131.600|大分|Oita|JP
34.716|135.332|西宮|Nishinomiya|JP
37.923|139.041|新潟|Niigata|JP
34.685|135.805|奈良|Nara-shi|JP
26.213|127.679|那覇|Naha|JP
35.181|136.906|名古屋|Nagoya|JP
32.750|129.883|長崎|Nagasaki|JP
35.856|139.903|流山|Nagareyama|JP
37.450|138.850|長岡|Nagaoka|JP
36.650|138.183|長野|Nagano|JP
31.917|131.417|宮崎|Miyazaki|JP
35.495|139.443|南林間|Minamirinkan|JP
36.233|137.967|松本|Matsumoto|JP
35.483|133.050|松江|Matsue|JP
35.780|139.901|松戶市|Matsudo|JP
36.400|139.083|前橋|Maebashi|JP
35.540|139.451|町田|Machida|JP
35.021|135.754|京都|Kyoto|JP
33.317|130.517|久留米|Kurume|JP
34.232|132.567|吳市|Kure|JP
34.583|133.767|倉敷|Kurashiki|JP
32.806|130.692|熊本|Kumamoto|JP
35.890|139.789|越谷|Koshigaya|JP
33.550|133.533|高知|Kochi|JP
34.691|135.183|神戶|Kobe|JP
33.852|130.850|北九州|Kitakyushu|JP
34.467|135.367|岸和田|Kishiwada|JP
35.521|139.717|川崎|Kawasaki|JP
35.805|139.711|川口|Kawaguchi|JP
35.909|139.485|川越|Kawagoe|JP
35.983|139.750|春日部|Kasukabe|JP
35.248|136.972|春日井|Kasugai|JP
35.862|139.977|柏|Kashiwa|JP
36.600|136.617|金沢|Kanazawa|JP
34.769|134.829|加古川市|Kakogawacho-honmachi|JP
31.567|130.550|鹿儿岛市|Kagoshima|JP
35.749|139.715|板橋|Itabashi|JP
36.317|139.200|伊勢崎|Isesaki|JP
35.300|136.800|一宮|Ichinomiya|JP
34.816|135.568|茨城市|Ibaraki|JP
34.400|132.450|広島|Hiroshima|JP
35.328|139.337|平塚|Hiratsuka|JP
34.814|135.649|枚方|Hirakata|JP
34.817|134.700|姫路|Himeji|JP
34.667|135.583|東大阪|Higashiosaka|JP
34.700|137.733|浜松|Hamamatsu|JP
35.656|139.324|八王子|Hachioji|JP
35.423|136.760|岐阜|Gifu|JP
35.701|139.986|本町|Honcho|JP
34.483|133.367|福山|Fukuyama|JP
33.600|130.417|福岡|Fukuoka|JP
36.064|136.223|福井|Fukui-shi|JP
35.349|139.477|藤沢|Fujisawa|JP
35.167|138.683|富士|Fuji|JP
35.659|139.548|調布ヶ丘|Chofu|JP
35.336|139.404|茅ケ崎|Chigasaki|JP
34.717|135.417|尼崎|Amagasaki|JP
35.600|139.317|相原|Aihara|JP
35.971|139.614|上尾|Ageo|JP
34.233|135.167|和歌山|Wakayama|JP
33.839|132.766|松山|Matsuyama|JP
38.233|140.367|山形|Yamagata|JP
36.083|140.117|つくば市|Tsukuba|JP
38.267|140.867|仙台|Sendai|JP
39.700|141.150|盛岡|Morioka|JP
36.350|140.450|水戸|Mito|JP
37.400|140.383|郡山|Koriyama|JP
37.050|140.883|いわき市|Iwaki|JP
35.517|140.083|原|Ichihara|JP
37.750|140.467|福島|Fukushima|JP
35.600|140.117|千葉|Chiba|JP
39.717|140.117|秋田|Akita|JP
43.067|141.350|札幌|Sapporo|JP
41.776|140.737|函館|Hakodate|JP
40.500|141.500|八戸|Hachinohe|JP
43.771|142.365|旭川|Asahikawa|JP
40.817|140.733|青森|Aomori|JP
34.766|135.628|寝屋川|Neyagawa|JP
35.908|139.657|Saitama|Saitama|JP
35.733|139.850|葛飾|Katsushika|JP
35.753|139.733|北|Kita|JP
35.561|139.716|大田区|Ota|JP
35.761|139.745|豊島|Toshima|JP
35.704|139.669|中野|Nakano|JP
35.738|139.780|荒川|Arakawa|JP
35.763|139.808|足立|Adachi|JP
35.692|139.873|江戸川区|Edogawe|JP
32.779|130.745|江東区|Koto|JP
35.473|139.451|大和|Yamato|JP
35.567|139.242|相模原|Sagamihara|JP
35.675|139.482|府中|Fuchu|JP
35.642|139.647|世田谷|Setagaya|JP
35.691|139.709|新宿|Shinjuku|JP
35.707|139.779|台東|Taito|JP
35.632|139.702|目黒|Meguro|JP
35.533|139.422|文京|Bunkyo|JP
35.659|139.707|渋谷|Shibuya|JP
36.201|140.284|杉並|Suginami|JP
35.734|139.906|市川|Ichikawa|JP
35.658|139.751|港区|Minato City|JP
-1.033|37.069|Thika|Thika|KE
-1.147|36.961|魯依魯|Ruiru|KE
-0.307|36.072|纳库鲁|Nakuru|KE
-1.283|36.817|內羅比|Nairobi|KE
-4.055|39.664|蒙巴萨|Mombasa|KE
-0.102|34.762|基蘇木|Kisumu|KE
-1.246|36.663|Kikuyu|Kikuyu|KE
0.284|34.752|卡卡梅加|Kakamega|KE
0.520|35.270|埃爾多雷特|Eldoret|KE
40.528|72.799|奧什|Osh|KG
42.870|74.590|比什凯克|Bishkek|KG
11.562|104.916|金边|Phnom Penh|KH
10.991|104.785|Takeo|Takeo|KH
39.153|127.444|元山市|Wonsan|KP
39.753|126.258|Tokch'on|Tokch'on|KP
39.432|125.933|Sunch'on|Sunch'on|KP
38.507|125.756|沙里院|Sariwon-si|KP
39.034|125.754|平壌|Pyongyang|KP
38.737|125.408|南浦|Namp'o|KP
38.992|125.659|Man'gyongdae-ri|Man'gyongdae-ri|KP
37.971|126.554|开城特级市|Kaesong|KP
39.701|125.893|Kaech'on|Kaech'on|KP
39.842|127.632|Hungnam|Hungnam|KP
39.918|127.536|咸興市|Hamhung|KP
38.041|125.715|海州|Haeju|KP
40.101|124.398|新义州|Sinuiju|KP
40.969|126.585|江界|Kanggye|KP
41.796|129.776|清津市|Chongjin|KP
40.606|128.782|Changam-ch'on|Changam-ch'on|KP
35.342|129.034|梁山市|Yangsan|KR
37.351|127.945|原州市|Wonju|KR
35.539|129.312|蔚山|Ulsan|KR
37.742|127.047|Uijeongbu-si|Uijeongbu-si|KR
36.350|127.385|大田广域市|Daejeon|KR
35.871|128.601|大邱广域市|Daegu|KR
37.278|127.032|水原市|Suwon|KR
34.950|127.488|Suncheon|Suncheon|KR
37.566|126.978|ソウル特別市|Seoul|KR
36.995|127.089|Pyeongtaek|Pyeongtaek|KR
35.102|129.030|釜山|Busan|KR
37.499|126.783|Bucheon-si|Bucheon-si|KR
36.029|129.365|Pohang|Pohang|KR
37.152|127.071|烏山市|Osan|KR
37.761|126.773|Paju|Paju|KR
34.813|126.392|Mokpo|Mokpo|KR
35.127|126.831|Masan|Masan|KR
35.823|128.738|慶山市|Gyeongsan-si|KR
35.843|129.212|慶州|Gyeongju|KR
35.155|126.916|光州|Gwangju|KR
35.979|126.711|群山市|Gunsan|KR
37.367|126.947|Gunpo|Gunpo|KR
36.114|128.336|亀尾市|Gumi|KR
37.656|126.835|Goyang-si|Goyang-si|KR
37.624|126.714|Gimpo-si|Gimpo-si|KR
35.234|128.881|Kimhae|Kimhae|KR
37.753|128.872|江陵市|Gangneung|KR
35.944|126.954|益山市|Iksan|KR
37.456|126.705|仁川广域市|Incheon|KR
37.207|126.817|华城市|Hwaseong-si|KR
36.977|127.929|忠州市|Chungju|KR
37.883|127.729|春川|Chuncheon|KR
35.825|127.148|全州|Jeonju|KR
36.637|127.490|清州市|Cheongju-si|KR
36.806|127.152|天安市|Cheonan|KR
35.193|128.085|晋州|Chinju|KR
33.510|126.522|済州市|Jeju City|KR
35.228|128.681|昌原|Changwon|KR
37.392|126.927|Anyang-si|Anyang-si|KR
37.324|126.822|安山|Ansan-si|KR
34.761|127.662|麗水市|Yeosu|KR
37.439|127.138|Seongnam-si|Seongnam-si|KR
37.540|127.206|Hanam|Hanam|KR
37.477|126.866|光明市|Gwangmyeong|KR
34.814|128.706|Geoje|Geoje|KR
36.592|127.292|世宗|Sejong|KR
29.077|48.084|Al Ahmadi|Al Ahmadi|KW
51.246|51.426|烏拉爾|Oral|KZ
49.802|73.102|Karagandy|Karagandy|KZ
47.105|51.884|阿特勞|Atyrau|KZ
50.280|57.207|阿克托比|Aktobe|KZ
42.898|71.373|塔拉兹|Taraz|KZ
43.295|68.257|Turkistan|Turkistan|KZ
42.310|69.600|奇姆肯特|Shymkent|KZ
50.421|80.250|塞米伊|Semey|KZ
44.853|65.509|克孜勒奧爾達|Kyzylorda|KZ
53.214|63.625|庫斯塔奈|Kostanay|KZ
54.873|69.151|彼得罗巴甫尔|Petropavl|KZ
52.276|76.969|巴甫洛達爾|Pavlodar|KZ
49.971|82.606|OEskemen|OEskemen|KZ
51.180|71.446|阿斯塔纳|Astana|KZ
43.252|76.912|阿拉木圖|Almaty|KZ
17.967|102.600|ヴィエンチャン市|Vientiane|LA
34.434|35.844|的黎波里|Tripoli|LB
33.900|35.483|Ra's Bayrut|Ra's Bayrut|LB
33.893|35.502|貝魯特|Beirut|LB
6.840|79.871|代希瓦勒-芒特拉维尼|Dehiwala-Mount Lavinia|LK
6.935|79.849|可倫坡|Colombo|LK
6.301|-10.797|蒙罗维亚|Monrovia|LR
-29.317|27.483|馬些盧|Maseru|LS
54.689|25.280|维尔纽斯|Vilnius|LT
54.902|23.909|考那斯|Kaunas|LT
56.946|24.106|里加|Riga|LV
32.115|20.069|班加西|Benghazi|LY
32.467|14.569|兹利坦|Zliten|LY
32.887|13.187|的黎波里|Tripoli|LY
32.375|15.093|Misratah|Misratah|LY
32.757|12.728|Az Zawiyah|Az Zawiyah|LY
32.649|14.262|胡姆斯|Al Khums|LY
35.578|-5.368|得土安|Tetouan|MA
33.929|-6.907|Temara|Temara|MA
35.767|-5.800|坦幾亞|Tangier|MA
34.053|-6.798|Sale|Sale|MA
32.299|-9.237|薩非|Safi|MA
34.013|-6.833|剌八|Rabat|MA
34.681|-1.909|乌季达|Oujda|MA
33.686|-7.383|穆罕默迪耶|Mohammedia|MA
33.894|-5.547|梅克内斯|Meknes|MA
31.634|-8.000|马拉喀什|Marrakesh|MA
32.881|-6.906|Khouribga|Khouribga|MA
34.261|-6.580|蓋尼特拉|Kenitra|MA
34.033|-5.000|Fes|Fes|MA
33.257|-8.509|杰迪代|El Jadida|MA
33.588|-7.611|卡萨布兰卡|Casablanca|MA
32.337|-6.350|貝尼邁拉勒|Beni Mellal|MA
35.252|-3.937|Al Hoceima|Al Hoceima|MA
30.420|-9.598|阿加迪尔|Agadir|MA
33.997|-6.740|Sale Al Jadida|Sale Al Jadida|MA
47.009|28.859|基希讷乌|Chisinau|MD
42.441|19.263|波德戈里察|Podgorica|ME
-18.149|49.402|图阿马西纳|Toamasina|MG
-15.717|46.317|马哈赞加|Mahajanga|MG
-21.453|47.086|菲亞納蘭楚阿|Fianarantsoa|MG
-19.866|47.033|安齐拉贝|Antsirabe|MG
-18.914|47.536|塔那那利佛|Antananarivo|MG
41.996|21.431|斯科普里|Skopje|MK
11.318|-5.667|錫卡索|Sikasso|ML
13.440|-6.259|塞古|Segou|ML
12.387|-5.465|庫佳拉|Koutiala|ML
12.609|-7.975|巴馬科|Bamako|ML
16.805|96.156|仰光|Yangon|MM
17.335|96.481|勃固|Bago|MM
16.491|97.628|毛淡棉|Mawlamyine|MM
21.975|96.084|曼德勒|Mandalay|MM
23.190|94.064|Kalemyo|Kalemyo|MM
16.889|96.103|Insein|Insein|MM
16.779|94.732|勃生|Pathein|MM
21.907|96.049|Amarapura|Amarapura|MM
19.745|96.130|Nay Pyi Taw|Nay Pyi Taw|MM
16.850|96.067|Hlaingthaya|Hlaingthaya|MM
47.908|106.883|乌兰巴托|Ulan Bator|MN
22.201|113.546|澳門|Macau|MO
18.086|-15.979|努瓦克肖特|Nouakchott|MR
-11.466|34.021|姆祖祖|Mzuzu|MW
-13.967|33.787|利隆圭|Lilongwe|MW
-15.785|35.009|布兰太尔|Blantyre|MW
19.797|-99.099|Zumpango|Zumpango|MX
19.255|-99.104|Xochimilco|Xochimilco|MX
19.279|-98.943|Xico|Xico|MX
19.359|-99.203|Alvaro Obregon|Alvaro Obregon|MX
17.986|-92.939|比亚埃尔莫萨|Villahermosa|MX
19.494|-99.111|Gustavo Adolfo Madero|Gustavo Adolfo Madero|MX
19.181|-96.143|韦拉克鲁斯|Veracruz|MX
16.754|-93.116|图斯特拉古铁雷斯|Tuxtla|MX
19.288|-99.653|托卢卡|Toluca|MX
19.295|-99.162|Tlalpan|Tlalpan|MX
19.540|-99.195|特拉尔内潘特拉|Tlalnepantla|MX
19.287|-99.005|Tlahuac|Tlahuac|MX
19.644|-99.216|Cuautitlan Izcalli|Cuautitlan Izcalli|MX
18.464|-97.397|提瓦坎|Tehuacan|MX
14.911|-92.265|塔帕丘拉|Tapachula de Cordova y Ordonez|MX
22.285|-97.878|坦皮科|Tampico|MX
16.730|-92.638|San Cristobal de las Casas|San Cristobal de las Casas|MX
26.080|-98.285|雷諾薩|Reynosa|MX
19.048|-98.207|普埃布拉|Puebla|MX
20.117|-98.733|帕丘卡|Pachuca de Soto|MX
17.060|-96.725|瓦哈卡市|Oaxaca|MX
27.476|-99.516|新拉雷多|Nuevo Laredo|MX
19.626|-99.316|尼古拉斯羅梅羅|Villa Nicolas Romero|MX
19.479|-99.240|瑙卡尔潘|Naucalpan de Juarez|MX
20.967|-89.623|梅里达|Merida|MX
25.880|-97.504|Heroica Matamoros|Heroica Matamoros|MX
19.332|-99.211|Magdalena Contreras|Magdalena Contreras|MX
18.881|-99.178|Jiutepec|Jiutepec|MX
19.531|-96.916|Xalapa de Enriquez|Xalapa de Enriquez|MX
19.313|-98.884|Ixtapaluca|Ixtapaluca|MX
19.355|-99.062|伊斯塔帕拉帕|Iztapalapa|MX
19.395|-99.098|Iztacalco|Iztacalco|MX
19.600|-99.049|埃卡特佩克德莫雷洛斯|Ecatepec de Morelos|MX
18.926|-99.231|庫埃納瓦卡|Cuernavaca|MX
19.347|-99.162|Coyoacan|Coyoacan|MX
18.884|-96.926|科爾多瓦|Cordoba|MX
18.149|-94.445|夸察夸爾科斯|Coatzacoalcos|MX
19.630|-99.104|San Francisco Coacalco|San Francisco Coacalco|MX
23.741|-99.144|維多利亞城|Ciudad Victoria|MX
19.401|-99.015|Ciudad Nezahualcoyotl|Ciudad Nezahualcoyotl|MX
19.428|-99.128|墨西哥城|Mexico City|MX
19.064|-98.304|乔卢拉|Cholula|MX
21.174|-86.847|坎昆|Cancun|MX
19.841|-90.517|Campeche|Campeche|MX
19.487|-99.186|Azcapotzalco|Azcapotzalco|MX
19.544|-99.234|Ciudad Lopez Mateos|Ciudad Lopez Mateos|MX
16.849|-99.909|阿卡普尔科|Acapulco de Juarez|MX
19.398|-99.158|Benito Juarez|Benito Juarez|MX
19.444|-99.105|Venustiano Carranza|Venustiano Carranza|MX
19.434|-99.200|Miguel Hidalgo|Miguel Hidalgo|MX
19.445|-99.146|Cuauhtemoc|Cuauhtemoc|MX
19.680|-99.010|Ojo de Agua|Ojo de Agua|MX
19.608|-99.169|Buenavista|Buenavista|MX
20.721|-103.387|萨波潘|Zapopan|MX
19.417|-102.058|烏魯阿潘|Uruapan|MX
25.544|-103.419|托雷翁|Torreon|MX
20.623|-103.242|托納拉|Tonala|MX
20.641|-103.293|特拉克帕克|Tlaquepaque|MX
32.503|-117.004|蒂華納|Tijuana|MX
21.507|-104.893|特皮克|Tepic|MX
22.189|-100.938|Soledad de Graciano Sanchez|Soledad de Graciano Sanchez|MX
25.673|-100.458|Santa Catarina|Santa Catarina|MX
25.742|-100.302|聖尼古拉斯市|San Nicolas de los Garza|MX
22.152|-100.971|圣路易斯波托西市|San Luis Potosi|MX
22.891|-109.912|サンルーカス岬|Cabo San Lucas|MX
25.426|-100.980|萨尔蒂约|Saltillo|MX
20.588|-100.388|克雷塔罗|Santiago de Queretaro|MX
20.617|-105.230|巴亚尔塔港|Puerto Vallarta|MX
19.701|-101.184|莫雷利亚|Morelia|MX
25.684|-100.317|蒙特雷|Monterrey|MX
26.907|-101.421|蒙克洛瓦|Monclova|MX
32.628|-115.454|墨西卡利|Mexicali|MX
23.222|-106.419|馬薩特蘭|Mazatlan|MX
25.791|-108.998|洛斯莫奇斯|Los Mochis|MX
21.122|-101.683|Leon de los Aldama|Leon de los Aldama|MX
24.142|-110.313|La Paz|La Paz|MX
25.647|-100.091|Ciudad Benito Juarez|Ciudad Benito Juarez|MX
20.671|-101.356|伊拉普阿托|Irapuato|MX
31.309|-110.942|諾加萊斯|Nogales|MX
29.089|-110.967|埃莫西约|Hermosillo|MX
25.677|-100.259|Guadalupe|Guadalupe|MX
20.677|-103.347|瓜达拉哈拉|Guadalajara|MX
25.569|-103.500|Gomez Palacio|Gomez Palacio|MX
25.797|-100.318|Ciudad General Escobedo|Ciudad General Escobedo|MX
31.871|-116.601|恩森那达|Ensenada|MX
24.020|-104.658|杜兰戈|Victoria de Durango|MX
24.802|-107.394|库利亚坎|Culiacan|MX
27.486|-109.941|奧夫雷貢城|Ciudad Obregon|MX
31.720|-106.461|華雷斯城|Ciudad Juarez|MX
29.323|-100.952|阿庫尼亞|Ciudad Acuna|MX
28.635|-106.089|奇瓦瓦市|Chihuahua|MX
20.522|-100.814|塞拉亞|Celaya|MX
25.781|-100.189|阿波達卡|Ciudad Apodaca|MX
21.883|-102.284|阿瓜斯卡连特斯|Aguascalientes|MX
19.373|-99.156|Benito Juarez|Benito Juarez|MX
19.386|-99.162|Colonia del Valle|Colonia del Valle|MX
1.462|103.905|巴西古当|Pasir Gudang|MY
1.502|103.744|Kampung Larkin Lama|Kampung Larkin Lama|MY
1.524|103.824|Pelentong|Pelentong|MY
1.466|103.758|新山|Johor Bahru|MY
2.030|103.317|Kluang|Kluang|MY
2.044|102.569|麻坡|Muar|MY
3.133|101.383|加埔区|Kapar|MY
3.085|101.533|沙亞南|Shah Alam|MY
3.037|101.443|巴生|Klang|MY
5.975|116.072|亞庇|Kota Kinabalu|MY
5.840|118.118|山打根|Sandakan|MY
4.245|117.891|斗湖|Tawau|MY
4.850|100.733|太平|Taiping|MY
4.584|101.083|怡保|Ipoh|MY
5.330|103.141|瓜拉登嘉楼|Kuala Terengganu|MY
2.196|102.240|马六甲|Malacca|MY
2.730|101.938|双溪乌绒|Seremban|MY
2.693|101.750|雪邦|Sepang|MY
5.363|100.467|大山脚|Bukit Mertajam|MY
3.210|101.561|Sungai Buloh|Sungai Buloh|MY
3.107|101.607|八打灵再也|Petaling Jaya|MY
3.141|101.687|吉隆坡|Kuala Lumpur|MY
3.207|101.727|Setapak|Setapak|MY
3.238|101.682|Batu Caves|Batu Caves|MY
3.808|103.326|关丹|Kuantan|MY
4.022|101.021|安顺|Teluk Intan|MY
5.647|100.488|Sungai Petani|Sungai Petani|MY
1.550|110.333|古晉|Kuching|MY
6.121|100.360|亚罗士打|Alor Setar|MY
6.049|102.140|Pasir Mas|Pasir Mas|MY
6.124|102.243|哥打巴鲁|Kota Bharu|MY
4.399|113.992|美里|Miri|MY
3.000|101.617|Puchong|Puchong|MY
1.532|103.755|Kampung Kangkar Teberau|Kampung Kangkar Teberau|MY
3.150|101.533|Kampung Baru Subang|Kampung Baru Subang|MY
3.050|101.767|Kampong Baharu Cheras Batu Sebelas|Kampong Baharu Cheras Batu Sebelas|MY
5.588|100.371|Kota Kuala Muda|Kota Kuala Muda|MY
3.255|101.667|Selayang Baru Utara|Selayang Baru Utara|MY
3.044|101.581|梳邦|Subang Jaya|MY
1.393|103.623|依斯干达公主城|Iskandar Puteri|MY
2.994|101.789|加影|Kajang|MY
3.069|101.607|Bandar Sunway|Bandar Sunway|MY
3.155|101.580|Kota Damansara|Kota Damansara|MY
3.199|101.650|Taman Petaling|Taman Petaling|MY
3.201|101.740|Wangsa Maju|Wangsa Maju|MY
1.533|103.667|蒲來|Mukim Pulai|MY
5.373|100.280|垄尾|Paya Terubong|MY
3.217|101.561|Bukit Rahman Putra|Bukit Rahman Putra|MY
1.504|103.875|Bandar Seri Alam|Bandar Seri Alam|MY
3.148|101.614|Bandar Utama|Bandar Utama|MY
3.049|101.680|Bukit Jalil|Bukit Jalil|MY
-16.156|33.587|太特|Tete|MZ
-17.879|36.888|克利馬內|Quelimane|MZ
-12.974|40.518|彭巴|Pemba|MZ
-15.116|39.267|楠普拉|Nampula|MZ
-14.563|40.685|Nacala|Nacala|MZ
-25.962|32.459|Matola|Matola|MZ
-25.966|32.583|马普托|Maputo|MZ
-13.313|35.241|利欣加|Lichinga|MZ
-19.116|33.483|希莫尤|Chimoio|MZ
-19.844|34.839|贝拉|Beira|MZ
-22.559|17.083|温得和克|Windhoek|NA
13.807|8.988|津德尔|Zinder|NE
13.514|2.110|尼亞美|Niamey|NE
13.500|7.102|Maradi|Maradi|NE
11.111|7.723|扎里亚|Zaria|NG
9.208|12.481|約拉|Yola|NG
4.927|6.268|Yenagoa|Yenagoa|NG
5.517|5.750|瓦里|Warri|NG
5.051|7.934|Uyo|Uyo|NG
5.525|7.495|乌穆阿希亚|Umuahia|NG
5.809|8.081|Ugep|Ugep|NG
13.063|5.243|索科托|Sokoto|NG
6.848|3.646|Shagamu|Shagamu|NG
5.894|5.677|Sapele|Sapele|NG
4.777|7.013|哈科特港|Port Harcourt|NG
7.854|3.932|Oyo|Oyo|NG
7.196|5.587|Owo|Owo|NG
5.484|7.033|奧韋里|Owerri|NG
6.689|3.232|Ota|Ota|NG
7.771|4.557|Osogbo|Osogbo|NG
6.150|6.786|奧尼查|Onitsha|NG
7.093|4.835|Ondo|Ondo|NG
7.551|6.236|Okene|Okene|NG
8.134|4.240|Ogbomoso|Ogbomoso|NG
10.269|13.267|Mubi|Mubi|NG
9.615|6.548|明納|Minna|NG
7.734|8.521|马库尔迪|Makurdi|NG
11.847|13.157|邁杜古里|Maiduguri|NG
6.454|3.395|拉哥斯|Lagos|NG
12.991|7.602|卡齐纳|Katsina|NG
12.000|8.517|卡諾|Kano|NG
10.526|7.439|卡杜納|Kaduna|NG
9.928|8.892|乔斯|Jos|NG
9.279|12.458|Jimeta|Jimeta|NG
7.635|4.182|Iwo|Iwo|NG
7.970|3.596|Iseyin|Iseyin|NG
8.497|4.542|伊洛林|Ilorin|NG
7.628|4.742|Ilesa|Ilesa|NG
5.182|7.715|Ikot Ekpene|Ikot Ekpene|NG
7.370|4.186|Ikire|Ikire|NG
6.597|3.342|Ikeja|Ikeja|NG
7.526|5.753|Ikare|Ikare|NG
6.819|3.917|Ijebu Ode|Ijebu Ode|NG
7.482|4.560|Ile-Ife|Ile-Ife|NG
7.378|3.906|伊巴丹|Ibadan|NG
8.943|7.082|Gwagwalada|Gwagwalada|NG
12.170|6.664|Gusau|Gusau|NG
10.290|11.167|Gombe|Gombe|NG
7.323|9.001|Gboko|Gboko|NG
6.441|7.499|埃努古|Enugu|NG
7.656|4.922|Efon-Alaaye|Efon-Alaaye|NG
6.601|3.488|Ebute Ikorodu|Ebute Ikorodu|NG
4.959|8.327|卡拉巴尔|Calabar|NG
9.080|6.010|Bida|Bida|NG
6.338|5.626|贝宁城|Benin City|NG
10.310|9.844|包奇|Bauchi|NG
6.013|6.748|Atani|Atani|NG
6.450|3.333|Aliayabiagba|Aliayabiagba|NG
7.253|5.193|阿庫雷|Akure|NG
6.616|3.333|Agege|Agege|NG
7.623|5.221|Ado-Ekiti|Ado-Ekiti|NG
9.058|7.495|阿布賈|Abuja|NG
7.156|3.345|阿贝奥库塔|Abeokuta|NG
5.107|7.367|阿巴|Aba|NG
6.447|3.415|Obalende|Obalende|NG
6.452|3.331|Ajegunle|Ajegunle|NG
6.607|3.302|Alimosho|Alimosho|NG
6.610|3.310|Akowonjo|Akowonjo|NG
6.446|3.477|Lekki|Lekki|NG
4.688|6.315|Ogbia|Ogbia|NG
11.560|9.664|Chakwama|Chakwama|NG
12.133|-86.250|馬拿瓜|Managua|NI
52.091|5.122|乌得勒支|Utrecht|NL
51.556|5.091|蒂尔堡|Tilburg|NL
52.077|4.299|海牙|The Hague|NL
51.922|4.479|鹿特丹|Rotterdam|NL
53.219|6.567|フローニンゲン市|Groningen|NL
51.441|5.478|埃因霍温|Eindhoven|NL
52.374|4.890|阿姆斯特丹|Amsterdam|NL
63.430|10.395|特隆赫姆|Trondheim|NO
59.913|10.746|奥斯陆|Oslo|NO
60.393|5.324|卑爾根|Bergen|NO
28.267|83.969|博克拉|Pokhara|NP
27.677|85.314|Patan|Patan|NP
27.702|85.321|加德滿都|Kathmandu|NP
28.702|80.590|Dhangadhi|Dhangadhi|NP
27.017|84.880|Birganj|Birganj|NP
26.455|87.270|比拉德訥格爾|Biratnagar|NP
27.680|84.436|婆罗多布尔|Bharatpur|NP
-41.287|174.776|威靈頓|Wellington|NZ
-36.800|174.750|北岸市|North Shore|NZ
-36.993|174.880|Manukau City|Manukau City|NZ
-43.533|172.633|克赖斯特彻奇|Christchurch|NZ
-36.849|174.763|奧克蘭都會區|Auckland|NZ
23.584|58.408|馬斯喀特|Muscat|OM
23.578|58.400|Bawshar|Bawshar|OM
23.670|58.189|锡卜|Seeb|OM
9.050|-79.471|San Miguelito|San Miguelito|PA
8.994|-79.520|巴拿馬城|Panama City|PA
-8.116|-79.030|特鲁希略|Trujillo|PE
-8.379|-74.554|普兰尔帕|Pucallpa|PE
-5.182|-80.657|皮乌拉|Piura|PE
-3.748|-73.253|伊基托斯|Iquitos|PE
-9.075|-78.594|钦博特|Chimbote|PE
-6.770|-79.855|奇克拉约|Chiclayo|PE
-7.164|-78.500|卡哈馬卡|Cajamarca|PE
-18.015|-70.254|塔克纳|Tacna|PE
-12.136|-77.007|Santiago de Surco|Santiago de Surco|PE
-12.043|-77.028|利馬|Lima|PE
-15.500|-70.133|胡利亞卡|Juliaca|PE
-14.075|-75.734|伊卡|Ica|PE
-12.069|-75.210|万卡约|Huancayo|PE
-13.532|-71.967|庫斯科|Cusco|PE
-12.052|-77.135|卡亞俄|Callao|PE
-16.399|-71.537|阿雷基帕|Arequipa|PE
-9.477|147.151|莫尔兹比港|Port Moresby|PG
6.910|122.074|三宝颜|Zamboanga|PH
14.700|120.967|Valenzuela|Valenzuela|PH
7.906|125.094|巴伦西亚城|NIA Valencia|PH
10.377|123.639|Toledo|Toledo|PH
14.559|121.133|Taytay|Taytay|PH
15.480|120.598|Tarlac City|Tarlac City|PH
7.447|125.805|塔古姆|Magugpo Poblacion|PH
14.524|121.079|Taguig|Taguig|PH
11.243|125.005|独鲁万市|Tacloban|PH
15.162|120.567|Santol|Santol|PH
14.312|121.111|Santa Rosa|Santa Rosa|PH
14.360|121.047|San Pedro|San Pedro|PH
14.068|121.326|圣巴勃罗|San Pablo|PH
14.814|121.045|San Jose del Monte|San Jose del Monte|PH
15.034|120.684|圣费尔南多|San Fernando|PH
14.649|121.051|奎松市|Quezon City|PH
9.739|118.735|普林塞薩港|Puerto Princesa|PH
14.537|121.001|Pasay|Pasay|PH
14.482|121.017|Paranaque City|Paranaque City|PH
7.308|125.684|巴拿波|Panabo|PH
7.826|123.437|Pagadian|Pagadian|PH
11.006|124.608|Ormoc|Ormoc|PH
14.829|120.283|奥隆阿波|Olongapo|PH
14.667|120.950|Navotas|Navotas|PH
14.390|121.047|Muntinlupa|Muntinlupa|PH
14.737|120.961|Meycauayan|Meycauayan|PH
14.648|121.113|Marikina City|Marikina City|PH
8.003|124.284|Marawi City|Marawi City|PH
8.167|124.217|Mantampay|Mantampay|PH
10.631|122.979|Mansilingan|Mansilingan|PH
14.604|120.982|馬尼拉|Manila|PH
10.324|123.922|Mandaue City|Mandaue City|PH
14.583|121.041|曼达卢永市|Mandaluyong City|PH
14.844|120.810|Malolos|Malolos|PH
14.673|120.940|Malabon|Malabon|PH
14.550|121.033|Makati City|Makati City|PH
13.931|121.617|卢塞纳|Lucena|PH
13.941|121.163|Lipa City|Lipa City|PH
8.944|125.502|Libertad|Libertad|PH
14.451|120.983|Las Pinas|Las Pinas|PH
10.310|123.949|ラプ＝ラプ市|Lapu-Lapu City|PH
6.503|124.847|科罗纳达尔|Koronadal|PH
9.984|122.814|Kabankalan|Kabankalan|PH
14.430|120.937|Imus|Imus|PH
10.697|122.564|Iloilo|Iloilo|PH
8.250|124.400|Iligan City|Iligan City|PH
8.229|124.243|伊利甘|Iligan|PH
6.113|125.172|三投斯將軍市|General Santos|PH
7.073|125.613|达沃市|Davao|PH
14.329|120.937|达斯马里尼亚斯|Dasmarinas|PH
7.224|124.246|Cotabato|Cotabato|PH
10.317|123.891|セブ市|Cebu City|PH
14.650|120.968|加洛坎|Caloocan|PH
14.212|121.165|卡兰巴|Calamba|PH
14.579|121.122|Cainta|Cainta|PH
8.482|124.647|卡加延德奥罗|Cagayan de Oro|PH
14.273|121.126|卡布堯|Cabuyao|PH
15.486|120.966|Cabanatuan City|Cabanatuan City|PH
8.949|125.544|武端市|Butuan|PH
7.204|124.440|Budta|Budta|PH
14.465|121.193|Binangonan|Binangonan|PH
14.343|121.081|Binan|Binan|PH
13.757|121.058|Batangas|Batangas|PH
16.416|120.593|碧瑶市|Baguio|PH
14.459|120.939|Bacoor|Bacoor|PH
10.667|122.950|Bacolod City|Bacolod City|PH
14.626|121.123|Antipolo|Antipolo|PH
15.150|120.583|Angeles City|Angeles City|PH
7.161|124.475|Malingao|Malingao|PH
14.697|121.080|Commonwealth|Commonwealth|PH
14.587|121.061|Pasig City|Pasig City|PH
14.778|121.045|Bagong Silang|Bagong Silang|PH
14.578|121.035|Mandaluyong|Mandaluyong|PH
24.789|68.965|Tando Bago|Tando Bago|PK
25.460|68.717|Tando Allahyar|Tando Allahyar|PK
24.885|68.814|Talhar|Talhar|PK
27.703|68.859|蘇庫爾|Sukkur|PK
35.298|75.634|斯卡杜|Skardu|PK
26.030|68.809|Sinjhoro|Sinjhoro|PK
32.493|74.531|锡亚尔科特|Sialkot|PK
27.956|68.638|Shikarpur|Shikarpur|PK
31.713|73.986|謝胡布爾|Shekhupura|PK
31.571|73.485|Shahkot|Shahkot|PK
32.086|72.674|萨戈达|Sargodha|PK
31.974|72.331|Sahiwal|Sahiwal|PK
30.666|73.102|薩希瓦爾|Sahiwal|PK
28.309|70.127|Saddiqabad|Saddiqabad|PK
33.597|73.048|拉瓦尔品第|Rawalpindi|PK
28.420|70.303|拉希姆亞爾汗|Rahim Yar Khan|PK
30.184|67.001|奎達|Quetta|PK
30.292|71.672|Qadirpur Ran|Qadirpur Ran|PK
31.898|73.273|Pindi Bhattian|Pindi Bhattian|PK
34.008|71.578|白沙瓦|Peshawar|PK
30.810|73.452|Okara|Okara|PK
26.239|68.404|Nawabshah|Nawabshah|PK
30.073|71.194|穆扎法尔格尔县|Muzaffargarh|PK
34.370|73.471|Muzaffarabad|Muzaffarabad|PK
31.803|74.258|ムリドゥケ村|Muridke|PK
30.197|71.478|木爾坦|Multan|PK
25.528|69.013|米爾布爾哈斯|Mirpur Khas|PK
34.779|72.363|明戈拉|Mingora|PK
34.198|72.050|馬爾丹|Mardan|PK
24.943|67.206|Malir Cantonment|Malir Cantonment|PK
27.559|68.212|Larkana|Larkana|PK
31.558|74.351|拉合尔|Lahore|PK
25.179|69.566|Kunri|Kunri|PK
27.812|66.611|Khuzdar|Khuzdar|PK
31.119|74.450|Kasur|Kasur|PK
24.861|67.010|卡拉奇|Karachi|PK
31.975|74.223|Kamoke|Kamoke|PK
31.568|73.183|Chak Jhumra|Chak Jhumra|PK
31.270|72.317|章萨德尔|Jhang Sadr|PK
29.505|71.222|Jalalpur Pirwala|Jalalpur Pirwala|PK
28.282|68.438|雅各布阿巴德|Jacobabad|PK
33.721|73.043|伊斯兰堡|Islamabad|PK
25.397|68.377|海得拉巴|Hyderabad|PK
32.071|73.688|Hafizabad|Hafizabad|PK
32.574|74.075|Gujrat|Gujrat|PK
32.156|74.187|古杰兰瓦拉|Gujranwala|PK
31.149|72.683|哥吉拉|Gojra|PK
35.919|74.312|吉尔吉特|Gilgit|PK
31.416|73.090|Faisalabad|Faisalabad|PK
25.157|69.111|Digri|Digri|PK
31.831|70.902|Dera Ismail Khan|Dera Ismail Khan|PK
30.046|70.640|德拉加齊汗|Dera Ghazi Khan|PK
29.558|70.376|Dajal|Dajal|PK
26.730|67.777|Dadu|Dadu|PK
30.966|73.979|Chunian|Chunian|PK
31.721|72.978|吉尼奧德|Chiniot|PK
30.167|72.650|Burewala|Burewala|PK
31.569|72.649|巴瓦那|Bhawana|PK
34.677|73.023|Battagram|Battagram|PK
32.985|70.604|Bannu|Bannu|PK
29.398|71.675|Bahawalpur|Bahawalpur|PK
29.998|73.253|Bahawalnagar|Bahawalnagar|PK
30.291|73.066|Arifwala|Arifwala|PK
34.146|73.212|Abbottabad|Abbottabad|PK
30.551|73.391|Bahawalnagar|Bahawalnagar|PK
33.771|72.751|Wah Cantt|Wah Cantt|PK
52.230|21.012|华沙|Warsaw|PL
51.403|21.147|拉多姆|Radom|PL
52.193|21.035|莫科托夫區|Mokotow|PL
51.251|22.570|卢布林|Lublin|PL
53.133|23.164|比亚韦斯托克|Bialystok|PL
51.103|17.030|弗罗茨瓦夫|Wroclaw|PL
53.429|14.553|什切青|Szczecin|PL
50.287|19.104|Sosnowiec|Sosnowiec|PL
52.407|16.930|波茲南|Poznan|PL
51.771|19.474|罗兹|Lodz|PL
50.061|19.937|克拉科夫|Krakow|PL
50.260|19.022|卡托維治|Katowice|PL
54.519|18.532|格丁尼亚|Gdynia|PL
54.352|18.649|格但斯克|Gdansk|PL
50.796|19.124|琴斯托霍瓦|Czestochowa|PL
53.123|18.008|比得哥什|Bydgoszcz|PL
18.399|-66.156|巴阿蒙|Bayamon|PR
18.466|-66.106|圣胡安|San Juan|PR
31.502|34.467|加沙|Gaza|PS
31.783|35.234|东耶路撒冷|East Jerusalem|PS
38.725|-9.150|里斯本|Lisbon|PT
41.148|-8.611|波圖|Porto|PT
-25.340|-57.509|聖洛倫索|San Lorenzo|PY
-25.504|-54.651|東方市|Ciudad del Este|PY
-25.286|-57.647|亞松森|Asuncion|PY
25.292|51.424|Ar Rayyan|Ar Rayyan|QA
25.285|51.531|多哈|Doha|QA
46.542|24.557|Targu Mures|Targu Mures|RO
45.754|21.226|Timisoara|Timisoara|RO
47.167|27.600|雅西|Iasi|RO
45.437|28.050|加拉茨|Galati|RO
44.317|23.800|克拉約瓦|Craiova|RO
44.181|28.634|康斯坦察|Constanta|RO
46.767|23.600|克卢日-纳波卡|Cluj-Napoca|RO
44.432|26.106|布加勒斯特|Bucharest|RO
45.649|25.606|Brasov|Brasov|RO
44.492|26.048|Sector 1|Sector 1|RO
44.453|26.133|Sector 2|Sector 2|RO
44.423|26.169|Sector 3|Sector 3|RO
44.376|26.121|Sector 4|Sector 4|RO
44.388|26.071|Sector 5|Sector 5|RO
44.436|26.016|Sector 6|Sector 6|RO
44.806|20.424|新贝尔格莱德|Novi Beograd|RS
43.325|21.903|Nis|Nis|RS
44.804|20.465|贝尔格莱德|Belgrade|RS
45.252|19.837|诺威萨|Novi Sad|RS
55.983|37.181|Zelenograd|Zelenograd|RU
56.639|47.891|Yoshkar-Ola|Yoshkar-Ola|RU
57.630|39.874|雅罗斯拉夫尔|Yaroslavl|RU
55.702|37.812|Vykhino-Zhulebino|Vykhino-Zhulebino|RU
51.668|39.192|Voronezh|Voronezh|RU
48.786|44.780|Volzhsky|Volzhsky|RU
59.224|39.884|沃洛格达|Vologda|RU
48.714|44.498|伏尔加格勒|Volgograd|RU
56.139|40.400|弗拉基米尔|Vladimir|RU
43.041|44.670|弗拉季高加索|Vladikavkaz|RU
54.328|48.387|乌里扬诺夫斯克|Ulyanovsk|RU
54.743|55.968|烏法|Ufa|RU
56.858|35.901|特维尔|Tver|RU
54.196|37.618|圖拉|Tula|RU
53.530|49.346|陶里亚蒂|Tolyatti|RU
52.736|41.441|坦波夫|Tambov|RU
47.236|38.905|塔甘羅格|Taganrog|RU
61.664|50.816|瑟克特夫卡爾|Syktyvkar|RU
53.638|55.953|斯捷尔利塔马克|Sterlitamak|RU
45.034|41.964|Stavropol|Stavropol|RU
51.303|37.846|Staryy Oskol|Staryy Oskol|RU
43.597|39.725|索契|Sochi|RU
54.778|32.051|斯摩棱斯克|Smolensk|RU
47.719|40.216|沙赫特|Shakhty|RU
55.936|37.549|Severnyy|Severnyy|RU
51.540|45.990|薩拉托夫|Saratov|RU
54.185|45.172|萨兰斯克|Saransk|RU
59.939|30.314|圣彼得堡|Saint Petersburg|RU
53.208|50.136|薩馬拉|Samara|RU
58.046|38.838|雷宾斯克|Rybinsk|RU
54.627|39.704|梁赞|Ryazan'|RU
47.220|39.708|顿河畔罗斯托夫|Rostov-on-Don|RU
57.819|28.332|普斯科夫|Pskov|RU
61.785|34.347|彼得罗扎沃茨克|Petrozavodsk|RU
58.010|56.250|彼尔姆|Perm|RU
53.196|45.011|奔萨|Penza|RU
51.232|58.488|奧爾斯克|Orsk|RU
51.767|55.099|奥伦堡|Orenburg|RU
52.969|36.079|Orel|Orel|RU
44.732|37.762|Novorossiysk|Novorossiysk|RU
58.521|31.271|大诺夫哥罗德|Velikiy Novgorod|RU
57.919|59.965|Nizhny Tagil|Nizhny Tagil|RU
56.329|44.002|Nizhniy Novgorod|Nizhniy Novgorod|RU
55.638|51.815|下卡姆斯克|Nizhnekamsk|RU
43.498|43.619|Nalchik|Nalchik|RU
55.737|52.420|Naberezhnyye Chelny|Naberezhnyye Chelny|RU
68.968|33.099|摩爾曼斯克|Murmansk|RU
55.752|37.618|莫斯科|Moscow|RU
55.650|37.717|Mar'ino|Mar'ino|RU
42.978|47.500|Makhachkala|Makhachkala|RU
53.398|59.007|马格尼托哥尔斯克|Magnitogorsk|RU
52.588|39.552|利佩茨克|Lipetsk|RU
51.727|36.185|库尔斯克|Kursk|RU
45.045|38.982|克拉斯诺达尔|Krasnodar|RU
57.766|40.928|科斯特羅馬|Kostroma|RU
58.598|49.658|基洛夫|Kirov|RU
55.900|37.428|希姆基|Khimki|RU
55.789|49.122|喀山|Kazan|RU
54.531|36.270|卡盧加|Kaluga|RU
54.706|20.511|加里寧格勒|Kaliningrad|RU
56.852|53.199|伊熱夫斯克|Izhevsk|RU
57.000|40.973|伊万诺沃|Ivanovo|RU
43.312|45.689|Grozny|Grozny|RU
56.244|43.455|捷尔任斯克|Dzerzhinsk|RU
59.133|37.900|切列波韋茨|Cherepovets|RU
56.132|47.246|切博克萨雷|Cheboksary|RU
53.271|34.321|Bryansk|Bryansk|RU
50.603|36.581|别尔哥罗德|Belgorod|RU
46.350|48.041|阿斯特拉罕|Astrakhan|RU
64.546|40.552|Arkhangel'sk|Arkhangel'sk|RU
56.857|60.615|葉卡捷琳堡|Yekaterinburg|RU
57.152|65.527|秋明|Tyumen|RU
56.500|84.982|托木斯克|Tomsk|RU
61.258|73.418|蘇爾古特|Surgut|RU
53.915|86.719|Prokop'yevsk|Prokop'yevsk|RU
54.992|73.369|鄂木斯克|Omsk|RU
55.023|82.932|新西伯利亚|Novosibirsk|RU
53.758|87.136|新库兹涅茨克|Novokuznetsk|RU
60.934|76.553|下瓦爾托夫斯克|Nizhnevartovsk|RU
55.449|65.343|库尔干|Kurgan|RU
56.037|92.931|Krasnoyarsk|Krasnoyarsk|RU
55.354|86.104|克麥羅沃|Kemerovo|RU
55.161|61.429|車里雅賓斯克|Chelyabinsk|RU
52.534|85.197|比斯克|Biysk|RU
53.362|83.728|巴尔瑙尔|Barnaul|RU
62.031|129.723|Yakutsk|Yakutsk|RU
43.106|131.874|海参崴|Vladivostok|RU
51.826|107.600|烏蘭烏德|Ulan-Ude|RU
50.550|137.010|阿穆尔河畔共青城|Komsomolsk-on-Amur|RU
48.462|135.097|伯力|Khabarovsk|RU
52.296|104.291|伊爾庫茨克|Irkutsk|RU
52.043|113.492|赤塔|Chita|RU
50.276|127.526|海兰泡|Blagoveshchensk|RU
52.560|103.914|安加尔斯克|Angarsk|RU
56.133|101.614|布拉茨克|Bratsk|RU
59.941|30.254|Vasyl'evsky Ostrov|Vasyl'evsky Ostrov|RU
59.997|30.390|Kalininskiy|Kalininskiy|RU
59.973|30.476|Krasnogvargeisky|Krasnogvargeisky|RU
59.931|30.361|Centralniy|Centralniy|RU
-1.950|30.059|吉佳利|Kigali|RW
24.090|38.062|Yanbu|Yanbu|SA
28.400|36.572|塔布克|Tabuk|SA
24.493|39.586|Sultanah|Sultanah|SA
17.149|42.625|Sabya|Sabya|SA
17.493|44.128|Najran|Najran|SA
21.427|39.826|麥加|Makkah|SA
18.300|42.733|海米斯穆謝特|Khamis Mushait|SA
21.490|39.186|吉达|Jeddah|SA
27.522|41.691|Ha'il|Ha'il|SA
28.433|45.971|Hafar Al-Batin|Hafar Al-Batin|SA
26.326|43.975|Buraydah|Buraydah|SA
21.270|40.416|塔伊夫|Ta'if|SA
26.260|50.205|Thuqbah|Thuqbah|SA
24.688|46.722|利雅得|Riyadh|SA
25.408|49.590|Al Mubarraz|Al Mubarraz|SA
24.469|39.614|麥地那|Madinah|SA
24.155|47.335|Al Kharj|Al Kharj|SA
27.017|49.623|Al Jubayl|Al Jubayl|SA
25.365|49.588|Al Hufuf|Al Hufuf|SA
26.434|50.103|达曼|Dammam|SA
18.216|42.505|艾卜哈|Abha|SA
14.401|33.520|Wad Medani|Wad Medani|SD
15.645|32.478|恩图曼|Omdurman|SD
13.148|33.931|Singa|Singa|SD
12.049|24.881|尼亚拉|Nyala|SD
13.163|32.663|Kosti|Kosti|SD
15.451|36.400|卡薩拉|Kassala|SD
19.617|37.216|苏丹港|Port Sudan|SD
13.184|30.217|El Obeid|El Obeid|SD
14.035|35.383|加达里夫|Al Qadarif|SD
15.649|32.535|Khartoum North|Khartoum North|SD
15.552|32.532|喀土穆|Khartoum|SD
13.628|25.349|El Fasher|El Fasher|SD
11.462|26.126|El Daein|El Daein|SD
59.329|18.069|斯德哥尔摩|Stockholm|SE
55.606|13.001|马尔莫|Malmoe|SE
57.707|11.967|哥德堡|Gothenburg|SE
1.333|103.933|Ulu Bedok|Ulu Bedok|SG
1.358|103.940|Tampines Estate|Tampines Estate|SG
1.290|103.850|新加坡|Singapore|SG
1.414|103.907|榜鹅|Punggol|SG
1.357|103.891|Hougang New Town|Hougang New Town|SG
1.334|103.723|裕廊|Jurong Town|SG
1.350|103.723|裕廊西|Jurong West|SG
1.349|103.950|淡滨尼|Tampines New Town|SG
1.433|103.831|义顺|Yishun New Town|SG
1.438|103.789|兀兰|Woodlands|SG
1.326|103.942|勿洛|Bedok New Town|SG
1.392|103.894|盛港|Sengkang New Town|SG
46.051|14.505|卢布尔雅那|Ljubljana|SI
48.714|21.258|科希策|Kosice|SK
48.148|17.107|布拉迪斯拉发|Bratislava|SK
7.877|-11.190|凯内马|Kenema|SL
8.487|-13.236|弗里敦|Freetown|SL
7.965|-11.738|博城|Bo|SL
12.568|-16.273|济金绍尔|Ziguinchor|SN
14.862|-15.875|圖巴|Touba|SN
14.783|-16.967|Thies Nones|Thies Nones|SN
14.789|-16.926|Thies|Thies|SN
16.018|-16.490|圣路易|Saint-Louis|SN
14.715|-17.273|吕菲斯克|Rufisque|SN
14.765|-17.391|皮金|Pikine|SN
14.422|-16.964|Mbour|Mbour|SN
14.152|-16.073|Kaolack|Kaolack|SN
14.694|-17.444|達喀爾|Dakar|SN
14.774|-17.402|Guediawaye|Guediawaye|SN
14.716|-17.273|Rufisque est|Rufisque est|SN
2.037|45.344|摩加迪休|Mogadishu|SO
1.716|44.772|Marka|Marka|SO
-0.358|42.545|Kismayo|Kismayo|SO
9.560|44.065|Hargeysa|Hargeysa|SO
11.767|51.217|El Dibir|El Dibir|SO
9.936|43.183|博拉马|Borama|SO
10.440|45.014|柏培拉|Berbera|SO
5.866|-55.167|巴拉馬利波|Paramaribo|SR
4.094|30.676|耶伊|Yei|SS
9.012|27.571|Winejok|Winejok|SS
4.852|31.582|Juba|Juba|SS
13.710|-89.140|索亞潘戈|Soyapango|SV
13.689|-89.187|聖薩爾瓦多|San Salvador|SV
13.483|-88.182|San Miguel|San Miguel|SV
34.889|35.887|Tartus|Tartus|SY
34.724|36.726|霍姆斯|Homs|SY
35.132|36.758|Hamah|Hamah|SY
36.201|37.161|阿勒颇|Aleppo|SY
33.510|36.291|大馬士革|Damascus|SY
35.336|40.141|代尔祖尔|Deir ez-Zor|SY
35.953|39.008|Ar Raqqah|Ar Raqqah|SY
35.531|35.791|拉塔基亚|Latakia|SY
36.502|40.748|Al Hasakah|Al Hasakah|SY
12.107|15.044|恩賈梅納|N'Djamena|TD
6.129|1.222|洛美|Lome|TG
13.598|100.597|サムットプラカーン県|Samut Prakan|TH
13.861|100.515|Mueang Nonthaburi|Mueang Nonthaburi|TH
13.754|100.501|曼谷|Bangkok|TH
13.362|100.983|Chon Buri|Chon Buri|TH
39.914|69.003|伊斯塔拉夫尚|Istaravshan|TJ
37.915|69.785|Kulob|Kulob|TJ
38.536|68.779|杜尚别|Dushanbe|TJ
40.294|70.431|科尼博多姆|Konibodom|TJ
40.126|70.625|伊斯法拉|Isfara|TJ
37.950|58.383|阿什哈巴德|Ashgabat|TM
41.836|59.967|达沙古兹|Dasoguz|TM
39.073|63.579|土庫曼納巴德|Tuerkmenabat|TM
36.819|10.166|突尼斯|Tunis|TN
35.825|10.637|昔兰尼|Sousse|TN
34.741|10.760|斯法克斯|Sfax|TN
38.495|43.383|凡城|Van|TR
38.674|29.406|烏沙克|Usak|TR
37.167|38.794|Sanliurfa|Sanliurfa|TR
36.918|34.893|大數|Tarsus|TR
39.748|37.016|錫瓦斯|Sivas|TR
37.074|36.248|奧斯曼尼耶|Osmaniye|TR
36.812|34.639|Mersin|Mersin|TR
38.612|27.426|Manisa|Manisa|TR
38.350|38.317|馬拉蒂亞|Malatya|TR
37.871|32.485|科尼亞|Konya|TR
38.400|27.100|Konak|Konak|TR
38.732|35.485|開塞利|Kayseri|TR
38.458|27.114|Karsiyaka|Karsiyaka|TR
37.585|36.926|卡赫拉曼馬拉什|Kahramanmaras|TR
38.413|27.138|伊兹密尔|Izmir|TR
36.587|36.173|伊斯肯德倫|Iskenderun|TR
37.059|37.383|加濟安泰普|Gaziantep|TR
39.777|30.521|埃斯基谢希尔|Eskisehir|TR
39.909|41.277|埃尔祖鲁姆|Erzurum|TR
38.674|39.223|埃拉泽|Elazig|TR
37.914|40.217|迪亚巴克尔|Diyarbakir|TR
37.774|29.087|代尼茲利|Denizli|TR
38.496|27.070|Cigli|Cigli|TR
38.479|27.240|Bornova|Bornova|TR
37.887|41.132|巴特曼|Batman|TR
39.649|27.886|巴勒克埃西爾|Balikesir|TR
36.908|30.696|安塔利亚|Antalya|TR
36.207|36.157|安条克|Antakya|TR
39.920|32.854|安卡拉|Ankara|TR
36.544|32.000|阿拉尼亚|Alanya|TR
38.373|34.025|阿克萨赖|Aksaray|TR
38.757|30.543|阿菲永卡拉希萨尔|Afyonkarahisar|TR
37.764|38.276|阿德亚曼|Adiyaman|TR
36.986|35.325|阿达纳|Adana|TR
39.968|32.731|Batikent|Batikent|TR
40.994|28.904|Zeytinburnu|Zeytinburnu|TR
41.023|29.014|UEskuedar|UEskuedar|TR
41.016|29.125|UEmraniye|UEmraniye|TR
41.005|39.727|特拉布宗|Trabzon|TR
41.060|28.987|Sisli|Sisli|TR
41.280|36.336|薩姆松|Samsun|TR
40.978|37.890|Ordu|Ordu|TR
40.936|29.155|Maltepe|Maltepe|TR
40.991|28.771|Kuecuekcekmece|Kuecuekcekmece|TR
41.014|28.950|伊斯坦堡|Istanbul|TR
40.803|29.431|蓋布澤|Gebze|TR
41.023|28.941|Fatih|Fatih|TR
41.027|28.677|Esenyurt|Esenyurt|TR
41.044|28.876|Esenler|Esenler|TR
40.549|34.953|喬魯姆|Corum|TR
41.161|27.801|喬爾盧|Corlu|TR
40.196|29.060|布尔萨|Bursa|TR
41.144|29.091|Beykoz|Beykoz|TR
41.039|28.857|Bagcilar|Bagcilar|TR
40.781|30.403|阿达帕扎勒|Adapazari|TR
40.983|29.117|Atasehir|Atasehir|TR
40.982|28.640|Beylikduezue|Beylikduezue|TR
39.918|32.863|Cankaya|Cankaya|TR
41.001|28.863|Bahcelievler|Bahcelievler|TR
41.107|28.868|Sultangazi|Sultangazi|TR
40.961|29.271|Sultanbeyli|Sultanbeyli|TR
41.002|29.232|Sancaktepe|Sancaktepe|TR
38.382|27.132|Karabaglar|Karabaglar|TR
36.892|30.765|Muratpasa|Muratpasa|TR
40.214|28.916|Niluefer|Niluefer|TR
37.805|29.042|Merkezefendi|Merkezefendi|TR
23.024|120.256|永康|Yongkang|TW
25.053|121.526|台北|Taipei|TW
22.993|120.205|台南|Tainan|TW
24.147|120.684|台中|Taichung|TW
25.014|121.467|板橋|Banqiao|TW
24.930|121.284|八徳区|Bade|TW
25.081|121.588|內湖|Neihu|TW
22.627|120.361|鳳山|Fengshan|TW
22.616|120.313|高雄|Kaohsiung|TW
24.804|120.969|新竹|Hsinchu|TW
25.066|121.660|汐止|Xizhi|TW
24.838|121.008|竹北|Zhubei|TW
25.131|121.741|基隆|Keelung|TW
23.479|120.449|嘉義市|Chiayi City|TW
24.073|120.563|彰化|Chang-hua|TW
24.069|120.551|半线|Changhua|TW
24.994|121.297|桃園區|Taoyuan|TW
25.062|121.457|新北|New Taipei City|TW
-6.164|39.198|桑给巴尔市|Zanzibar|TZ
-9.300|32.767|Tunduma|Tunduma|TZ
-5.069|39.099|坦噶|Tanga|TZ
-5.016|32.827|塔波拉|Tabora|TZ
-7.967|31.617|松巴萬加|Sumbawanga|TZ
-4.816|34.744|Singida|Singida|TZ
-2.517|32.900|姆万扎|Mwanza|TZ
-6.344|31.070|Mpanda|Mpanda|TZ
-3.350|37.333|莫希|Moshi|TZ
-6.821|37.661|莫罗戈罗|Morogoro|TZ
-8.900|33.450|姆貝亞|Mbeya|TZ
-4.877|29.627|基戈馬|Kigoma|TZ
-6.767|38.917|Kibaha|Kibaha|TZ
-4.577|30.102|卡蘇盧|Kasulu|TZ
-3.833|32.600|卡哈馬|Kahama|TZ
-7.767|35.700|伊林加|Iringa|TZ
-8.133|36.683|Ifakara|Ifakara|TZ
-2.873|32.233|Geita|Geita|TZ
-6.172|35.739|多多马|Dodoma|TZ
-6.823|39.270|三蘭港|Dar es Salaam|TZ
-2.800|33.983|Bariadi|Bariadi|TZ
-3.367|36.683|阿鲁沙|Arusha|TZ
-10.683|35.650|松蓋阿|Songea|TZ
50.262|28.679|日托米尔|Zhytomyr|UA
47.852|35.117|扎波罗热|Zaporizhzhya|UA
50.511|30.603|Vyhurivshchyna-Troyeshchyna|Vyhurivshchyna-Troyeshchyna|UA
49.232|28.469|文尼察|Vinnytsya|UA
49.554|25.591|捷尔诺波尔|Ternopil|UA
50.917|34.799|蘇梅|Sumy|UA
44.957|34.111|辛菲罗波尔|Simferopol|UA
44.608|33.521|塞瓦斯托波爾|Sevastopol|UA
50.620|26.237|羅夫諾|Rivne|UA
49.589|34.554|波尔塔瓦|Poltava|UA
46.486|30.744|敖德薩|Odesa|UA
46.976|31.993|Mykolayiv|Mykolayiv|UA
47.095|37.541|日本語|Mariupol|UA
48.048|37.926|马克耶夫卡|Makiyivka|UA
49.838|24.023|利沃夫|Lviv|UA
50.758|25.350|盧茨克|Lutsk|UA
48.568|39.306|卢甘斯克|Luhansk|UA
50.455|30.524|基輔|Kyiv|UA
47.906|33.394|克里沃罗格|Kryvyy Rih|UA
49.063|33.405|克列緬丘格|Kremenchuk|UA
48.508|32.266|克洛佩夫尼茨基|Kropyvnytskyi|UA
49.418|26.979|Khmelnytskyi|Khmelnytskyi|UA
49.982|36.255|哈爾科夫|Kharkiv|UA
48.923|24.712|Ivano-Frankivsk|Ivano-Frankivsk|UA
48.300|38.017|戈爾洛夫卡|Horlivka|UA
48.023|37.802|頓涅茨克|Donetsk|UA
48.467|35.041|聶伯城|Dnipro|UA
48.517|34.606|卡姆扬斯凯|Kamyanske|UA
48.290|25.932|切爾諾夫策|Chernivtsi|UA
51.505|31.287|切尔尼戈夫|Chernihiv|UA
49.445|32.057|切爾卡瑟|Cherkasy|UA
49.799|30.116|白采尔科维|Bila Tserkva|UA
50.022|36.349|Saltivka|Saltivka|UA
50.513|30.506|オボロン地区|Obolon|UA
50.454|30.601|ドニプロ地区|Dniprovskyi|UA
50.522|30.682|デスニアンスキー地区|Desna|UA
50.464|30.466|Shevchenkivskyi|Shevchenkivskyi|UA
50.416|30.695|ダルニツキー地区|Darnytsya|UA
49.999|36.316|Saltivskyi|Saltivskyi|UA
50.020|36.225|Shevchenkivskyi|Shevchenkivskyi|UA
0.442|33.179|Njeru|Njeru|UG
-0.605|30.649|Mbarara|Mbarara|UG
0.400|32.633|Kira|Kira|UG
0.438|32.602|Kasangati|Kasangati|UG
0.316|32.582|坎帕拉|Kampala|UG
0.253|32.557|Bunamwaya|Bunamwaya|UG
0.295|32.502|Kyengera|Kyengera|UG
0.364|32.529|Nansana|Nansana|UG
34.730|-86.586|亨茨维尔|Huntsville|US
34.746|-92.290|列度洛埠|Little Rock|US
38.895|-77.036|华盛顿特区|Washington|US
25.858|-80.278|海厄利亞|Hialeah|US
30.332|-81.656|杰克逊维尔|Jacksonville|US
25.774|-80.194|迈阿密|Miami|US
28.538|-81.379|奥兰多|Orlando|US
27.771|-82.679|St. Petersburg|St. Petersburg|US
30.438|-84.281|塔拉赫西|Tallahassee|US
27.948|-82.458|坦帕|Tampa|US
33.749|-84.388|亚特兰大|Atlanta|US
32.461|-84.988|哥伦布|Columbus|US
39.768|-86.158|印第安納波利斯|Indianapolis|US
37.692|-97.338|威奇托|Wichita|US
37.989|-84.478|列克星敦|Lexington|US
38.050|-84.459|Lexington-Fayette|Lexington-Fayette|US
38.254|-85.759|路易維爾|Louisville|US
38.413|-82.709|米茲|Meads|US
30.443|-91.187|巴吞鲁日|Baton Rouge|US
29.955|-90.075|新奥尔良|New Orleans|US
39.290|-76.612|巴爾的摩|Baltimore|US
39.100|-94.579|堪薩斯城|Kansas City|US
38.627|-90.198|圣路易斯|St. Louis|US
35.227|-80.843|夏洛特|Charlotte|US
35.994|-78.899|德罕|Durham|US
35.053|-78.878|費耶特維爾|Fayetteville|US
36.073|-79.792|格林斯伯勒|Greensboro|US
35.772|-78.639|罗利|Raleigh|US
35.787|-78.664|West Raleigh|West Raleigh|US
36.100|-80.244|温斯顿-塞勒姆|Winston-Salem|US
39.127|-84.514|辛辛那提|Cincinnati|US
39.961|-82.999|哥伦布|Columbus|US
35.468|-97.516|俄克拉荷馬城|Oklahoma City|US
36.154|-95.993|圖爾薩|Tulsa|US
39.952|-75.164|費城|Philadelphia|US
35.150|-90.049|孟菲斯|Memphis|US
36.166|-86.784|納殊維爾|Nashville|US
35.087|-90.057|New South Memphis|New South Memphis|US
32.736|-97.108|阿灵顿|Arlington|US
30.267|-97.743|奧斯汀|Austin|US
27.801|-97.396|科珀斯克里斯蒂|Corpus Christi|US
29.969|-95.697|Cypress|Cypress|US
32.783|-96.807|達拉斯|Dallas|US
32.725|-97.321|沃思堡|Fort Worth|US
32.913|-96.639|加兰|Garland|US
29.763|-95.363|休斯敦|Houston|US
32.814|-96.949|欧文|Irving|US
27.506|-99.508|拉雷多|Laredo|US
33.020|-96.699|普莱诺|Plano|US
29.424|-98.494|圣安东尼奥|San Antonio|US
38.881|-77.104|阿靈頓縣|Arlington|US
36.819|-76.275|切萨皮克|Chesapeake|US
36.847|-76.285|諾福克|Norfolk|US
37.554|-77.460|列治文|Richmond|US
36.853|-75.978|維珍尼亞海灘|Virginia Beach|US
41.601|-93.609|德梅因|Des Moines|US
41.761|-88.320|Aurora|Aurora|US
41.850|-87.650|芝加哥|Chicago|US
41.131|-85.129|韋恩堡|Fort Wayne|US
42.358|-71.060|波士頓|Boston|US
42.333|-71.049|South Boston|South Boston|US
42.263|-71.802|伍斯特|Worcester|US
42.331|-83.046|底特律|Detroit|US
44.980|-93.264|明尼亞波利斯|Minneapolis|US
44.944|-93.093|圣保罗|Saint Paul|US
40.800|-96.667|林肯|Lincoln|US
41.256|-95.940|奥马哈|Omaha|US
40.728|-74.078|泽西市|Jersey City|US
40.736|-74.172|紐華克|Newark|US
40.850|-73.866|The Bronx|The Bronx|US
40.650|-73.950|ブルックリン区|Brooklyn|US
42.886|-78.878|水牛城|Buffalo|US
40.691|-73.806|ジャマイカ地区|Jamaica|US
40.783|-73.966|曼哈顿|Manhattan|US
40.714|-74.006|紐約|New York City|US
40.681|-73.837|Queens|Queens|US
43.155|-77.616|羅徹斯特|Rochester|US
40.562|-74.140|Staten Island|Staten Island|US
40.787|-73.975|上西城|Upper West Side|US
40.930|-73.898|揚克斯|Yonkers|US
41.499|-81.695|克利夫兰|Cleveland|US
41.664|-83.555|托莱多|Toledo|US
40.441|-79.996|匹兹堡|Pittsburgh|US
43.073|-89.401|麦迪逊|Madison|US
43.039|-87.906|密尔沃基|Milwaukee|US
33.306|-111.841|钱德勒|Chandler|US
33.353|-111.789|吉尔伯特|Gilbert|US
33.539|-112.186|格蘭岱爾|Glendale|US
33.502|-112.178|Maryvale|Maryvale|US
33.422|-111.823|梅薩|Mesa|US
33.448|-112.074|凤凰城|Phoenix|US
33.509|-111.899|斯科茨代爾|Scottsdale|US
32.222|-110.926|图森|Tucson|US
33.835|-117.915|安那罕|Anaheim|US
35.373|-119.019|贝克斯菲尔德|Bakersfield|US
32.640|-117.084|丘拉維斯塔|Chula Vista|US
34.092|-117.435|方塔納|Fontana|US
37.548|-121.989|費利蒙|Fremont|US
36.748|-119.772|弗雷斯诺|Fresno|US
34.143|-118.255|格倫代爾|Glendale|US
33.660|-117.999|亨廷頓比奇|Huntington Beach|US
33.669|-117.823|歐文|Irvine|US
33.767|-118.189|長灘|Long Beach|US
34.052|-118.244|洛杉矶|Los Angeles|US
37.639|-120.997|莫德斯托|Modesto|US
33.938|-117.231|莫雷諾谷|Moreno Valley|US
37.804|-122.271|奥克兰|Oakland|US
34.197|-119.177|奥克斯纳德|Oxnard|US
33.953|-117.396|里弗赛德|Riverside|US
38.582|-121.494|沙加緬度|Sacramento|US
34.108|-117.290|聖貝納迪諾|San Bernardino|US
32.716|-117.165|聖地牙哥|San Diego|US
37.775|-122.419|三藩市|San Francisco|US
37.339|-121.895|聖荷西|San Jose|US
33.746|-117.868|圣安娜|Santa Ana|US
37.958|-121.291|士德頓|Stockton|US
39.729|-104.832|奥罗拉|Aurora|US
38.834|-104.821|科罗拉多斯普林斯|Colorado Springs|US
39.739|-104.985|丹佛|Denver|US
35.084|-106.651|阿布奎基|Albuquerque|US
36.040|-114.982|亨德森|Henderson|US
36.175|-115.137|拉斯維加斯|Las Vegas|US
36.199|-115.118|北拉斯維加斯|North Las Vegas|US
36.097|-115.147|天堂市|Paradise|US
39.530|-119.814|雷諾|Reno|US
31.759|-106.487|艾爾帕索|El Paso|US
33.578|-101.855|拉伯克|Lubbock|US
43.614|-116.203|博伊西|Boise|US
45.523|-122.676|波特蘭|Portland|US
40.761|-111.891|盐湖城|Salt Lake City|US
47.606|-122.332|西雅圖|Seattle|US
47.660|-117.429|斯波坎|Spokane|US
47.253|-122.444|塔科马|Tacoma|US
21.307|-157.858|檀香山|Honolulu|US
61.218|-149.900|安克拉治|Anchorage|US
46.245|-119.196|三城|Tri-Cities|US
-34.903|-56.188|蒙得维的亚|Montevideo|UY
42.459|59.606|努库斯|Nukus|UZ
39.655|66.964|撒馬爾罕|Samarkand|UZ
38.861|65.789|卡爾希|Qarshi|UZ
39.770|64.431|布哈拉|Bukhara|UZ
41.371|69.279|Yunusobod|Yunusobod|UZ
41.265|69.216|塔什干|Tashkent|UZ
40.529|70.942|Qo'qon|Qo'qon|UZ
40.998|71.673|納曼干|Namangan|UZ
40.472|71.725|Marg'ilon|Marg'ilon|UZ
40.384|71.784|费尔干纳|Fergana|UZ
41.282|69.181|Chilanzar|Chilanzar|UZ
40.783|72.351|安集延|Andijon|UZ
8.593|-70.226|Alto Barinas|Alto Barinas|VE
9.318|-70.604|巴莱拉|Valera|VE
10.162|-68.000|巴伦西亚|Valencia|VE
10.229|-67.474|圖爾梅羅|Turmero|VE
10.233|-66.665|Santa Teresa del Tuy|Santa Teresa del Tuy|VE
10.340|-68.743|聖費利佩|San Felipe|VE
7.766|-72.236|聖克里斯托瓦爾|San Cristobal|VE
10.214|-64.633|拉克魯斯港|Puerto La Cruz|VE
10.958|-63.870|波拉马尔|Porlamar|VE
10.477|-66.808|佩塔雷|Petare|VE
8.579|-71.169|梅里達市|Merida|VE
10.250|-67.595|马拉凯|Maracay|VE
10.642|-71.611|马拉开波|Maracaibo|VE
10.350|-67.043|洛斯特克斯|Los Teques|VE
10.474|-66.542|瓜蒂雷|Guatire|VE
10.470|-66.619|Guarenas|Guarenas|VE
8.889|-64.253|埃爾蒂格雷|El Tigre|VE
10.464|-64.179|庫馬納|Cumana|VE
11.408|-69.678|聖安娜德科羅|Coro|VE
10.202|-71.315|奧赫達城|Ciudad Ojeda|VE
8.351|-62.641|圭亞那城|Ciudad Guayana|VE
8.124|-63.547|玻利瓦尔城|Ciudad Bolivar|VE
10.488|-66.879|卡拉卡斯|Caracas|VE
10.399|-71.452|卡維馬斯|Cabimas|VE
10.434|-66.876|Baruta|Baruta|VE
10.065|-69.357|巴基西梅托|Barquisimeto|VE
8.621|-70.231|巴里納斯|Barinas|VE
10.138|-64.688|巴塞羅那|Barcelona|VE
9.746|-63.183|馬圖林|Maturin|VE
7.890|-67.472|San Fernando de Apure|San Fernando de Apure|VE
10.933|107.233|Xuan Loc|Xuan Loc|VN
10.346|107.084|頭 頓市|Vung Tau|VN
18.673|105.692|荣市|Vinh|VN
21.267|106.133|Viet Yen|Viet Yen|VN
21.323|105.402|Viet Tri|Viet Tri|VN
21.033|105.900|Long Bien|Long Bien|VN
10.849|106.772|Thu GJuc|Thu GJuc|VN
10.980|106.652|土龍木市社|Thu Dau Mot|VN
10.823|106.630|ホーチミン市|Ho Chi Minh City|VN
19.800|105.767|タインホア市|Thanh Hoa|VN
21.594|105.848|Thai Nguyen|Thai Nguyen|VN
10.536|106.414|Tan An|Tan An|VN
21.141|105.507|Son Tay|Son Tay|VN
9.600|105.972|Soc Trang|Soc Trang|VN
10.291|105.756|Sa Dec|Sa Dec|VN
10.012|105.081|迪石市|Rach Gia|VN
13.776|109.224|歸仁市|Qui Nhon|VN
15.120|108.792|廣義市|Quang Ngai|VN
10.633|107.067|Phu My|Phu My|VN
10.929|108.102|潘切|Phan Thiet|VN
11.564|108.989|Phan Rang-Thap Cham|Phan Rang-Thap Cham|VN
12.492|109.125|Ninh Hoa|Ninh Hoa|VN
20.258|105.980|Hoa Lu|Hoa Lu|VN
12.245|109.194|芽庄市|Nha Trang|VN
19.327|105.821|Nghi Son|Nghi Son|VN
20.434|106.177|Nam GJinh|Nam GJinh|VN
10.360|106.360|My Tho|My Tho|VN
10.386|105.435|Long Xuyen|Long Xuyen|VN
21.853|106.761|Lang Son|Lang Son|VN
14.355|108.008|Kon Tum|Kon Tum|VN
16.462|107.595|順化|Hue|VN
20.950|107.073|ハロン市|Ha Long|VN
18.343|105.906|河靜市|Ha Tinh|VN
21.024|105.841|河內|Hanoi|VN
20.865|106.683|海防市|Haiphong|VN
20.941|106.333|Hai Duong|Hai Duong|VN
21.082|106.514|Thi Tran GJong Trieu|Thi Tran GJong Trieu|VN
15.889|108.254|GJien Ban|GJien Ban|VN
10.907|106.769|Di An|Di An|VN
16.068|108.221|岘港|Da Nang|VN
11.946|108.442|Da Lat|Da Lat|VN
10.753|106.659|Cho Lon|Cho Lon|VN
21.067|106.317|Chi Linh|Chi Linh|VN
10.460|105.633|Cao Lanh|Cao Lanh|VN
10.037|105.788|芹苴市|Can Tho|VN
9.177|105.152|Ca Mau|Ca Mau|VN
12.667|108.038|Buon Ma Thuot|Buon Ma Thuot|VN
10.945|106.824|Bien Hoa|Bien Hoa|VN
11.150|106.600|Ben Cat|Ben Cat|VN
21.083|105.383|Ba Vi|Ba Vi|VN
21.186|106.076|Bac Ninh|Bac Ninh|VN
21.273|106.195|北江市|Bac Giang|VN
13.886|109.108|An Nhon|An Nhon|VN
10.811|106.706|Binh Thanh|Binh Thanh|VN
21.037|105.836|Ba Dinh|Ba Dinh|VN
10.224|103.972|フーコック島|Phu Quoc|VN
10.496|107.168|Thanh Pho Ba Ria|Thanh Pho Ba Ria|VN
21.032|105.801|Cau Giay|Cau Giay|VN
20.995|105.800|Thanh Xuan|Thanh Xuan|VN
21.013|105.825|GJong GJa|GJong GJa|VN
21.013|105.848|Hai Ba Trung|Hai Ba Trung|VN
16.071|108.191|Thanh Khe|Thanh Khe|VN
10.747|106.649|Quan Sau|Quan Sau|VN
10.764|106.644|Quan Muoi Mot|Quan Muoi Mot|VN
10.768|106.666|Quan Muoi|Quan Muoi|VN
10.775|106.686|Quan Ba|Quan Ba|VN
21.020|105.939|Gia Lam|Gia Lam|VN
10.924|106.714|Thuan An|Thuan An|VN
21.065|105.747|Bac Tu Liem|Bac Tu Liem|VN
21.420|105.890|Pho Yen|Pho Yen|VN
42.673|21.167|普里什蒂納|Pristina|XK
13.580|44.021|Taiz|Taiz|YE
15.355|44.206|萨那|Sanaa|YE
13.967|44.183|伊卜|Ibb|YE
14.542|49.124|Mukalla|Mukalla|YE
14.798|42.955|Al Hudaydah|Al Hudaydah|YE
12.780|45.039|亚丁|Aden|YE
-26.163|27.872|魯德普特|Roodepoort|ZA
-25.871|29.233|威特班克|Emalahleni|ZA
-27.977|26.735|韋爾科姆|Welkom|ZA
-26.673|27.926|弗里尼欣|Vereeniging|ZA
-26.712|27.838|范德拜爾帕克|Vanderbijlpark|ZA
-33.756|25.401|尤丹赫支|Kariega|ZA
-25.996|28.227|Thembisa|Thembisa|ZA
-26.268|27.858|索韋托|Soweto|ZA
-25.473|28.099|Soshanguve|Soshanguve|ZA
-26.104|28.054|Sandton|Sandton|ZA
-25.668|27.242|勒斯滕堡|Rustenburg|ZA
-28.783|32.038|Richards Bay|Richards Bay|ZA
-26.094|28.001|兰德堡|Randburg|ZA
-25.745|28.188|普利托利亞|Pretoria|ZA
-33.961|25.615|伊莉莎白港|Gqeberha|ZA
-23.904|29.469|波羅克瓦尼|Polokwane|ZA
-29.617|30.393|彼得马里茨堡|Pietermaritzburg|ZA
-27.758|29.932|Newcastle|Newcastle|ZA
-32.933|27.777|Mdantsane|Mdantsane|ZA
-26.086|27.775|克魯格斯多普|Krugersdorp|ZA
-26.852|26.667|克萊克斯多普|Klerksdorp|ZA
-26.202|28.044|約翰尼斯堡|Johannesburg|ZA
-26.215|28.164|傑米斯頓|Germiston|ZA
-26.533|27.850|伊瓦頓|Evaton|ZA
-33.015|27.912|東倫敦|East London|ZA
-29.858|31.029|德班|Durban|ZA
-26.237|28.369|Brakpan|Brakpan|ZA
-29.267|26.726|Botshabelo|Botshabelo|ZA
-26.212|28.260|Boksburg|Boksburg|ZA
-29.121|26.214|布隆方丹|Bloemfontein|ZA
-26.188|28.321|伯諾尼|Benoni|ZA
-25.859|28.186|杉球恩|Centurion|ZA
-33.734|18.975|帕阿爾|Paarl|ZA
-33.926|18.423|好望角鎮|Cape Town|ZA
-33.967|18.502|Athlone|Athlone|ZA
-34.084|18.821|Somerset West|Somerset West|ZA
-25.933|28.012|Diepsloot|Diepsloot|ZA
-12.169|26.389|索盧韋齊|Solwezi|ZM
-12.959|28.637|恩多拉|Ndola|ZM
-15.407|28.287|盧薩卡|Lusaka|ZM
-12.802|28.213|基特韦|Kitwe|ZM
-14.447|28.446|卡布韦|Kabwe|ZM
-13.633|32.650|奇帕塔|Chipata|ZM
-12.529|27.884|欽戈拉|Chingola|ZM
-18.971|32.671|穆塔雷|Mutare|ZW
-17.828|31.053|哈拉雷|Harare|ZW
-20.150|28.583|布拉瓦约|Bulawayo|ZW
-17.890|31.148|Epworth|Epworth|ZW
-18.013|31.076|Chitungwiza|Chitungwiza|ZW
42.508|1.521|安道爾城|Andorra la Vella|AD
17.121|-61.843|圣约翰|Saint John's|AG
18.217|-63.058|瓦利|The Valley|AI
-14.278|-170.702|帕果帕果|Pago Pago|AS
12.524|-70.027|奥拉涅斯塔德|Oranjestad|AW
60.097|19.935|Mariehamn|Mariehamn|AX
13.107|-59.620|布里奇敦|Bridgetown|BB
26.257|50.612|Al Muharraq|Al Muharraq|BH
17.895|-62.851|居斯塔维亚|Gustavia|BL
32.300|-64.792|Pembroke Parish|Pembroke Parish|BM
4.890|114.940|斯里巴加湾市|Bandar Seri Begawan|BN
12.150|-68.267|克拉伦代克|Kralendijk|BQ
27.466|89.642|廷布|Thimphu|BT
17.500|-88.198|伯利兹市|Belize City|BZ
-12.157|96.823|West Island|West Island|CC
-21.207|-159.775|阿瓦鲁阿|Avarua|CK
14.932|-23.513|培亞|Praia|CV
12.122|-68.886|威廉斯塔德|Willemstad|CW
-10.422|105.679|飞鱼湾|Flying Fish Cove|CX
15.302|-61.388|羅索|Roseau|DM
27.142|-13.188|阿尤恩|Laayoune|EH
-18.071|178.513|Nasinu|Nasinu|FJ
-51.694|-57.857|斯坦利|Stanley|FK
7.446|151.841|維諾|Weno|FM
62.010|-6.772|托爾斯港|Torshavn|FO
12.053|-61.752|Saint George's|Saint George's|GD
4.938|-52.335|開雲|Cayenne|GF
49.460|-2.535|圣彼得港|Saint Peter Port|GG
36.145|-5.353|直布罗陀|Gibraltar|GI
64.183|-51.722|努克|Nuuk|GL
16.273|-61.505|薩萊比梅|Les Abymes|GP
1.864|9.766|巴塔|Bata|GQ
-54.281|-36.509|古利德維肯|Grytviken|GS
13.518|144.839|Dededo Village|Dededo Village|GU
54.150|-4.483|道格拉斯|Douglas|IM
64.135|-21.895|雷克亞維克|Reykjavik|IS
49.188|-2.105|Saint Helier|Saint Helier|JE
1.328|172.977|Tarawa|Tarawa|KI
-11.702|43.255|莫洛尼|Moroni|KM
17.296|-62.725|巴斯特尔|Basseterre|KN
19.287|-81.374|喬治敦|George Town|KY
14.067|-60.950|Gros Islet|Gros Islet|LC
47.165|9.509|Schaan|Schaan|LI
49.610|6.133|盧森堡城|Luxembourg|LU
43.737|7.421|Monaco|Monaco|MC
18.105|-63.054|Grand-Case|Grand-Case|MF
7.090|171.380|Majuro|Majuro|MH
15.212|145.755|Saipan|Saipan|MP
14.604|-61.074|法兰西堡|Fort-de-France|MQ
16.792|-62.211|布莱兹|Brades|MS
35.951|14.416|San Pawl il-Bahar|San Pawl il-Bahar|MT
-20.162|57.499|路易港|Port Louis|MU
4.175|73.509|瑪律|Male|MV
-22.274|166.449|努美阿|Noumea|NC
-29.055|167.966|金斯敦|Kingston|NF
-0.535|166.910|Yangor|Yangor|NR
-19.053|-169.920|阿洛菲|Alofi|NU
-17.559|-149.604|Faaa|Faaa|PF
46.779|-56.177|Saint-Pierre|Saint-Pierre|PM
-25.066|-130.101|亚当斯敦|Adamstown|PN
7.340|134.473|Koror|Koror|PW
-20.882|55.450|Saint-Denis|Saint-Denis|RE
-9.433|159.950|霍尼亚拉|Honiara|SB
-4.620|55.455|維多利亞|Victoria|SC
-7.929|-14.412|乔治敦|Georgetown|SH
78.223|15.647|朗伊爾城|Longyearbyen|SJ
43.969|12.482|塞拉瓦莱|Serravalle|SM
0.338|6.730|圣多美|Sao Tome|ST
18.049|-63.065|Cul de Sac|Cul de Sac|SX
-26.499|31.380|曼齐尼|Manzini|SZ
21.783|-72.252|Providenciales|Providenciales|TC
-49.349|70.219|法兰西港|Port-aux-Francais|TF
-9.200|-171.848|Nukunonu|Nukunonu|TK
-8.559|125.574|帝力|Dili|TL
-21.137|-175.201|努库阿洛法|Nuku'alofa|TO
10.517|-61.417|Chaguanas|Chaguanas|TT
-8.524|179.194|Funafuti|Funafuti|TV
41.903|12.454|Vatican City|Vatican City|VA
13.155|-61.227|金斯敦|Kingstown|VC
18.427|-64.621|罗德城|Road Town|VG
17.728|-64.747|Saint Croix|Saint Croix|VI
-17.736|168.314|維拉港|Port-Vila|VU
-13.282|-176.175|马塔乌图|Mata-Utu|WF
-13.833|-171.767|阿皮亚|Apia|WS
-12.782|45.229|Mamoudzou|Mamoudzou|YT
"""
    static func le7() {
        if !cities.isEmpty { return }
        var arr: [(Double, Double, String, String, String)] = []
        for line in ec7.split(separator: "\n") {
            let f = line.split(separator: "|", omittingEmptySubsequences: false)
            guard f.count == 5, let lat = Double(f[0]), let lon = Double(f[1]) else { continue }
            arr.append((lat, lon, String(f[2]), String(f[3]), String(f[4])))
        }
        cities = arr
    }
    static func load() {
        le7()
        if loading { return }
        loading = true
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let file = docs.appendingPathComponent("cities5000.txt")
        if let data = try? Data(contentsOf: file), data.count > 1000000 { parse(data); loading = false; return }
        guard let url = URL(string: NCVault.s(16218)) else { loading = false; return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let txt = unzip(data) else { loading = false; return }
            try? txt.write(to: file)
            parse(txt); loading = false
        }.resume()
    }
    static func unzip(_ zip: Data) -> Data? {

        guard zip.count > 30 else { return nil }
        let nameLen = Int(zip[26]) | (Int(zip[27]) << 8)
        let extraLen = Int(zip[28]) | (Int(zip[29]) << 8)
        let method = Int(zip[8]) | (Int(zip[9]) << 8)
        let compSize = Int(zip[18]) | (Int(zip[19]) << 8) | (Int(zip[20]) << 16) | (Int(zip[21]) << 24)
        let uncompSize = Int(zip[22]) | (Int(zip[23]) << 8) | (Int(zip[24]) << 16) | (Int(zip[25]) << 24)
        let start = 30 + nameLen + extraLen
        guard start + compSize <= zip.count, uncompSize > 0, uncompSize <= 50_000_000 else { return nil }
        let comp = zip.subdata(in: start..<(start + compSize))
        if method == 0 { return comp }
        var out = Data(count: uncompSize)
        let result = out.withUnsafeMutableBytes { dst -> Int in
            comp.withUnsafeBytes { src -> Int in
                compression_decode_buffer(dst.baseAddress!.assumingMemoryBound(to: UInt8.self), uncompSize, src.baseAddress!.assumingMemoryBound(to: UInt8.self), compSize, nil, COMPRESSION_ZLIB)
            }
        }
        return result == uncompSize ? out : nil
    }
    static func parse(_ data: Data) {
        guard let text = String(data: data, encoding: .utf8) else { return }
        var arr: [(Double, Double, String, String, String)] = []
        for line in text.split(separator: "\n") {
            let f = line.split(separator: "\t", omittingEmptySubsequences: false)
            guard f.count > 8, let lat = Double(f[4]), let lon = Double(f[5]) else { continue }
            var zh = ""
            for alt in f[3].split(separator: ",") {
                if alt.unicodeScalars.contains(where: { $0.value >= 0x4E00 && $0.value <= 0x9FFF }) { zh = String(alt); break }
            }
            arr.append((lat, lon, zh, String(f[2]), String(f[8])))
        }
        cities = arr
    }
    static func nearest(lat: Double, lon: Double, zh: Bool) -> String? {
        if cities.isEmpty { le7() }
        var best: (Double, String, String, String)? = nil
        for c in cities {
            let dlat = c.lat - lat
            var dlon = c.lon - lon
            if dlon > 180 { dlon -= 360 }
            if dlon < -180 { dlon += 360 }
            let d = dlat * dlat + dlon * dlon
            if best == nil || d < best!.0 { best = (d, c.zh, c.en, c.cc) }
        }
        guard let b = best else { return nil }
        let country = Locale(identifier: zh ? "zh_CN" : "en_US").localizedString(forRegionCode: b.3) ?? b.3
        let city = zh && !b.1.isEmpty ? b.1 : b.2
        return country + " " + city
    }
}
