import XCTest

@testable import Ozet

/// Dart'ın ürettiğiyle aynı olduğu, `haber_ornekleri_test.dart` ile ortak dosyadan denetlenir.
final class HaberTests: XCTestCase {
  private struct Dosya: Decodable {
    let bildirimAnahtari: String
    let alan: String
    let dilim: String
    let ornekler: [Ornek]
  }

  private struct Ornek: Decodable {
    struct Kurulan: Decodable, Equatable {
      let no: Int
      let an: Int64
      let baslik: String
      let veri: String
    }

    let icerik: HaberIcerigi
    let simdi: Double
    let gizli: Bool
    let odakta: Bool
    let karsiAd: String?
    let kayit: String
    let veri: String
    let no: Int
    let baslik: String
    let govde: String?
    let hatirlatmalar: [Kurulan]

    var an: Date { Date(timeIntervalSince1970: simdi / 1000) }
  }

  private var dosya: Dosya!
  private var takvim = Calendar(identifier: .gregorian)

  override func setUpWithError() throws {
    let kok = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../../..")
    dosya = try JSONDecoder().decode(
      Dosya.self,
      from: Data(
        contentsOf: kok.appending(path: "test/features/esitleme/ornekler/haber.json")))
    takvim.timeZone = try XCTUnwrap(TimeZone(identifier: dosya.dilim))
  }

  private func ayar(gizli: Bool = false, odakta: Bool = false, karsiAd: String? = nil)
    -> EklentiAyari
  {
    EklentiAyari(
      sunucu: "https://mim.ornek.test", jeton: "j", alan: dosya.alan, nesil: "n",
      anahtar: dosya.bildirimAnahtari, karsiAd: karsiAd, gizli: gizli, odakta: odakta)
  }

  private func gelen(_ o: Ornek) -> [AnyHashable: Any] {
    [
      "tur": "is", "alan": dosya.alan, "nesil": "n", "kayit": o.kayit, "sira": "7",
      "veri": o.veri, "aps": ["alert": "x"],
    ]
  }

  func testOrnekler() throws {
    XCTAssertFalse(dosya.ornekler.isEmpty)
    for o in dosya.ornekler {
      let ayar = ayar(gizli: o.gizli, odakta: o.odakta, karsiAd: o.karsiAd)
      let h = try XCTUnwrap(GelenHaber(gelen(o), ayar: ayar), o.icerik.gorev)
      XCTAssertEqual(h.icerik, o.icerik)
      XCTAssertEqual(h.sira, 7)
      XCTAssertEqual(h.icerik.no, o.no)
      XCTAssertEqual(h.icerik.baslik(karsiAd: o.karsiAd), o.baslik)
      XCTAssertEqual(h.icerik.govde(simdi: o.an, takvim: takvim, gizli: o.gizli), o.govde)
      let veri = try XCTUnwrap(
        JSONSerialization.jsonObject(with: Data(h.icerik.veri(simdi: o.an, sira: 7).utf8))
          as? [String: Any])
      XCTAssertEqual(veri["tur"] as? String, o.icerik.tur == .verildi ? "verildi" : "haber")
      XCTAssertEqual(veri["gorev"] as? String, o.icerik.gorev)
      XCTAssertEqual(veri["sira"] as? Int, 7)
      let kurulan = h.icerik.hatirlatmalar(
        simdi: o.an, takvim: takvim, gizli: o.gizli, odakta: o.odakta, sira: 7)
      XCTAssertEqual(
        kurulan.map {
          Ornek.Kurulan(no: $0.no, an: $0.an.milisaniye, baslik: $0.baslik, veri: $0.veri)
        }, o.hatirlatmalar)
    }
  }

  /// Apple sırayı bozabilir; eski haber yeni saatin hatırlatmasını geri almaz.
  func testYeniHaberVarken() throws {
    let o = dosya.ornekler[0].icerik
    let saat = o.veri(simdi: Date(), sira: 6)
    let kurulan = try XCTUnwrap(
      o.hatirlatmalar(
        simdi: .distantPast, takvim: takvim, gizli: false, odakta: false, sira: 6
      ).first).veri
    for veri in [saat, kurulan] {
      XCTAssertTrue(yenisiVar([nil, "bozuk", veri], gorev: o.gorev, sira: 5))
      XCTAssertFalse(yenisiVar([veri], gorev: o.gorev, sira: 6))
      XCTAssertFalse(yenisiVar([veri], gorev: "baska", sira: 5))
    }
    let mimin = #"{"tur":"gorev","gorev":"\#(o.gorev)","an":1,"kesin":true,"odakta":false}"#
    XCTAssertFalse(yenisiVar([mimin], gorev: o.gorev, sira: 0))
  }

