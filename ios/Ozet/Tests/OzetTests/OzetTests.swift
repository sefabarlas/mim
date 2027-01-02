import XCTest

@testable import Ozet

final class OzetTests: XCTestCase {
  private let metin = """
    {"surum":1,"gizli":true,"bitis":400000,"kareler":[
      {"an":100000,"alt":"2 iş, 1 geciken","kisaAlt":"1 geciken","isler":[
        {"kimlik":"k1","ad":"Ayşe’yi ara","zaman":"15:00","geciken":false},
        {"kimlik":"k2","ad":"fatura","zaman":"Dün","geciken":true}]},
      {"an":200000,"alt":"1 iş","kisaAlt":"1 iş","isler":[
        {"kimlik":"k1","ad":"Ayşe’yi ara","zaman":"15:00","geciken":false}]},
      {"an":300000,"alt":"","kisaAlt":"","isler":[]}]}
    """

  private func an(_ saniye: Double) -> Date { Date(timeIntervalSince1970: saniye) }

  func testKareler() throws {
    let ozet = try XCTUnwrap(WidgetOzeti.coz(Data(metin.utf8)))
    XCTAssertTrue(ozet.gizli)
    XCTAssertEqual(ozet.kare(an(199))?.alt, "2 iş, 1 geciken")
    XCTAssertEqual(ozet.kare(an(199))?.kisaAlt, "1 geciken")
    XCTAssertEqual(
      ozet.kare(an(199))?.isler.last,
      WidgetIsi(kimlik: "k2", ad: "fatura", zaman: "Dün", geciken: true))
    XCTAssertEqual(ozet.kare(an(300))?.isler, [])
    XCTAssertNil(ozet.kare(an(99)))
    XCTAssertNil(ozet.kare(an(400)))
  }

  func testZamanCizelgesiSimdidenBaslarVeBosBiter() throws {
    let ozet = try XCTUnwrap(WidgetOzeti.coz(Data(metin.utf8)))
    let girisler = zamanCizelgesi(ozet, simdi: an(250))
    XCTAssertEqual(girisler.map(\.date), [an(250), an(300), an(400)])
    XCTAssertEqual(girisler.map { $0.kare?.alt }, ["1 iş", "", nil])
    XCTAssertEqual(girisler.map(\.gizli), [true, true, true])
  }

  func testOzetYoksaVeyaEskiyseTekBosGiris() throws {
    XCTAssertEqual(zamanCizelgesi(nil, simdi: an(5)), [WidgetGirisi(date: an(5), kare: nil, gizli: false)])
    let ozet = try XCTUnwrap(WidgetOzeti.coz(Data(metin.utf8)))
    XCTAssertEqual(zamanCizelgesi(ozet, simdi: an(400)).map(\.date), [an(400)])
    XCTAssertNil(zamanCizelgesi(ozet, simdi: an(900))[0].kare)
  }

  func testMikrofonYalnizOzetVarDerseCizilir() throws {
    let eski = try XCTUnwrap(WidgetOzeti.coz(Data(metin.utf8)))
    XCTAssertEqual(zamanCizelgesi(eski, simdi: an(150)).map(\.ses), [false, false, false, false])
    let yeni = metin.replacingOccurrences(of: #""gizli""#, with: #""ses":true,"gizli""#)
    let ozet = try XCTUnwrap(WidgetOzeti.coz(Data(yeni.utf8)))
    XCTAssertEqual(zamanCizelgesi(ozet, simdi: an(150)).map(\.ses), [true, true, true, true])
    XCTAssertEqual(zamanCizelgesi(ozet, simdi: an(900)).map(\.ses), [true])
    XCTAssertEqual(zamanCizelgesi(nil, simdi: an(5)).map(\.ses), [false])
  }

  func testOkunamayanOzetYokSayilir() {
    for bozuk in ["", "{", "[]", #"{"surum":1}"#, metin.replacingOccurrences(of: #""surum":1"#, with: #""surum":2"#)] {
      XCTAssertNil(WidgetOzeti.coz(Data(bozuk.utf8)))
    }
    XCTAssertNil(WidgetOzeti.coz(nil))
  }

  func testDavetinIstegiBaglantininKendisidir() throws {
    for metin in ["https://ornek.test/davet/no#gizli", "com.sefabarlas.mim://davet/no/gizli"] {
      XCTAssertEqual(Istek.coz(try XCTUnwrap(URL(string: metin))), metin)
    }
    for metin in ["https://ornek.test/baska#x", "com.sefabarlas.mim://baska", "com.ornek://davet/no"] {
      XCTAssertNil(Istek.coz(try XCTUnwrap(URL(string: metin))))
    }
  }

  func testAdres() throws {
    for istek in [Istek.yaz, Istek.sesle, Istek.bugun, Istek.gorev("01JF-a_b")] {
      XCTAssertEqual(Istek.coz(try XCTUnwrap(Istek.adres(istek))), istek)
    }
    XCTAssertNil(Istek.coz(try XCTUnwrap(URL(string: "https://ornek.com/yaz"))))
  }

  func testKilitEkranindaAdGizlenir() throws {
    let ozet = try XCTUnwrap(WidgetOzeti.coz(Data(metin.utf8)))
    let kare = ozet.kare(an(150))
    XCTAssertEqual(kilitYazisi(kare, gizli: false), KilitYazisi(ust: "15:00", alt: "Ayşe’yi ara", istek: "gorev/k1"))
    XCTAssertEqual(kilitYazisi(kare, gizli: true), KilitYazisi(ust: "Bugün", alt: "2 iş, 1 geciken", istek: "bugun"))
    XCTAssertEqual(
      kilitYazisi(ozet.kare(an(350)), gizli: false),
      KilitYazisi(ust: "Bugün", alt: "Bugün için iş yok", istek: "bugun"))
    XCTAssertEqual(kilitYazisi(nil, gizli: true), KilitYazisi(ust: "Mim", alt: "Aklında ne var?", istek: "yaz"))
    let saatsiz = WidgetKaresi(
      an: 0, alt: "1 iş", kisaAlt: "1 iş",
      isler: [WidgetIsi(kimlik: "k", ad: "yedekle", zaman: "", geciken: false)])
    XCTAssertEqual(kilitYazisi(saatsiz, gizli: false).ust, "Bugün")
  }

  /// App Group kaydı yokken yazmak ve okumak sessizce geçilir.
  func testKlasorYoksa() throws {
    XCTAssertNoThrow(try OzetDosyasi.yaz("{}", klasor: nil))
    XCTAssertNil(OzetDosyasi.oku(klasor: nil))
  }

  func testYazilanOkunurVeYedegeGirmez() throws {
    let kok = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: kok, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: kok) }
    try OzetDosyasi.yaz(metin, klasor: kok)
    try OzetDosyasi.yaz(metin, klasor: kok)
    XCTAssertEqual(OzetDosyasi.oku(klasor: kok)?.gizli, true)
    let widget = kok.appendingPathComponent("widget")
    XCTAssertEqual(try widget.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
  }
}
