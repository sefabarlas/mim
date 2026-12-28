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
  'cihaz',
  'ayar',
];

/// Her türün sütunları ve eşitlenen alanları.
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
};
