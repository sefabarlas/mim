import 'package:mim/shared/zaman/gun_saati.dart';

/// Günün bölümü.
enum GunBolumu {
  /// "sabah"
  sabah('sabah'),

  /// "öğlen"
  oglen('öğlen'),

  /// "akşam"
  aksam('akşam'),

  /// "gece"
  gece('gece');

  new(this.ad);

  /// Cümlede geçen küçük harfli adı.
  final String ad;

  /// [sozcuk] bir gün bölümüyse o bölüm.
  static GunBolumu? bul(String sozcuk) {
    for (final b in values) {
      if (b.ad == sozcuk) return b;
    }
    return null;
  }
}

/// Günün bölümlerinin saatleri; "yarın akşam" yazılınca kullanılır.
final class GunBolumleri {
  /// Verilmeyen bölüm varsayılan saatini alır.
  const new({
    this.sabah = const GunSaati(9, 0),
    this.oglen = const GunSaati(12, 30),
    this.aksam = const GunSaati(19, 0),
    this.gece = const GunSaati(22, 0),
  });

  /// Sabah.
  final GunSaati sabah;

  /// Öğlen.
  final GunSaati oglen;

  /// Akşam.
  final GunSaati aksam;

  /// Gece.
  final GunSaati gece;

  /// [bolum] için ayarlı saat.
  GunSaati saati(GunBolumu bolum) => switch (bolum) {
    GunBolumu.sabah => sabah,
    GunBolumu.oglen => oglen,
    GunBolumu.aksam => aksam,
    GunBolumu.gece => gece,
  };
}
