/// Görevin önceliği; saatsiz görevlerin sırasını belirler.
enum Oncelik {
  /// Öncelik verilmemiş.
  yok,

  /// Düşük.
  dusuk,

  /// Orta.
  orta,

  /// Yüksek.
  yuksek;

  /// Ekrandaki adı.
  String get metin => switch (this) {
    yok => 'Yok',
    dusuk => 'Düşük',
    orta => 'Orta',
    yuksek => 'Yüksek',
  };
}
