/// Hatırlatmanın gelmesi için telefonda açık olması gereken ayar.
enum Izin {
  /// Bildirim gösterme.
  bildirim,

  /// Tam dakikasında alarm kurma.
  alarm,

  /// Pilde "Kısıtlama yok".
  pil,

  /// Xiaomi'de otomatik başlatma.
  otomatikBaslatma,
}

/// Bu telefonda gereken ayarlar, istenme sırasıyla, ve hangilerinin açık
/// olduğu. iPhone'da bir, Android'de üç, Xiaomi'de dört ayar vardır.
extension type const Izinler(Map<Izin, bool> _acik) {
  /// Gereken ayarlar.
  Iterable<Izin> get gerekenler => _acik.keys;

  /// [izin] açık mı.
  bool acik(Izin izin) => _acik[izin] ?? true;

  /// Kapalı ilk ayar; hepsi açıksa `null`.
  Izin? get eksik =>
      _acik.entries.where((e) => !e.value).map((e) => e.key).firstOrNull;
}
