import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;
  late ListeDeposu listeler;

  setUp(() {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    listeler = testListeDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<String> ekle(
    String ad, {
    String? liste,
    Gun? tarih,
    List<String> etiketler = const [],
  }) async => (await depo.ekle(
    Cozum(ad: ad, liste: liste, tarih: tarih, etiketler: etiketler),
  )).kimlik;
  Future<String?> listesi(String gorev) async =>
      (await depo.gorev(gorev).first)!.liste?.ad;
  Future<List<String>> etiketleri(String gorev) async => [
    for (final e in (await depo.gorev(gorev).first)!.etiketler) e.ad,
  ];
  Future<List<(String, Renk, int)>> hepsi() async => [
    for (final (:liste, :acik) in await listeler.listeler().first)
      (liste.ad, liste.renk, acik),
  ];
  Future<List<String>> degisenler(String kayit) async => [
    for (final d in await vt.select(vt.degisiklikler).get())
      if (d.kayit == kayit) '${d.tur} ${d.alan}',
  ];

  group('liste', () {
    test('eklendiği sırada durur; adı ve rengi değişir', () async {
      final ev = (await listeler.listeAc(' Ev ', Renk.cam))!;
      await listeler.listeAc('İş', Renk.gok);
      expect(await hepsi(), [('Ev', Renk.cam, 0), ('İş', Renk.gok, 0)]);

      final degisti = await listeler.listeDegistir(
        ev.kimlik,
        ad: 'Yuva',
        renk: Renk.mor,
      );
      expect(degisti, isTrue);
      expect(await hepsi(), [('Yuva', Renk.mor, 0), ('İş', Renk.gok, 0)]);
      expect(await degisenler(ev.kimlik), [
        'liste ad',
        'liste renk',
        'liste sira',
        'liste ad',
        'liste renk',
      ]);
    });

    test('aynı ad ikinci kez açılmaz, büyük küçük harfe bakılmaz', () async {
      await listeler.listeAc('İş', Renk.gok);
      final ev = (await listeler.listeAc('Ev', Renk.cam))!;
      expect(await listeler.listeAc('iş', Renk.mor), isNull);
      expect(
        await listeler.listeDegistir(ev.kimlik, ad: 'İŞ', renk: Renk.cam),
        isFalse,
      );
      // Kendi adını yeniden yazmak çakışma değildir.
      expect(
        await listeler.listeDegistir(ev.kimlik, ad: 'EV', renk: Renk.cam),
        isTrue,
      );
      expect([for (final (ad, _, _) in await hepsi()) ad], ['İş', 'EV']);
    });

    group('taşıma', () {
      Future<List<String>> adlar() async => [
        for (final (ad, _, _) in await hepsi()) ad,
      ];
      late String a;
      late String b;
      late String c;
      setUp(() async {
        a = (await listeler.listeAc('A', Renk.cam))!.kimlik;
        b = (await listeler.listeAc('B', Renk.gok))!.kimlik;
        c = (await listeler.listeAc('C', Renk.mor))!.kimlik;
      });

      test('verilen yere geçer, yalnız yeri değişenler yazılır', () async {
        await listeler.listeTasi(c, 1);
        expect(await adlar(), ['A', 'C', 'B']);
        expect(await degisenler(a), hasLength(3));
        expect((await degisenler(b)).skip(3), ['liste sira']);
        expect((await degisenler(c)).skip(3), ['liste sira']);

        await listeler.listeTasi(a, 2);
        expect(await adlar(), ['C', 'B', 'A']);
      });

      test('yeni liste sona gelir', () async {
        await listeler.listeTasi(c, 0);
        await listeler.listeAc('D', Renk.bal);
        expect(await adlar(), ['C', 'A', 'B', 'D']);
      });

      test('silinmiş liste taşınmaz', () async {
        await listeler.listeSil(b);
        await listeler.listeTasi(b, 0);
        expect(await adlar(), ['A', 'C']);
      });

      test('sıra numarası aynı olanlar da taşınır', () async {
        // Son liste silinip yenisi açılınca, geri alınan onun numarasını taşır.
        final geriAl = (await listeler.listeSil(c))!;
        await listeler.listeAc('D', Renk.bal);
        await geriAl();
        expect(await adlar(), ['A', 'B', 'C', 'D']);
        await listeler.listeTasi(c, 3);
        expect(await adlar(), ['A', 'B', 'D', 'C']);
      });
    });

    test('yalnız açık görevler sayılır', () async {
      final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await ekle('a', liste: ev);
      final b = await ekle('b', liste: ev);
      final c = await ekle('c', liste: ev);
      await ekle('d');
      expect((await hepsi()).single.$3, 3);
      await depo.tamamla(b);
      await depo.sil(c);
      expect((await hepsi()).single.$3, 1);
    });

    test('silinince görevler listesiz kalır, geri alınca döner', () async {
      final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await listeler.listeAc('İş', Renk.gok);
      final kisisel = (await listeler.listeAc('Kişisel', Renk.mor))!.kimlik;
      final a = await ekle('a', liste: ev);
      final b = await ekle('b', liste: ev);
      final biten = await ekle('biten', liste: ev);
      await depo.tamamla(biten);

      final geriAl = await listeler.listeSil(ev);
      expect([for (final (ad, _, _) in await hepsi()) ad], ['İş', 'Kişisel']);
      expect(await listesi(a), isNull);
      expect(await degisenler(ev), contains('liste silinme'));
      expect((await degisenler(a)).last, 'gorev liste');

      // Arada başka listeye konan orada kalır.
      await depo.listeyeTasi(b, kisisel);
      await geriAl!();
      expect(await hepsi(), [
        ('Ev', Renk.cam, 1),
        ('İş', Renk.gok, 0),
        ('Kişisel', Renk.mor, 1),
      ]);
      expect(await listesi(a), 'Ev');
      expect(await listesi(b), 'Kişisel');
      expect(await listesi(biten), 'Ev');
    });

    test('olmayan liste silinmez, değişmez', () async {
      expect(await listeler.listeSil('yok'), isNull);
      expect(
        await listeler.listeDegistir('yok', ad: 'a', renk: Renk.gri),
        isTrue,
      );
      expect(await hepsi(), isEmpty);
    });
  });

  group('etiket', () {
    test('Türkçe sırada; adı ve rengi değişir', () async {
      await ekle('a', etiketler: ['şehir', 'iş', 'çiçek']);
      final etiketler = await listeler.etiketler().first;
      expect([for (final e in etiketler) e.ad], ['çiçek', 'iş', 'şehir']);
      expect(etiketler.first.renk, Renk.gri);

      final cicek = etiketler.first.kimlik;
      expect(
        await listeler.etiketDegistir(cicek, ad: 'bitki', renk: Renk.cam),
        isTrue,
      );
      final ilk = (await listeler.etiketler().first).first;
      expect((ilk.ad, ilk.renk), ('bitki', Renk.cam));
      expect(
        await listeler.etiketDegistir(cicek, ad: 'İŞ', renk: Renk.cam),
        isFalse,
      );
    });

    test(
      'silinince görevlerden kalkar, geri alınca aynı sıraya döner',
      () async {
        final a = await ekle('a', etiketler: ['bir', 'iki', 'üç']);
        final b = await ekle('b', etiketler: ['iki']);
        final iki = (await listeler.etiketler().first)
            .singleWhere((e) => e.ad == 'iki')
            .kimlik;
        final geriAl = await listeler.etiketSil(iki);
        expect(await etiketleri(a), ['bir', 'üç']);
        expect(await etiketleri(b), isEmpty);
        expect((await degisenler(b)).last, 'gorev etiketler');

        await geriAl!();
        expect(await etiketleri(a), ['bir', 'iki', 'üç']);
        expect(await etiketleri(b), ['iki']);
      },
    );

    test(
      'silindikten sonra aynı adla açılan varsa geri alma ona bağlar',
      () async {
        final a = await ekle('a', etiketler: ['iş']);
        final is1 = (await listeler.etiketler().first).single.kimlik;
        final geriAl = await listeler.etiketSil(is1);
        await ekle('b', etiketler: ['İş']);
        await geriAl!();
        expect(await listeler.etiketler().first, hasLength(1));
        expect(await etiketleri(a), ['İş']);
      },
    );
  });

  group('görevin', () {
    test('listesi, önceliği ve etiketleri değişir', () async {
      final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
      final a = await ekle('a', etiketler: ['iş']);
      await depo.listeyeTasi(a, ev);
      await depo.oncelikVer(a, Oncelik.yuksek);
      await depo.etiketle(a, ['fatura', 'İş']);
      final g = (await depo.gorev(a).first)!;
      expect((g.liste?.ad, g.oncelik), ('Ev', Oncelik.yuksek));
      // Var olan etiket yeniden açılmaz.
      expect([for (final e in g.etiketler) e.ad], ['fatura', 'iş']);
      expect((await degisenler(a)).skip(3), [
        'gorev liste',
        'gorev oncelik',
        'gorev etiketler',
      ]);

      // Aynısını yeniden vermek iz bırakmaz.
      final once = (await degisenler(a)).length;
      await depo.listeyeTasi(a, ev);
      await depo.etiketle(a, ['Fatura', 'iş']);
      await depo.oncelikVer(a, Oncelik.yuksek);
      expect(await degisenler(a), hasLength(once));

      await depo.listeyeTasi(a, null);
      expect(await listesi(a), isNull);
    });

    test('olmayan listeye konmaz', () async {
      final a = await ekle('a', liste: 'yok');
      expect(await listesi(a), isNull);
      await depo.listeyeTasi(a, 'yok');
      expect(await listesi(a), isNull);
    });

    test('listesi olan tarihsiz görev Gelen kutusu’nda değildir', () async {
      final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
      final a = await ekle('a', liste: ev);
      await ekle('b');
      Future<List<String>> gelen() async => [
        for (final g in await depo.gelenKutusu().first) g.ad,
      ];
      expect(await gelen(), ['b']);
      await depo.listeyeTasi(a, null);
      expect(await gelen(), ['b', 'a']);
    });
  });

  test('renk adı bilinmiyorsa gridir', () {
    expect(Renk.adla('gok'), Renk.gok);
    expect(Renk.adla('turuncu'), Renk.gri);
  });
}
