import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/tarih_kaliplari.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Tekrar ifadesinde virgülün yerini tutar; sözcük sayılmaz.
const virgul = ',';

/// Eşleşen tekrar ifadesi.
final class TekrarEslesmesi {
  /// Eşleşmeyi kurar.
  const new(this.uzunluk, this.kur, {required this.gunlu, this.bolum});

  /// Kaç sözcük tuttuğu.
  final int uzunluk;

  /// Verilen günden başlayan kural. "2 haftada bir" gibi günü söylenmeyen
  /// tekrar, haftanın veya ayın gününü buradan alır.
  final Tekrar Function(Gun baslangic) kur;

  /// Günü ifadenin içinde: "her pazartesi", "her ayın 1’i".
  final bool gunlu;

  /// "her akşam" içindeki gün bölümü.
  final GunBolumu? bolum;
}

final List<String> _gunler = [for (final ad in gunAdlari) kucult(ad)];
final List<String> _aylar = [for (final ad in ayAdlari) kucult(ad)];

final _rakam = RegExp(r'^\d{1,3}$');
const _sayilar = [
  'bir', 'iki', 'üç', 'dört', 'beş', 'altı', 'yedi', 'sekiz', 'dokuz', 'on', //
];

const Map<String, TekrarBirimi> _birimler = {
  'gün': TekrarBirimi.gun,
  'hafta': TekrarBirimi.hafta,
  'ay': TekrarBirimi.ay,
  'yıl': TekrarBirimi.yil,
};
const Map<String, TekrarBirimi> _birimde = {
  'günde': TekrarBirimi.gun,
  'haftada': TekrarBirimi.hafta,
  'ayda': TekrarBirimi.ay,
  'yılda': TekrarBirimi.yil,
};
const _kez = {'kez', 'kere', 'defa'};

/// "1’i", "15’inde", "31inde", "15" (ardından "günü" gelirse).
final _ayinGunu = RegExp(r"^(\d{1,2})['’‘]?s?[iıuü](n[dt][ea])?$");

/// Küçük harfli [s] sözcüklerinin başındaki en uzun tekrar ifadesi.
///
/// Yarım anlaşılan ifade eşleşmez: "her ayın ilk pazartesi", "her ay"
/// sayılmaz.
TekrarEslesmesi? tekrarEsle(List<String> s) {
  TekrarEslesmesi? enUzun;
  for (final kalip in [
    _herGun,
    _herBolum,
    _haftaninBolumu,
    _gunlerde,
    _aralikli,
    _ayinGunundeki,
    _yilinGunundeki,
    _bitince,
  ]) {
    final e = kalip(s);
    if (e != null && e.uzunluk > (enUzun?.uzunluk ?? 0)) enUzun = e;
  }
  return enUzun;
}

/// [s] tekrar anlatmaya başlıyor mu: "her saat", "haftada 3 gün". Anlatıyor ama
/// [tekrarEsle] tanımıyorsa cümleden hiç zaman alınmaz ki "her saat 9’da" tek
/// seferlik görev olmasın.
bool tekrarMi(List<String> s) => switch (s) {
  ['her', final sayi, final birim, ...]
      when _sayi(sayi) != null && _birimMi(birim) =>
    true,
  ['her', final birim, ...] =>
    _gunler.contains(birim) ||
        GunBolumu.bul(birim) != null ||
        _birimMi(birim) ||
        birim == 'haftanın' ||
        birim == 'ayın' ||
        birim == 'yılın',
  [final birim, final sayi, final kez, ...]
      when _birimde.containsKey(birim) && _sayi(sayi) != null =>
    kez == 'gün' || _kez.contains(kez),
  [final sayi, 'saatte' || 'dakikada', 'bir', ...] => _sayi(sayi) != null,
  _ => false,
};

bool _birimMi(String s) =>
    _birimler.containsKey(s) ||
    _birimde.containsKey(s) ||
    const {'saat', 'saatte', 'dakika', 'dakikada'}.contains(s);

/// 1–999: "3", "üç".
int? _sayi(String s) {
  if (_rakam.hasMatch(s)) {
    final n = int.parse(s);
    return n > 0 ? n : null;
  }
  final i = _sayilar.indexOf(s);
  return i < 0 ? null : i + 1;
}

TekrarEslesmesi _sabit(int uzunluk, Tekrar t, {GunBolumu? bolum}) =>
    TekrarEslesmesi(
      uzunluk,
      (_) => t,
      gunlu: t is! GunlukTekrar && t is! BitinceTekrar,
      bolum: bolum,
    );

/// "her gün", "gün aşırı".
TekrarEslesmesi? _herGun(List<String> s) => switch (s) {
  ['her', 'gün', ...] => _sabit(2, const GunlukTekrar()),
  ['gün', 'aşırı', ...] => _sabit(2, const GunlukTekrar(2)),
  ['günaşırı', ...] => _sabit(1, const GunlukTekrar(2)),
  _ => null,
};

