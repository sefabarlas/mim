import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/turkce.dart';

/// Cümlede yazdığı hâliyle saat; hangi güne ve günün hangi yarısına düştüğü
/// henüz belli değildir.
final class YazilanSaat {
  /// "15’te", "sabah 5’te".
  const new(this.saat, this.dakika, {required this.kesin, this.bolum});

  /// Yanında saat olmayan gün bölümü: "yarın akşam".
  const new yalniz(GunBolumu this.bolum)
    : saat = null,
      dakika = 0,
      kesin = true;

  /// 0–23; yalnız gün bölümü yazıldıysa boş.
  final int? saat;

  /// 0–59.
  final int dakika;

  /// Yirmi dört saatlik yazım: "15:00", "08:00". "8" ise akşam da olabilir.
  final bool kesin;

  /// Yanında yazan gün bölümü.
  final GunBolumu? bolum;

  /// Aynı saat, [bolum] bölümünde.
  YazilanSaat bolumle(GunBolumu bolum) =>
      YazilanSaat(saat, dakika, kesin: kesin, bolum: bolum);
}

/// Eşleşen kalıp: kaç sözcük tuttuğu ve yazılan saat.
typedef SaatEslesmesi = ({int uzunluk, YazilanSaat saat});

final _sayi = RegExp(r'^\d+$');

/// "saat" sözcüğünden sonra: "9", "15:30", "15.30", "9’da".
final _saattenSonra = RegExp(r"^(\d{1,2})(?:[:.](\d{2}))?(?:['’‘]?[dt][ea])?$");

/// Tek başına iki nokta ister: "10:30", "10:30’da".
final _ikiNoktali = RegExp(r"^(\d{1,2}):(\d{2})(?:['’‘]?[dt][ea])?$");

/// İki nokta yoksa ek ister: "15’te", "15te", "15.30’da".
final _ekli = RegExp(r"^(\d{1,2})(?:\.(\d{2}))?['’‘]?[dt][ea]$");

/// Küçük harfli [s] sözcüklerinin başındaki saat: "15’te", "saat 9",
/// "akşam 8 buçukta". Yalın sayı saat değildir. [onceki], bir önceki
/// sözcüktür; "2 saat 15" ve "ayın 15’te" biri saat sayılmaz.
SaatEslesmesi? saatEsle(List<String> s, {String? onceki}) {
  if (s.isEmpty) return null;
  final bolum = GunBolumu.bul(s.first);
  final bas = bolum == null ? 0 : 1;
  if (bolum == null && onceki == 'ayın') return null;

  switch (s.sublist(bas)) {
    case ['saat', _, 'dakika' || 'dk', ...]:
      return null;
    case ['saat', ...] when bolum == null && _sayi.hasMatch(onceki ?? ''):
      return null;
    case ['saat', final sayi, 'buçuk' || 'buçukta', ...]
        when _sayi.hasMatch(sayi):
      return _kur(bas + 3, sayi, '30', bolum);
    case ['saat', final sozcuk, ...]:
      final es = _saattenSonra.firstMatch(sozcuk);
      return es == null ? null : _kur(bas + 2, es[1]!, es[2], bolum);
    case [final sayi, 'buçukta', ...] when _sayi.hasMatch(sayi):
      return _kur(bas + 2, sayi, '30', bolum);
    case [final sozcuk, ...]:
      final es = _ikiNoktali.firstMatch(sozcuk) ?? _ekli.firstMatch(sozcuk);
      return es == null ? null : _kur(bas + 1, es[1]!, es[2], bolum);
    default:
      return null;
  }
}

/// Eşleşen "… sonra" kalıbı: kaç sözcük tuttuğu ve ne kadar sonrası.
typedef SonraEslesmesi = ({int uzunluk, Duration sure});

