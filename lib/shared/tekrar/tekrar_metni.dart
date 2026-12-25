import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Tekrarın adı: "Her pazartesi", "Her 3 ay", "Bitince 3 gün sonra".
String tekrarMetni(Tekrar t) {
  final her = t.aralik == 1 ? 'Her' : 'Her ${t.aralik}';
  return switch (t) {
    BitinceTekrar(:final birim, :final aralik) =>
      'Bitince $aralik ${birim.ad} sonra',
    GunlukTekrar() => '$her gün',
    HaftalikTekrar.isGunu => 'Her iş günü',
    HaftalikTekrar.haftaSonu => 'Her hafta sonu',
    HaftalikTekrar(aralik: 1, :final gunler) => 'Her ${_gunler(gunler)}',
    HaftalikTekrar(gunler: [_]) => '$her hafta',
    HaftalikTekrar(:final gunler) => '$her hafta, ${_gunler(gunler)}',
    AylikTekrar(aralik: 1, gun: null) => 'Ayın son günü',
    AylikTekrar(gun: null) => '$her ay, son gün',
    AylikTekrar() => '$her ay',
    YillikTekrar() => '$her yıl',
  };
}

/// "pazartesi, çarşamba ve cuma".
String _gunler(List<int> gunler) {
  final adlar = [for (final g in gunler) gunAdlari[g - 1].toLowerCase()];
  final son = adlar.removeLast();
  return adlar.isEmpty ? son : '${adlar.join(', ')} ve $son';
}

/// "Ayın 24’ü", okunuşuna göre.
String ayinGunu(int gun) {
  final ek = switch (gun) {
    30 => 'u',
    20 => 'si',
    10 => 'u',
    _ => switch (gun % 10) {
      2 || 7 => 'si',
      3 || 4 => 'ü',
      6 => 'sı',
      9 => 'u',
      _ => 'i',
    },
  };
  return 'Ayın $gun’$ek';
}

/// Sıradaki günler, yinelenen ay ve yıl yazılmadan: "24, 27, 30 Ara",
/// "24 Ara 2026, 2027, 2028".
String gunDizisi(List<Gun> gunler) {
  String ay(Gun g) => ayAdlari[g.ay - 1].substring(0, 3);
  final ilk = gunler.first;
  if (gunler.any((g) => (g.yil - ilk.yil) * 12 + g.ay - ilk.ay >= 12)) {
    final ayniGun = gunler.every((g) => g.ay == ilk.ay && g.gun == ilk.gun);
    return [
      for (final (i, g) in gunler.indexed)
        if (ayniGun && i > 0) '${g.yil}' else '${g.gun} ${ay(g)} ${g.yil}',
    ].join(', ');
  }
  return [
    for (final (i, g) in gunler.indexed)
      if (i + 1 < gunler.length && gunler[i + 1].ay == g.ay)
        '${g.gun}'
      else
        '${g.gun} ${ay(g)}',
  ].join(', ');
}