  func testAcilamayan() throws {
    let o = dosya.ornekler[0]
    XCTAssertNotNil(GelenHaber(gelen(o), ayar: ayar()))
    let bozuklar: [(String, Any?)] = [
      ("alan", "0193f5a0-0000-7000-8000-0000000000ab"), ("veri", nil), ("veri", "AQ"),
      ("veri", "!"), ("kayit", dosya.ornekler[1].kayit), ("sira", "x"), ("sira", nil),
      ("veri", "Ag" + o.veri.dropFirst(2)), ("veri", String(o.veri.dropLast(2)) + "AA"),
    ]
    for (anahtar, deger) in bozuklar {
      var g = gelen(o)
      g[anahtar] = deger
      XCTAssertNil(GelenHaber(g, ayar: ayar()), "\(anahtar) \(String(describing: deger))")
    }
  }

  /// Saati değişen işin eski hatırlatmaları kalkar. Tekrarlayanın sonraki seferlerini Mim kurar; o
  /// uyanana kadar dururlar.
  func testKalkacaklar() {
    let g = "0193f5a0-1111-7000-8000-000000000001"
    func istek(_ no: Int, _ gorev: String, _ an: Int64, tur: String = "gorev") -> KuruluBildirim {
      KuruluBildirim(
        kimlik: "\(no)", veri: #"{"tur":"\#(tur)","gorev":"\#(gorev)","an":\#(an),"kesin":true}"#)
    }
    let saat: Int64 = 3_600_000
    let gun = 24 * saat
    let kurulu = [
      istek(17, g, gun + saat / 6), istek(18, g, gun + saat),
      istek(20, g, 2 * gun), istek(21, g, 2 * gun + saat / 6),
      istek(24, "baska", gun), istek(28, g, gun, tur: "verildi"),
      KuruluBildirim(kimlik: "5", veri: "bozuk"), KuruluBildirim(kimlik: "6", veri: nil),
    ]
    XCTAssertEqual(eskiHatirlatmalar(kurulu, gorev: g), ["17", "18"])
    XCTAssertEqual(eskiHatirlatmalar([], gorev: g), [])
  }

  func testAyar() throws {
    let metin = """
      {"sunucu":"https://mim.ornek.test:8443","jeton":"j","alan":"a","nesil":"n","anahtar":"k",\
      "gizli":true,"odakta":false}
      """
    let a = try XCTUnwrap(EklentiAyari.coz(Data(metin.utf8)))
    XCTAssertTrue(a.gizli)
    XCTAssertNil(a.karsiAd)
    XCTAssertNil(EklentiAyari.coz(nil))
    XCTAssertNil(EklentiAyari.coz(Data("{}".utf8)))
  }

  /// "Ulaştı", yalnız açılan iş için.
  func testUlastiIstegi() throws {
    let o = dosya.ornekler[0]
    let h = try XCTUnwrap(GelenHaber(gelen(o), ayar: ayar()))
    let istek = try XCTUnwrap(h.ulastiIstegi(ayar()))
    XCTAssertEqual(
      istek.url?.absoluteString, "https://mim.ornek.test/v1/alan/\(dosya.alan)/ulasti")
    XCTAssertEqual(istek.httpMethod, "PUT")
    XCTAssertEqual(istek.value(forHTTPHeaderField: "Authorization"), "Bearer j")
    XCTAssertEqual(istek.value(forHTTPHeaderField: "X-Mim-Surum"), "2")
    XCTAssertEqual(istek.value(forHTTPHeaderField: "Content-Type"), "application/json")
    let govde = try XCTUnwrap(
      JSONSerialization.jsonObject(with: istek.httpBody ?? Data()) as? [String: Any])
    XCTAssertEqual(govde["nesil"] as? String, "n")
    XCTAssertEqual(govde["sira"] as? Int, 7)
    XCTAssertEqual(govde["kayit"] as? String, o.kayit)
  }
}
