import 'package:mim/features/yazma/domain/gun_bolumleri.dart';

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

/// "2 saat sonra" kalıbındaki saat sayısı; üç sözcük tutar.
int? saatSonraEsle(List<String> s) {
  if (s case [final sayi, 'saat', 'sonra', ...]
      when _sayi.hasMatch(sayi) && sayi.length <= 3) {
    final n = int.parse(sayi);
    if (n > 0) return n;
  }
  return null;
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
