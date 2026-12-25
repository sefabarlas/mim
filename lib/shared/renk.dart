import 'package:material_ui/material_ui.dart' show Color;
import 'package:mim/shared/tema/mim_theme.dart';

/// Liste ve etiket noktalarının renkleri, seçim sayfasındaki sırayla. Anlamı ad
/// taşır, renk yalnız göz hafızası içindir.
enum Renk {
  /// Deniz.
  deniz('Deniz'),

  /// Gök.
  gok('Gök'),

  /// Mor.
  mor('Mor'),

  /// Kiraz.
  kiraz('Kiraz'),

  /// Kiremit.
  kiremit('Kiremit'),

  /// Bal.
  bal('Bal'),

  /// Çam.
  cam('Çam'),

  /// Gri; renk seçilmemiş.
  gri('Gri');

  new(this.metin);

  /// Veritabanındaki adından; bilinmeyen ad gridir.
  factory adla(String ad) => values.asNameMap()[ad] ?? gri;

  /// Ekran okuyucunun okuduğu ad.
  final String metin;

  /// Temadaki karşılığı.
  Color tema(MimRenkler r) => switch (this) {
    deniz => r.renkDeniz,
    gok => r.renkGok,
    mor => r.renkMor,
    kiraz => r.renkKiraz,
    kiremit => r.renkKiremit,
    bal => r.renkBal,
    cam => r.renkCam,
    gri => r.renkGri,
  };
}