/// "her akşam". "Her sabah akşam" günde iki kezdir, tanınmaz.
TekrarEslesmesi? _herBolum(List<String> s) {
  if (s case ['her', final sozcuk, ...final kalan]) {
    final bolum = GunBolumu.bul(sozcuk);
    if (bolum == null) return null;
    final ikinci = switch (kalan) {
      ['ve' || 'veya' || virgul, final b, ...] => b,
      [final b, ...] => b,
      _ => '',
    };
    if (GunBolumu.bul(ikinci) != null || ikinci == 'yarısı') return null;
    return _sabit(2, const GunlukTekrar(), bolum: bolum);
  }
  return null;
}

/// "her iş günü", "hafta içi her gün", "her hafta sonu".
TekrarEslesmesi? _haftaninBolumu(List<String> s) => switch (s) {
  ['her', 'iş', 'günü', ...] ||
  ['her', 'hafta', 'içi', ...] => _sabit(3, HaftalikTekrar.isGunu),
  ['hafta', 'içi', 'her', 'gün', ...] => _sabit(4, HaftalikTekrar.isGunu),
  ['iş', 'günleri', ...] => _sabit(2, HaftalikTekrar.isGunu),
  ['her', 'hafta', 'sonu', ...] => _sabit(3, HaftalikTekrar.haftaSonu),
  ['hafta', 'sonu', 'her', 'gün', ...] => _sabit(4, HaftalikTekrar.haftaSonu),
  ['hafta', 'sonları', ...] => _sabit(2, HaftalikTekrar.haftaSonu),
  _ => null,
};

/// "her pazartesi", "her pazartesi, çarşamba ve cuma", "salı ve perşembe
/// günleri".
TekrarEslesmesi? _gunlerde(List<String> s) {
  if (s case ['her', ...final kalan]) {
    final g = _gunListesi(kalan);
    return g == null ? null : _sabit(g.uzunluk + 1, HaftalikTekrar(g.gunler));
  }
  final g = _gunListesi(s);
  return g != null && g.cogul
      ? _sabit(g.uzunluk, HaftalikTekrar(g.gunler))
      : null;
}

/// "her 2 haftada bir cuma", "3 günde bir", "her hafta", "ayda bir kez", "her
/// ay ayın 15’inde".
TekrarEslesmesi? _aralikli(List<String> s) {
  final (uzunluk, n, birim) = switch (s) {
    ['her', final sayi, final b, 'bir', ...]
        when _sayi(sayi) != null && _birimde.containsKey(b) =>
      (4, _sayi(sayi)!, _birimde[b]!),
    ['her', final sayi, final b, ...]
        when _sayi(sayi) != null &&
            (_birimde.containsKey(b) || _birimler.containsKey(b)) =>
      (3, _sayi(sayi)!, (_birimde[b] ?? _birimler[b])!),
    ['her', final b, ...] when _birimler.containsKey(b) => (
      2,
      1,
      _birimler[b]!,
    ),
    [final sayi, final b, 'bir', ...]
        when _sayi(sayi) != null && _birimde.containsKey(b) =>
      (3, _sayi(sayi)!, _birimde[b]!),
    // "Günde bir" kaç günde bir olduğunu söylemez.
    [final b, 'bir', ...] when _birimde.containsKey(b) && b != 'günde' => (
      2,
      1,
      _birimde[b]!,
    ),
    _ => (0, 0, TekrarBirimi.gun),
  };
  if (uzunluk == 0) return null;

  var kalan = s.sublist(uzunluk);
  var toplam = uzunluk;
  if (s[uzunluk - 1] == 'bir' && kalan.isNotEmpty) {
    if (_kez.contains(kalan.first) || kalan.first == 'gün') {
      kalan = kalan.sublist(1);
      toplam++;
    }
  }
  if (_yarimMi(kalan)) return null;

  switch (birim) {
    case TekrarBirimi.gun:
      return _sabit(toplam, GunlukTekrar(n));
    case TekrarBirimi.hafta:
      final g = _gunListesi(kalan);
      return g != null
          ? _sabit(toplam + g.uzunluk, HaftalikTekrar(g.gunler, n))
          : TekrarEslesmesi(
              toplam,
              (b) => HaftalikTekrar([b.haftaGunu], n),
              gunlu: false,
            );
    case TekrarBirimi.ay:
      final (ek, icinde) = switch (kalan) {
        ['ayın', ...final k] => (1, _ayinIci(k)),
        _ => (0, _ayinIci(kalan)),
      };
      if (icinde != null) {
        return _sabit(toplam + ek + icinde.uzunluk, _aylik(icinde.gun, n));
      }
      return ek > 0
          ? null
          : TekrarEslesmesi(toplam, (b) => AylikTekrar(b.gun, n), gunlu: false);
    case TekrarBirimi.yil:
      final g = _ayVeGun(kalan);
      return g != null
          ? _sabit(toplam + 2, YillikTekrar(g.ay, g.gun, n))
          : TekrarEslesmesi(
              toplam,
              (b) => YillikTekrar(b.ay, b.gun, n),
              gunlu: false,
            );
  }
}

