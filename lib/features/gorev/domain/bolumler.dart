import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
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

/// Liste ve Etiket ekranı: gecikenler, tarihliler ve tarihsizler. Boş bölüm
/// yoktur.
///
/// Tarihsizler önceliğe, sonra yeniden eskiye göredir; [gorevler] eklenme
/// sırasındadır.
List<Bolum> listeBolumleri(List<Gorev> gorevler, DateTime an) {
  final tarihli = zamanaGore([
    for (final g in gorevler)
      if (g.tarih != null) g,
  ]);
  final tarihsiz = sirala(
    [
      for (final g in gorevler.reversed)
        if (g.tarih == null) g,
    ],
    [oncelikliOnce],
  );
  return [
    for (final (ad, bolum) in [
      (
        'Geciken',
        [
          for (final g in tarihli)
            if (gecikenMi(g, an)) g,
        ],
      ),
      (
        'Tarihli',
        [
          for (final g in tarihli)
            if (!gecikenMi(g, an)) g,
        ],
      ),
      ('Tarihsiz', tarihsiz),
    ])
      if (bolum.isNotEmpty)
        (
          ad: ad,
          geciken: ad == 'Geciken',
          satirlar: [for (final g in bolum) gunluSatir(g, an)],
        ),
  ];
}

/// Tamamlananlar: bittiği gün altında, solda bittiği saat. [gorevler] yeni
/// bitenden eskiyedir.
List<Bolum> tamamlananBolumleri(List<Gorev> gorevler, {required Gun bugun}) {
  final gunler = <Gun, List<Gorev>>{};
  for (final g in gorevler) {
    (gunler[Gun.an(g.tamamlanma!)] ??= []).add(g);
  }
  return [
    for (final MapEntry(key: gun, value: gorevler) in gunler.entries)
      (
        ad: switch (gun) {
          _ when gun == bugun => 'Bugün',
          _ when gun == bugun.ekle(-1) => 'Dün',
          _ => uzunGun(gun, bugun: bugun),
        },
        geciken: false,
        satirlar: [
          for (final g in gorevler)
            (
              gorev: g,
              zaman: GunSaati.an(g.tamamlanma!).metin,
              geciken: false,
              bekliyor: false,
            ),
        ],
      ),
  ];
}

/// Arama sonuçları: önce açıklar, sonra tamamlananlar. [gorevler] eklenme
/// sırasındadır.
///
/// Aranan bütün sözcükler görev adında, notta veya alt görev adlarında geçer;
/// sıraları önemsizdir. Büyük küçük harf ve Türkçe işaretler ayrılmaz: "cop"
/// ile "çöp" birbirini bulur.
List<Bolum> aramaBolumleri(List<Gorev> gorevler, String aranan, DateTime an) {
  final sozcukler = _aranir(aranan).split(RegExp(r'\s+'))
    ..removeWhere((s) => s.isEmpty);
  if (sozcukler.isEmpty) return const [];
  final bulunan = [
    for (final g in gorevler)
      if (_aranir(
            [g.ad, ?g.not, for (final a in g.altGorevler) a.ad].join('\n'),
          )
          case final metin when sozcukler.every(metin.contains))
        g,
  ];
  final acik = listeBolumleri([
    for (final g in bulunan)
      if (g.tamamlanma == null) g,
  ], an).expand((b) => b.satirlar).toList();
  final biten = sirala<Gorev>(
    [
      for (final g in bulunan)
        if (g.tamamlanma != null) g,
    ],
    [(a, b) => b.tamamlanma!.compareTo(a.tamamlanma!)],
  );
  final bugun = Gun.an(an);
  return [
    if (acik.isNotEmpty)
      (
        ad: 'Açık',
        geciken: false,
        satirlar: [
          // Tarihsizin sütunu boş kalır ki adlar aynı hizada dursun.
          for (final (:gorev, :zaman, :geciken, :bekliyor) in acik)
            (
              gorev: gorev,
              zaman: zaman ?? '',
              geciken: geciken,
              bekliyor: bekliyor,
            ),
        ],
      ),
    if (biten.isNotEmpty)
      (
        ad: 'Tamamlanan',
        geciken: false,
        satirlar: [
          for (final g in biten)
            (
              gorev: g,
              zaman: satirZamani(
                Gun.an(g.tamamlanma!),
                null,
                bugun: bugun,
                bugunuYaz: true,
              ),
              geciken: false,
              bekliyor: false,
            ),
        ],
      ),
  ];
}

/// Küçük harfli, Türkçe işaretsiz ve tek tür kesme işaretli hâli.
String _aranir(String metin) => isaretsiz(metin).replaceAll('’', "'");

/// Gün başlığı olmayan listedeki satır: "Bugün 18:30", "1 Oca". Tarihsiz
/// görevin zaman sütunu yoktur.
DiziSatiri gunluSatir(Gorev g, DateTime an) {
  final tarih = g.tarih;
  if (tarih == null) {
    return (gorev: g, zaman: null, geciken: false, bekliyor: false);
  }
  return (
    gorev: g,
    zaman: satirZamani(tarih, g.saat, bugun: Gun.an(an), bugunuYaz: true),
    geciken: gecikenMi(g, an),
    bekliyor: yanitBekliyor(g, an),
  );
}

/// Yüksek öncelik önce.
int oncelikliOnce(Gorev a, Gorev b) =>
    b.oncelik.index.compareTo(a.oncelik.index);

/// Tarihli görevler zamana göre. Saatsizler günlerinin sonunda, önceliğe
/// göredir; eşitlikte gelen sıra korunur.
List<Gorev> zamanaGore(List<Gorev> gorevler) => sirala(gorevler, [
  (a, b) => a.tarih!.compareTo(b.tarih!),
  (a, b) => dakikasi(a.saat).compareTo(dakikasi(b.saat)),
  (a, b) => a.saat == null ? oncelikliOnce(a, b) : 0,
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
