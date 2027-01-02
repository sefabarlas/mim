/// Kaydın kendi satırı: kalıcı silindiği veya silindikten sonra geri geldiği.
const isaretAlani = '';

/// Bütün tercihlerin tek kaydı.
const ayarKaydi = 'ayar';

/// Eşitlenen türler, gönderilme sırasıyla: bağlanılan kayıt önce gider.
const esitlenenTurler = [
  'liste',
  'etiket',
  'gorev',
  'alt_gorev',
  'ek',
  'ortaklik',
  'cihaz',
  'ayar',
  'tasindi',
];

/// Kişisel alandaki türlerin sütunları ve eşitlenen alanları.
///
/// Birbirine bağlı sütunlar tek alandır: tarih, saat ve tekrar ayrı ayrı
/// birleşirse tarihi olmayan ama tekrarlayan bir görev çıkabilir.
const Map<String, Map<String, String>> esitlenenAlanlar = {
  'liste': {'ad': 'ad', 'renk': 'renk', 'sira': 'sira'},
  'etiket': {'ad': 'ad', 'renk': 'renk'},
  'gorev': {
    'ad': 'ad',
    'not_metni': 'not',
    'sira': 'sira',
    'oncelik': 'oncelik',
    'liste': 'liste',
    // `gorev_etiket` tablosu, görevin tek alanı olarak gider.
    'etiketler': 'etiketler',
    'tamamlanma': 'tamamlanma',
    'silinme': 'silinme',
    'tarih': 'zaman',
    'saat': 'zaman',
    'tekrar': 'zaman',
    'seri': 'zaman',
    'seri_tarih': 'zaman',
    'seri_saat': 'zaman',
  },
  'alt_gorev': {
    'gorev': 'gorev',
    'ad': 'ad',
    'sira': 'sira',
    'tamamlanma': 'tamamlanma',
  },
  'cihaz': {'ad': 'ad'},
  'ayar': {'tercihler': 'tercihler'},
  // Ortak işteki etiketlerin veya ortak listenin sıran; karşı taraf görmez.
  'ek': {'kayit': 'kayit', 'etiketler': 'etiketler', 'sira': 'sira'},
  // Ortak alanın anahtarı ve durumu; kişinin bütün telefonları ortak listeyi
  // bununla açar.
  'ortaklik': {
    'alan': 'alan',
    'anahtar': 'anahtar',
    'uye': 'uye',
    'davet': 'davet',
    'durum': 'durum',
    'haber': 'haber',
  },
  // Ortak liste bu hesapta kişisele alındı.
  'tasindi': {'an': 'an'},
};

/// Ortak alandaki türlerin sütunları ve alanları.
final Map<String, Map<String, String>> ortakAlanlar = {
  // Kişinin yazdığı ad; iki kişinin de bir kaydı olur.
  'uye': const {'ad': 'ad'},
  // `son`: liste ortaklıktan çıktı (`kisisel`) veya silindi (`listesiz`).
  'liste': const {'ad': 'ad', 'renk': 'renk', 'son': 'son'},
  'gorev': {...esitlenenAlanlar['gorev']!, 'yapacak': 'yapacak'}
    ..remove('etiketler'),
  'alt_gorev': esitlenenAlanlar['alt_gorev']!,
};

/// Kaydın durduğu alan; sırası `ortak` sütununun değeridir.
enum Yer {
  /// Kişinin kendi telefonları arasında.
  kisisel,

  /// İki kişi arasında.
  ortak;

  /// `ortak` sütunundan.
  factory sutundan({required bool ortak}) => ortak ? Yer.ortak : Yer.kisisel;

  /// Buradaki türler, gönderilme sırasıyla.
  Iterable<String> get turler =>
      this == ortak ? ortakAlanlar.keys : esitlenenTurler;

  /// [tur]ün buradaki sütunları ve alanları.
  Map<String, String> alanlar(String tur) =>
      (this == ortak ? ortakAlanlar : esitlenenAlanlar)[tur]!;
}
