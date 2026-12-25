import 'package:meta/meta.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Takvim günü: saati ve saat dilimi yoktur.
@immutable
final class Gun implements Comparable<Gun> {
  /// Yıl, ay ve ayın gününden kurar. Var olan bir gün olmalıdır; dışarıdan
  /// gelen metin için [Gun.coz] kullanılır.
  const new(this.yil, this.ay, this.gun);

  /// [an] zamanının telefondaki günü.
  factory an(DateTime an) {
    assert(!an.isUtc, 'Gün, telefonun yerel zamanından alınır');
    return Gun(an.year, an.month, an.day);
  }

  /// `2026-12-24` biçimini okur; başka biçimde veya takvimde olmayan günde
  /// [FormatException] atar.
  factory coz(String iso) {
    if (_bicim.hasMatch(iso)) {
      final [yil, ay, gun] = iso.split('-').map(int.parse).toList();
      final sonuc = Gun(yil, ay, gun);
      // DateTime 30 Şubat'ı 2 Mart yapar; değişmediyse gün gerçektir.
      if (sonuc.ekle(0) == sonuc) return sonuc;
    }
    throw FormatException('Tarih değil', iso);
  }

  static final _bicim = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Yıl.
  final int yil;

  /// Ay, 1–12.
  final int ay;

  /// Ayın günü, 1–31.
  final int gun;

  // Yaz saati günü 23 veya 25 saat yapmasın diye hesap UTC'de yapılır.
  DateTime get _utc => DateTime.utc(yil, ay, gun);

  /// [gunSayisi] gün sonrası; eksi değer geriye gider.
  Gun ekle(int gunSayisi) {
    final d = DateTime.utc(yil, ay, gun + gunSayisi);
    return Gun(d.year, d.month, d.day);
  }

  /// [once] gününden bu yana geçen gün sayısı.
  int farki(Gun once) => _utc.difference(once._utc).inDays;

  /// Bu günün [saat] anı, telefonun bulunduğu yerin saatiyle.
  DateTime saatte(GunSaati saat) =>
      DateTime(yil, ay, gun, saat.saat, saat.dakika);

  /// Haftanın günü: pazartesi 1, pazar 7.
  int get haftaGunu => _utc.weekday;

  /// `2026-12-24` biçimi.
  String get iso => [
    '$yil'.padLeft(4, '0'),
    '$ay'.padLeft(2, '0'),
    '$gun'.padLeft(2, '0'),
  ].join('-');

  @override
  int compareTo(Gun other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) =>
      other is Gun && other.yil == yil && other.ay == ay && other.gun == gun;

  @override
  int get hashCode => Object.hash(yil, ay, gun);

  @override
  String toString() => iso;
}
