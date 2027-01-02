import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ortak_veri.dart';
import '../../yardimci/uygulama.dart';

typedef _Iz = ({int zaman, bool bekliyor, bool? silindi});

void main() {
  const bugun = Gun(2026, 12, 24);
  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late ListeDeposu listeler;
  late AltGorevDeposu altlar;
  late CopDeposu cop;

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 9);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    listeler = testListeDeposu(vt, () => simdi);
    altlar = testAltDeposu(vt, () => simdi);
    cop = CopDeposu(vt, simdi: () => simdi, kimlikUret: () => 'yok');
    await birlikteKur(vt);
  });
  tearDown(() => vt.close());

  void ilerle([int dakika = 1]) => simdi = simdi.add(Duration(minutes: dakika));
  int ms() => simdi.millisecondsSinceEpoch;

  Future<Map<String, _Iz>> izler(Yer yer, String kayit) async => {
    for (final d in await vt.select(vt.degisiklikler).get())
      if (d.ortak == (yer == Yer.ortak) && d.kayit == kayit)
        d.alan: (zaman: d.zaman, bekliyor: d.bekliyor, silindi: d.silindi),
  };
  Future<void> silindiMi(Yer yer, String kayit) async {
    final i = await izler(yer, kayit);
    expect(i.keys, [isaretAlani], reason: '$yer $kayit');
    expect((i['']!.silindi, i['']!.bekliyor), (true, true));
  }

  Future<void> hepsiBekliyor(Yer yer, String tur, String kayit) async {
    final i = await izler(yer, kayit);
    final alanlar = {...yer.alanlar(tur).values};
    expect(i.keys.toSet()..remove(isaretAlani), alanlar, reason: kayit);
    expect(i.values.every((d) => d.bekliyor), isTrue);
    expect(i[isaretAlani]?.silindi, isNot(isTrue));
  }

  Future<void> hepsiGitti() async {
    await vt
        .update(vt.degisiklikler)
        .write(const DegisikliklerCompanion(bekliyor: Value(false)));
  }

  Future<GorevKaydi?> kayit(String k) => (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(k))).getSingleOrNull();
  Future<String> ekle(
    String ad, {
    String? liste,
    Tekrar? tekrar,
    List<String> etiketler = const [],
  }) async => (await depo.ekle(
    Cozum(
      ad: ad,
      liste: liste,
      tarih: tekrar == null ? null : bugun,
      saat: tekrar == null ? null : const GunSaati(9, 0),
      tekrar: tekrar,
      etiketler: etiketler,
    ),
  )).kimlik;
  Future<String> liste(String ad, {bool ortak = false}) async {
    final l = (await listeler.listeAc(ad, Renk.cam))!.kimlik;
    if (ortak) await listeler.ortakYap(l);
    return l;
  }

  String yeniKimlik(String k) => kisiselKimlik('kisisel', k);

  group('yer', () {
    test('ortak listeye yazılan iş ve alt görevi ortaktır', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev);
      final a = (await altlar.ekle(g, 'yarım yağlı'))!;
      expect((await kayit(g))!.ortak, isTrue);
      expect((await izler(Yer.ortak, g)).keys, {'ad', 'sira', 'liste'});
      expect(await izler(Yer.kisisel, g), isEmpty);
      expect((await izler(Yer.ortak, a)).keys, {'gorev', 'ad', 'sira'});
      expect(await izler(Yer.kisisel, a), isEmpty);

      await altlar.sil(a);
      await silindiMi(Yer.ortak, a);
      expect(await izler(Yer.kisisel, a), isEmpty);
    });

    test('kişisel listeye yazılan kişiseldir', () async {
      await liste('Ev', ortak: true);
      final g = await ekle('rapor', liste: await liste('İş'));
      expect((await kayit(g))!.ortak, isFalse);
      expect(await izler(Yer.ortak, g), isEmpty);
    });

    test('ortağa taşınan iş kimliğini korur, zamanları da', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', etiketler: ['market']);
      final a = (await altlar.ekle(g, 'yarım'))!;
      final yazildi = ms();
      ilerle();
      await depo.oncelikVer(g, Oncelik.yuksek);
      final oncelik = ms();
      await hepsiGitti();
      ilerle();
      await depo.listeyeTasi(g, ev);

      expect((await kayit(g))!.ortak, isTrue);
      await hepsiBekliyor(Yer.ortak, 'gorev', g);
      await hepsiBekliyor(Yer.ortak, 'alt_gorev', a);
      final i = await izler(Yer.ortak, g);
      expect(i['ad']!.zaman, yazildi);
      expect(i['not']!.zaman, yazildi, reason: 'hiç değişmemiş alan');
      expect(i['oncelik']!.zaman, oncelik);
      expect(i['liste']!.zaman, ms());
      await silindiMi(Yer.kisisel, g);
      await silindiMi(Yer.kisisel, a);
      // Etiketi yalnız kendisi görür.
      final ek = await izler(Yer.kisisel, ekKimligi(g));
      expect(ek.keys, {'kayit', 'etiketler'});
      expect(
        (ek['etiketler']!.zaman, ek['etiketler']!.bekliyor),
        (yazildi, true),
      );
    });

    test('kişisele taşınan iş her şeyiyle yeni kimlik alır', () async {
      final ev = await liste('Ev', ortak: true);
      final is_ = await liste('İş');
      final g = await ekle(
        'çöp',
        liste: ev,
        tekrar: const GunlukTekrar(),
        etiketler: ['ev işi'],
      );
      final a = (await altlar.ekle(g, 'cam'))!;
      final yazildi = ms();
      final seri = (await kayit(g))!.seri!;
      await vt
          .into(vt.hatirlatmalar)
          .insert(
            HatirlatmaKaydi(
              bildirim: 5,
              gorev: g,
              gorevAni: DateTime.utc(2026, 12, 24, 6),
              sira: 0,
            ),
          );
      await hepsiGitti();
      ilerle();
      await depo.listeyeTasi(g, is_);

      final y = yeniKimlik(g);
      expect(await kayit(g), isNull);
      final k = (await kayit(y))!;
      expect((k.ortak, k.ad, k.liste), (false, 'çöp', is_));
      expect((k.seri, k.seriTarih), (yeniKimlik(seri), bugun));
      final o = (await depo.gorev(y).first)!;
      expect([for (final e in o.etiketler) e.ad], ['ev işi']);
      expect(o.altGorevler.single.kimlik, yeniKimlik(a));
      expect((await vt.select(vt.hatirlatmalar).getSingle()).gorev, y);

      await hepsiBekliyor(Yer.kisisel, 'gorev', y);
      await hepsiBekliyor(Yer.kisisel, 'alt_gorev', yeniKimlik(a));
      final i = await izler(Yer.kisisel, y);
      expect((i['ad']!.zaman, i['etiketler']!.zaman), (yazildi, yazildi));
      expect(i['liste']!.zaman, ms());
      await silindiMi(Yer.ortak, g);
      await silindiMi(Yer.ortak, a);
      await silindiMi(Yer.kisisel, ekKimligi(g));
    });

    test('gidip gelen iş iki alanda da canlanmaz, kaybolmaz', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev);
      await depo.listeyeTasi(g, null);
      await depo.listeyeTasi(yeniKimlik(g), ev);
      await depo.listeyeTasi(yeniKimlik(g), null);
      final son = yeniKimlik(yeniKimlik(g));
      expect([for (final k in await depo.hepsi().first) k.kimlik], [son]);
      await silindiMi(Yer.ortak, g);
      await silindiMi(Yer.ortak, yeniKimlik(g));
      await silindiMi(Yer.kisisel, yeniKimlik(g));
      await hepsiBekliyor(Yer.kisisel, 'gorev', son);
      expect(await depo.guncelKimlik(g), son);
    });

    test('düşen taşıma hiçbir şeyi değiştirmez', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev);
      final once = await vt.select(vt.degisiklikler).get();
      await vt.customStatement(
        'CREATE TRIGGER dur BEFORE DELETE ON gorev '
        "BEGIN SELECT RAISE(ABORT, 'dur'); END",
      );
      await expectLater(depo.listeyeTasi(g, null), throwsA(isA<KayitHatasi>()));
      expect((await kayit(g))!.ortak, isTrue);
      expect(await vt.select(vt.gorevler).get(), hasLength(1));
      expect(await vt.select(vt.degisiklikler).get(), once);
    });
  });

  group('eski kimlik', () {
    test('ekran, bildirim ve widget aynı işi bulur', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev);
      final a = (await altlar.ekle(g, 'yarım'))!;
      final gorulen = <String?>[];
      final d = depo.gorev(g).listen((o) => gorulen.add(o?.ad));
      await pumpEventQueue();
      await depo.listeyeTasi(g, null);
      await pumpEventQueue();
      await depo.guncelle(g, ad: 'sütlü kahve', not: 'iki');
      await altlar.adlandir(a, 'tam yağlı');
      await altlar.ekle(g, 'şekersiz');
      await depo.etiketle(g, ['market']);
      await pumpEventQueue();
      await d.cancel();
      expect(gorulen, isNot(contains(null)));
      expect(gorulen.last, 'sütlü kahve');

      expect(await depo.varMi(g), isTrue);
      expect(await depo.guncelKimlik(g), yeniKimlik(g));
      final o = (await depo.gorev(g).first)!;
      expect((o.kimlik, o.not), (yeniKimlik(g), 'iki'));
      expect([for (final a in o.altGorevler) a.ad], ['tam yağlı', 'şekersiz']);
      expect(o.etiketler.single.ad, 'market');

      await (await depo.tamamla(g))!();
      await (await depo.sil(g))!();
      await depo.sil(g);
      expect(await depo.varMi(g), isFalse);
      expect(await depo.gorev(g).first, isNull);
      await (await cop.geriGetir(g))!();
      await cop.bosalt([g]);
      expect(await depo.guncelKimlik(g), isNull);
      expect(await vt.select(vt.gorevler).get(), isEmpty);
    });

    test('hesapsız telefonda olmayan kimlik yalnızca yoktur', () async {
      await vt.delete(vt.ortakliklar).go();
      await vt.delete(vt.hesaplar).go();
      expect(await depo.guncelKimlik('yok'), isNull);
      expect(await depo.gorev('yok').first, isNull);
    });

    test('hesaptan çıkılsa da yeni kimlik aynı alandan türer', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev);
      await vt.delete(vt.hesaplar).go();
      await depo.listeyeTasi(g, null);
      expect(await kayit(yeniKimlik(g)), isNotNull);
    });
  });

  group('ortakYap', () {
    test('açık işler ortak olur, biten ve çöpteki kişisel kalır', () async {
      final ev = await liste('Ev');
      final acik = await ekle('süt', liste: ev);
      final biten = await ekle('ekmek', liste: ev);
      final copte = await ekle('un', liste: ev);
      await depo.tamamla(biten);
      await depo.sil(copte);
      await listeler.ortakYap(ev);

      expect((await vt.select(vt.listeler).getSingle()).ortak, isTrue);
      expect(
        [
          for (final k in [acik, biten, copte]) (await kayit(k))!.ortak,
        ],
        [true, false, false],
      );
      await hepsiBekliyor(Yer.ortak, 'liste', ev);
      await silindiMi(Yer.kisisel, ev);
      expect((await izler(Yer.kisisel, ekKimligi(ev))).keys, {'kayit', 'sira'});
      for (final k in [biten, copte]) {
        expect(await izler(Yer.ortak, k), isEmpty);
        expect((await izler(Yer.kisisel, k))[isaretAlani], isNull);
      }
      // Yinelenince bir şey değişmez.
      final once = await vt.select(vt.degisiklikler).get();
      await listeler.ortakYap(ev);
      expect(await vt.select(vt.degisiklikler).get(), once);
    });

    test('serinin yalnız açık seferi ortaktır, sonraki de öyle', () async {
      final ev = await liste('Ev');
      final ilk = await ekle('çöp', liste: ev, tekrar: const GunlukTekrar());
      await depo.tamamla(ilk);
      await listeler.ortakYap(ev);
      final acik = (await depo.listedekiler(ev).first).single;
      expect((await kayit(ilk))!.ortak, isFalse);
      expect((await kayit(acik.kimlik))!.ortak, isTrue);
      await depo.tamamla(acik.kimlik);
      final yeni = (await depo.listedekiler(ev).first).single;
      expect((await kayit(yeni.kimlik))!.ortak, isTrue);
      expect((await kayit(acik.kimlik))!.ortak, isTrue);
    });

    test('bitmiş kişisel iş yeniden açılınca ortak olur', () async {
      final ev = await liste('Ev');
      final g = await ekle('süt', liste: ev);
      final a = (await altlar.ekle(g, 'yarım'))!;
      ilerle();
      await depo.tamamla(g);
      await listeler.ortakYap(ev);
      ilerle();
      final geri = (await depo.yenidenAc(g))!;
      expect((await kayit(g))!.ortak, isTrue);
      await hepsiBekliyor(Yer.ortak, 'alt_gorev', a);
      await silindiMi(Yer.kisisel, g);
      await geri();
      final k = (await kayit(g))!;
      expect((k.tamamlanma != null, k.ortak), (true, true));
    });

    test('bitmiş kişisel iş düzenlenince de silinince de kişiseldir', () async {
      final ev = await liste('Ev');
      final g = await ekle('süt', liste: ev);
      await depo.tamamla(g);
      await listeler.ortakYap(ev);
      await depo.guncelle(g, not: 'iki');
      await depo.sil(g);
      expect((await kayit(g))!.ortak, isFalse);
      expect(await izler(Yer.ortak, g), isEmpty);
    });

    test('çöpten dönen kişisel iş ortak olur; geri alınabilir', () async {
      final ev = await liste('Ev');
      final g = await ekle('süt', liste: ev);
      await depo.sil(g);
      await listeler.ortakYap(ev);
      final geri = (await cop.geriGetir(g))!;
      expect((await kayit(g))!.ortak, isTrue);
      await geri();
      expect((await kayit(g))!.silinme, isNotNull);
    });
  });

  group('yalnız kişinin gördüğü', () {
    test('ortak işin etiketi ortak alanda işaretlenmez', () async {
      final ev = await liste('Ev', ortak: true);
      final g = await ekle('süt', liste: ev, etiketler: ['market']);
      await hepsiGitti();
      ilerle();
      await depo.etiketle(g, ['pazar']);
      final e = (await listeler.etiketler().first).singleWhere(
        (e) => e.ad == 'pazar',
      );
      ilerle();
      await listeler.etiketSil(e.kimlik);
      expect((await izler(Yer.ortak, g)).containsKey('etiketler'), isFalse);
      expect(
        (await izler(Yer.ortak, g)).values.any((i) => i.bekliyor),
        isFalse,
      );
      expect(
        (await izler(Yer.kisisel, ekKimligi(g)))['etiketler']!.zaman,
        ms(),
      );
    });

    test('ortak listenin sırası da öyle', () async {
      final ev = await liste('Ev', ortak: true);
      await liste('İş');
      await hepsiGitti();
      ilerle();
      await listeler.listeTasi(ev, 1);
      expect((await izler(Yer.ortak, ev)).keys, {
        'ad',
        'renk',
        'son',
        isaretAlani,
      });
      expect((await izler(Yer.kisisel, ekKimligi(ev)))['sira']!.zaman, ms());
      await listeler.listeDegistir(ev, ad: 'Yuva', renk: Renk.cam);
      expect((await izler(Yer.ortak, ev))['ad']!.zaman, ms());
    });
  });

  test('ortak iş çöpte ortak durur, kalkınca eki de kalkar', () async {
    final ev = await liste('Ev', ortak: true);
    final g = await ekle('süt', liste: ev, etiketler: ['market']);
    final h = await ekle('un', liste: ev, etiketler: ['market']);
    await depo.sil(g);
    await depo.sil(h);
    expect((await kayit(g))!.ortak, isTrue);
    expect(
      (await izler(Yer.kisisel, ekKimligi(g))).keys,
      contains('etiketler'),
    );
    await cop.bosalt([g]);
    ilerle(60 * 24 * 31);
    await cop.suresiDolanlariSil();
    for (final k in [g, h]) {
      await silindiMi(Yer.ortak, k);
      await silindiMi(Yer.kisisel, ekKimligi(k));
    }
    final etiketsiz = await ekle('tuz', liste: ev);
    await depo.sil(etiketsiz);
    await cop.bosalt([etiketsiz]);
    expect(await izler(Yer.kisisel, ekKimligi(etiketsiz)), isEmpty);
  });

  group('ortaklığın bitmesi', () {
    late String ev;
    late String acik;
    late String biten;
    late String eskiBiten;
    setUp(() async {
      ev = await liste('Ev');
      eskiBiten = await ekle('un', liste: ev);
      await depo.tamamla(eskiBiten);
      await listeler.ortakYap(ev);
      acik = await ekle('süt', liste: ev, etiketler: ['market']);
      biten = await ekle('ekmek', liste: ev);
      await depo.tamamla(biten);
      await hepsiGitti();
      ilerle();
    });

    Future<String?> son() async =>
        (await vt.select(vt.kapananListeler).getSingleOrNull())?.son;

    test('çıkarılan liste her işiyle kişisel olur', () async {
      final yeni = await listeler.ortakliktanCikar(ev);
      expect(yeni, yeniKimlik(ev));
      final l = await vt.select(vt.listeler).getSingle();
      expect((l.kimlik, l.ad, l.ortak), (yeni, 'Ev', false));
      for (final k in [yeniKimlik(acik), yeniKimlik(biten), eskiBiten]) {
        final g = (await kayit(k))!;
        expect((g.ortak, g.liste), (false, yeni));
      }
      await hepsiBekliyor(Yer.kisisel, 'liste', yeni!);
      await hepsiBekliyor(Yer.kisisel, 'gorev', yeniKimlik(acik));
      // Karşı taraf kendi kopyasını alabilsin: hiçbiri silinmez.
      expect(await izler(Yer.ortak, acik), isEmpty);
      expect((await izler(Yer.ortak, ev)).keys, {'son'});
      expect(await son(), 'kisisel');
      expect((await izler(Yer.kisisel, tasindiKimligi(ev))).keys, {'an'});
      await silindiMi(Yer.kisisel, ekKimligi(ev));
      await silindiMi(Yer.kisisel, ekKimligi(acik));
    });

    test('silinen listenin işleri listesiz kalır', () async {
      await listeler.ortakListeSil(ev);
      expect(await vt.select(vt.listeler).get(), isEmpty);
      for (final k in [yeniKimlik(acik), yeniKimlik(biten), eskiBiten]) {
        final g = (await kayit(k))!;
        expect((g.ortak, g.liste), (false, null));
      }
      expect(await son(), 'listesiz');
      expect((await izler(Yer.ortak, ev)).keys, {'son'});
      expect(await izler(Yer.kisisel, yeniKimlik(ev)), isEmpty);
    });

    test('kimse katılmadıysa ortak alanda bir şey kalmaz', () async {
      await vt
          .update(vt.ortakliklar)
          .write(const OrtakliklarCompanion(karsiUye: Value(null)));
      await listeler.ortakliktanCikar(ev);
      for (final k in [ev, acik, biten]) {
        await silindiMi(Yer.ortak, k);
      }
      expect(await son(), isNull);
      expect(await kayit(yeniKimlik(acik)), isNotNull);
    });

    test('yeniden paylaşılan liste eskisinden ayrıdır', () async {
      final yeni = (await listeler.ortakliktanCikar(ev))!;
      await listeler.ortakYap(yeni);
      expect((await izler(Yer.ortak, ev)).keys, {'son'});
      await hepsiBekliyor(Yer.ortak, 'liste', yeni);
      expect((await kayit(yeniKimlik(acik)))!.ortak, isTrue);
    });

    test('açık duran ekran, çıkarılan listeyi yeni kimliğiyle izler', () async {
      final gorulen = <(String, bool)?>[];
      final dinleme = listeler.liste(ev).listen((o) {
        final l = o?.liste;
        final simdiki = l == null ? null : (l.kimlik, l.ortak);
        if (gorulen.isEmpty || gorulen.last != simdiki) gorulen.add(simdiki);
      });
      await pumpEventQueue();
      final yeni = (await listeler.ortakliktanCikar(ev))!;
      await pumpEventQueue();
      expect(gorulen, [(ev, true), (yeni, false)]);
      expect(await listeler.ortaklar(), isEmpty);
      await listeler.listeSil(yeni);
      await pumpEventQueue();
      expect(gorulen.last, isNull);
      await dinleme.cancel();
    });

    test('kişisel liste için ikisi de bir şey yapmaz', () async {
      final is_ = await liste('İş');
      expect(await listeler.ortakliktanCikar(is_), isNull);
      await listeler.ortakListeSil(is_);
      expect(await vt.select(vt.listeler).get(), hasLength(2));
    });

    test('listeSil ortak listede çağrılamaz', () async {
      await expectLater(listeler.listeSil(ev), throwsA(isA<KayitHatasi>()));
      expect(await vt.select(vt.listeler).get(), hasLength(1));
    });
  });

  test(
    'silinen listeyi geri alınca işler aynı adlı ortak listeye döner',
    () async {
      final ev = await liste('Ev');
      final g = await ekle('süt', liste: ev);
      final geri = (await listeler.listeSil(ev))!;
      await liste('Ev', ortak: true);
      await geri();
      expect((await kayit(g))!.ortak, isTrue);
      await silindiMi(Yer.kisisel, g);
    },
  );
}
