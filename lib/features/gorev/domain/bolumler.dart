import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Listedeki bir görev. `zaman` boşsa sütun boş kalır, `null` ise açılmaz.
/// `bekliyor`, hatırlatmanın yanıtlanmadığını söyler.
typedef DiziSatiri = ({
  Gorev gorev,
  String? zaman,
  bool geciken,
  bool bekliyor,
});

/// Başlık altında toplanmış görevler. `ad` yoksa başlık da yoktur; `geciken`
/// başlığın rengidir.
typedef Bolum = ({String? ad, bool geciken, List<DiziSatiri> satirlar});

/// Yaklaşan: yarından başlayarak gün gün. Günün içinde saatliler, sonra
/// önceliğe göre saatsizler; "Saatsiz" günde bir kez yazar.
///
/// [gorevler] eklenme sırasındadır; eşitlikte bu sıra korunur.
List<Bolum> yaklasanBolumleri(List<Gorev> gorevler, {required Gun bugun}) {
  final gunler = <Gun, List<Gorev>>{};
  for (final g in zamanaGore(gorevler)) {
    (gunler[g.tarih!] ??= []).add(g);
  }
  return [
    for (final MapEntry(key: gun, value: gorevler) in gunler.entries)
      (
        ad: [
          if (gun == bugun.ekle(1)) 'Yarın',
          uzunGun(gun, bugun: bugun),
        ].join(', '),
        geciken: false,
        satirlar: [
          for (final (i, g) in gorevler.indexed)
            (
              gorev: g,
              zaman: i > 0 && g.saat == null && gorevler[i - 1].saat == null
                  ? ''
                  : satirZamani(gun, g.saat, bugun: bugun, gunBasligiVar: true),
              geciken: false,
              bekliyor: false,
            ),
        ],
      ),
  ];
}

/// Tarihli görevler zamana göre. Saatsizler günlerinin sonunda, önceliğe
/// göredir; eşitlikte gelen sıra korunur.
List<Gorev> zamanaGore(List<Gorev> gorevler) => sirala(gorevler, [
  (a, b) => a.tarih!.compareTo(b.tarih!),
  (a, b) => dakikasi(a.saat).compareTo(dakikasi(b.saat)),
  (a, b) => a.saat == null ? b.oncelik.index.compareTo(a.oncelik.index) : 0,
]);

/// [olculer]e göre sıralı yeni liste; hepsi eşitse gelen sıra korunur.
List<T> sirala<T>(List<T> liste, List<Comparator<T>> olculer) {
  final sirali = [...liste.indexed]
    ..sort((a, b) {
      for (final olcu in olculer) {
        final fark = olcu(a.$2, b.$2);
        if (fark != 0) return fark;
      }
      return a.$1.compareTo(b.$1);
    });
  return [for (final (_, e) in sirali) e];
}

/// Günün kaçıncı dakikası; saatsiz iş günün sonundadır.
int dakikasi(GunSaati? saat) =>
    saat == null ? 24 * 60 : saat.saat * 60 + saat.dakika;
