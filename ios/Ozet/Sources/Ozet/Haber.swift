import CryptoKit
import Foundation

/// Haberin türü: `haber.dart`.
enum HaberTuru: String, Decodable {
  case verildi, saat, birakti, alindi, bitti

  /// Ses çıkarmaz.
  var sessiz: Bool { self == .alindi || self == .bitti }

  /// İşi bu telefonda hatırlatılacak kılar.
  var hatirlatir: Bool { !sessiz }
}

/// Bildirimin şifreli içeriği: `haber_icerigi.dart`. Metni, numarası ve kurduğu hatırlatmalar
/// Dart'takilerle aynıdır (`haber_bildirimi.dart`, `planlayici.dart`); Mim uyanınca aynı numarayla
/// yerine geçer.
struct HaberIcerigi: Decodable, Equatable {
  let tur: HaberTuru
  let kim: String
  let gorev: String
  let ad: String
  let tarih: String?
  let saat: String?

  var no: Int {
    let sira = Int(bildirimOzeti(gorev)) % ((1 << 25) - ayrilmis) * 2
    return ayrilmis + (sira + (tur == .verildi ? 0 : 1)) * 4 + 3
  }

  /// Dart'ın `Bildirim.veri` metni: dokununca veya düğmesine basınca okunur.
  func veri(simdi: Date, sira: Int) -> String {
    #"{"tur":"\#(tur == .verildi ? "verildi" : "haber")","gorev":"\#(gorev)""#
      + #","an":\#(simdi.milisaniye),"kesin":true,"odakta":false,"sira":\#(sira)}"#
  }

  func baslik(karsiAd: String?) -> String {
    let kisi = kirpik(kim).isEmpty ? karsiAd ?? "Öbür kişi" : kirpik(kim)
    return switch tur {
    case .verildi: "\(kisi) sana iş verdi"
    case .saat: "\(kisi) saati değiştirdi"
    case .birakti: "\(kisi) işi bıraktı"
    case .alindi: "\(kisi) aldı"
    case .bitti: "\(kisi) bitirdi"
    }
  }

  func govde(simdi: Date, takvim: Calendar, gizli: Bool) -> String? {
    if gizli { return nil }
    let zamanli = tur == .verildi || tur == .saat
    return [kirpik(ad), zamanli ? zaman(simdi, takvim) : nil].compactMap { $0 }.joined(
      separator: ", ")
  }

  private func zaman(_ simdi: Date, _ takvim: Calendar) -> String? {
    guard let g = tarih.flatMap(gunCoz), let gun = takvim.date(from: g) else {
      return tur == .saat ? "tarihi kalktı" : nil
    }
    let fark =
      takvim.dateComponents([.day], from: takvim.startOfDay(for: simdi), to: gun).day ?? 0
    let yazi =
      switch fark {
      case 0: "bugün"
      case 1: "yarın"
      case -1: "dün"
      default:
        "\(g.day!) \(aylar[g.month! - 1])" + (abs(fark) > 300 ? " \(g.year!)" : "")
      }
    return [yazi, saatCoz(saat) == nil ? nil : saat].compactMap { $0 }.joined(separator: " ")
  }

  /// Saatli işin daha gelmemiş hatırlatmaları. Mim, haberin [sira]sına kadar okumadan bunları
  /// kaldırmaz; okuyunca yerlerine kendisininkini kurar.
  func hatirlatmalar(simdi: Date, takvim: Calendar, gizli: Bool, odakta: Bool, sira haber: Int)
    -> [Hatirlatma]
  {
    guard tur.hatirlatir, var g = tarih.flatMap(gunCoz), let (s, d) = saatCoz(saat) else {
      return []
    }
    (g.hour, g.minute) = (s, d)
    guard let gorevAni = takvim.date(from: g) else { return [] }
    let taban =
      ayrilmis + Int(bildirimOzeti("\(gorev)|\(gorevAni.milisaniye)")) % ((1 << 26) - ayrilmis) * 4
    return araliklar.enumerated().compactMap { sira, aralik in
      let an = gorevAni + aralik
      guard an > simdi else { return nil }
      let omur =
        sira + 1 < araliklar.count ? #","omur":\#(Int(araliklar[sira + 1] - aralik) + 5)"# : ""
      return Hatirlatma(
        no: taban + sira, an: an, baslik: gizli ? "Bir hatırlatman var" : ad,
        veri: #"{"tur":"gorev","gorev":"\#(gorev)","an":\#(an.milisaniye)\#(omur)"#
          + #","kesin":true,"odakta":\#(odakta),"sira":\#(haber)}"#)
    }
  }
}

/// Kurulacak tek hatırlatma; `veri` Dart'ın `Bildirim.veri` metnidir.
struct Hatirlatma: Equatable {
  let no: Int
  let an: Date
  let baslik: String
  let veri: String
}

/// Telefonda kurulu duran bir bildirim.
struct KuruluBildirim {
  let kimlik: String
  let veri: String?
}

/// Saati değişen işin kalkacak hatırlatmaları. Tekrarlayan işin yalnız ilk seferinindir:
/// sonrakileri Mim uyanınca düzeltir, o zamana kadar iş hatırlatmasız kalmaz.
func eskiHatirlatmalar(_ kurulu: [KuruluBildirim], gorev: String) -> [String] {
  struct Veri: Decodable {
    let tur: String
    let gorev: String?
    let an: Int64?
  }
  let isin = kurulu.compactMap { b -> (kimlik: String, gorevAni: Int64)? in
    guard let no = Int(b.kimlik), no >= ayrilmis, let metin = b.veri,
      let v = try? JSONDecoder().decode(Veri.self, from: Data(metin.utf8)),
      v.tur == "gorev", v.gorev == gorev, let an = v.an,
      araliklar.indices.contains((no - ayrilmis) % 4)
    else { return nil }
    return (b.kimlik, an - Int64(araliklar[(no - ayrilmis) % 4] * 1000))
  }
  let ilk = isin.map(\.gorevAni).min()
  return isin.filter { $0.gorevAni == ilk }.map(\.kimlik)
}

/// Telefonda duran bildirimlerden biri, işin [sira]dan yeni bir haberinden mi; haberin kendisi veya
/// kurdurduğu hatırlatma.
func yenisiVar(_ veriler: [String?], gorev: String, sira: Int) -> Bool {
  struct Veri: Decodable {
    let gorev: String?
    let sira: Int?
  }
  return veriler.contains { metin in
    guard let metin, let v = try? JSONDecoder().decode(Veri.self, from: Data(metin.utf8)) else {
      return false
    }
    return v.gorev == gorev && (v.sira ?? 0) > sira
  }
}

/// Mim'in eklentiye bıraktıkları: `bildirim_adresi.dart`. `anahtar` yalnız bildirimleri açar.
struct EklentiAyari: Decodable {
  let sunucu: String
  let jeton: String
  let alan: String
  let nesil: String
  let anahtar: String
  let karsiAd: String?
  let gizli: Bool
  let odakta: Bool

