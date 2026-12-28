import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/degisiklik_izi.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late Veritabani vt;
  late DateTime simdi;
  late GorevDeposu depo;
  late AltGorevDeposu altlar;

  /// Aynı kimliklerle başlayan bir telefon.
  Future<String> kur() async {
    simdi = DateTime(2026, 12, 24, 15);
    vt = bellekVeritabani();
    addTearDown(vt.close);
    depo = testDeposu(vt, () => simdi);
    altlar = testAltDeposu(vt, () => simdi);
    final g = await depo.ekle(
      const Cozum(ad: 'ilaç', tarih: Gun(2026, 12, 24), tekrar: GunlukTekrar()),
    );
    await altlar.ekle(g.kimlik, 'su');
    await altlar.ekle(g.kimlik, 'yemek');
    return g.kimlik;
  }

  Future<GorevKaydi> acik() async =>
      (await vt.select(vt.gorevler).get()).singleWhere(
        (g) => g.tamamlanma == null && g.silinme == null && g.seri != null,
      );
  Future<List<String>> altKimlikleri(String gorev) async => [
    for (final a in (await depo.gorev(gorev).first)!.altGorevler) a.kimlik,
  ];

  test('iki telefonda ayrı günlerde biten iş aynı sefere geçer', () async {
    final sonuclar = <(String, List<String>, Gun?)>[];
    for (final bitis in [
      DateTime(2026, 12, 24, 20),
      DateTime(2026, 12, 26, 9),
    ]) {
      final g = await kur();
      simdi = bitis;
      await depo.tamamla(g);
      final yeni = await acik();
      sonuclar.add((yeni.kimlik, await altKimlikleri(yeni.kimlik), yeni.tarih));
    }
    final [bir, iki] = sonuclar;
    expect(iki.$1, bir.$1);
    expect(iki.$2, bir.$2);
    expect(bir.$2.toSet(), hasLength(2));
    expect(
      (bir.$3, iki.$3),
      (const Gun(2026, 12, 25), const Gun(2026, 12, 27)),
    );
    expect(bir.$1, matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-')));
  });

  test('ardışık seferlerin kimlikleri ayrıdır', () async {
    var g = await kur();
    final gorulen = {g};
    for (var i = 0; i < 5; i++) {
      await depo.tamamla(g);
      g = (await acik()).kimlik;
      expect(gorulen.add(g), isTrue);
      simdi = simdi.add(const Duration(days: 1));
    }
  });

  test('bitir, geri al, yeniden bitir: tek sonraki sefer, canlanmış', () async {
    final g = await kur();
    final geri = (await depo.tamamla(g))!;
    final ilk = (await acik()).kimlik;
    await geri();
    final iz = DegisiklikIzi(vt);
    expect(await iz.yeni(ilk), {'gorev silindi'});
    await depo.tamamla(g);
    expect((await acik()).kimlik, ilk);
    expect(await vt.select(vt.gorevler).get(), hasLength(2));
    expect(
      await iz.yeni(ilk),
      containsAll(['gorev canlandi', 'gorev ad', 'gorev zaman']),
    );
  });

  test('sonraki seferin kimliği çöpte doluysa yenisi yine açılır', () async {
    final g = await kur();
    await depo.tamamla(g);
    final ilk = (await acik()).kimlik;
    // Sefer çöpteyken öncekini yeniden açıp seriye bağlı bırakan eski veri.
    await depo.sil(ilk);
    await vt.customStatement(
      "UPDATE gorev SET tamamlanma = NULL WHERE kimlik = '$g'",
    );
    await depo.tamamla(g);
    final yeni = await acik();
    expect(yeni.kimlik, isNot(ilk));
    expect(await altKimlikleri(yeni.kimlik), hasLength(2));
    expect(
      await CopDeposu(
        vt,
        simdi: () => simdi,
        kimlikUret: () => 'x',
      ).cop(simdi).first,
      hasLength(1),
    );
  });

  test('sırası eşit olanlar her listede kimlik sırasındadır', () async {
    vt = bellekVeritabani();
    addTearDown(vt.close);
    simdi = DateTime(2026, 12, 24, 15);
    depo = testDeposu(vt, () => simdi);
    Future<void> yaz(String k, {bool tarihli = false}) async {
      await vt
          .into(vt.gorevler)
          .insert(
            GorevlerCompanion.insert(
              kimlik: k,
              ad: k,
              oncelik: Oncelik.yok,
              sira: 1,
              tarih: Value(tarihli ? const Gun(2026, 12, 30) : null),
            ),
          );
    }

    for (final k in ['t2', 't3', 't1']) {
      await yaz(k, tarihli: true);
    }
    for (final k in ['g2', 'g3', 'g1']) {
      await yaz(k);
      await vt
          .into(vt.altGorevler)
          .insert(
            AltGorevlerCompanion.insert(
              kimlik: 'a$k',
              gorev: 't1',
              ad: k,
              sira: 1,
            ),
          );
    }
    List<String> adlar(Iterable<dynamic> l) => [
      // Her kaydın kimliği okunur.
      // ignore: avoid_dynamic_calls
      for (final g in l) g.kimlik as String,
    ];
    expect(adlar(await depo.yaklasan(const Gun(2026, 12, 24)).first), [
      't1',
      't2',
      't3',
    ]);
    expect(adlar(await depo.gelenKutusu().first), ['g3', 'g2', 'g1']);
    expect(adlar(await depo.tarihsizler().first), ['g3', 'g2', 'g1']);
    expect(adlar((await depo.gorev('t1').first)!.altGorevler), [
      'ag1',
      'ag2',
      'ag3',
    ]);
  });
}
