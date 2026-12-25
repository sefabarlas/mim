import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late AltGorevDeposu altlar;

  setUp(() {
    // 24 Aralık 2026 Perşembe, 09:05.
    simdi = DateTime(2026, 12, 24, 9, 5);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    altlar = testAltDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<String> ekle({
    Tekrar? tekrar = const GunlukTekrar(),
    GunSaati? saat = const GunSaati(9, 0),
  }) async {
    final g = await depo.ekle(
      Cozum(
        ad: 'ilaç',
        tarih: const Gun(2026, 12, 24),
        saat: saat,
        tekrar: tekrar,
        etiketler: const ['sağlık'],
      ),
    );
    await altlar.ekle(g.kimlik, 'su');
    await altlar.ekle(g.kimlik, 'hap');
    return g.kimlik;
  }

  Future<List<GorevKaydi>> acik() async => [
    for (final g in await vt.select(vt.gorevler).get())
      if (g.tamamlanma == null && g.silinme == null) g,
  ];

  /// Veritabanındaki bütün görev bilgisi, kimlik sırasıyla.
  Future<List<Object>> durum() async => [
    ...(await vt.select(vt.gorevler).get())
      ..sort((a, b) => a.kimlik.compareTo(b.kimlik)),
    ...(await vt.select(vt.altGorevler).get())
      ..sort((a, b) => a.kimlik.compareTo(b.kimlik)),
    ...(await vt.select(vt.gorevEtiketleri).get())
      ..sort((a, b) => a.gorev.compareTo(b.gorev)),
  ];

  /// Seri bozulmadı: açık görevlerin en çok biri aynı seridedir.
  Future<void> tekSefer() async {
    final seriler = [
      for (final g in await acik())
        if (g.seri != null) g.seri,
    ];
    expect(seriler.toSet(), hasLength(seriler.length));
  }

  test(
    'onunla biten alt görevler açılır, önceden biten bitmiş kalır',
    () async {
      final k = await ekle(tekrar: null);
      await altlar.isaretle('a1', tamam: true);
      simdi = DateTime(2026, 12, 24, 10);
      await depo.tamamla(k);
      simdi = DateTime(2026, 12, 26, 10);
      expect(await depo.yenidenAc(k), isNotNull);
      final g = (await depo.gorev(k).first)!;
      expect(g.tamamlanma, isNull);
      expect([for (final a in g.altGorevler) a.tamam], [true, false]);
      expect(g.tarih, const Gun(2026, 12, 24));
    },
  );

  test('açık, silinmiş veya olmayan görev yeniden açılmaz', () async {
    final k = await ekle(tekrar: null);
    expect(await depo.yenidenAc(k), isNull);
    expect(await depo.yenidenAc('yok'), isNull);
    await depo.tamamla(k);
    await depo.sil(k);
    expect(await depo.yenidenAc(k), isNull);
  });

  group('tekrarlayan görev', () {
    test('sıradaki sefere dokunulmadıysa o kalkar, iş seriye döner', () async {
      final k = await ekle();
      final once = await durum();
      await depo.tamamla(k);
      // İki gün sonra, sıradaki sefer gecikmişken.
      simdi = DateTime(2026, 12, 26, 20);
      await depo.yenidenAc(k);
      expect(await durum(), once);
      expect((await acik()).single.tekrar, const GunlukTekrar());
    });

    for (final (ad, dokun) in <(String, Future<void> Function(String))>[
      ('ertelendiyse', (s) => depo.birSaatErtele(s)),
      ('adı değiştiyse', (s) => depo.guncelle(s, ad: 'şurup')),
      (
        'listeye konduysa',
        (s) async {
          final ev = await testListeDeposu(
            vt,
            () => simdi,
          ).listeAc('Ev', Renk.cam);
          await depo.listeyeTasi(s, ev!.kimlik);
        },
      ),
      ('etiketi değiştiyse', (s) => depo.etiketle(s, [])),
      ('tekrarı değiştiyse', (s) => depo.tekrarla(s, const GunlukTekrar(2))),
      (
        'alt görevi işaretlendiyse',
        (s) async {
          final a = (await depo.gorev(s).first)!.altGorevler.first;
          await altlar.isaretle(a.kimlik, tamam: true);
        },
      ),
      ('alt görevi eklendiyse', (s) => altlar.ekle(s, 'peçete')),
    ]) {
      test('sıradaki sefer $ad kalır; açılan iş tek seferliktir', () async {
        final k = await ekle();
        await depo.tamamla(k);
        final sonraki = (await acik()).single.kimlik;
        await dokun(sonraki);
        await depo.yenidenAc(k);

        final gorevler = {for (final g in await acik()) g.kimlik: g};
        expect(gorevler.keys, unorderedEquals([k, sonraki]));
        expect(gorevler[k]!.tekrar, isNull);
        expect(gorevler[k]!.seri, isNull);
        expect(gorevler[sonraki]!.tekrar, isNotNull);
        await tekSefer();

        // Yeniden bitince yeni sefer açmaz.
        await depo.tamamla(k);
        expect((await acik()).single.kimlik, sonraki);
      });
    }

    test('aralıklı tekrarda günü kaydırılan sefer kalır', () async {
      final k = await ekle(tekrar: const GunlukTekrar(3));
      await depo.tamamla(k);
      final sonraki = (await acik()).single.kimlik;
      await depo.guncelle(
        sonraki,
        zaman: (const Gun(2026, 12, 29), const GunSaati(9, 0)),
      );
      await depo.yenidenAc(k);
      expect(await acik(), hasLength(2));
      await tekSefer();
    });

    test('son sefer değilse seri sürer, iş tek seferlik açılır', () async {
      final ilk = await ekle();
      await depo.tamamla(ilk);
      simdi = DateTime(2026, 12, 25, 9, 5);
      await depo.tamamla((await acik()).single.kimlik);
      final sonraki = (await acik()).single.kimlik;
      await depo.yenidenAc(ilk);
      expect(await acik(), hasLength(2));
      expect(
        (await acik()).singleWhere((g) => g.tekrar != null).kimlik,
        sonraki,
      );
      await tekSefer();
    });

    test(
      'durdurulmuş seri yeniden başlamaz; silinen dönse de tektir',
      () async {
        final k = await ekle();
        await depo.tamamla(k);
        final geriAl = await depo.sil((await acik()).single.kimlik);
        await depo.yenidenAc(k);
        expect((await acik()).single.tekrar, isNull);
        await geriAl!();
        expect(await acik(), hasLength(2));
        await tekSefer();
      },
    );

    test('aynı gün iki kez bitirip ikisini açınca da tektir', () async {
      final ilk = await ekle();
      await depo.tamamla(ilk);
      final ikinci = (await acik()).single.kimlik;
      await depo.tamamla(ikinci);
      await depo.yenidenAc(ilk);
      await tekSefer();
      await depo.yenidenAc(ikinci);
      await tekSefer();
      expect(await acik(), hasLength(2));
    });
  });

  group('geri alınınca', () {
    test('kalkan sefer alt görevleri ve etiketiyle döner', () async {
      final k = await ekle();
      await depo.tamamla(k);
      final once = await durum();
      final geriAl = await depo.yenidenAc(k);
      expect(await durum(), isNot(once));
      await geriAl!();
      expect(await durum(), once);
    });

    test('seriden ayrılan iş seriye bitmiş olarak döner', () async {
      final k = await ekle();
      await depo.tamamla(k);
      await depo.birSaatErtele((await acik()).single.kimlik);
      final once = await durum();
      final geriAl = await depo.yenidenAc(k);
      await geriAl!();
      expect(await durum(), once);
    });

    test('bu arada göreve dokunulduysa bir şey bozmaz', () async {
      final k = await ekle();
      await depo.tamamla(k);
      final geriAl = await depo.yenidenAc(k);
      await altlar.ekle(k, 'peçete');
      final once = await durum();
      await geriAl!();
      expect(await durum(), once);
    });
  });
}
