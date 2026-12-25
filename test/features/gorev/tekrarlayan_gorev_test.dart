import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);
  const dokuz = GunSaati(9, 0);

  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() {
    // 24 Aralık 2026 Perşembe, 09:05.
    simdi = DateTime(2026, 12, 24, 9, 5);
    vt = Veritabani(NativeDatabase.memory());
    depo = testDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<String> ekle({
    Tekrar? tekrar = const GunlukTekrar(),
    Gun? tarih = bugun,
    GunSaati? saat = dokuz,
    Oncelik oncelik = Oncelik.yok,
    List<String> etiketler = const [],
  }) async => (await depo.ekle(
    Cozum(
      ad: 'ilaç',
      tarih: tarih,
      saat: saat,
      tekrar: tekrar,
      oncelik: oncelik,
      etiketler: etiketler,
    ),
  )).kimlik;

  Future<List<GorevKaydi>> hepsi() => vt.select(vt.gorevler).get();
  Future<List<GorevKaydi>> acik() async => [
    for (final g in await hepsi())
      if (g.tamamlanma == null && g.silinme == null) g,
  ];
  (String?, String?) zaman(GorevKaydi g) => (g.tarih?.iso, g.saat?.metin);
  (String?, String?) seri(GorevKaydi g) =>
      (g.seriTarih?.iso, g.seriSaat?.metin);

  test('eklenen görevde seri okunur', () async {
    final k = await ekle();
    final g = (await depo.gorev(k).first)!;
    expect(g.tekrar, const GunlukTekrar());
    expect((g.seri!.tarih, g.seri!.saat), (bugun, dokuz));
    final tek = (await depo.gorev(await ekle(tekrar: null)).first)!;
    expect((tek.tekrar, tek.seri), (null, null));
  });

  group('tamamlanınca', () {
    test('kayıt geçmişe geçer, yeni sefer her şeyiyle gelir', () async {
      final k = await ekle(oncelik: Oncelik.orta, etiketler: ['ev', 'sağlık']);
      await depo.guncelle(k, not: 'tok karnına');
      await depo.tamamla(k);

      final [eski, yeni] = await hepsi();
      expect((eski.kimlik, eski.tamamlanma), (k, simdi.toUtc()));
      expect(zaman(eski), ('2026-12-24', '09:00'));
      expect(yeni.tamamlanma, isNull);
      expect(yeni.kimlik, isNot(k));
      expect(yeni.seri, eski.seri);
      expect((yeni.ad, yeni.notMetni), ('ilaç', 'tok karnına'));
      expect((yeni.oncelik, yeni.sira), (Oncelik.orta, eski.sira));
      expect(yeni.tekrar, const GunlukTekrar());
      expect(zaman(yeni), ('2026-12-25', '09:00'));

      final okunan = (await depo.gorev(yeni.kimlik).first)!;
      expect([for (final e in okunan.etiketler) e.ad], ['ev', 'sağlık']);
      expect(await vt.select(vt.etiketler).get(), hasLength(2));
    });

    test('art arda iki dokunuş tek sefer açar', () async {
      final k = await ekle();
      expect(await depo.tamamla(k), isNotNull);
      expect(await depo.tamamla(k), isNull);
      expect(await hepsi(), hasLength(2));
    });

    test('tekrarlamayan görev yeni sefer açmaz', () async {
      await depo.tamamla(await ekle(tekrar: null));
      expect(await hepsi(), hasLength(1));
    });

    test('yeni seferin her alanı değişiklik kaydındadır', () async {
      await depo.tamamla(await ekle(etiketler: ['ev']));
      final yeni = (await acik()).single.kimlik;
      final alanlar = [
        for (final d in await vt.select(vt.degisiklikler).get())
          if (d.kayit == yeni) d.alan,
      ];
      expect(alanlar, [
        'ad',
        'sira',
        'tarih',
        'saat',
        'tekrar',
        'seri',
        'seri_tarih',
        'seri_saat',
        'etiketler',
      ]);
    });
  });

  group('birikme olmaz', () {
    test('üç gün yapılmayan iş tektir, tamamlanınca yarına geçer', () async {
      final k = await ekle(tarih: const Gun(2026, 12, 21));
      final l = await depo.bugun(simdi).first;
      expect((l.siradaki?.kimlik, l.kalan.length), (k, 0));
      await depo.tamamla(k);
      expect(zaman((await acik()).single), ('2026-12-25', '09:00'));
    });

    test('bitince türü bittiği günden sayar', () async {
      await depo.tamamla(
        await ekle(
          tarih: const Gun(2026, 12, 20),
          tekrar: const BitinceTekrar(TekrarBirimi.gun, 3),
        ),
      );
      expect(zaman((await acik()).single), ('2026-12-27', '09:00'));
    });
  });

  group('erteleme yalnız o seferi kaydırır', () {
    Future<void> sonrasi(String bitis, (String, String) beklenen) async {
      simdi = DateTime.parse(bitis);
      await depo.tamamla((await acik()).single.kimlik);
      final yeni = (await acik()).single;
      expect(zaman(yeni), beklenen);
      expect(seri(yeni), beklenen);
    }

    test('1 saat', () async {
      final k = await ekle();
      await depo.birSaatErtele(k);
      final g = (await acik()).single;
      expect(zaman(g), ('2026-12-24', '10:05'));
      expect(seri(g), ('2026-12-24', '09:00'));
      await sonrasi('2026-12-24T10:10', ('2026-12-25', '09:00'));
    });

    test('Yarın', () async {
      final k = await ekle(tekrar: const GunlukTekrar(3));
      await depo.yarinaAl(k);
      expect(zaman((await acik()).single), ('2026-12-25', '09:00'));
      await sonrasi('2026-12-25T09:10', ('2026-12-27', '09:00'));
    });

    test('Başka zaman', () async {
      final k = await ekle(tekrar: HaftalikTekrar(const [4]));
      await depo.guncelle(
        k,
        zaman: (const Gun(2026, 12, 26), const GunSaati(14, 0)),
        erteleme: true,
      );
      await sonrasi('2026-12-26T14:10', ('2026-12-31', '09:00'));
    });

    test(
      'ertelenen gün gelmeden bitirilirse sıradaki sefer atlanmaz',
      () async {
        final k = await ekle();
        await depo.yarinaAl(k);
        await sonrasi('2026-12-24T20:00', ('2026-12-25', '09:00'));
      },
    );

    test('ertesi günün hatırlatmasında Yarın, serinin saatine alır', () async {
      final k = await ekle();
      await depo.birSaatErtele(k);
      simdi = DateTime(2026, 12, 25, 9, 1);
      await depo.yarinaAl(k);
      expect(zaman((await acik()).single), ('2026-12-26', '09:00'));
    });
  });

  group('Zaman’dan düzenleme', () {
    test('saat değişince serinin saati de değişir', () async {
      final k = await ekle();
      await depo.guncelle(k, zaman: (bugun, const GunSaati(10, 0)));
      await depo.tamamla(k);
      expect(zaman((await acik()).single), ('2026-12-25', '10:00'));
    });

    test('yalnız gün değişince o sefer kayar', () async {
      final k = await ekle(tekrar: const AylikTekrar(24));
      await depo.guncelle(k, zaman: (const Gun(2026, 12, 26), dokuz));
      await depo.tamamla(k);
      expect(zaman((await acik()).single), ('2027-01-24', '09:00'));
    });

    test('aralıklı tekrar yeni günden sayılır', () async {
      final k = await ekle(tekrar: const GunlukTekrar(3));
      await depo.guncelle(k, zaman: (const Gun(2026, 12, 26), dokuz));
      simdi = DateTime(2026, 12, 26, 9, 1);
      await depo.tamamla(k);
      expect(zaman((await acik()).single), ('2026-12-29', '09:00'));
    });

    test('ertelenmiş seferin günü değişince saat serininki kalır', () async {
      final k = await ekle();
      await depo.birSaatErtele(k);
      await depo.guncelle(k, zaman: (yarin, const GunSaati(10, 5)));
      expect(seri((await acik()).single), ('2026-12-24', '09:00'));
    });

    test('tarih kalkınca tekrar da kalkar', () async {
      final k = await ekle();
      await depo.guncelle(k, zaman: (null, null));
      final g = (await acik()).single;
      expect(
        (g.tekrar, g.seri, g.seriTarih, g.seriSaat),
        (null, null, null, null),
      );
      await depo.tamamla(k);
      expect(await hepsi(), hasLength(1));
    });
  });

  group('tekrarı değiştirme', () {
    test('tek seferlik görev seri olur, günü korunur', () async {
      final k = await ekle(tekrar: null);
      await depo.tekrarla(k, const GunlukTekrar());
      final g = (await acik()).single;
      expect(zaman(g), ('2026-12-24', '09:00'));
      expect(seri(g), ('2026-12-24', '09:00'));
      expect(g.seri, isNotNull);
    });

    test('günü kurala uymuyorsa uyan ilk güne geçer', () async {
      final k = await ekle(tekrar: null);
      await depo.tekrarla(k, const AylikTekrar.sonGun());
      expect(zaman((await acik()).single), ('2026-12-31', '09:00'));
    });

    test('tarihsiz görev bugünden başlar, saatsizdir', () async {
      final k = await ekle(tekrar: null, tarih: null, saat: null);
      await depo.tekrarla(k, const GunlukTekrar());
      expect(zaman((await acik()).single), ('2026-12-24', null));
    });

    test('kural değişince seri aynı kalır, ertelenen sefer yerinde', () async {
      final k = await ekle();
      final once = (await acik()).single.seri;
      await depo.birSaatErtele(k);
      await depo.tekrarla(k, const GunlukTekrar(2));
      final g = (await acik()).single;
      expect(g.seri, once);
      expect(zaman(g), ('2026-12-24', '10:05'));
      expect(seri(g), ('2026-12-24', '09:00'));
    });

    test('kaldırılınca görev kalır, yenisi gelmez', () async {
      final k = await ekle();
      await depo.tekrarla(k, null);
      expect(zaman((await acik()).single), ('2026-12-24', '09:00'));
      await depo.tamamla(k);
      expect(await acik(), isEmpty);
    });

    test('aynı kural hiçbir şey yazmaz', () async {
      final k = await ekle();
      final once = await vt.select(vt.degisiklikler).get();
      await depo.tekrarla(k, const GunlukTekrar());
      expect(await vt.select(vt.degisiklikler).get(), once);
    });
  });

  group('geri alma', () {
    test('yeni seferi de kaldırır', () async {
      final k = await ekle(etiketler: ['ev']);
      final once = await hepsi();
      final geri = await depo.tamamla(k);
      final yeni = (await acik()).single.kimlik;
      // Bu arada hatırlatması kurulmuş.
      await vt
          .into(vt.hatirlatmalar)
          .insert(
            HatirlatmalarCompanion.insert(
              gorev: yeni,
              gorevAni: DateTime(2026, 12, 25, 9).toUtc(),
              sira: 0,
            ),
          );
      await geri!();
      expect(await hepsi(), once);
      expect(await vt.select(vt.gorevEtiketleri).get(), hasLength(1));
      expect(await vt.select(vt.hatirlatmalar).get(), isEmpty);
      final son = (await vt.select(vt.degisiklikler).get()).last;
      expect(
        [for (final d in await vt.select(vt.degisiklikler).get()) d]
            .where((d) => d.kayit == yeni)
            .last
            .alan,
        'silinme',
      );
      expect(son.kayit, anyOf(k, yeni));
    });

    test('yeni sefere dokunulduysa hiçbir şey değişmez', () async {
      final geri = await depo.tamamla(await ekle());
      final yeni = (await acik()).single.kimlik;
      await depo.tamamla(yeni);
      final once = await hepsi();
      await geri!();
      expect(await hepsi(), once);
      expect(await acik(), hasLength(1));
    });

    test('ertelemeyi geri alır, seri yerindedir', () async {
      final k = await ekle();
      final once = await hepsi();
      final geri = await depo.birSaatErtele(k);
      await geri!();
      expect(await hepsi(), once);
    });
  });

  test('silinince seri durur, geri alınca döner', () async {
    final k = await ekle();
    final geri = await depo.sil(k);
    expect(await acik(), isEmpty);
    expect(await hepsi(), hasLength(1));
    await geri!();
    expect((await acik()).single.tekrar, const GunlukTekrar());
  });

  test('yazma yarıda kalırsa görev bitmiş görünmez', () async {
    final k = await ekle();
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE INSERT ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await expectLater(depo.tamamla(k), throwsA(isA<KayitHatasi>()));
    expect((await acik()).single.kimlik, k);
  });

  test('tarihsiz tekrar bugünden sonraki ilk uyan güne yazılır', () async {
    await ekle(tekrar: HaftalikTekrar(const [1]), tarih: null, saat: null);
    expect(zaman((await acik()).single), ('2026-12-28', null));
  });
}
