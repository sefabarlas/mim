import Foundation

/// Widget'taki bir iş; saatsizse `zaman` boştur.
struct WidgetIsi: Codable, Equatable {
  let kimlik: String
  let ad: String
  let zaman: String
  let geciken: Bool
}

/// Widget'ın `an`dan (ms) sonraki karenin anına kadar göstereceği.
struct WidgetKaresi: Codable, Equatable {
  let an: Double
  let alt: String
  let kisaAlt: String
  let isler: [WidgetIsi]

  var tarih: Date { Date(timeIntervalSince1970: an / 1000) }
}

/// Dart'ın yazdığı özet: `widget_ozeti.dart`. Burada hesap yapılmaz, yalnız kare seçilir.
struct WidgetOzeti: Codable, Equatable {
  let surum: Int
  let gizli: Bool
  let bitis: Double
  let kareler: [WidgetKaresi]

  var bitisTarihi: Date { Date(timeIntervalSince1970: bitis / 1000) }

  /// Okunamayan veya başka sürümün yazdığı özet yok sayılır.
  static func coz(_ veri: Data?) -> WidgetOzeti? {
    guard let veri, let ozet = try? JSONDecoder().decode(WidgetOzeti.self, from: veri),
      ozet.surum == 1
    else { return nil }
    return ozet
  }

  /// `simdi` gösterilecek kare; özet eskidiyse `nil`.
  func kare(_ simdi: Date) -> WidgetKaresi? {
    simdi >= bitisTarihi ? nil : kareler.last { $0.tarih <= simdi }
  }
}

/// WidgetKit'in `date` anında göstereceği; `kare` yoksa boş hâl.
struct WidgetGirisi: Equatable {
  let date: Date
  let kare: WidgetKaresi?
  let gizli: Bool
}

/// Bütün kareler ve özet eskiyince gösterilecek boş hâl.
func zamanCizelgesi(_ ozet: WidgetOzeti?, simdi: Date) -> [WidgetGirisi] {
  guard let ozet, simdi < ozet.bitisTarihi else {
    return [WidgetGirisi(date: simdi, kare: nil, gizli: ozet?.gizli ?? false)]
  }
  let sonraki = ozet.kareler.filter { $0.tarih > simdi }
  return [WidgetGirisi(date: simdi, kare: ozet.kare(simdi), gizli: ozet.gizli)]
    + sonraki.map { WidgetGirisi(date: $0.tarih, kare: $0, gizli: ozet.gizli) }
    + [WidgetGirisi(date: ozet.bitisTarihi, kare: nil, gizli: ozet.gizli)]
}

/// Kilit ekranındaki dikdörtgenin iki satırı ve dokununca açılacak yer.
struct KilitYazisi: Equatable {
  let ust: String
  let alt: String
  let istek: String
}

func kilitYazisi(_ kare: WidgetKaresi?, gizli: Bool) -> KilitYazisi {
  guard let kare else {
    return KilitYazisi(ust: "Mim", alt: Metin.ozetYok, istek: Istek.yaz)
  }
  guard let ilk = kare.isler.first else {
    return KilitYazisi(ust: Metin.bugun, alt: Metin.isYok, istek: Istek.bugun)
  }
  if gizli { return KilitYazisi(ust: Metin.bugun, alt: kare.alt, istek: Istek.bugun) }
  return KilitYazisi(
    ust: ilk.zaman.isEmpty ? Metin.bugun : ilk.zaman, alt: ilk.ad, istek: Istek.gorev(ilk.kimlik))
}

/// Widget metinleri; Android'dekilerle aynıdır (`values/strings.xml`).
enum Metin {
  static let bugun = "Bugün"
  static let gorevEkle = "Görev ekle"
  static let aciklama = "Bugünün ilk işleri ve görev ekleme düğmesi"
  static let isYok = "Bugün için iş yok"
  static let ozetYok = "Aklında ne var?"
}
