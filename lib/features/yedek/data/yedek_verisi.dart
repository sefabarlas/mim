import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
import 'package:mim/features/yedek/data/yedek_ortaklik.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

typedef _Satir = Map<String, Object?>;

/// Yedeğe giren tablolar; bir satırın bağlandığı tablo ondan önce gelir.
///
/// Sütunlar şemadan okunur: eklenen sütun kendiliğinden yedeğe girer. Yine de
/// [yedekBicimi] artmalıdır ki eski Mim o dosyayı sessizce eksik yüklemesin.
List<TableInfo<Table, Object?>> yedeklenenTablolar(Veritabani vt) => [
  vt.listeler,
  vt.etiketler,
  vt.gorevler,
  vt.altGorevler,
  vt.gorevEtiketleri,
  vt.ayarlar,
];

/// Veritabanındaki yedeklenecek bütün satırlar; boş alan yazılmaz. Telefona
/// özel ayarlar girmez.
Future<YedekVerisi> yedekVerisiOku(Veritabani vt) => vt.transaction(
  () async => {
    for (final t in yedeklenenTablolar(vt))
      t.actualTableName: [
        for (final s
            in await vt
                .customSelect(
                  'SELECT * FROM "${t.actualTableName}" '
                  'ORDER BY ${_anahtar(t).join(', ')}',
                )
                .get())
          if (_girer(t, s.data))
            {for (final MapEntry(:key, :value) in s.data.entries) key: ?value},
      ],
  },
);

/// [veri] yüklenebilir mi; bellekte boş bir veritabanına yükleyerek bakar.
/// Yüklenemezse [YedekHatasi] atar.
Future<void> yedekVerisiDenetle(YedekVerisi veri) async {
  final vt = Veritabani(NativeDatabase.memory());
  try {
    await vt.transaction(() => _yaz(vt, veri));
  } on Object {
    throw const YedekHatasi(YedekSorunu.bozuk);
  } finally {
    await vt.close();
  }
}

/// Şimdiki verinin yerine [veri]yi koyar. Tek işlemdir: yarıda kalırsa veya
/// yazılan, dosyadakiyle aynı çıkmazsa hiçbir satır değişmez. Telefona özel
/// ayarlar ve duran görevlerin hatırlatma kayıtları kalır; hatırlatmaların
/// yeniden kurulması gerekir.
///
/// Değişenler [an]da değişmiş sayılır. [butun] ise dosyadaki her alan öyledir
/// ve başka telefonda silinmiş, burada bilinmeyen kayıt da geri gelir.
Future<void> yedekVerisiYaz(
  Veritabani vt,
  YedekVerisi veri, {
  required DateTime an,
  bool butun = false,
}) async {
  try {
    await vt.transaction(() async {
      final eski = await yedekVerisiOku(vt);
      final hatirlatmalar = await vt.select(vt.hatirlatmalar).get();
      await vt.delete(vt.hatirlatmalar).go();
      for (final t in yedeklenenTablolar(vt).reversed) {
        await (vt.delete(t)..where(
              (_) => t == vt.ayarlar
                  ? vt.ayarlar.ad.isIn(AyarDeposu.yedeklenenler)
                  : const Constant(true),
            ))
            .go();
      }
      final (:yeni, :ortaktan) = await ortagaDokunmadan(vt, eski, veri);
      await _yaz(vt, yeni);
      final duran = {for (final g in yeni['gorev']!) g['kimlik']};
      await vt.batch(
        (b) => b.insertAll(vt.hatirlatmalar, [
          for (final h in hatirlatmalar)
            if (duran.contains(h.gorev)) h,
        ]),
      );
      await _degisiklikleriYaz(
        vt,
        eski,
        await yedekVerisiOku(vt),
        an,
        butun: butun,
        ortaktan: ortaktan,
      );
    });
  } on YedekHatasi {
    rethrow;
  } on Object catch (e, iz) {
    // Veritabanının hatası yazılan değerleri de taşır.
    Error.throwWithStackTrace(KayitHatasi(e), iz);
  }
}

