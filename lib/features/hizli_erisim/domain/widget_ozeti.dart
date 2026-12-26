import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Widget, Mim hiç çalışmasa da bu kadar gün doğru kalır.
const ozetSuresi = 14;

/// Telefona yazılan en çok kare.
const enCokKare = 120;

/// Orta boy widget'taki iş sayısı; küçüğü bunun ikisini gösterir.
const _isSayisi = 3;

/// Widget'taki bir iş. Saatsiz bugünün işinde `zaman` boştur.
typedef WidgetIsi = ({String kimlik, String ad, String zaman, bool geciken});

/// Widget'ın `an`dan sonraki karenin anına kadar göstereceği. `alt` orta
/// boyun, `kisaAlt` küçük boyun başlığının altındadır; iş yoksa ikisi de boş.
typedef WidgetKaresi = ({
  DateTime an,
  String alt,
  String kisaAlt,
  List<WidgetIsi> isler,
});

/// Widget'ın göstereceği her şey. Telefonun yerel tarafı yalnız anı gelen
/// kareyi seçer ve çizer.
final class WidgetOzeti {
  /// Özeti kurar.
  const new({
    required this.kareler,
    required this.bitis,
    required this.adiGizle,
    required this.ses,
  });

  /// Anı artan kareler; ilki şimdikidir.
  final List<WidgetKaresi> kareler;

  /// Bu andan sonra son kare de eskimiştir.
  final DateTime bitis;

  /// Kilit ekranında görev adı görünmesin.
  final bool adiGizle;

  /// "Sesle ekle" düğmesi görünsün.
  final bool ses;

  /// Yerel tarafın okuduğu biçim: `WidgetOzeti.kt`, `WidgetOzeti.swift`.
  Map<String, Object> get json => {
    'surum': 1,
    'gizli': adiGizle,
    'ses': ses,
    'bitis': bitis.millisecondsSinceEpoch,
    'kareler': [
      for (final k in kareler)
        {
          'an': k.an.millisecondsSinceEpoch,
          'alt': k.alt,
          'kisaAlt': k.kisaAlt,
          'isler': [
            for (final i in k.isler)
              {
                'kimlik': i.kimlik,
                'ad': i.ad,
                'zaman': i.zaman,
                'geciken': i.geciken,
              },
          ],
        },
    ],
  };
}

/// Tarihli açık [gorevler]den [simdi] ve sonrasında widget'ta görünecekler.
/// [gorevler] eklenme sırasındadır. Sonraki kareler, hiçbir iş bitmeyecek gibi
/// hesaplanır; biten iş özeti yeniden yazdırır.
WidgetOzeti widgetOzeti(
  List<Gorev> gorevler,
  DateTime simdi, {
  required bool adiGizle,
  required bool ses,
}) {
  final bas = _basi(Gun.an(simdi));
  final son = _basi(Gun.an(simdi).ekle(ozetSuresi));
  final kareler = <WidgetKaresi>[];
  var bitis = son;
  for (final an in [simdi, ..._degisimler(gorevler, simdi, son)]) {
    // İlk kare günün başından geçerlidir: içerik değişmedikçe özet de değişmez.
    final kare = _kare(gorevler, an, baslangic: kareler.isEmpty ? bas : an);
    if (kareler.isNotEmpty && _ayni(kareler.last, kare)) continue;
    if (kareler.length == enCokKare) {
      bitis = an;
      break;
    }
    kareler.add(kare);
  }
  return WidgetOzeti(
    kareler: kareler,
    bitis: bitis,
    adiGizle: adiGizle,
    ses: ses,
  );
}

/// Listenin değişebileceği anlar: gün başları ve saatli işlerin hatırlatma
/// anları. Sonuncusu bir saat sonradır, iş o an gecikir.
List<DateTime> _degisimler(List<Gorev> gorevler, DateTime simdi, DateTime son) {
  final bugun = Gun.an(simdi);
  final anlar = {
    for (var i = 1; i < ozetSuresi; i++) _basi(bugun.ekle(i)),
    for (final g in gorevler)
      for (final an in [?g.an, ...g.sonrakiHatirlatmalar.keys])
        for (final aralik in hatirlatmaAraliklari) an.add(aralik),
  };
  return [
    for (final a in anlar)
      if (a.isAfter(simdi) && a.isBefore(son)) a,
  ]..sort();
}

DateTime _basi(Gun gun) => gun.saatte(const GunSaati(0, 0));

WidgetKaresi _kare(
  List<Gorev> gorevler,
  DateTime an, {
  required DateTime baslangic,
}) {
  final bugun = Gun.an(an);
  final (:siradaki, neden: _, :kalan) = bugunListesi([
    for (final g in gorevler)
      if (g.tarih case final t? when t.compareTo(bugun) <= 0) g,
  ], an);
  if (siradaki == null) {
    return (an: baslangic, alt: '', kisaAlt: '', isler: const []);
  }
  final isler = [siradaki, ...kalan];
  final geciken = isler.where((g) => gecikenMi(g, an)).length;
  final sayi = '${isler.length} iş';
  return (
    an: baslangic,
    alt: geciken == 0 ? sayi : '$sayi, $geciken geciken',
    kisaAlt: geciken == 0 ? sayi : '$geciken geciken',
    isler: [for (final g in isler.take(_isSayisi)) _is(g, an, bugun)],
  );
}

WidgetIsi _is(Gorev g, DateTime an, Gun bugun) {
  // Yanıt bekleyen tekrarlı işte, hatırlatan seferin zamanı yazar.
  final (tarih, saat) = switch (bekleyenHal(g, an)?.gorevAni) {
    final a? => (Gun.an(a), GunSaati.an(a)),
    null => (g.tarih!, g.saat),
  };
  return (
    kimlik: g.kimlik,
    ad: g.ad.replaceAll(RegExp(r'\s+'), ' ').trim(),
    zaman: tarih == bugun && saat == null
        ? ''
        : satirZamani(tarih, saat, bugun: bugun),
    geciken: gecikenMi(g, an),
  );
}

bool _ayni(WidgetKaresi a, WidgetKaresi b) {
  if (a.alt != b.alt || a.isler.length != b.isler.length) return false;
  for (final (i, is_) in a.isler.indexed) {
    if (is_ != b.isler[i]) return false;
  }
  return true;
}
