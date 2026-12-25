import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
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

  /// Alt görevleriyle bir görev; `+` ile başlayan bitmiştir.
  Future<String> ekle(List<String> adlar, {Tekrar? tekrar}) async {
    final g = await depo.ekle(
      Cozum(
        ad: 'market',
        tarih: const Gun(2026, 12, 24),
        saat: const GunSaati(9, 0),
        tekrar: tekrar,
        etiketler: const ['ev', 'alışveriş'],
      ),
    );
    for (final ad in adlar) {
      final a = await altlar.ekle(g.kimlik, ad.replaceFirst('+', ''));
      if (ad.startsWith('+')) await altlar.isaretle(a!, tamam: true);
    }
    return g.kimlik;
  }

  Future<List<String>> yazili(String gorev) async => [
    for (final a in (await depo.gorev(gorev).first)!.altGorevler)
      '${a.tamam ? '+' : ''}${a.ad}',
  ];
  Future<String> acik() async {
    final hepsi = await vt.select(vt.gorevler).get();
    return hepsi
        .singleWhere((g) => g.tamamlanma == null && g.silinme == null)
        .kimlik;
  }

  Future<List<String>> degisenler(String kayit) async => [
    for (final d in await vt.select(vt.degisiklikler).get())
      if (d.kayit == kayit) '${d.tur} ${d.alan}',
  ];

  group('düzenleme', () {
    test('eklenir, işaretlenir ve ilerleme görünür', () async {
      final k = await ekle(['süt', '+yumurta', ' ekmek ']);
      expect(await yazili(k), ['süt', '+yumurta', 'ekmek']);
      expect((await depo.gorev(k).first)!.ilerleme, '1/3');
      await altlar.isaretle('a1', tamam: true);
      await altlar.isaretle('a2', tamam: false);
      expect(await yazili(k), ['+süt', 'yumurta', 'ekmek']);
      expect(await degisenler('a1'), [
        'alt_gorev ad',
        'alt_gorev sira',
        'alt_gorev tamamlanma',
      ]);
    });

    test('alt görevi olmayanın ilerlemesi yoktur', () async {
      final k = await ekle([]);
      expect((await depo.gorev(k).first)!.ilerleme, isNull);
    });

    test('boş ad eklenmez, adı boşaltılamaz', () async {
      final k = await ekle(['süt']);
      expect(await altlar.ekle(k, '  '), isNull);
      await altlar.adlandir('a1', ' ');
      expect(await yazili(k), ['süt']);
      await altlar.adlandir('a1', 'laktozsuz süt');
      expect(await yazili(k), ['laktozsuz süt']);
    });

    test('taşınır; yalnız yeri değişenler yazılır', () async {
      final k = await ekle(['a', 'b', 'c', 'd']);
      final once = (await degisenler('a4')).length;
      await altlar.tasi('a3', 0);
      expect(await yazili(k), ['c', 'a', 'b', 'd']);
      expect(await degisenler('a4'), hasLength(once));
      await altlar.tasi('a3', 3);
      expect(await yazili(k), ['a', 'b', 'd', 'c']);
    });

    test('silinir, geri alınınca yerine döner', () async {
      final k = await ekle(['a', '+b', 'c']);
      final geriAl = await altlar.sil('a2');
      expect(await yazili(k), ['a', 'c']);
      await geriAl!();
      expect(await yazili(k), ['a', '+b', 'c']);
      expect(await altlar.sil('yok'), isNull);
    });

    test('silinen veya olmayan göreve eklenmez', () async {
      final k = await ekle([]);
      await depo.sil(k);
      expect(await altlar.ekle(k, 'a'), isNull);
      expect(await altlar.ekle('yok', 'a'), isNull);
    });

    test('bütün alt görevler bitince ana görev açık kalır', () async {
      final k = await ekle(['+a', '+b']);
      expect(await acik(), k);
    });
  });

  group('ana görev tamamlanınca', () {
    test('açıklar da tamamlanır, geri alınca yalnız onlar açılır', () async {
      final k = await ekle(['+a', 'b', 'c']);
      simdi = simdi.add(const Duration(minutes: 5));
      final geriAl = await depo.tamamla(k);
      expect(await yazili(k), ['+a', '+b', '+c']);
      expect((await degisenler('a2')).last, 'alt_gorev tamamlanma');
      await geriAl!();
      expect(await yazili(k), ['+a', 'b', 'c']);
    });

    test('yeni sefere sırasıyla ve işaretsiz geçer', () async {
      final k = await ekle(['+a', 'b', 'c'], tekrar: const GunlukTekrar());
      await altlar.tasi('a3', 0);
      await depo.tamamla(k);
      final yeni = await acik();
      expect(yeni, isNot(k));
      expect(await yazili(yeni), ['c', 'a', 'b']);
      expect(await yazili(k), ['+c', '+a', '+b']);
      expect((await depo.gorev(yeni).first)!.ilerleme, '0/3');
      expect((await vt.select(vt.altGorevler).get()).length, 6);

      // Ertesi gün yine.
      simdi = DateTime(2026, 12, 25, 9, 5);
      await altlar.isaretle(
        (await depo.gorev(yeni).first)!.altGorevler.first.kimlik,
        tamam: true,
      );
      await depo.tamamla(yeni);
      expect(await yazili(await acik()), ['c', 'a', 'b']);
    });

    test('geri alma yeni seferi alt görevleriyle kaldırır', () async {
      final k = await ekle(['+a', 'b'], tekrar: const GunlukTekrar());
      final once = await vt.select(vt.altGorevler).get();
      simdi = simdi.add(const Duration(minutes: 5));
      final geriAl = await depo.tamamla(k);
      final yeni = (await depo.gorev(await acik()).first)!;
      await geriAl!();
      expect(await vt.select(vt.altGorevler).get(), once);
      expect(await acik(), k);
      expect(
        (await degisenler(yeni.altGorevler.first.kimlik)).last,
        'alt_gorev silinme',
      );
    });

    for (final (ad, dokun) in <(String, Future<void> Function(String))>[
      (
        'alt görevi işaretlendiyse',
        (yeni) async {
          final a = (await depo.gorev(yeni).first)!.altGorevler.first;
          await altlar.isaretle(a.kimlik, tamam: true);
        },
      ),
      ('alt görev eklendiyse', (yeni) => altlar.ekle(yeni, 'c')),
      ('etiketi değiştiyse', (yeni) => depo.etiketle(yeni, ['ev'])),
    ]) {
      test('yeni seferin $ad geri alma onu bozmaz', () async {
        final k = await ekle(['a', 'b'], tekrar: const GunlukTekrar());
        final geriAl = await depo.tamamla(k);
        final yeni = await acik();
        await dokun(yeni);
        final once = await vt.select(vt.altGorevler).get();
        await geriAl!();
        expect(await vt.select(vt.altGorevler).get(), once);
        expect(await acik(), yeni);
      });
    }

    test('bildirimden Tamamla da aynıdır', () async {
      final k = await ekle(['+a', 'b'], tekrar: const GunlukTekrar());
      await eylemiUygula(depo, (
        tur: BildirimTuru.gorev,
        gorev: k,
        eylem: BildirimEylemi.tamamla,
      ));
      expect(await yazili(k), ['+a', '+b']);
      expect(await yazili(await acik()), ['a', 'b']);
    });
  });
}
