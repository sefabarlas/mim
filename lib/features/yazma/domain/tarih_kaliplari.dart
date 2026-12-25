import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Eşleşen kalıp: kaç sözcük tuttuğu ve hangi günü gösterdiği.
typedef TarihEslesmesi = ({int uzunluk, Gun gun});

final List<String> _aylar = [for (final ad in ayAdlari) kucult(ad)];
final List<String> _gunler = [for (final ad in gunAdlari) kucult(ad)];

final _gunSayisi = RegExp(r'^\d{1,3}$');
final _ayinGunu = RegExp(r'^\d{1,2}$');
final _yil = RegExp(r'^\d{4}$');

/// "15’inde", "2'sinde", "28inde".
final _gununde = RegExp(r"^(\d{1,2})['’‘]?s?[iıuü]n[dt][ea]$");

/// Küçük harfli [s] sözcüklerinin başındaki en uzun tarih kalıbı. [bagli]
/// ise "3 gün sonra" başka bir günden sayılır ("ameliyattan 3 gün sonra") ve
/// eşleşmez.
TarihEslesmesi? tarihEsle(List<String> s, Gun bugun, {bool bagli = false}) {
  TarihEslesmesi? enUzun;
  for (final kalip in [
    _yakinGun,
    _haftaninGunu,
    _gelecekHafta,
    if (!bagli) _gunSonra,
    _ayVeGun,
    _ayinGunundeki,
  ]) {
    final e = kalip(s, bugun);
    if (e != null && e.uzunluk > (enUzun?.uzunluk ?? 0)) enUzun = e;
  }
  return enUzun;
}

/// "bugün", "yarın", "öbür gün"; "bu akşam" içindeki "bu" da bugündür.
TarihEslesmesi? _yakinGun(List<String> s, Gun bugun) => switch (s) {
  ['bugün', ...] => (uzunluk: 1, gun: bugun),
  ['yarın', ...] => (uzunluk: 1, gun: bugun.ekle(1)),
  ['öbür', 'gün', ...] => (uzunluk: 2, gun: bugun.ekle(2)),
  ['bu', final b, ...] when GunBolumu.bul(b) != null => (
    uzunluk: 1,
    gun: bugun,
  ),
  _ => null,
};

/// "cuma", "cuma günü": bugünden sonraki ilk o gün.
TarihEslesmesi? _haftaninGunu(List<String> s, Gun bugun) {
  final ad = _gunAdi(s);
  if (ad == null) return null;
  final fark = (ad.sira - bugun.haftaGunu) % 7;
  return (uzunluk: ad.uzunluk, gun: bugun.ekle(fark == 0 ? 7 : fark));
}

/// "haftaya", "gelecek hafta": gelecek takvim haftasının pazartesisi; ardından
/// gün adı gelirse o haftanın o günü. "haftaya bugün" yedi gün sonrasıdır.
TarihEslesmesi? _gelecekHafta(List<String> s, Gun bugun) {
  final bas = switch (s) {
    ['haftaya', ...] => 1,
    ['gelecek', 'hafta', ...] => 2,
    _ => 0,
  };
  if (bas == 0) return null;

  final kalan = s.sublist(bas);
  if (kalan case ['bugün', ...]) return (uzunluk: bas + 1, gun: bugun.ekle(7));

  final pazartesi = bugun.ekle(8 - bugun.haftaGunu);
  final ad = _gunAdi(kalan);
  return ad == null
      ? (uzunluk: bas, gun: pazartesi)
      : (uzunluk: bas + ad.uzunluk, gun: pazartesi.ekle(ad.sira - 1));
}

/// "3 gün sonra".
TarihEslesmesi? _gunSonra(List<String> s, Gun bugun) {
  if (s case [final sayi, 'gün', 'sonra', ...] when _gunSayisi.hasMatch(sayi)) {
    final n = int.parse(sayi);
    if (n > 0) return (uzunluk: 3, gun: bugun.ekle(n));
  }
  return null;
}

/// "5 ocak", "5 ocak 2028". Yıl yoksa geçmemiş ilk 5 ocak; yazılan tarih
/// geçmişse kalıp hiç eşleşmez.
TarihEslesmesi? _ayVeGun(List<String> s, Gun bugun) {
  if (s case [final sayi, final ayAdi, ...] when _ayinGunu.hasMatch(sayi)) {
    final ay = _aylar.indexOf(ayAdi) + 1;
    if (ay == 0) return null;
    final gun = int.parse(sayi);

    if (s.length > 2 && _yil.hasMatch(s[2])) {
      final tarih = gercekGun(int.parse(s[2]), ay, gun);
      return tarih == null || tarih.compareTo(bugun) < 0
          ? null
          : (uzunluk: 3, gun: tarih);
    }
    // 29 Şubat en çok sekiz yılda bir gelir.
    for (var yil = bugun.yil; yil <= bugun.yil + 8; yil++) {
      final tarih = gercekGun(yil, ay, gun);
      if (tarih != null && tarih.compareTo(bugun) >= 0) {
        return (uzunluk: 2, gun: tarih);
      }
    }
  }
  return null;
}

/// "ayın 15’inde": geçmemiş ilk 15. O gün olmayan ay atlanır.
TarihEslesmesi? _ayinGunundeki(List<String> s, Gun bugun) {
  if (s case ['ayın', final sozcuk, ...]) {
    final es = _gununde.firstMatch(sozcuk);
    if (es == null) return null;
    final gun = int.parse(es[1]!);
    for (var i = 0; i <= 2; i++) {
      final ay = bugun.ay + i;
      final tarih = gercekGun(
        bugun.yil + (ay - 1) ~/ 12,
        (ay - 1) % 12 + 1,
        gun,
      );
      if (tarih != null && tarih.compareTo(bugun) >= 0) {
        return (uzunluk: 2, gun: tarih);
      }
    }
  }
  return null;
}

({int uzunluk, int sira})? _gunAdi(List<String> s) {
  if (s.isEmpty) return null;
  final sira = _gunler.indexOf(s.first) + 1;
  if (sira == 0) return null;
  return (uzunluk: s.length > 1 && s[1] == 'günü' ? 2 : 1, sira: sira);
}

/// Takvimde böyle bir gün varsa o gün.
Gun? gercekGun(int yil, int ay, int gun) {
  final g = Gun(yil, ay, gun);
  return g.ekle(0) == g ? g : null;
}