/// Boş tablolara [veri]yi yazar ve yazılanı denetler.
Future<void> _yaz(Veritabani vt, YedekVerisi veri) async {
  final tablolar = {
    for (final t in yedeklenenTablolar(vt)) t.actualTableName: t,
  };
  if (veri.length != tablolar.length ||
      !tablolar.keys.every(veri.containsKey)) {
    throw const YedekHatasi(YedekSorunu.bozuk);
  }
  final girenler = {
    for (final MapEntry(key: ad, value: t) in tablolar.entries)
      t: [
        for (final s in veri[ad]!)
          if (_girer(t, s)) s,
      ],
  };
  await vt.batch((b) {
    for (final MapEntry(key: t, value: satirlar) in girenler.entries) {
      for (final s in satirlar) {
        // Sütun adları SQL'e yazılır; yalnız şemadakiler geçer.
        if (s.isEmpty || !s.keys.every(t.columnsByName.containsKey)) {
          throw const YedekHatasi(YedekSorunu.bozuk);
        }
        b.customStatement(
          'INSERT INTO "${t.actualTableName}" (${s.keys.join(', ')}) '
          'VALUES (${List.filled(s.length, '?').join(', ')})',
          [...s.values],
          [TableUpdate.onTable(t, kind: UpdateKind.insert)],
        );
      }
    }
  });
  await _denetle(vt, girenler);
}

/// SQLite'ın kendisinin yakalamadığı bozukluklar.
Future<void> _denetle(
  Veritabani vt,
  Map<TableInfo<Table, Object?>, List<_Satir>> girenler,
) async {
  void olmali(bool dogru) {
    if (!dogru) throw const YedekHatasi(YedekSorunu.bozuk);
  }

  final yazilan = await yedekVerisiOku(vt);
  for (final MapEntry(key: t, value: satirlar) in girenler.entries) {
    // Gün, tekrar, öncelik ve anlar okunabiliyor mu; okunamayan hata atar.
    await vt.select(t).get();
    // SQLite sayıyı metne, metni sayıya sessizce çevirir.
    final duran = _dizin(t, yazilan[t.actualTableName]!);
    olmali(duran.length == satirlar.length);
    for (final s in satirlar) {
      final d = duran[_kimlik(t, s)];
      olmali(d != null && s.keys.every((k) => s[k] == d[k]));
    }
  }

  final acikSeriler = <Object>{};
  for (final g in yazilan['gorev']!) {
    for (final saat in [g['saat'], g['seri_saat']].nonNulls) {
      olmali(GunSaati.dene('$saat') != null);
    }
    final seri = g['seri'];
    olmali((seri == null) == (g['tekrar'] == null));
    olmali((seri == null) == (g['seri_tarih'] == null));
    olmali(seri != null || g['seri_saat'] == null);
    if (seri != null && g['tamamlanma'] == null && g['silinme'] == null) {
      olmali(acikSeriler.add(seri));
    }
  }
}

