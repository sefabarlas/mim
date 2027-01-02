import 'dart:io';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/uygulama.dart';
import 'semalar/schema.dart';

void main() {
  late SchemaVerifier denetci;
  setUpAll(() => denetci = SchemaVerifier(GeneratedHelper()));

  for (final eski in [1, 2, 3, 4, 5, 6]) {
    test('$eski. sürümün şeması 7 olur', () async {
      final vt = Veritabani(await denetci.startAt(eski));
      addTearDown(vt.close);
      await denetci.migrateAndValidate(vt, 7);
    });
  }

  group('0.8.0’dan geçiş', () {
    /// İçinde bir görev olan 4. sürüm dosyası.
    Future<File> dosya4() async {
      final klasor = Directory.systemTemp.createTempSync('mim_gecis');
      addTearDown(() => klasor.deleteSync(recursive: true));
      final sema = await denetci.schemaAt(4);
      sema.rawDatabase
        ..execute(
          'INSERT INTO gorev (kimlik, ad, oncelik, sira) '
          "VALUES ('g1', 'süt', 'yok', 1)",
        )
        ..execute(
          'INSERT INTO degisiklik (tur, kayit, alan, an) VALUES '
          "('gorev', 'g1', 'ad', '2026-12-24T12:00:00.000Z')",
        )
        ..execute("VACUUM INTO '${klasor.path}/mim.sqlite'");
      return File('${klasor.path}/mim.sqlite');
    }

    test('yarıda kalırsa bir sonraki açılışta baştan yapılır', () async {
      final dosya = await dosya4();
      // Eski günlük kaldırıldıktan sonraki bir adım düşer.
      sqlite3.open(dosya.path)
        ..execute('CREATE INDEX yabanci ON gorev (ad)')
        ..close();
      final yarim = dosyaVeritabani(dosya);
      await expectLater(yarim.select(yarim.gorevler).get(), throwsA(anything));
      await yarim.close();
      sqlite3.open(dosya.path)
        ..execute('DROP INDEX yabanci')
        ..close();

      final vt = dosyaVeritabani(dosya);
      addTearDown(vt.close);
      expect((await vt.select(vt.gorevler).getSingle()).ad, 'süt');
      expect((await vt.select(vt.degisiklikler).getSingle()).alan, 'ad');
    });

    test('Mim ile arka plan aynı anda açarsa ikisi de çalışır', () async {
      for (var i = 0; i < 12; i++) {
        final dosya = await dosya4();
        final ikisi = [dosyaVeritabani(dosya), dosyaVeritabani(dosya)];
        final gelen = await Future.wait([
          for (final (n, vt) in ikisi.indexed)
            Future<void>.delayed(Duration(milliseconds: n * i))
                .then((_) => vt.select(vt.gorevler).getSingle()),
        ]);
        expect([for (final g in gelen) g.ad], ['süt', 'süt']);
        for (final vt in ikisi) {
          await vt.close();
        }
      }
    });
  });

  group('0.9.0’dan geçiş', () {
    /// İçinde gönderilmiş, bekleyen ve silinmiş kayıtlar olan 5. sürüm dosyası.
    Future<File> dosya5() async {
      final klasor = Directory.systemTemp.createTempSync('mim_gecis');
      addTearDown(() => klasor.deleteSync(recursive: true));
      final sema = await denetci.schemaAt(5);
      sema.rawDatabase
        ..execute("INSERT INTO liste VALUES ('l1', 'Ev', 'cam', 1)")
        ..execute(
          'INSERT INTO gorev (kimlik, ad, oncelik, sira, liste) VALUES '
          "('g1', 'süt', 'yok', 1, 'l1'), ('g2', 'ekmek', 'yok', 2, NULL)",
        )
        ..execute("INSERT INTO alt_gorev VALUES ('a1', 'g1', 'yarım', 1, NULL)")
        ..execute(
          'INSERT INTO degisiklik '
          '(tur, kayit, alan, zaman, bekliyor, silindi, hazir) VALUES '
          "('gorev', 'g1', 'ad', 5, 1, NULL, x'0102'), "
          "('gorev', 'g1', 'sira', 4, 0, NULL, NULL), "
          "('gorev', 'eski', '', 9, 1, 1, NULL)",
        )
        ..execute("INSERT INTO esitlenen VALUES ('g1'), ('l1')")
        ..execute("INSERT INTO yabanci VALUES (x'0a', x'0b', 7, x'0c')")
        ..execute("INSERT INTO cihaz VALUES ('c1', 'iPhone')")
        ..execute(
          'INSERT INTO hesap (tek, cihaz, alan, nesil, sira, ilk, girisler) '
          "VALUES (1, 'c1', 'kisisel', 'n1', 42, 0, 'google')",
        )
        ..execute("VACUUM INTO '${klasor.path}/mim.sqlite'");
      return File('${klasor.path}/mim.sqlite');
    }

    Future<void> hepsiYerinde(Veritabani vt) async {
      expect(
        [
          for (final g in await vt.select(vt.gorevler).get())
            (g.kimlik, g.ad, g.liste, g.ortak),
        ],
        [('g1', 'süt', 'l1', false), ('g2', 'ekmek', null, false)],
      );
      final l = await vt.select(vt.listeler).getSingle();
      expect((l.ad, l.renk, l.ortak), ('Ev', 'cam', false));
      expect((await vt.select(vt.altGorevler).getSingle()).ad, 'yarım');
      expect(
        {
          for (final d in await vt.select(vt.degisiklikler).get())
            (
              (d.ortak, d.tur, d.kayit, d.alan),
              (d.zaman, d.bekliyor, d.silindi, d.hazir?.join(' ')),
            ),
        },
        {
          ((false, 'gorev', 'g1', 'ad'), (5, true, null, '1 2')),
          ((false, 'gorev', 'g1', 'sira'), (4, false, null, null)),
          ((false, 'gorev', 'eski', ''), (9, true, true, null)),
        },
      );
      expect(
        {
          for (final e in await vt.select(vt.esitlenenler).get())
            (e.ortak, e.kayit),
        },
        {(false, 'g1'), (false, 'l1')},
      );
      final y = await vt.select(vt.yabancilar).getSingle();
      expect(
        (y.ortak, [...y.kayit, ...y.etiket, ...y.veri].join(' '), y.zaman),
        (false, '10 11 12', 7),
      );
      final h = await vt.select(vt.hesaplar).getSingle();
      expect((h.alan, h.nesil, h.sira, h.ilk), ('kisisel', 'n1', 42, false));
      expect((await vt.select(vt.cihazlar).getSingle()).ad, 'iPhone');
      expect(await vt.select(vt.ortakliklar).get(), isEmpty);
    }

    test('her kayıt durur ve kişiseldir, bekleyenler bekler', () async {
      final vt = dosyaVeritabani(await dosya5());
      addTearDown(vt.close);
      await hepsiYerinde(vt);
    });

    test('aynı kayıt iki yerde ayrı ayrı izlenebilir', () async {
      final vt = dosyaVeritabani(await dosya5());
      addTearDown(vt.close);
      await vt
          .into(vt.degisiklikler)
          .insert(
            const DegisiklikKaydi(
              ortak: true,
              tur: 'gorev',
              kayit: 'g1',
              alan: 'ad',
              zaman: 6,
              bekliyor: true,
            ),
          );
      await vt
          .into(vt.esitlenenler)
          .insert(const EsitlenenKaydi(ortak: true, kayit: 'g1'));
      expect(await vt.select(vt.degisiklikler).get(), hasLength(4));
      expect(await vt.select(vt.esitlenenler).get(), hasLength(3));
    });

    test('yarıda kalırsa bir sonraki açılışta baştan yapılır', () async {
      final dosya = await dosya5();
      // Tablolar yeniden kurulduktan sonraki bir adım düşer.
      sqlite3.open(dosya.path)
        ..execute('CREATE INDEX ortaklik ON gorev (ad)')
        ..close();
      final yarim = dosyaVeritabani(dosya);
      await expectLater(yarim.select(yarim.gorevler).get(), throwsA(anything));
      await yarim.close();
      final ham = sqlite3.open(dosya.path);
      expect(ham.userVersion, 5);
      ham
        ..execute('DROP INDEX ortaklik')
        ..close();

      final vt = dosyaVeritabani(dosya);
      addTearDown(vt.close);
      await hepsiYerinde(vt);
    });
  });

  test('0.10.0’daki ortaklık durur, kimin yapacağı belli değildir', () async {
    final sema = await denetci.schemaAt(6);
    sema.rawDatabase
      ..execute("INSERT INTO liste VALUES ('l1', 'Ev', 'cam', 1, 1)")
      ..execute(
        'INSERT INTO gorev (kimlik, ad, oncelik, sira, liste, ortak) '
        "VALUES ('g1', 'süt', 'yok', 1, 'l1', 1)",
      )
      ..execute(
        'INSERT INTO ortaklik (tek, kisisel, alan, nesil, sira, ilk, uye) '
        "VALUES (1, 'k', 'o', 'n', 42, 0, 'u')",
      );
    final vt = Veritabani(sema.newConnection());
    addTearDown(vt.close);
    final g = await vt.select(vt.gorevler).getSingle();
    expect((g.ad, g.ortak, g.yapacak), ('süt', true, null));
    final o = await vt.select(vt.ortakliklar).getSingle();
    expect((o.alan, o.sira, o.uye, o.ulastirilan), ('o', 42, 'u', 0));
  });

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

  test('0.8.0’ın değişiklik günlüğü alan başına tek satıra iner', () async {
    final sema = await denetci.schemaAt(4);
    String kayit(String tur, String kayit, String alan, int dakika) =>
        "('$tur', '$kayit', '$alan', "
        "'2026-12-24T12:${'$dakika'.padLeft(2, '0')}:00.000Z')";
    sema.rawDatabase
      ..execute("INSERT INTO liste VALUES ('l1', 'Ev', 'cam', 1)")
      ..execute(
        'INSERT INTO gorev (kimlik, ad, tarih, saat, oncelik, sira, silinme, '
        "liste) VALUES ('g1', 'Süt', '2026-12-24', '15:00', 'yok', 1, "
        "'2026-12-24T12:09:00.000Z', 'l1')",
      )
      ..execute("INSERT INTO alt_gorev VALUES ('a1', 'g1', 'yarım', 1, NULL)")
      ..execute(
        'INSERT INTO degisiklik (tur, kayit, alan, an) VALUES '
        '${[
          kayit('gorev', 'g1', 'ad', 1),
          kayit('gorev', 'g1', 'tarih', 2),
          kayit('gorev', 'g1', 'saat', 5),
          kayit('gorev', 'g1', 'ad', 4),
          kayit('gorev', 'g1', 'silinme', 9),
          kayit('alt_gorev', 'a1', 'ad', 3),
          // Silinip geri alınmış liste; silme hiçbir yere gitmemişti.
          kayit('liste', 'l1', 'silinme', 6),
          kayit('liste', 'l1', 'ad', 7),
          // Kalıcı silinenler.
          kayit('gorev', 'yok', 'silinme', 8),
          kayit('etiket', 'eski', 'ad', 1),
          kayit('etiket', 'eski', 'silinme', 2),
        ].join(', ')}',
      );
    final vt = Veritabani(sema.newConnection());
    addTearDown(vt.close);
    int an(int dakika) =>
        DateTime.utc(2026, 12, 24, 12, dakika).millisecondsSinceEpoch;
    expect(
      {
        for (final d in await vt.select(vt.degisiklikler).get())
          (d.tur, d.kayit, d.alan, d.zaman, d.bekliyor, d.silindi),
      },
      {
        ('gorev', 'g1', 'ad', an(4), true, null),
        ('gorev', 'g1', 'zaman', an(5), true, null),
        ('gorev', 'g1', 'silinme', an(9), true, null),
        ('alt_gorev', 'a1', 'ad', an(3), true, null),
        ('liste', 'l1', 'ad', an(7), true, null),
        ('gorev', 'yok', '', an(8), true, true),
        ('etiket', 'eski', '', an(2), true, true),
      },
    );
    expect((await vt.select(vt.gorevler).getSingle()).liste, 'l1');
    expect((await vt.select(vt.altGorevler).getSingle()).ad, 'yarım');
  });
}
