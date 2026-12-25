import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';
import 'semalar/schema.dart';

void main() {
  late SchemaVerifier denetci;
  setUpAll(() => denetci = SchemaVerifier(GeneratedHelper()));

  for (final eski in [1, 2, 3]) {
    test('$eski. sürümün şeması 4 olur', () async {
      final vt = Veritabani(await denetci.startAt(eski));
      addTearDown(vt.close);
      await denetci.migrateAndValidate(vt, 4);
    });
  }

  test('0.1.0’daki kayıtlar geçişten aynen çıkar', () async {
    final sema = await denetci.schemaAt(1);
    sema.rawDatabase
      ..execute(
        'INSERT INTO gorev (kimlik, ad, not_metni, tarih, saat, oncelik, sira, '
        "tamamlanma) VALUES ('g1', 'İğne yaptır', 'aç karnına', '2026-12-25', "
        "'10:30', 'yuksek', 1, NULL), ('g2', 'Ekmek al', NULL, NULL, NULL, "
        "'yok', 2, '2026-12-24T12:05:00.000Z')",
      )
      ..execute("INSERT INTO etiket VALUES ('e1', 'sağlık', 'gri')")
      ..execute("INSERT INTO gorev_etiket VALUES ('g1', 'e1', 0)")
      ..execute(
        'INSERT INTO degisiklik (tur, kayit, alan, an) VALUES '
        "('gorev', 'g1', 'ad', '2026-12-24T12:00:00.000Z')",
      );

    final vt = Veritabani(sema.newConnection());
    addTearDown(vt.close);
    final simdi = DateTime(2026, 12, 24, 15, 5);
    final depo = GorevDeposu(vt, simdi: () => simdi, kimlikUret: () => 'yeni');

    final g = (await depo.gorev('g1').first)!;
    expect(
      (g.ad, g.not, g.tarih, g.saat, g.oncelik),
      (
        'İğne yaptır',
        'aç karnına',
        const Gun(2026, 12, 25),
        const GunSaati(10, 30),
        Oncelik.yuksek,
      ),
    );
    expect([for (final e in g.etiketler) e.ad], ['sağlık']);
    expect(g.hatirlatmalar, isEmpty);
    final biten = await (vt.select(
      vt.gorevler,
    )..where((g) => g.kimlik.equals('g2'))).getSingle();
    expect(biten.tamamlanma, DateTime.utc(2026, 12, 24, 12, 5));
    expect((await vt.select(vt.degisiklikler).getSingle()).kayit, 'g1');

    // Eski görev yazılabilir ve hatırlatılacaklar arasındadır.
    expect((await depo.hatirlatilacaklar()).single.kimlik, 'g1');
    await depo.tamamla('g1');
    expect(await depo.hatirlatilacaklar(), isEmpty);
  });

  test('0.2.0’daki kayıtlar aynen çıkar, tekrar eklenebilir', () async {
    final sema = await denetci.schemaAt(2);
    sema.rawDatabase
      ..execute(
        'INSERT INTO gorev (kimlik, ad, not_metni, tarih, saat, oncelik, sira, '
        "tamamlanma, silinme) VALUES ('g1', 'İlacı iç', 'tok karnına', "
        "'2026-12-24', '15:00', 'orta', 1, NULL, NULL), ('g2', 'Eski', NULL, "
        "NULL, NULL, 'yok', 2, NULL, '2026-12-24T12:05:00.000Z')",
      )
      ..execute("INSERT INTO etiket VALUES ('e1', 'sağlık', 'gri')")
      ..execute("INSERT INTO gorev_etiket VALUES ('g1', 'e1', 0)")
      ..execute(
        'INSERT INTO hatirlatma (bildirim, gorev, gorev_ani, sira) VALUES '
        "(16, 'g1', '${DateTime(2026, 12, 24, 15).toUtc().toIso8601String()}', "
        '0)',
      )
      ..execute("INSERT INTO ayar VALUES ('kontrolGoruldu', 'evet')")
      ..execute(
        'INSERT INTO degisiklik (tur, kayit, alan, an) VALUES '
        "('gorev', 'g1', 'ad', '2026-12-24T12:00:00.000Z')",
      );

    final vt = Veritabani(sema.newConnection());
    addTearDown(vt.close);
    final simdi = DateTime(2026, 12, 24, 15, 5);
    var no = 0;
    final depo = GorevDeposu(
      vt,
      simdi: () => simdi,
      kimlikUret: () => 'yeni${++no}',
    );

    final g = (await depo.gorev('g1').first)!;
    expect(
      (g.ad, g.not, g.tarih, g.saat, g.oncelik, g.seri),
      (
        'İlacı iç',
        'tok karnına',
        const Gun(2026, 12, 24),
        const GunSaati(15, 0),
        Oncelik.orta,
        null,
      ),
    );
    expect([for (final e in g.etiketler) e.ad], ['sağlık']);
    expect(g.hatirlatmalar, {0});
    final kayitlar = await vt.select(vt.gorevler).get();
    expect(kayitlar, hasLength(2));
    expect(kayitlar.last.silinme, DateTime.utc(2026, 12, 24, 12, 5));
    expect((await vt.select(vt.ayarlar).getSingle()).ad, 'kontrolGoruldu');
    expect(await vt.select(vt.degisiklikler).get(), hasLength(1));

    await depo.tekrarla('g1', const GunlukTekrar());
    await depo.tamamla('g1');
    final yeni = (await vt.select(vt.gorevler).get()).last;
    expect((yeni.ad, yeni.tarih), ('İlacı iç', const Gun(2026, 12, 25)));
  });

  test('0.3.0’daki tekrarlayan görev aynen çıkar, listeye konabilir', () async {
    final sema = await denetci.schemaAt(3);
    sema.rawDatabase
      ..execute(
        'INSERT INTO gorev (kimlik, ad, not_metni, tarih, saat, oncelik, sira, '
        'tamamlanma, silinme, tekrar, seri, seri_tarih, seri_saat) VALUES '
        "('g1', 'İlacı iç', 'tok karnına', '2026-12-24', '16:05', 'orta', 1, "
        "NULL, NULL, 'gun/1', 's1', '2026-12-24', '15:00'), "
        "('g0', 'İlacı iç', NULL, '2026-12-23', '15:00', 'orta', 1, "
        "'2026-12-23T12:05:00.000Z', NULL, 'gun/1', 's1', '2026-12-23', "
        "'15:00')",
      )
      ..execute("INSERT INTO etiket VALUES ('e1', 'sağlık', 'gri')")
      ..execute("INSERT INTO gorev_etiket VALUES ('g1', 'e1', 0)")
      ..execute("INSERT INTO ayar VALUES ('kontrolGoruldu', 'evet')")
      ..execute(
        'INSERT INTO degisiklik (tur, kayit, alan, an) VALUES '
        "('gorev', 'g1', 'ad', '2026-12-24T12:00:00.000Z')",
      );

    final vt = Veritabani(sema.newConnection());
    addTearDown(vt.close);
    final simdi = DateTime(2026, 12, 24, 15, 5);
    final depo = testDeposu(vt, () => simdi);
    final listeler = testListeDeposu(vt, () => simdi);

    final g = (await depo.gorev('g1').first)!;
    expect(
      (g.ad, g.not, g.tarih, g.saat, g.oncelik, g.tekrar),
      (
        'İlacı iç',
        'tok karnına',
        const Gun(2026, 12, 24),
        const GunSaati(16, 5),
        Oncelik.orta,
        const GunlukTekrar(),
      ),
    );
    expect(
      (g.seri!.kimlik, g.seri!.tarih, g.seri!.saat),
      ('s1', const Gun(2026, 12, 24), const GunSaati(15, 0)),
    );
    expect([for (final e in g.etiketler) e.ad], ['sağlık']);
    expect(g.liste, isNull);
    expect(g.altGorevler, isEmpty);
    expect(
      (await depo.gorev('g0').first)!.tamamlanma,
      DateTime.utc(2026, 12, 23, 12, 5).toLocal(),
    );
    expect((await vt.select(vt.ayarlar).getSingle()).ad, 'kontrolGoruldu');
    expect(await vt.select(vt.degisiklikler).get(), hasLength(1));

    final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
    await depo.listeyeTasi('g1', ev);
    await depo.tamamla('g1');
    final yeni = (await vt.select(vt.gorevler).get()).last;
    expect((yeni.tarih, yeni.liste), (const Gun(2026, 12, 25), ev));
  });
}
