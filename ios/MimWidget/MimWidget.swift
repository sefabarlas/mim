import SwiftUI
import WidgetKit

@main
struct MimWidgetlari: WidgetBundle {
  var body: some Widget {
    BugunWidget()
    GorevEkleWidget()
  }
}

/// Bugünün ilk işleri; ana ekranda küçük ve orta, kilit ekranında dikdörtgen.
struct BugunWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "bugun", provider: OzetSaglayici()) { giris in
      BugunGorunumu(giris: giris)
    }
    .configurationDisplayName(Metin.bugun)
    .description(Metin.aciklama)
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    .contentMarginsDisabled()
  }
}

/// Kilit ekranındaki yuvarlak "Görev ekle".
struct GorevEkleWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "gorevEkle", provider: OzetSaglayici()) { _ in
      GorevEkleGorunumu()
    }
    .configurationDisplayName(Metin.gorevEkle)
    .description("Yazma alanını açar")
    .supportedFamilies([.accessoryCircular])
  }
}

extension WidgetGirisi: TimelineEntry {}

struct OzetSaglayici: TimelineProvider {
  func placeholder(in context: Context) -> WidgetGirisi { .ornek }

  func getSnapshot(in context: Context, completion: @escaping (WidgetGirisi) -> Void) {
    completion(context.isPreview ? .ornek : girisler()[0])
  }

  /// Bütün kareler birden verilir; görev değişince uygulama yeniden ister.
  func getTimeline(
    in context: Context, completion: @escaping (Timeline<WidgetGirisi>) -> Void
  ) {
    completion(Timeline(entries: girisler(), policy: .never))
  }

  private func girisler() -> [WidgetGirisi] {
    zamanCizelgesi(OzetDosyasi.oku(klasor: OzetDosyasi.klasor), simdi: .now)
  }
}

extension WidgetGirisi {
  /// Widget seçilirken görünen örnek; işler tuvaldekilerdir.
  static let ornek = WidgetGirisi(
    date: .now,
    kare: WidgetKaresi(
      an: 0, alt: "5 iş, 1 geciken", kisaAlt: "1 geciken",
      isler: [
        WidgetIsi(kimlik: "1", ad: "Ayşe’yi ara", zaman: "15:00", geciken: false),
        WidgetIsi(kimlik: "2", ad: "Elektrik faturasını öde", zaman: "Dün", geciken: true),
        WidgetIsi(kimlik: "3", ad: "Market alışverişi", zaman: "18:30", geciken: false),
      ]),
    gizli: false)
}