/// Yüklemenin değiştirdiği alanları `degisiklik` tablosunda işaretler;
/// eşitleme yüklemeyi de böyle görür. [ortaktan] gelen kayıt açıldığı andan
/// beri öyledir: ortakta hâlâ duruyorsa, iki kişinin oradaki değişiklikleri
/// yedeğin üstüne gelir.
Future<void> _degisiklikleriYaz(
  Veritabani vt,
  YedekVerisi eski,
  YedekVerisi yeni,
  DateTime an, {
  required bool butun,
  required Set<String> ortaktan,
}) async {
  DateTime degisme(String kayit) => ortaktan.contains(kayit)
      ? DateTime.fromMillisecondsSinceEpoch(olusmaAni(kayit))
      : an;
  final silinen = <(String, String)>[];
  final degisen = <(String, String), Set<String>>{};
  final ortaklar = {
    for (final tablo in ['liste', 'gorev'])
      for (final s in yeni[tablo]!)
        if (s['ortak'] == 1) s['kimlik'],
  };
  void degisti(String tur, String kayit, String sutun) =>
      (degisen[(tur, kayit)] ??= {}).add(sutun);
  for (final t in <TableInfo<Table, Object?>>[
    vt.listeler,
    vt.etiketler,
    vt.gorevler,
    vt.altGorevler,
  ]) {
    final ad = t.actualTableName;
    final once = _dizin(t, eski[ad]!);
    final sonra = _dizin(t, yeni[ad]!);
    for (final kimlik in once.keys) {
      if (!sonra.containsKey(kimlik)) silinen.add((ad, kimlik));
    }
    for (final MapEntry(key: kimlik, value: s) in sonra.entries) {
      // Ortak olan değişmedi; alt görev göreviyle birliktedir.
      if (ortaklar.contains(s['gorev'] ?? kimlik)) continue;
      final o = once[kimlik] ?? const {};
      // Boş sütun satırda yer almaz; bütünü istenirse onlar da sayılır.
      for (final sutun
          in butun ? esitlenenAlanlar[ad]!.keys : {...o.keys, ...s.keys}) {
        // Hangi alanda durduğu ve kimin yapacağı, kişiselde eşitlenmez.
        if (const ['kimlik', 'ortak', 'yapacak'].contains(sutun)) continue;
        if (butun || o[sutun] != s[sutun]) {
          degisti(ad, kimlik, sutun);
        }
      }
    }
  }
  final once = _etiketler(eski);
  final sonra = _etiketler(yeni);
  for (final g in yeni['gorev']!) {
    final kimlik = g['kimlik']! as String;
    if (once[kimlik] == sonra[kimlik]) continue;
    if (ortaklar.contains(kimlik)) {
      degisti('ek', ekKimligi(kimlik), 'etiketler');
    } else {
      degisti('gorev', kimlik, 'etiketler');
    }
  }
  await vt.batch((b) {
    for (final (tur, kayit) in silinen) {
      b.kaldirildi(Yer.kisisel, tur, kayit, an);
    }
    for (final MapEntry(key: (tur, kayit), value: sutunlar)
        in degisen.entries) {
      b.degisti(Yer.kisisel, tur, kayit, sutunlar, degisme(kayit));
      // Hesaba ulaştığı bilinmeyen kaydı, sonradan öğrenilen silme götürmez.
      if (butun) {
        b.customStatement(
          'DELETE FROM esitlenen WHERE ortak = 0 AND kayit = ?',
          [kayit],
        );
      }
    }
  });
}

/// Görevin etiketleri, sırasıyla tek metinde.
Map<String, String> _etiketler(YedekVerisi veri) {
  final sonuc = <String, List<(int, String)>>{};
  for (final b in veri['gorev_etiket']!) {
    (sonuc[b['gorev']! as String] ??= []).add((
      b['sira']! as int,
      b['etiket']! as String,
    ));
  }
  return {
    for (final MapEntry(:key, :value) in sonuc.entries)
      key: (value..sort((a, b) => a.$1.compareTo(b.$1)))
          .map((e) => e.$2)
          .join(' '),
  };
}

bool _girer(TableInfo<Table, Object?> t, _Satir satir) =>
    t is! $AyarlarTable || AyarDeposu.yedeklenenler.contains(satir['ad']);

List<String> _anahtar(TableInfo<Table, Object?> t) => [
  for (final s in t.$primaryKey) s.$name,
];

String _kimlik(TableInfo<Table, Object?> t, _Satir satir) =>
    [for (final a in _anahtar(t)) satir[a]].join(' ');

Map<String, _Satir> _dizin(
  TableInfo<Table, Object?> t,
  List<_Satir> satirlar,
) => {for (final s in satirlar) _kimlik(t, s): s};
