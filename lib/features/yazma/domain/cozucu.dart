import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/saat_kaliplari.dart';
import 'package:mim/features/yazma/domain/saat_secimi.dart';
import 'package:mim/features/yazma/domain/tarih_kaliplari.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Yazılan cümleden görevin adını ve zamanını çıkarır.
///
/// Kurallarla çalışır, tahmin etmez: soldan sağa en uzun kalıbı eşler,
/// anlamadığı sözcüğü adda bırakır. İlk tarih ve ilk saat alınır.
Cozum coz(
  String metin, {
  required DateTime simdi,
  GunBolumleri bolumler = const GunBolumleri(),
}) {
  final bugun = Gun.an(simdi);
  final sozcukler = _ayir(metin);
  final isaretler = <Isaret>[];
  Gun? tarih;
  YazilanSaat? yazilan;
  DateTime? sonra;

  var i = 0;
  // Sıradaki [uzunluk] sözcüğü işaretler ve geçer.
  void al(int uzunluk) {
    _isaretle(
      isaretler,
      metin,
      sozcukler[i].bas,
      sozcukler[i + uzunluk - 1].son,
    );
    i += uzunluk;
  }

  while (i < sozcukler.length && sonra == null) {
    final obek = _obek(sozcukler, i);

    if (tarih == null && yazilan == null) {
      final saat = saatSonraEsle(obek);
      if (saat != null) {
        sonra = simdi.add(Duration(hours: saat));
        al(3);
        continue;
      }
    }

    if (tarih == null) {
      final e = tarihEsle(obek, bugun);
      if (e != null) {
        tarih = e.gun;
        al(e.uzunluk);
        // Gün bölümü tek başına yalnız günün hemen yanında saattir.
        if (i == sozcukler.length || sozcukler[i - 1].kesik) continue;
        final yanindaki = _obek(sozcukler, i);
        final bolum = GunBolumu.bul(yanindaki.first);
        if (bolum == null || saatEsle(yanindaki) != null) continue;
        if (yazilan == null) {
          yazilan = YazilanSaat.yalniz(bolum);
          al(1);
        } else if (yazilan.bolum == null) {
          yazilan = yazilan.bolumle(bolum);
          al(1);
        }
        continue;
      }
    }

    if (yazilan == null) {
      final e = saatEsle(obek, onceki: i == 0 ? null : sozcukler[i - 1].oz);
      if (e != null) {
        yazilan = e.saat;
        al(e.uzunluk);
        continue;
      }
    }
    i++;
  }

  final (gun, saat) = switch ((sonra, yazilan)) {
    (final an?, _) => (Gun.an(an), GunSaati(an.hour, an.minute)),
    (_, final y?) => saatSec(y, tarih: tarih, simdi: simdi, bolumler: bolumler),
    _ => (tarih, null),
  };

  return Cozum(
    ad: _ad(metin, isaretler),
    tarih: gun,
    saat: saat,
    isaretler: List.unmodifiable(isaretler),
  );
}

/// Zaman işareti ekler. Öncekiyle arasında yalnız boşluk varsa onu uzatır:
/// "yarın 15’te" tek işarettir.
void _isaretle(List<Isaret> isaretler, String metin, int bas, int son) {
  final bitisik =
      isaretler.isNotEmpty &&
      metin.substring(isaretler.last.son, bas).trim().isEmpty;
  final ilk = bitisik ? isaretler.removeLast().bas : bas;
  isaretler.add((
    bas: ilk,
    son: son,
    tur: IsaretTuru.zaman,
    metin: metin.substring(ilk, son),
  ));
}

/// Çevresindeki noktalama çıkmış, küçük harfli sözcük ve metindeki yeri.
/// `kesik`, sözcükten sonra virgül gibi bir duraklama olduğunu söyler.
typedef _Sozcuk = ({int bas, int son, String oz, bool kesik});

final _sozcuk = RegExp(r'''[("“‘«]*([^\s]*?)([.,;:!?)"”»…]*)(?=\s|$)''');

/// En uzun kalıplar dört sözcüktür: "gelecek hafta cuma günü",
/// "akşam saat 9 buçukta".
const _enUzunKalip = 4;

List<_Sozcuk> _ayir(String metin) => [
  for (final parca in RegExp(r'\S+').allMatches(metin))
    if (_sozcuk.matchAsPrefix(parca[0]!) case final es? when es[1] != '')
      (
        bas: parca.start + es[0]!.length - es[2]!.length - es[1]!.length,
        son: parca.start + es[0]!.length - es[2]!.length,
        oz: kucult(es[1]!),
        // "5. ocak" bir bütündür.
        kesik: es[2] != '' && es[2] != '.',
      ),
];

/// [i] sırasından başlayan, duraklamayı aşmayan sözcükler.
List<String> _obek(List<_Sozcuk> sozcukler, int i) {
  final obek = <String>[];
  for (final s in sozcukler.skip(i).take(_enUzunKalip)) {
    obek.add(s.oz);
    if (s.kesik) break;
  }
  return obek;
}

/// İşaretler çıkınca kalan metin; ortada kalan noktalama ve boşluk da gider.
String _ad(String metin, List<Isaret> isaretler) {
  if (isaretler.isEmpty) return metin.trim();
  final parcalar = <String>[];
  var bas = 0;
  for (final isaret in isaretler) {
    parcalar.add(metin.substring(bas, isaret.bas));
    bas = isaret.son + _artik.matchAsPrefix(metin, isaret.son)![0]!.length;
  }
  parcalar.add(metin.substring(bas));
  return parcalar
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .join(' ')
      .replaceFirst(RegExp(r'[,;]+$'), '');
}

final _artik = RegExp('[.,;:!?…]*');