  static func coz(_ veri: Data?) -> EklentiAyari? {
    veri.flatMap { try? JSONDecoder().decode(EklentiAyari.self, from: $0) }
  }
}

/// Sunucudan gelen bildirimin açılmış hâli; açılamıyorsa kurulmaz.
struct GelenHaber {
  let icerik: HaberIcerigi
  let sira: Int
  private let alan: String
  private let nesil: String
  private let kayit: String

  init?(_ gelen: [AnyHashable: Any], ayar: EklentiAyari) {
    // Biçim baytı, 12 bayt başlangıç, şifreli gövde, 16 bayt doğrulama.
    guard let alan = gelen["alan"] as? String, alan == ayar.alan,
      let nesil = gelen["nesil"] as? String,
      let sira = (gelen["sira"] as? String).flatMap(Int.init),
      let kayitMetni = gelen["kayit"] as? String, let kayit = base64UrlCoz(kayitMetni),
      let veri = (gelen["veri"] as? String).flatMap(base64UrlCoz),
      veri.count > 1 + 12 + 16, veri.first == 1,
      let anahtar = base64UrlCoz(ayar.anahtar), anahtar.count == 32,
      let alanBayt = UUID(uuidString: alan)?.uuid,
      let kutu = try? AES.GCM.SealedBox(combined: veri.dropFirst()),
      let acik = try? AES.GCM.open(
        kutu, using: SymmetricKey(data: anahtar),
        authenticating: withUnsafeBytes(of: alanBayt) { Data($0) } + kayit),
      let icerik = try? JSONDecoder().decode(HaberIcerigi.self, from: acik),
      icerik.tarih == nil || icerik.tarih.flatMap(gunCoz) != nil
    else { return nil }
    (self.icerik, self.sira) = (icerik, sira)
    (self.alan, self.nesil, self.kayit) = (alan, nesil, kayitMetni)
  }

  /// "Bu iş bu telefona ulaştı." Öbür değişiklikleri görmediği için yalnız bu işi söyler.
  func ulastiIstegi(_ ayar: EklentiAyari) -> URLRequest? {
    guard let adres = URL(string: "\(ayar.sunucu)/v1/alan/\(alan)/ulasti") else { return nil }
    var istek = URLRequest(url: adres)
    istek.httpMethod = "PUT"
    istek.setValue("2", forHTTPHeaderField: "X-Mim-Surum")
    istek.setValue("Bearer \(ayar.jeton)", forHTTPHeaderField: "Authorization")
    istek.setValue("application/json", forHTTPHeaderField: "Content-Type")
    istek.httpBody = try? JSONSerialization.data(withJSONObject: [
      "nesil": nesil, "sira": sira, "kayit": kayit,
    ])
    return istek
  }
}

extension Date {
  var milisaniye: Int64 { Int64((timeIntervalSince1970 * 1000).rounded()) }
}

private let ayrilmis = 16
private let araliklar: [TimeInterval] = [0, 600, 3600]
private let aylar = [
  "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim",
  "Kasım", "Aralık",
]

/// FNV-1a, 32 bit.
private func bildirimOzeti(_ s: String) -> UInt32 {
  let h = s.utf16.reduce(UInt32(0x811c_9dc5)) { ($0 ^ UInt32($1)) &* 0x0100_0193 }
  return h ^ (h >> 16)
}

private func kirpik(_ s: String) -> String { s.trimmingCharacters(in: .whitespacesAndNewlines) }

/// `2026-12-25`; takvimde olmayan gün `nil`.
private func gunCoz(_ iso: String) -> DateComponents? {
  guard let e = iso.wholeMatch(of: #/(\d{4})-(\d{2})-(\d{2})/#) else { return nil }
  let g = DateComponents(year: Int(e.1), month: Int(e.2), day: Int(e.3))
  return g.isValidDate(in: Calendar(identifier: .gregorian)) ? g : nil
}

/// `18:00`.
private func saatCoz(_ metin: String?) -> (Int, Int)? {
  guard let e = metin?.wholeMatch(of: #/(\d{2}):(\d{2})/#), let s = Int(e.1), let d = Int(e.2),
    s < 24, d < 60
  else { return nil }
  return (s, d)
}

private func base64UrlCoz(_ metin: String) -> Data? {
  let duz = metin.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
  return Data(base64Encoded: duz.padding(toLength: (duz.count + 3) / 4 * 4, withPad: "=", startingAt: 0))
}
