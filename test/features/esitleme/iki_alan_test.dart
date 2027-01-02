import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:uuid/uuid.dart';

import '../../yardimci/davet_denemesi.dart';
import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/sahte_sunucu.dart';

/// Ortak alanın anahtarı.
final _ortakAnahtar = Uint8List.fromList(List.generate(32, (i) => 200 - i));

/// Kişisel ve ortak alanın birlikte birleştirilmesi; numaralar
/// `dilim-09b-ortak-liste.md`, "İki alanın kuralları".
void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;

  /// Sefa'nın iki telefonu ve Ayşe'nin iki telefonu.
  late DenemeTelefonu s1;
  late DenemeTelefonu s2;
  late DenemeTelefonu y1;
  late DenemeTelefonu y2;
  late String ortakAlan;
  late List<DenemeTelefonu> hepsi;

  Future<DenemeTelefonu> gir(String kisi, int tohum) => DenemeTelefonu.gir(
    sunucu,
    () => simdi,
    tohum: tohum,
    kisi: kisi,
    anahtar: kisi == 'sefa' ? denemeAnahtari : baskaAnahtar,
  );

  setUp(() async {
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    s1 = await gir('sefa', 1);
    s2 = await gir('sefa', 2);
    y1 = await gir('ayse', 3);
    y2 = await gir('ayse', 4);
    hepsi = [s1, s2, y1, y2];
    final davet = await ornekDavet(_ortakAnahtar);
    ortakAlan = const Uuid().v4();
    final alan = await s1.baglanti.alanAc(
      ortakAlan,
      iz: (await Sifreleme.kur(_ortakAnahtar, yer: Yer.ortak)).iz,
      davet: davet.istek,
    );
    await y1.baglanti.davetKatil(davet.istek.no, kanit: davet.gizli.kanit);
    for (final t in hepsi) {
      await t.ortakOl(alan, _ortakAnahtar);
    }
  });
  tearDown(() async {
    for (final t in hepsi) {
      await t.kapat();
    }
  });

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);

  Future<int> satirSayisi(DenemeTelefonu t, String tablo) async =>
      (await t.vt.customSelect('SELECT count(*) n FROM $tablo').getSingle())
          .read<int>('n');

  /// Herkes durulunca bir kişinin telefonları aynıdır, ortak kayıtlar dördünde
  /// de aynıdır ve gönderecek bir şey kalmaz.
  Future<void> durul() async {
    for (var i = 0; i < 3; i++) {
      for (final t in hepsi) {
        await t.ikisiniEsitle();
        ilerle();
      }
    }
    expect(await s2.veri(), await s1.veri(), reason: 'Sefa ayrıştı');
    expect(await y2.veri(), await y1.veri(), reason: 'Ayşe ayrıştı');
    for (final t in hepsi) {
      expect(await t.ortakVeri(), await s1.ortakVeri(), reason: 'ortak');
      expect(await t.bekleyen(), 0, reason: 'bekleyen');
      expect(await t.birlestirici.gonderilecekVar(), isFalse);
      expect(
        await t.vt.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      final once = ((await t.hesap()).sira, (await t.ortaklik()).sira);
      await t.ikisiniEsitle();
      expect(
        ((await t.hesap()).sira, (await t.ortaklik()).sira),
        once,
        reason: 'durulmadı',
      );
    }
  }

  Future<String> liste(
    DenemeTelefonu t,
    String ad, {
    bool ortak = false,
  }) async {
    final l = (await t.listeler.listeAc(ad, Renk.cam))!.kimlik;
    if (ortak) await t.listeler.ortakYap(l);
    return l;
  }

  Future<String> ekle(
    DenemeTelefonu t,
    String ad, {
    String? liste,
    bool gunluk = false,
    List<String> etiketler = const [],
  }) async => (await t.gorevler.ekle(
    Cozum(
      ad: ad,
      liste: liste,
      tarih: gunluk ? const Gun(2026, 12, 28) : null,
      tekrar: gunluk ? const GunlukTekrar() : null,
      etiketler: etiketler,
    ),
  )).kimlik;

  Future<List<GorevKaydi>> kayitlar(DenemeTelefonu t) => (t.vt.select(
    t.vt.gorevler,
  )..orderBy([(g) => OrderingTerm(expression: g.ad)])).get();

  /// Ad, ortak mı, listesinin adı.
  Future<List<(String, bool, String?)>> isler(DenemeTelefonu t) async => [
    for (final s
        in await t.vt
            .customSelect(
              'SELECT g.ad, g.ortak, l.ad AS liste FROM gorev g '
              'LEFT JOIN liste l ON l.kimlik = g.liste ORDER BY g.ad, g.ortak',
            )
            .get())
      (s.read('ad'), s.read('ortak'), s.readNullable('liste')),
  ];
  Future<List<(String, bool)>> listeler(DenemeTelefonu t) async => [
    for (final l in await (t.vt.select(
      t.vt.listeler,
    )..orderBy([(l) => OrderingTerm(expression: l.sira)])).get())
      (l.ad, l.ortak),
  ];
  Future<Gorev> bul(DenemeTelefonu t, String kimlik) async =>
      (await t.gorevler.gorev(kimlik).first)!;
  List<String> etiketAdlari(Gorev g) => [for (final e in g.etiketler) e.ad];
  List<String> altAdlari(Gorev g) => [for (final a in g.altGorevler) a.ad];

  Future<List<Gorev>> aciklar(DenemeTelefonu t) async => [
    for (final k in await kayitlar(t))
      if (k.tamamlanma == null && k.silinme == null) await bul(t, k.kimlik),
  ];

  int ortaktakiler() => sunucu.ortakAlan(ortakAlan).degerSayisi;

  test('paylaşılan liste ve işleri karşıya geçer, gerisi geçmez', () async {
    final ev = await liste(s1, 'Ev');
    final g = await ekle(s1, 'süt', liste: ev, etiketler: ['gizlietiket']);
    await s1.altlar.ekle(g, 'yarım yağlı');
    await ekle(s1, 'gizliiş', liste: await liste(s1, 'gizliliste'));
    final biten = await ekle(s1, 'gizlibiten', liste: ev);
    await s1.gorevler.tamamla(biten);
    await durul();
    await s1.listeler.ortakYap(ev);
    await durul();

    expect(await isler(y1), [('süt', true, 'Ev')]);
    expect(await listeler(y1), [('Ev', true)]);
    expect(altAdlari(await bul(y1, g)), ['yarım yağlı']);
    expect(etiketAdlari(await bul(y1, g)), isEmpty);
    expect(etiketAdlari(await bul(s2, g)), ['gizlietiket']);
    for (final t in ['gorev', 'liste', 'etiket', 'degisiklik', 'yabanci']) {
      for (final s in await y1.vt.customSelect('SELECT * FROM $t').get()) {
        expect(jsonEncode('${s.data}'), isNot(contains('gizli')));
      }
    }
    // Ayşe'nin değişikliği de geri gelir.
    await y2.gorevler.guncelle(g, not: 'iki tane');
    await durul();
    expect((await bul(s1, g)).not, 'iki tane');
  });

  group('3. açık iş listesine uyar', () {
    test('öbür telefonda eklenen iş de ortak olur', () async {
      final ev = await liste(s1, 'Ev');
      await ekle(s1, 'süt', liste: ev);
      await durul();
      final sonra = await ekle(s2, 'un', liste: ev, etiketler: ['market']);
      await s2.altlar.ekle(sonra, 'tam buğday');
      await s1.listeler.ortakYap(ev);
      await durul();
      expect(await isler(y1), [('süt', true, 'Ev'), ('un', true, 'Ev')]);
      expect(altAdlari(await bul(y1, sonra)), ['tam buğday']);
      expect(etiketAdlari(await bul(s1, sonra)), ['market']);
    });

    test('bitmiş kişisel iş ortak listesini kaybetmez', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.gorevler.tamamla(g);
      await s1.listeler.ortakYap(ev);
      await durul();
      expect(await isler(s2), [('süt', false, 'Ev')]);
      expect(await isler(y1), isEmpty);

      await s2.gorevler.yenidenAc(g);
      await durul();
      expect(await isler(y1), [('süt', true, 'Ev')]);
    });

    test('aynı anda ayrı listelere konan iş tek kalır', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await liste(s1, 'İş');
      final g = await ekle(s1, 'süt');
      await durul();
      await s1.gorevler.listeyeTasi(g, ev);
      ilerle();
      final is2 = (await s2.vt.select(s2.vt.listeler).get()).singleWhere(
        (l) => l.ad == 'İş',
      );
      await s2.gorevler.listeyeTasi(g, is2.kimlik);
      await durul();
      expect(await isler(s1), [('süt', false, 'İş')]);
      expect(await isler(y1), isEmpty);
    });
  });

  group('4. bekleyen değişiklik işle birlikte taşınır', () {
    test('ortağa giderken', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      final a = (await s1.altlar.ekle(g, 'yarım'))!;
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniEsitle();
      ilerle();
      await s2.gorevler.guncelle(g, not: 'iki tane');
      await s2.gorevler.etiketle(g, ['market']);
      await s2.altlar.adlandir(a, 'tam yağlı');
      await s2.altlar.ekle(g, 'cam şişe');
      await s2.listeler.listeDegistir(ev, ad: 'Yuva', renk: Renk.mor);
      await durul();
      final y = await bul(y1, g);
      expect((y.not, y.liste!.ad), ('iki tane', 'Yuva'));
      expect(altAdlari(y), ['tam yağlı', 'cam şişe']);
      expect(etiketAdlari(await bul(s1, g)), ['market']);
    });

    test('kişisele dönerken', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev);
      final a = (await s1.altlar.ekle(g, 'yarım'))!;
      await durul();
      await s1.gorevler.listeyeTasi(g, null);
      await s1.ikisiniEsitle();
      ilerle();
      await s2.gorevler.guncelle(g, not: 'iki tane');
      await s2.gorevler.etiketle(g, ['market']);
      await s2.altlar.adlandir(a, 'tam yağlı');
      await s2.altlar.ekle(g, 'cam şişe');
      await durul();
      expect(await isler(s1), [('süt', false, null)]);
      final s = await bul(s1, g);
      expect(s.not, 'iki tane');
      expect(etiketAdlari(s), ['market']);
      expect(altAdlari(s), ['tam yağlı', 'cam şişe']);
      expect(await isler(y1), isEmpty);
      expect(await satirSayisi(s1, 'alt_gorev'), 2);
    });

    test('etiketi olan işe eklenen etiket de geçer', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev, etiketler: ['market']);
      await durul();
      await s1.gorevler.listeyeTasi(g, null);
      await s1.ikisiniEsitle();
      ilerle();
      await s2.gorevler.etiketle(g, ['market', 'pazar']);
      await durul();
      expect(etiketAdlari(await bul(s1, g)), ['market', 'pazar']);
    });

    test('taşıyan telefon gönderirken ulaşmış değişiklik de geçer', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.listeler.ortakYap(ev);
      await s2.gorevler.guncelle(g, not: 'iki tane');
      await s2.gorevler.etiketle(g, ['market']);
      await s2.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect((await bul(t, g)).not, 'iki tane');
      }
      expect(etiketAdlari(await bul(s1, g)), ['market']);

      await s1.gorevler.listeyeTasi(g, null);
      await y1.gorevler.guncelle(g, ad: 'yoğurt');
      await y1.ikisiniEsitle();
      await durul();
      expect((await aciklar(s2)).single.ad, 'yoğurt');
      expect(await isler(y1), isEmpty);
    });

    for (final once in ['ekleyen', 'taşıyan']) {
      test('paylaşıp vazgeçilen işin alt görevi, önce $once', () async {
        final ev = await liste(s1, 'Ev');
        final g = await ekle(s1, 'süt', liste: ev);
        await durul();
        await s2.gorevler.guncelle(g, not: 'iki tane');
        await s2.altlar.ekle(g, 'light');
        await s1.listeler.ortakYap(ev);
        await s1.listeler.ortakliktanCikar(ev);
        if (once == 'ekleyen') await s2.ikisiniEsitle();
        await durul();
        for (final t in [s1, s2]) {
          final tek = (await aciklar(t)).single;
          expect(altAdlari(tek), ['light']);
          expect(tek.not, 'iki tane');
        }
      });
    }

    test('okuduktan sonra taşınmışsa iş bir an bile kaybolmaz', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s2.ikisiniAl();
      await s1.gorevler.listeyeTasi(g, null);
      await s1.ikisiniEsitle();
      ilerle();
      await s2.gorevler.guncelle(g, not: 'iki tane');
      expect(await s2.ikisiniGonder(), isTrue);
      expect(await isler(s2), hasLength(1));
      await durul();
      expect((await bul(s1, g)).not, 'iki tane');
      expect(await isler(s1), hasLength(1));
    });
  });

  group('5. yarım kalan taşıma', () {
    test('ortağa: her kopmada iş durur, sonunda tektir', () async {
      for (var kopma = 1; kopma < 4; kopma++) {
        final ev = await liste(s1, 'Ev$kopma');
        final g = await ekle(s1, 'süt$kopma', liste: ev, etiketler: ['market']);
        await durul();
        await s1.listeler.ortakYap(ev);
        await s1.ikisiniAl();
        await s1.ikisiniGonder(enCok: kopma);
        await s2.ikisiniEsitle();
        expect(
          [
            for (final k in await kayitlar(s2))
              if (k.kimlik == g) k.ortak,
          ],
          [kopma > 1],
          reason: 'kopma $kopma',
        );
        await durul();
        expect((await bul(y1, g)).ad, 'süt$kopma');
        expect(etiketAdlari(await bul(s2, g)), ['market']);
      }
      expect(await isler(s1), hasLength(3));
    });

    test('kişisele: her kopmada iş durur, sonunda tektir', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      for (var kopma = 1; kopma < 3; kopma++) {
        final g = await ekle(s1, 'süt$kopma', liste: ev);
        await durul();
        await s1.gorevler.listeyeTasi(g, null);
        await s1.ikisiniAl();
        await s1.ikisiniGonder(enCok: kopma);
        await s2.ikisiniEsitle();
        expect(
          [
            for (final k in await kayitlar(s2))
              if (k.ad == 'süt$kopma') k.ad,
          ],
          isNotEmpty,
          reason: 'kopma $kopma',
        );
        await durul();
        expect(await isler(s2), hasLength(kopma));
        expect(await isler(y1), isEmpty);
      }
    });

    test('ortakta kalıcı silinen iş, yarım paylaşmadan geri gelmez', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniAl();
      await s1.ikisiniGonder(enCok: 2);
      await y1.ikisiniEsitle();
      await y1.gorevler.sil(g);
      await y1.cop.bosalt([g]);
      await y1.ikisiniEsitle();
      await s2.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), isEmpty);
      }
    });

    test('ortakta silinmişken yedekten geri gelen iş kişisel kalır', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      final eski = (await kayitlar(s1)).single;
      await y1.gorevler.sil(g);
      await y1.cop.bosalt([g]);
      await durul();
      await s1.vt.batch(
        (b) => b
          ..insert(
            s1.vt.gorevler,
            eski.copyWith(ortak: false, liste: const Value(null)),
          )
          ..degisti(
            Yer.kisisel,
            'gorev',
            g,
            Yer.kisisel.alanlar('gorev').keys,
            simdi,
          ),
      );
      await durul();
      expect(await isler(s2), [('süt', false, null)]);
      expect(await isler(y1), isEmpty);
    });
  });

  group('6 ve 8. ortaklıktan çıkan liste', () {
    late String ev;
    late String acik;
    setUp(() async {
      ev = await liste(s1, 'Ev', ortak: true);
      acik = await ekle(s1, 'süt', liste: ev, etiketler: ['market']);
      await s1.altlar.ekle(acik, 'yarım');
      await durul();
      final biten = await ekle(y1, 'un', liste: ev);
      final copte = await ekle(s1, 'tuz', liste: ev);
      await durul();
      await y1.gorevler.etiketle(acik, ['pazar']);
      await y1.gorevler.tamamla(biten);
      await s1.gorevler.sil(copte);
      await durul();
    });

    test('ikisinde de kişisel olur, ortak alanda bir şey kalmaz', () async {
      await s1.listeler.ortakliktanCikar(ev);
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), [
          ('süt', false, 'Ev'),
          ('tuz', false, 'Ev'),
          ('un', false, 'Ev'),
        ]);
        expect(await listeler(t), [('Ev', false)]);
        expect(await satirSayisi(t, 'kapanan_liste'), 0);
      }
      expect(etiketAdlari(await bul(s2, acik)), ['market']);
      expect(etiketAdlari(await bul(y2, acik)), ['pazar']);
      expect(altAdlari(await bul(y2, acik)), ['yarım']);
      expect(ortaktakiler(), 0);
      // Artık birbirinden ayrıdır.
      await y1.gorevler.guncelle(acik, ad: 'yoğurt');
      await durul();
      expect((await bul(s1, acik)).ad, 'süt');
    });

    test('silinirse işler herkeste listesiz kalır', () async {
      await y1.listeler.ortakListeSil(ev);
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), [
          ('süt', false, null),
          ('tuz', false, null),
          ('un', false, null),
        ]);
        expect(await listeler(t), isEmpty);
      }
      expect(ortaktakiler(), 0);
    });

    test('her kopmada karşı taraf işlerini alır', () async {
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniAl();
      for (var i = 0; i < 4; i++) {
        await s1.ikisiniGonder(enCok: 1);
        // Çıkaranın öbür telefonu, kendini karşı taraf sanıp silmemeli.
        await s2.ikisiniEsitle();
      }
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), hasLength(3));
      }
    });

    test('çıkarırken öbür telefonun eklediği iş kaybolmaz', () async {
      await ekle(s2, 'ekmek', liste: ev);
      await s2.ikisiniEsitle();
      await s1.listeler.ortakliktanCikar(ev);
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), contains(('ekmek', false, 'Ev')));
      }
    });

    test('tam o sırada sunucuya ulaşan iş de kaybolmaz', () async {
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniAl();
      await ekle(s2, 'ekmek', liste: ev);
      await s2.ikisiniEsitle();
      while (await s1.ikisiniGonder()) {}
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), contains(('ekmek', false, 'Ev')));
      }
    });

    test('öbür telefonun eklediğini karşı taraf önce silse de', () async {
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniAl();
      await ekle(s2, 'ekmek', liste: ev);
      await s2.ikisiniEsitle();
      while (await s1.ikisiniGonder()) {}
      await s2.ikisiniEsitle();
      await y1.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), contains(('ekmek', false, 'Ev')));
      }
    });

    for (final bastan in [false, true]) {
      test('karşı taraf silerken öbürü okumamışsa da: $bastan', () async {
        await s1.listeler.ortakliktanCikar(ev);
        await s1.ikisiniAl();
        final g = await ekle(s2, 'ekmek', liste: ev);
        await s2.altlar.ekle(g, 'tam buğday');
        await s2.ikisiniEsitle();
        while (await s1.ikisiniGonder()) {}
        await y1.ikisiniEsitle();
        if (bastan) await s2.birlestirici.sifirdanOku(Yer.kisisel);
        await durul();
        for (final t in hepsi) {
          expect(await isler(t), contains(('ekmek', false, 'Ev')));
        }
        expect(
          altAdlari(await bul(s1, kisiselKimlik((await s1.hesap()).alan, g))),
          ['tam buğday'],
        );
      });
    }

    test('çıkaranın sonradan gelen alt görevi karşıdan silinmez', () async {
      await s2.altlar.ekle(acik, 'light');
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniEsitle();
      await s2.ikisiniGonder();
      await s1.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect(altAdlari(await bul(t, acik)), ['yarım', 'light']);
      }
    });

    test('çıkaran aylarca internetsiz kalmışsa da', () async {
      await s1.listeler.ortakliktanCikar(ev);
      ilerle(const Duration(days: 100));
      await ekle(s2, 'ekmek', liste: ev);
      await s2.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect(await isler(t), contains(('ekmek', false, 'Ev')));
      }
    });

    test('karşının o sırada bu listeye koyduğu iş de alınır', () async {
      final yol = await liste(s1, 'Yol', ortak: true);
      final g = await ekle(s1, 'harita', liste: yol);
      await durul();
      await y1.gorevler.listeyeTasi(g, ev);
      await y1.ikisiniEsitle();
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniEsitle();
      expect(await isler(s1), contains(('harita', false, 'Ev')));
      await durul();
      expect(await isler(y2), contains(('harita', false, 'Ev')));
    });

    test('çıkarmadan önceki değişiklik, alınan kopyaya yenilmez', () async {
      await y2.gorevler.guncelle(acik, not: 'iki tane');
      ilerle();
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniEsitle();
      await y1.ikisiniEsitle();
      await durul();
      expect((await bul(y1, acik)).not, 'iki tane');
    });

    test('ortak alan bitince herkes kendi kopyasını alır', () async {
      await ekle(y2, 'ekmek', liste: ev);
      for (final t in hepsi) {
        final h = await t.hesap();
        await t.birlestirici.isle(
          kisisel: (gelen: const [], tamKopya: false, sira: h.sira),
          ortakBitti: true,
        );
        expect(await t.ortakVeri(), isEmpty);
        expect(
          await (t.vt.select(
            t.vt.degisiklikler,
          )..where((d) => d.ortak.equals(true))).get(),
          isEmpty,
        );
      }
      await s1.esitle();
      await s2.esitle();
      await s1.esitle();
      await y1.esitle();
      await y2.esitle();
      await y1.esitle();
      expect(await s2.veri(), await s1.veri());
      expect(await y2.veri(), await y1.veri());
      expect(await isler(s1), hasLength(3));
      expect(await isler(y1), hasLength(4));
      expect(await listeler(y1), [('Ev', false)]);
      expect(etiketAdlari(await bul(y1, acik)), ['pazar']);
    });
  });

  group('7. bir kez alınır', () {
    late String ev;
    late String g;
    setUp(() async {
      ev = await liste(s1, 'Ev', ortak: true);
      g = await ekle(s1, 'süt', liste: ev);
      await durul();
    });

    test('gönderilmemiş iş ve değişiklik yeni kimliğe geçer', () async {
      await s2.gorevler.guncelle(g, not: 'iki tane');
      final yeni = await ekle(s2, 'un', liste: ev);
      await s2.altlar.ekle(yeni, 'tam buğday');
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniEsitle();
      await y1.ikisiniEsitle();
      await durul();
      expect(await isler(s1), [('süt', false, 'Ev'), ('un', false, 'Ev')]);
      expect((await bul(s1, g)).not, 'iki tane');
      expect(altAdlari(await bul(s1, yeni)), ['tam buğday']);
      expect(await isler(y1), [('süt', false, 'Ev')]);
    });

    test('alınıp kalıcı silinen iş geç açılan telefondan dönmez', () async {
      for (final duzenle in [false, true]) {
        final k = await ekle(s1, 'un', liste: ev);
        await durul();
        final l = (await s1.vt.select(s1.vt.listeler).get())
            .singleWhere((l) => l.ortak)
            .kimlik;
        if (duzenle) await s2.gorevler.guncelle(k, not: 'geç');
        await s1.listeler.ortakliktanCikar(l);
        await s1.ikisiniEsitle();
        await s1.gorevler.sil(k);
        await s1.cop.bosalt([k]);
        await s1.ikisiniEsitle();
        if (duzenle) {
          // Ayşe hiç açmadı; silindi bilgisi de çoktan kalktı.
          ilerle(const Duration(days: 100));
          sunucu.bakim();
        }
        await s2.ikisiniAl();
        Future<List<String>> adlar(DenemeTelefonu t) async => [
          for (final (ad, _, _) in await isler(t)) ad,
        ];
        expect(await adlar(s2), isNot(contains('un')));
        await durul();
        for (final t in [s1, s2]) {
          expect(await adlar(t), isNot(contains('un')));
        }
        ev = await liste(s1, 'Başka$duzenle', ortak: true);
      }
    });

    for (final gun in [0, 100]) {
      test('$gun gün sonra gelen telefon kapanmış listeyi almaz', () async {
        await s1.listeler.ortakliktanCikar(ev);
        await s1.ikisiniEsitle();
        await s1.gorevler.sil(g);
        await s1.cop.bosalt([g]);
        await s1.ikisiniEsitle();
        ilerle(Duration(days: gun));
        sunucu.bakim();
        final s3 = await gir('sefa', 5);
        addTearDown(s3.kapat);
        final ben = (await s3.baglanti.ben()).ortaklar.single.alan;
        await s3.ortakOl(ben, _ortakAnahtar);
        await s3.ikisiniEsitle();
        expect(await isler(s3), isEmpty);
        expect(await s3.veri(), await s1.veri());
        await durul();
        expect(await isler(y1), [('süt', false, 'Ev')]);
      });
    }
  });

  test('ikimizde de “Ev” varken ikisi ayrı durur', () async {
    await ekle(y1, 'benim', liste: await liste(y1, 'Ev'));
    final ev = await liste(s1, 'Ev', ortak: true);
    await ekle(s1, 'bizim', liste: ev);
    await durul();
    expect(await listeler(y2), [('Ev', false), ('Ev', true)]);
    expect(await isler(y2), [('benim', false, 'Ev'), ('bizim', true, 'Ev')]);
  });

  test('ikisinin de paylaştığı aynı adlı listeler birleşir', () async {
    final ev = await liste(s1, 'Ev');
    final biten = await ekle(s1, 'eski', liste: ev);
    await s1.gorevler.tamamla(biten);
    await ekle(s1, 'süt', liste: ev);
    await s1.listeler.ortakYap(ev);
    ilerle();
    final evY = await liste(y1, 'ev');
    final bitenY = await ekle(y1, 'eskiy', liste: evY);
    await y1.gorevler.tamamla(bitenY);
    await ekle(y1, 'un', liste: evY);
    await y1.listeler.ortakYap(evY);
    await durul();
    expect(await listeler(s1), [('Ev', true)]);
    expect(await isler(s1), [
      ('eski', false, 'Ev'),
      ('süt', true, 'Ev'),
      ('un', true, 'Ev'),
    ]);
    expect(await isler(y2), [
      ('eskiy', false, 'Ev'),
      ('süt', true, 'Ev'),
      ('un', true, 'Ev'),
    ]);
  });

  test('yeniden paylaşılan liste karşıdaki kopyaya karışmaz', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev);
    await durul();
    final yeni = (await s1.listeler.ortakliktanCikar(ev))!;
    await durul();
    await s1.listeler.ortakYap(yeni);
    await durul();
    await s1.gorevler.guncelle(g, ad: 'yoğurt');
    await durul();
    expect(await isler(y1), [('süt', false, 'Ev'), ('yoğurt', true, 'Ev')]);
    expect(await isler(s1), [('yoğurt', true, 'Ev')]);
  });

  test('kapattığın liste karşıda aynı adlısıyla birleşince ayrışmaz', () async {
    final evY = await liste(y1, 'Yol', ortak: true);
    await ekle(y1, 'harita', liste: evY);
    await liste(s1, 'Yol', ortak: true);
    await y1.ikisiniEsitle();
    await y1.listeler.ortakListeSil(evY);
    await s1.ikisiniEsitle();
    await durul();
    expect(await isler(y2), contains(('harita', false, null)));
  });

  for (var kopma = 1; kopma < 8; kopma++) {
    test('kapatıp yeniden paylaşırken $kopma. yazmada kopunca', () async {
      final yol = await liste(y1, 'Yol', ortak: true);
      await ekle(y1, 'harita', liste: yol);
      await durul();
      final yeni = (await y1.listeler.ortakliktanCikar(yol))!;
      await y1.listeler.ortakYap(yeni);
      await y1.ikisiniAl();
      await y1.ikisiniGonder(enCok: kopma);
      await s1.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect({for (final (ad, _, _) in await isler(t)) ad}, {'harita'});
      }
    });
  }

  for (final bosaltilmis in [false, true]) {
    test('yeni kimliğe dönmüş işi listeden çıkarınca: $bosaltilmis', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniEsitle();
      await y1.ikisiniEsitle();
      final yeni = (await s1.listeler.ortakliktanCikar(ev))!;
      await s1.ikisiniEsitle();
      await s1.listeler.ortakYap(yeni);
      await s1.ikisiniEsitle();
      // Karşı taraf eski kaydı ortak alandan kaldırmış da olabilir.
      if (bosaltilmis) await y1.ikisiniEsitle();
      ilerle();
      await s2.gorevler.listeyeTasi(g, null);
      await durul();
      expect(await isler(s1), [('süt', false, null)]);
    });
  }

  for (final (once, gun) in [
    ('karşı taraf kapatır', 0),
    ('kendin kapatırsın', 0),
    ('karşı taraf kapatır', 50),
  ]) {
    test('iki telefonun ayrı ayrı paylaştığı liste: $once, $gun', () async {
      final ev = await liste(s1, 'Ev');
      await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniEsitle();
      await y1.ikisiniEsitle();
      await s1.listeler.ortakliktanCikar(ev);
      await s1.ikisiniEsitle();
      await y1.ikisiniEsitle();
      // Hiçbirini görmeyen ikinci telefon aynı listeyi yeniden paylaşır.
      ilerle(Duration(days: gun, minutes: 1));
      await ekle(s2, 'un', liste: ev);
      await s2.listeler.ortakYap(ev);
      await durul();
      expect(await isler(y1), contains(('un', true, 'Ev')));
      ilerle(Duration(days: gun));
      await (once == 'kendin kapatırsın' ? s1 : y1).listeler.ortakListeSil(ev);
      await durul();
      for (final t in hepsi) {
        expect([
          for (final (ad, ortak, _) in await isler(t)) (ad, ortak),
        ], contains(('un', false)));
      }
    });
  }

  test('saati geride olan telefon, yeniden paylaşılanı da çıkarır', () async {
    final ev = await liste(s1, 'Ev');
    await durul();
    await s1.listeler.ortakYap(ev);
    await s1.ikisiniEsitle();
    await y1.ikisiniEsitle();
    await s1.listeler.ortakliktanCikar(ev);
    await s1.ikisiniEsitle();
    await y1.ikisiniEsitle();
    s2.saatFarki = const Duration(minutes: 4);
    await ekle(s2, 'un', liste: ev);
    await s2.listeler.ortakYap(ev);
    for (final t in [s2, s1, y1]) {
      await t.ikisiniEsitle();
    }
    await s1.listeler.ortakliktanCikar(ev);
    for (final t in [s1, s1, s2]) {
      await t.ikisiniEsitle();
    }
    await durul();
    expect(await isler(y1), [('un', false, 'Ev')]);
  });

  test('yeniden paylaşılan işin silinen alt görevi geri gelmez', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev);
    await s1.altlar.ekle(g, 'sade');
    await durul();
    final yeni = (await s1.listeler.ortakliktanCikar(ev))!;
    final alt = await s1.vt.select(s1.vt.altGorevler).getSingle();
    await s1.altlar.sil(alt.kimlik);
    await s1.listeler.ortakYap(yeni);
    await s1.ikisiniEsitle();
    await s2.ikisiniEsitle();
    await durul();
    final sut = (await kayitlar(s2)).single.kimlik;
    expect(altAdlari(await bul(s2, sut)), isEmpty);
  });

  test('önceki ortaklıkta da çıkarılmış listenin işi kaybolmaz', () async {
    final ev = await liste(s1, 'Ev');
    await s1.vt.batch(
      (b) => b.degisti(Yer.kisisel, 'tasindi', tasindiKimligi(ev), const [
        'an',
      ], simdi),
    );
    ilerle(const Duration(days: 100));
    await ekle(s1, 'süt', liste: ev);
    await s1.listeler.ortakYap(ev);
    await durul();
    await y1.listeler.ortakliktanCikar(ev);
    await durul();
    for (final t in hepsi) {
      expect(await isler(t), [('süt', false, 'Ev')]);
    }
  });

  test('paylaşılırken öbür telefonda çöpten dönen iş tek kalır', () async {
    final ev = await liste(s1, 'Ev');
    final g = await ekle(s1, 'süt', liste: ev);
    await durul();
    await s1.listeler.ortakYap(ev);
    ilerle();
    await s2.gorevler.sil(g);
    ilerle();
    await s2.cop.geriGetir(g);
    await s2.ikisiniEsitle();
    await durul();
    for (final t in hepsi) {
      expect(await isler(t), [('süt', true, 'Ev')]);
    }
  });

  test(
    'paylaşıldığı bilinmeden kapanan listeye konan iş karşıda durur',
    () async {
      final ev = await liste(s1, 'Ev');
      final yol = await liste(s1, 'Yol', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s2.listeler.ortakYap(ev);
      await s2.ikisiniEsitle();
      await y1.ikisiniEsitle();
      await y1.listeler.ortakListeSil(yol);
      await y1.ikisiniEsitle();
      ilerle();
      await s1.gorevler.listeyeTasi(g, yol);
      await s1.ikisiniEsitle();
      await durul();
      for (final t in hepsi) {
        expect((await isler(t)).map((i) => i.$1), contains('süt'));
      }
      expect(await isler(s1), await isler(s2));
    },
  );

  test('kapatıldığı bilinmeden paylaşılan liste açık kalır', () async {
    final ev = await liste(s1, 'Ev');
    await ekle(s1, 'süt', liste: ev);
    await durul();
    await s1.listeler.ortakYap(ev);
    await s1.ikisiniEsitle();
    await y1.ikisiniEsitle();
    await s1.listeler.ortakListeSil(ev);
    ilerle();
    await s2.listeler.ortakYap(ev);
    ilerle();
    for (final t in [s2, y1, s1, s2]) {
      await t.ikisiniEsitle();
    }
    await durul();
    for (final t in [y1, y2]) {
      expect(await isler(t), [('süt', true, 'Ev')]);
    }
    expect(await isler(s1), contains(('süt', true, 'Ev')));
  });

  test('yazarken kapanan listeye taşındığı öğrenilen iş durur', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final yol = await liste(s1, 'Yol', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev);
    await durul();
    await s1.listeler.ortakliktanCikar(yol);
    await s1.gorevler.guncelle(g, ad: 'yoğurt');
    ilerle();
    await s2.gorevler.listeyeTasi(g, yol);
    await s1.gorevler.listeyeTasi(g, await liste(s1, 'Yeni', ortak: true));
    await s1.vt.customStatement(
      "UPDATE degisiklik SET zaman = zaman - 30000 WHERE alan = 'liste'",
    );
    s1.baglanti.yazarken = () async {
      s1.baglanti.yazarken = null;
      await s2.ikisiniEsitle();
    };
    await s1.ikisiniEsitle();
    await durul();
    for (final t in hepsi) {
      expect((await isler(t)).map((i) => i.$1), contains('yoğurt'));
    }
  });

  for (final kapatan in ['taşıyan', 'karşı taraf']) {
    test('kapanan listeye taşındığı bilinmeyen iş durur: $kapatan', () async {
      final yol = await liste(s1, 'Yol', ortak: true);
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: yol);
      await durul();
      await y1.gorevler.listeyeTasi(g, ev);
      await (kapatan == 'taşıyan' ? y1 : s1).listeler.ortakliktanCikar(ev);
      if (kapatan != 'taşıyan') await s1.ikisiniEsitle();
      await durul();
      expect(await isler(s1), contains(('süt', true, 'Yol')));
      expect(await isler(y1), contains(('süt', false, 'Ev')));
    });
  }

  test('çoktan kalkmış listeye taşınan iş karşıdan silinmez', () async {
    final yol = await liste(s1, 'Yol', ortak: true);
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: yol);
    await durul();
    await s2.gorevler.listeyeTasi(g, ev);
    await s1.listeler.ortakliktanCikar(ev);
    for (final t in [s1, y1, s1]) {
      await t.ikisiniEsitle();
    }
    await durul();
    expect(await isler(y1), [('süt', true, 'Yol')]);
    expect(await isler(s1), contains(('süt', true, 'Yol')));
  });

  test('çıkaranın kopyası öbür telefonun değişikliğini alır', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev);
    await durul();
    await s1.listeler.ortakliktanCikar(ev);
    await s2.gorevler.guncelle(g, ad: 'yoğurt');
    await s2.altlar.ekle(g, 'sade');
    await s2.ikisiniEsitle();
    // Karşı taraf ortak alanı, değişikliği yapan telefondan önce boşaltır.
    await s1.ikisiniEsitle();
    await y1.ikisiniEsitle();
    await durul();
    for (final t in hepsi) {
      expect(await isler(t), [('yoğurt', false, 'Ev')]);
      expect(altAdlari(await bul(t, g)), ['sade']);
    }
  });

  test('yeniden paylaşılan işe, çıkaranın görmediği alt görev geçer', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev);
    await durul();
    final yeni = (await s1.listeler.ortakliktanCikar(ev))!;
    await s2.altlar.ekle(g, 'sade');
    await s2.ikisiniEsitle();
    await s1.gonder();
    await s2.al();
    await s2.listeler.ortakYap(yeni);
    await s2.birlestirici.isle(
      kisisel: (
        gelen: const [],
        tamKopya: false,
        sira: (await s2.hesap()).sira,
      ),
      ortakBitti: true,
    );
    final sut = (await kayitlar(s2)).single.kimlik;
    expect(altAdlari(await bul(s2, sut)), ['sade']);
  });

  group('9. listesi kalkmış ortak iş', () {
    test('bir telefonda birleşip kalkan listenin işi, görende durur', () async {
      final yol = await liste(y1, 'Yol');
      ilerle();
      final ev = await liste(s1, 'Ev', ortak: true);
      await durul();
      await s1.listeler.listeDegistir(ev, ad: 'Yol', renk: Renk.cam);
      await s1.ikisiniEsitle();
      await y1.listeler.ortakYap(yol);
      await y1.ikisiniAl();
      await s2.ikisiniEsitle();
      ilerle();
      await s2.listeler.listeDegistir(ev, ad: 'Ev', renk: Renk.cam);
      await ekle(s2, 'un', liste: ev);
      await s2.ikisiniEsitle();
      await y2.ikisiniEsitle();
      expect(await isler(y2), [('un', true, 'Ev')]);
      while (await y1.ikisiniGonder()) {}
      for (final t in [s2, s1, y2]) {
        await t.ikisiniEsitle();
      }
      await durul();
      for (final t in [s1, s2, y2]) {
        // Birleştiren telefon işi yeni listeye bağlamışsa o da görünür.
        expect({for (final (ad, _, _) in await isler(t)) ad}, {'un'});
      }
    });

    test('internetsiz ekleyende listesiz kalır', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await durul();
      final g = await ekle(y1, 'un', liste: ev, etiketler: ['pazar']);
      await y1.altlar.ekle(g, 'tam buğday');
      await s1.listeler.ortakListeSil(ev);
      await s1.ikisiniEsitle();
      await y2.ikisiniEsitle();
      await durul();
      expect(await isler(y1), [('un', false, null)]);
      expect(etiketAdlari(await bul(y2, g)), ['pazar']);
      expect(altAdlari(await bul(y2, g)), ['tam buğday']);
      expect(await isler(s1), isEmpty);
      expect(ortaktakiler(), 0);
    });

    test('yeni gelen telefona gösterilmez', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await ekle(s1, 'süt', liste: ev);
      await s1.ikisiniEsitle();
      sunucu.ortakAlan(ortakAlan).kaydiUnut(kimlikBaytlari(ev));
      await y1.ikisiniEsitle();
      expect(await isler(y1), isEmpty);
      expect(await y1.bekleyen(), 0);
    });
  });

  group('tekrarlayan iş', () {
    test('ikisi de bitirince tek sefer açılır, etiketler ayrıdır', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(
        s1,
        'çöp',
        liste: ev,
        gunluk: true,
        etiketler: ['a'],
      );
      await durul();
      await y1.gorevler.etiketle(g, ['b']);
      await durul();
      await s1.gorevler.tamamla(g);
      ilerle();
      await y1.gorevler.tamamla(g);
      await durul();
      for (final (t, etiket) in [(s2, 'a'), (y2, 'b')]) {
        final acik = (await aciklar(t)).single;
        expect(etiketAdlari(acik), [etiket]);
        expect(await isler(t), hasLength(2));
      }
    });

    for (final ulasti in [false, true]) {
      test('geri alınıp yeniden açılan sefer, ortaklık bitince sırasını '
          'korur; karşıya ulaştı: $ulasti', () async {
        final ev = await liste(s1, 'Ev', ortak: true);
        await ekle(s1, 'un', liste: ev);
        final g = await ekle(
          s1,
          'çöp',
          liste: ev,
          gunluk: true,
          etiketler: ['a'],
        );
        await durul();
        final geri = await s1.gorevler.tamamla(g);
        await durul();
        await geri!();
        await durul();
        await s1.gorevler.tamamla(g);
        if (ulasti) await durul();
        for (final t in [s1, s2]) {
          await t.birlestirici.isle(
            kisisel: await t.birlestirici.okunmus(),
            ortakBitti: true,
          );
        }
        await s1.esitle();
        await s2.esitle();
        await s1.esitle();
        expect(await s2.veri(), await s1.veri());
        for (final t in [s1, s2]) {
          final sefer = (await aciklar(t)).singleWhere((g) => g.ad == 'çöp');
          final kayit = (await t.vt.select(t.vt.gorevler).get()).singleWhere(
            (g) => g.kimlik == sefer.kimlik,
          );
          expect(kayit.sira, isPositive);
          expect(etiketAdlari(sefer), ['a']);
        }
      });
    }

    test('11. karşının açtığı sefere kendi etiketlerin geçer', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(
        s1,
        'çöp',
        liste: ev,
        gunluk: true,
        etiketler: ['a'],
      );
      await durul();
      await y1.gorevler.tamamla(g);
      await durul();
      final acik = (await aciklar(s2)).single;
      expect(etiketAdlari(acik), ['a']);
      expect((await aciklar(y2)).single.etiketler, isEmpty);

      // Kaldırılan etiket geri gelmez.
      await s2.gorevler.etiketle(acik.kimlik, []);
      await durul();
      expect((await aciklar(s1)).single.etiketler, isEmpty);
      await s1.gorevler.etiketle(g, ['b']);
      await durul();
      expect((await aciklar(s1)).single.etiketler, isEmpty);
    });

    test('10. iki alandaki açık seferlerden ortaktaki seride kalır', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'çöp', liste: ev, gunluk: true);
      await s1.gorevler.tamamla(g);
      await durul();
      await s1.listeler.ortakYap(ev);
      final sonraki = (await aciklar(s1)).single.kimlik;
      ilerle(const Duration(days: 1));
      await s1.gorevler.guncelle(sonraki, not: 'kâğıt');
      await s1.gorevler.tamamla(sonraki);
      // Öbür telefon ilk seferi yeniden açıp listeden çıkarıyor.
      await s2.gorevler.yenidenAc(g);
      await s2.gorevler.listeyeTasi(g, null);
      await durul();
      final acik = [
        for (final k in await kayitlar(s1))
          if (k.tamamlanma == null) (k.ortak, k.seri != null),
      ];
      expect(acik, unorderedEquals([(true, true), (false, false)]));
    });
  });

  group('yalnız kişinin gördüğü', () {
    test('karşı taraf işi silince etiket kaydı da kalkar', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev, etiketler: ['market']);
      await durul();
      await y1.gorevler.sil(g);
      await y1.cop.bosalt([g]);
      await durul();
      final ek = await (s2.vt.select(
        s2.vt.degisiklikler,
      )..where((d) => d.kayit.equals(ekKimligi(g)))).get();
      expect([for (final d in ek) d.silindi], [true]);
    });

    test('yeni ortak liste sonda görünür, sıra kişinindir', () async {
      await liste(y1, 'İş');
      await durul();
      final ev = await liste(s1, 'Ev', ortak: true);
      await liste(s1, 'Yol');
      await durul();
      expect(await listeler(y2), [('İş', false), ('Ev', true)]);
      await y1.listeler.listeTasi(ev, 0);
      await durul();
      expect(await listeler(y2), [('Ev', true), ('İş', false)]);
      expect(await listeler(s2), [('Ev', true), ('Yol', false)]);
    });

    test('silinen ve birleşen etiket ortak işte de düzelir', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      final g = await ekle(s1, 'süt', liste: ev, etiketler: ['x']);
      ilerle();
      final h = await ekle(s2, 'un', etiketler: ['X']);
      await durul();
      expect(etiketAdlari(await bul(s1, g)), etiketAdlari(await bul(s1, h)));
      await s2.listeler.etiketSil(
        (await s2.vt.select(s2.vt.etiketler).getSingle()).kimlik,
      );
      await durul();
      expect((await bul(s1, g)).etiketler, isEmpty);
    });
  });

  group('ortak alan okunamazken', () {
    test('taşınan işe öbür telefonun eklediği alt görev durur', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s2.altlar.ekle(g, 'light');
      await s2.ikisiniEsitle();
      await s1.listeler.ortakYap(ev);
      await s1.al();
      await s1.gonder();
      await durul();
      for (final t in hepsi) {
        expect(altAdlari(await bul(t, g)), ['light']);
      }
    });

    test('burada kapanan listeye öbür telefonun eklediği iş durur', () async {
      final ev = await liste(s1, 'Ev');
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniEsitle();
      await s1.listeler.ortakliktanCikar(ev);
      await ekle(s2, 'un', liste: ev);
      await s2.gonder();
      await s1.al();
      expect(await isler(s1), [('un', false, null)]);
      await durul();
      expect(await isler(s1), [('un', false, 'Ev')]);
    });

    test('taşınan iş kaybolmaz, okununca tek olur', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      final biten = await ekle(s1, 'eski', liste: ev);
      await s1.gorevler.tamamla(biten);
      await durul();
      await s2.gorevler.guncelle(g, not: 'iki tane');
      await s1.listeler.ortakYap(ev);
      await s1.ikisiniEsitle();

      await s2.al();
      await s2.gonder();
      await s2.al();
      expect(await isler(s2), [('eski', false, 'Ev'), ('süt', false, 'Ev')]);
      await durul();
      expect(await isler(s2), [('eski', false, 'Ev'), ('süt', true, 'Ev')]);
      expect((await bul(y1, g)).not, 'iki tane');
    });

    test('kişisel silme, iş ortağa ulaşmadan gitmez', () async {
      final ev = await liste(s1, 'Ev');
      final g = await ekle(s1, 'süt', liste: ev);
      await durul();
      await s1.listeler.ortakYap(ev);
      await s1.gonder();
      await s2.al();
      expect(await isler(s2), hasLength(1));
      final k = kimlikBaytlari(g);
      expect([
        for (final d in (await s1.baglanti.oku(
          (await s1.hesap()).alan,
          nesil: (await s1.hesap()).nesil,
          sonra: 0,
        )).degerler)
          if ('${d.kayit}' == '$k' && d.silindi) 1,
      ], isEmpty);
      await durul();
      expect(await isler(y1), hasLength(1));
    });

    test('kalıcı silinen iş, ortak okununca kalkar', () async {
      await ekle(s1, 'ortak', liste: await liste(s1, 'Ev', ortak: true));
      final g = await ekle(s1, 'süt');
      await durul();
      await s1.gorevler.sil(g);
      await s1.cop.bosalt([g]);
      await s1.ikisiniEsitle();
      await s2.al();
      expect(await isler(s2), hasLength(2));
      await s2.ikisiniEsitle();
      expect(await isler(s2), [('ortak', true, 'Ev')]);
      await durul();
    });
  });

  test('ortak alanın kopyası yenilenince her şey yeniden gider', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', liste: ev, etiketler: ['market']);
    await ekle(y1, 'un', liste: ev);
    await durul();
    final once = [for (final t in hepsi) await t.veri()];
    final nesil = sunucu.ortakAlan(ortakAlan).basaDon();
    for (final t in hepsi) {
      await t.birlestirici.bastan(Yer.ortak, nesil);
    }
    await durul();
    expect([for (final t in hepsi) await t.veri()], once);
    expect(etiketAdlari(await bul(s2, g)), ['market']);
  });
}