/// Küçük harfli [s] sözcüklerinin başındaki süre: "2 saat sonra",
/// "15 dakika sonra", "yarım saat sonra", "bir buçuk saat sonra",
/// "1 saat 15 dakika sonra". [onceki], bir önceki sözcüktür; yarısı anlaşılan
/// süre ("yüz beş dakika sonra", "1 saat 75 dakika sonra") eşleşmez.
SonraEslesmesi? sonraEsle(List<String> s, {String? onceki}) {
  if (s case ['yarım', 'saat', 'sonra', ...]) {
    return (uzunluk: 3, sure: const Duration(minutes: 30));
  }
  if (onceki == 'yüz' && s.isNotEmpty && !_sayi.hasMatch(s.first)) return null;
  if (_dakikaOku(s) case (:final n, :final uzunluk)?
      when onceki != 'saat' && _sonraMi(s, uzunluk)) {
    return (uzunluk: uzunluk + 1, sure: Duration(minutes: n));
  }
  final saat = _sayiOku(s);
  if (saat == null) return null;
  final kalan = s.sublist(saat.uzunluk);
  switch (kalan) {
    case ['saat', 'sonra', ...]:
      return (uzunluk: saat.uzunluk + 2, sure: Duration(hours: saat.n));
    case ['buçuk', 'saat', 'sonra', ...]:
      return (
        uzunluk: saat.uzunluk + 3,
        sure: Duration(hours: saat.n, minutes: 30),
      );
    case ['saat', ...final kusur]:
      final dakika = _dakikaOku(kusur);
      if (dakika == null || dakika.n > 59 || !_sonraMi(kusur, dakika.uzunluk)) {
        return null;
      }
      return (
        uzunluk: saat.uzunluk + dakika.uzunluk + 2,
        sure: Duration(hours: saat.n, minutes: dakika.n),
      );
  }
  return null;
}

bool _sonraMi(List<String> s, int sira) =>
    s.length > sira && s[sira] == 'sonra';

final _bitisikDakika = RegExp(r'^(\d{1,3})dk$');

/// "15 dakika", "on beş dk", "15dk".
({int n, int uzunluk})? _dakikaOku(List<String> s) {
  if (s.isEmpty) return null;
  if (_bitisikDakika.firstMatch(s.first) case final es?) {
    final n = int.parse(es[1]!);
    return n > 0 ? (n: n, uzunluk: 1) : null;
  }
  final sayi = _sayiOku(s);
  if (sayi == null || s.length <= sayi.uzunluk) return null;
  return switch (s[sayi.uzunluk]) {
    'dakika' || 'dk' => (n: sayi.n, uzunluk: sayi.uzunluk + 1),
    _ => null,
  };
}

final List<String> _birler = sayiAdlari.sublist(0, 9);
const _onlar = [
  'on', 'yirmi', 'otuz', 'kırk', 'elli', 'altmış', 'yetmiş', 'seksen', //
  'doksan',
];

/// 1–999: "15"; yazıyla 1–99: "beş", "on beş".
({int n, int uzunluk})? _sayiOku(List<String> s) {
  if (s.isEmpty) return null;
  if (_sayi.hasMatch(s.first)) {
    final n = s.first.length > 3 ? 0 : int.parse(s.first);
    return n > 0 ? (n: n, uzunluk: 1) : null;
  }
  final onlar = (_onlar.indexOf(s.first) + 1) * 10;
  final kalan = onlar == 0 ? s : s.sublist(1);
  final birler = kalan.isEmpty ? 0 : _birler.indexOf(kalan.first) + 1;
  if (onlar + birler == 0) return null;
  return (n: onlar + birler, uzunluk: onlar > 0 && birler > 0 ? 2 : 1);
}

/// Günde böyle bir saat varsa eşleşme.
SaatEslesmesi? _kur(
  int uzunluk,
  String saatMetni,
  String? dakikaMetni,
  GunBolumu? bolum,
) {
  if (saatMetni.length > 2) return null;
  final saat = int.parse(saatMetni);
  final dakika = int.parse(dakikaMetni ?? '0');
  if (saat > 23 || dakika > 59) return null;
  return (
    uzunluk: uzunluk,
    saat: YazilanSaat(
      saat,
      dakika,
      kesin: saat > 12 || saatMetni.startsWith('0'),
      bolum: bolum,
    ),
  );
}