/// Aralığın ardından gelen ve onu yarım bırakan sözcükler: "her hafta 3 gün",
/// "her ay ilk pazartesi".
bool _yarimMi(List<String> s) => switch (s) {
  [final sayi, final b, ...] when _sayi(sayi) != null =>
    b == 'gün' || _kez.contains(b),
  ['ilk' || 'son' || 'ikinci' || 'üçüncü' || 'dördüncü', final b, ...] =>
    _gunler.contains(b) || b == 'hafta',
  _ => false,
};

/// "her ayın 1’i", "her ayın son günü".
TekrarEslesmesi? _ayinGunundeki(List<String> s) {
  if (s case ['her', 'ayın', ...final kalan]) {
    final e = _ayinIci(kalan);
    if (e != null) return _sabit(2 + e.uzunluk, _aylik(e.gun, 1));
  }
  return null;
}

/// Ayın günü; son günse 0.
({int uzunluk, int gun})? _ayinIci(List<String> s) {
  switch (s) {
    case ['son', 'günü' || 'gününde', ...]:
      return (uzunluk: 2, gun: 0);
    case ['sonu' || 'sonunda', ...]:
      return (uzunluk: 1, gun: 0);
    case ['ilk', 'günü' || 'gününde', ...]:
      return (uzunluk: 2, gun: 1);
    case [final sayi, 'günü' || 'gününde', ...] when _rakam.hasMatch(sayi):
      final gun = int.parse(sayi);
      return gun < 1 || gun > 31 ? null : (uzunluk: 2, gun: gun);
    case [final sozcuk, ...final kalan]:
      final es = _ayinGunu.firstMatch(sozcuk);
      if (es == null) return null;
      final gun = int.parse(es[1]!);
      // "Her ayın 1’i ve 15’i" iki ayrı gündür, tanınmaz.
      final ikinci = switch (kalan) {
        ['ve' || 'veya' || 'ile' || virgul, final b, ...] => b,
        _ => '',
      };
      return gun < 1 || gun > 31 || _ayinGunu.hasMatch(ikinci)
          ? null
          : (uzunluk: 1, gun: gun);
    default:
      return null;
  }
}

Tekrar _aylik(int gun, int aralik) =>
    gun == 0 ? AylikTekrar.sonGun(aralik) : AylikTekrar(gun, aralik);

/// "her 5 ocak".
TekrarEslesmesi? _yilinGunundeki(List<String> s) {
  if (s case ['her', ...final kalan]) {
    final g = _ayVeGun(kalan);
    if (g != null) return _sabit(3, YillikTekrar(g.ay, g.gun));
  }
  return null;
}

({int ay, int gun})? _ayVeGun(List<String> s) {
  if (s case [final sayi, final ayAdi, ...] when _rakam.hasMatch(sayi)) {
    final ay = _aylar.indexOf(ayAdi) + 1;
    final gun = int.parse(sayi);
    // 29 Şubat da geçerlidir; artık yıla bakılır.
    if (ay > 0 && gercekGun(2028, ay, gun) != null) return (ay: ay, gun: gun);
  }
  return null;
}

/// "bitince 3 gün sonra".
TekrarEslesmesi? _bitince(List<String> s) {
  if (s case ['bitince', final sayi, final b, 'sonra', ...]) {
    final (n, birim) = (_sayi(sayi), _birimler[b]);
    if (n != null && birim != null) {
      return _sabit(4, BitinceTekrar(birim, n));
    }
  }
  return null;
}

/// [s] başındaki günler: "pazartesi", "salı günü", "salı ve perşembe günleri".
/// Araya bağlaç konmadan yan yana yazılan günler en az üç taneyse listedir;
/// "her pazartesi salı toplantısı" yalnız pazartesidir.
({int uzunluk, List<int> gunler, bool cogul})? _gunListesi(List<String> s) =>
    _gunleriOku(s, bitisik: true) ?? _gunleriOku(s, bitisik: false);

({int uzunluk, List<int> gunler, bool cogul})? _gunleriOku(
  List<String> s, {
  required bool bitisik,
}) {
  final gunler = <int>[];
  var uzunluk = 0;
  var i = 0;
  var cogul = false;
  while (true) {
    var k = i;
    var sozcuk = 0;
    if (gunler.isNotEmpty) {
      if (k < s.length && s[k] == virgul) k++;
      if (k < s.length && s[k] == 've') {
        k++;
        sozcuk++;
      }
      if (k == i && !bitisik) break;
    }
    if (k >= s.length) break;
    final gun = _gunler.indexOf(s[k]) + 1;
    if (gun == 0) break;
    gunler.add(gun);
    uzunluk += sozcuk + 1;
    i = k + 1;
    if (i < s.length && (s[i] == 'günü' || s[i] == 'günleri')) {
      cogul = s[i] == 'günleri';
      uzunluk++;
      i++;
      if (cogul) break;
    }
  }
  if (gunler.isEmpty) return null;
  if (bitisik && gunler.length < 3) return null;
  return (uzunluk: uzunluk, gunler: gunler, cogul: cogul);
}
