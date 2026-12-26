import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/soz_sayi.dart';

/// Cümlede yazdığı hâliyle saat; hangi güne ve günün hangi yarısına düştüğü
/// henüz belli değildir.
final class YazilanSaat {
  /// "15’te", "sabah 5’te".
  const new(
    this.saat,
    this.dakika, {
    required this.kesin,
    this.bolum,
    this.once = 0,
  });

  /// Yanında saat olmayan gün bölümü: "yarın akşam".
  const new yalniz(GunBolumu this.bolum)
    : saat = null,
      dakika = 0,
      once = 0,
      kesin = true;

  /// 0–23; yalnız gün bölümü yazıldıysa boş.
  final int? saat;

  /// 0–59.
  final int dakika;

  /// "Dokuza çeyrek kala" içindeki 15: günün yarısına söylenen saat karar
  /// verir, dakika sonra çıkarılır.
  final int once;

  /// Yirmi dört saatlik yazım: "15:00", "08:00". "8" ise akşam da olabilir.
  final bool kesin;

  /// Yanında yazan gün bölümü.
  final GunBolumu? bolum;

  /// Aynı saat, [bolum] bölümünde.
  YazilanSaat bolumle(GunBolumu bolum) =>
      YazilanSaat(saat, dakika, kesin: kesin, bolum: bolum, once: once);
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

/// "saat 8 30", "9’a 10 kala".
final _dakika = RegExp(r'^\d{1,2}$');

/// "9’a", "7'ye", ardından "kala" gelir.
final _yonelme = RegExp(r"^(\d{1,2})['’‘]?y?[ae]$");

/// "8’i", "2'yi", ardından "geçe" gelir.
final _belirtme = RegExp(r"^(\d{1,2})['’‘]?y?[ıiuü]$");

/// Telefonun söylenenden yazdığı eksiz saat: "8.15".
final _noktali = RegExp(r'^(\d{1,2})\.(\d{2})$');

/// Küçük harfli [s] sözcüklerinin başındaki saat: "15’te", "saat 9",
/// "akşam 8 buçukta", "9’a çeyrek kala". Yalın sayı saat değildir. [onceki],
/// bir önceki sözcüktür; "2 saat 15" ve "ayın 15’te" biri saat sayılmaz.
///
/// [sesli] metinde "8.15" de saattir; önünde "saat", gün bölümü veya
/// ([zamanYaninda] ise) gün olmalıdır.
SaatEslesmesi? saatEsle(
  List<String> s, {
  String? onceki,
  bool sesli = false,
  bool zamanYaninda = false,
}) {
  if (s.isEmpty) return null;
  final bolum = GunBolumu.bul(s.first);
  final bas = bolum == null ? 0 : 1;
  if (bolum == null && onceki == 'ayın') return null;

  final kalan = s.sublist(bas);
  if (belirsizSaat(kalan, sesli: sesli)) return null;
  final saatli = kalan.firstOrNull == 'saat';
  if (_kalaGece(saatli ? kalan.sublist(1) : kalan, bolum) case final e?) {
    return (uzunluk: bas + (saatli ? 1 : 0) + e.uzunluk, saat: e.saat);
  }

  switch (kalan) {
    case ['saat', _, 'dakika' || 'dk', ...]:
      return null;
    case ['saat', ...] when bolum == null && _sayi.hasMatch(onceki ?? ''):
      return null;
    case ['saat', final sayi, 'buçuk' || 'buçukta', ...]
        when _sayi.hasMatch(sayi):
      return _kur(bas + 3, sayi, '30', bolum);
    case ['saat', final sayi, final dakika, ...final ardi]
        when _sayi.hasMatch(sayi) && _dakikaMi(dakika, ardi):
      return _kur(bas + 3, sayi, dakika, bolum);
    case ['saat', final sozcuk, ...]:
      final es = _saattenSonra.firstMatch(sozcuk);
      return es == null ? null : _kur(bas + 2, es[1]!, es[2], bolum);
    case [final sayi, 'buçukta', ...] when _sayi.hasMatch(sayi):
      return _kur(bas + 2, sayi, '30', bolum);
    case [final sozcuk, ...]
        when sesli &&
            (bolum != null || zamanYaninda) &&
            _noktali.hasMatch(sozcuk):
      final es = _noktali.firstMatch(sozcuk)!;
      return _kur(bas + 1, es[1]!, es[2], bolum);
    case [final sozcuk, ...]:
      final es = _ikiNoktali.firstMatch(sozcuk) ?? _ekli.firstMatch(sozcuk);
      return es == null ? null : _kur(bas + 1, es[1]!, es[2], bolum);
    default:
      return null;
  }
}

/// Saate benzeyen ama hangi saat olduğu belli olmayan söz.
///
/// Redmi "dokuza çeyrek kala" sözünü "9.45" yazar; [sesli] metinde yarımdan
/// sonrası bu yüzden saat sayılmaz. "9’da çeyrek kala" da yarım duyulmuştur.
/// İkisinde de saat kurmamak, yanlış saate kurmaktan iyidir.
bool belirsizSaat(List<String> s, {required bool sesli}) {
  final kalan = s.firstOrNull == 'saat' ? s.sublist(1) : s;
  if (kalan case [final sozcuk, ...final ardi]) {
    if (sesli && ardi.firstOrNull != 'geçe') {
      final dakika = _noktali.firstMatch(sozcuk)?[2];
      if (dakika != null && int.parse(dakika) > 30) return true;
    }
    return _ekli.hasMatch(sozcuk) && _dakikaVe(ardi, 'kala') != null;
  }
  return false;
}

/// "9’a çeyrek kala", "8’i 20 geçe"; telefonun yazdığı "8.20 geçe".
SaatEslesmesi? _kalaGece(List<String> s, GunBolumu? bolum) {
  if (s.length < 2) return null;
  if (s[1] == 'geçe') {
    final es = _noktali.firstMatch(s.first);
    return es == null ? null : _kur(2, es[1]!, es[2], bolum);
  }
  final ardi = s.sublist(1);
  if (_belirtme.firstMatch(s.first) case final es?) {
    final dakika = _dakikaVe(ardi, 'geçe');
    return dakika == null ? null : _kur(3, es[1]!, '$dakika', bolum);
  }
  if (_yonelme.firstMatch(s.first) case final es?) {
    final dakika = _dakikaVe(ardi, 'kala');
    return dakika == null ? null : _kur(3, es[1]!, null, bolum, once: dakika);
  }
  return null;
}

/// [s], "çeyrek [son]" veya "20 [son]" ise dakikası.
int? _dakikaVe(List<String> s, String son) {
  if (s.length < 2 || s[1] != son) return null;
  final n = s.first == 'çeyrek'
      ? 15
      : _dakika.hasMatch(s.first)
      ? int.parse(s.first)
      : 0;
  return n > 0 && n < 60 ? n : null;
}

/// "saat 8 30" içindeki 30; "saat 8 15 dakika yürü" ve "saat 9 20 kişi"
/// içindeki sayılar değil.
bool _dakikaMi(String sozcuk, List<String> ardi) =>
    _dakika.hasMatch(sozcuk) &&
    int.parse(sozcuk) >= 10 &&
    int.parse(sozcuk) < 60 &&
    !sayilanMi(ardi.firstOrNull);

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

/// 1–999: "15"; yalın "bir" rakama çevrilmediği için ayrıca okunur.
({int n, int uzunluk})? _sayiOku(List<String> s) {
  if (s.isEmpty) return null;
  if (_sayi.hasMatch(s.first)) {
    final n = s.first.length > 3 ? 0 : int.parse(s.first);
    return n > 0 ? (n: n, uzunluk: 1) : null;
  }
  return s.first == 'bir' ? (n: 1, uzunluk: 1) : null;
}

/// Günde böyle bir saat varsa eşleşme.
SaatEslesmesi? _kur(
  int uzunluk,
  String saatMetni,
  String? dakikaMetni,
  GunBolumu? bolum, {
  int once = 0,
}) {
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
      once: once,
    ),
  );
}
