import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/tarih_kaliplari.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Yazılan cümleden görevin adını ve zamanını çıkarır.
///
/// Kurallarla çalışır, tahmin etmez: soldan sağa en uzun kalıbı eşler,
/// anlamadığı sözcüğü adda bırakır. İlk tarih alınır.
Cozum coz(String metin, {required DateTime simdi}) {
  final bugun = Gun.an(simdi);
  final sozcukler = _ayir(metin);
  final isaretler = <Isaret>[];
  Gun? tarih;

  for (var i = 0; i < sozcukler.length && tarih == null; i++) {
    final e = tarihEsle(_obek(sozcukler, i), bugun);
    if (e == null) continue;
    tarih = e.gun;
    final bas = sozcukler[i].bas;
    final son = sozcukler[i + e.uzunluk - 1].son;
    isaretler.add((
      bas: bas,
      son: son,
      tur: IsaretTuru.zaman,
      metin: metin.substring(bas, son),
    ));
  }

  return Cozum(
    ad: _ad(metin, isaretler),
    tarih: tarih,
    isaretler: List.unmodifiable(isaretler),
  );
}

/// Çevresindeki noktalama çıkmış, küçük harfli sözcük ve metindeki yeri.
/// `kesik`, sözcükten sonra virgül gibi bir duraklama olduğunu söyler.
typedef _Sozcuk = ({int bas, int son, String oz, bool kesik});

final _sozcuk = RegExp(r'''[("“‘«]*([^\s]*?)([.,;:!?)"”»…]*)(?=\s|$)''');

/// En uzun kalıp dört sözcüktür: "gelecek hafta cuma günü".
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
