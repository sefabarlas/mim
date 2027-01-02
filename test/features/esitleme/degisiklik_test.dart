import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  var simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;
  late ListeDeposu listeler;
  late AltGorevDeposu altlar;

  setUp(() {
    simdi = DateTime(2026, 12, 24, 15, 5);
    vt = Veritabani(NativeDatabase.memory());
    depo = testDeposu(vt, () => simdi);
    listeler = testListeDeposu(vt, () => simdi);
    altlar = AltGorevDeposu(
      vt,
      simdi: () => simdi,
      kimlikUret: () => 'alt-${simdi.microsecondsSinceEpoch}',
    );
  });
  tearDown(() => vt.close());

  int ms(DateTime an) => an.millisecondsSinceEpoch;
  Future<List<DegisiklikKaydi>> satirlar(String kayit) async => [
    for (final d in await vt.select(vt.degisiklikler).get())
      if (d.kayit == kayit) d,
  ];
  Future<Set<String>> alanlar(String kayit) async => {
    for (final d in await satirlar(kayit)) d.alan,
  };
  Future<DegisiklikKaydi> isaret(String kayit) async =>
      (await satirlar(kayit)).singleWhere((d) => d.alan.isEmpty);

  test('değişen ve silinen, izleyenlere haber verir', () async {
    final haberler = <int>[];
    final dinleme = Birlestirici.bekleyenSayisi(vt).listen(haberler.add);
    await pumpEventQueue();
    final g = await depo.ekle(const Cozum(ad: 'a'));
    await pumpEventQueue();
    await depo.sil(g.kimlik);
    await depo.ekle(const Cozum(ad: 'b'));
    await pumpEventQueue();
    expect(haberler, [0, 1, 2]);
    var silindi = 0;
    final silme = vt
        .tableUpdates(TableUpdateQuery.onTable(vt.degisiklikler))
        .listen((_) => silindi++);
    await vt.batch((b) => b.kaldirildi(Yer.kisisel, 'gorev', g.kimlik, simdi));
    await pumpEventQueue();
    expect(silindi, 1);
    await dinleme.cancel();
    await silme.cancel();
  });

  test('şemadaki her sütunun eşitlenip eşitlenmeyeceği bellidir', () {
    for (final t in <TableInfo<Table, Object?>>[
      vt.listeler,
      vt.etiketler,
      vt.gorevler,
      vt.altGorevler,
    ]) {
      expect(
        {for (final s in t.$columns) s.$name},
        {
          'kimlik',
          ...esitlenenAlanlar[t.actualTableName]!.keys,
          // Hangi alanda durduğu değer olarak gönderilmez.
          if (t == vt.listeler || t == vt.gorevler) 'ortak',
          // Kişiselde kimin yapacağı yoktur.
          ...?ortakAlanlar[t.actualTableName]?.keys.where((s) => s != 'son'),
        }.difference({'etiketler'}),
        reason: t.actualTableName,
      );
    }
  });

  test('aynı alana iki yazma tek satırdır, zamanı hep ilerler', () async {
    final g = await depo.ekle(const Cozum(ad: 'süt'));
    final ilk = (await satirlar(g.kimlik)).singleWhere((d) => d.alan == 'ad');
    expect((ilk.zaman, ilk.bekliyor, ilk.hazir), (ms(simdi), true, null));

    simdi = simdi.subtract(const Duration(hours: 2));
    await depo.guncelle(g.kimlik, ad: 'yoğurt');
    final son = (await satirlar(g.kimlik)).singleWhere((d) => d.alan == 'ad');
    expect(son.zaman, ilk.zaman + 1);

    simdi = simdi.add(const Duration(days: 1));
    await depo.guncelle(g.kimlik, ad: 'peynir');
    expect(
      (await satirlar(g.kimlik)).singleWhere((d) => d.alan == 'ad').zaman,
      ms(simdi),
    );
  });

  test('yeniden yazılan alan gönderilmek üzere bekler', () async {
    final g = await depo.ekle(const Cozum(ad: 'süt'));
    await vt.customStatement(
      "UPDATE degisiklik SET bekliyor = 0, hazir = x'01'",
    );
    await depo.guncelle(g.kimlik, ad: 'yoğurt');
    expect({
      for (final d in await satirlar(g.kimlik)) (d.alan, d.bekliyor, d.hazir),
    }, containsAll([('ad', true, null)]));
    expect(
      (await satirlar(g.kimlik)).singleWhere((d) => d.alan == 'sira').bekliyor,
      isFalse,
    );
  });

  test('tarih, saat ve tekrar tek alandır', () async {
    final g = await depo.ekle(
      const Cozum(ad: 'ilaç', tarih: Gun(2026, 12, 24), tekrar: GunlukTekrar()),
    );
    expect(await alanlar(g.kimlik), {'ad', 'sira', 'zaman'});
  });

  group('kalıcı silme', () {
    test('görev ve alt görevleri yalnız silindi işareti bırakır', () async {
      final g = await depo.ekle(
        const Cozum(
          ad: 'ilaç',
          tarih: Gun(2026, 12, 24),
          tekrar: GunlukTekrar(),
        ),
      );
      final a = (await altlar.ekle(g.kimlik, 'su'))!;
      final geri = (await depo.tamamla(g.kimlik))!;
      final sonraki = (await vt.select(vt.gorevler).get()).last.kimlik;
      final sonrakiAlt = (await vt.select(vt.altGorevler).get()).last.kimlik;
      await geri();
      for (final k in [sonraki, sonrakiAlt]) {
        expect(await alanlar(k), {''});
        expect((await isaret(k)).silindi, isTrue);
      }
      expect(await alanlar(a), isNot(contains('')));
    });

    test('liste ve etiket geri alınınca canlandı olur', () async {
      final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
      final g = await depo.ekle(
        Cozum(ad: 'süt', liste: ev, etiketler: const ['market']),
      );
      final etiket = g.etiketler.single.kimlik;
      final geri = [
        (await listeler.listeSil(ev))!,
        (await listeler.etiketSil(etiket))!,
      ];
      expect((await isaret(ev)).silindi, isTrue);
      expect(await alanlar(etiket), {''});
      final silme = (await isaret(ev)).zaman;
      for (final g in geri) {
        await g();
      }
      final canlanan = await isaret(ev);
      expect((canlanan.silindi, canlanan.bekliyor), (false, true));
      expect(canlanan.zaman, greaterThan(silme));
      expect(await alanlar(ev), {'', 'ad', 'renk', 'sira'});
      expect(await alanlar(etiket), {'', 'ad', 'renk'});
    });

    test('alt görev silinir, geri alınır, yeniden silinir', () async {
      final g = await depo.ekle(const Cozum(ad: 'market'));
      final a = (await altlar.ekle(g.kimlik, 'süt'))!;
      final geri = (await altlar.sil(a))!;
      expect(await alanlar(a), {''});
      await geri();
      final canli = await isaret(a);
      // Boş alan da gider; sunucudaki eskisi geri gelmez.
      expect(await alanlar(a), {'', 'gorev', 'ad', 'sira', 'tamamlanma'});
      await altlar.sil(a);
      final silme = await isaret(a);
      expect(silme.silindi, isTrue);
      expect(silme.zaman, greaterThan(canli.zaman));
    });
  });

  test('çöpe atmak kalıcı silme değildir', () async {
    final g = await depo.ekle(const Cozum(ad: 'süt'));
    await depo.sil(g.kimlik);
    expect(await alanlar(g.kimlik), {'ad', 'sira', 'silinme'});
  });
}
