import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:uuid/uuid.dart';

import '../../yardimci/davet_denemesi.dart';
import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/sahte_sunucu.dart';

/// Ortak alanın anahtarı.
final Uint8List _ortakAnahtar = Uint8List.fromList(
  List.generate(32, (i) => 200 - i),
);

/// Eşitleyicinin iki alanı birlikte eşitlemesi; numaralar
/// `dilim-09b-ortak-liste.md`, "İki alanın kuralları".
void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;
  late DenemeTelefonu s1;
  late DenemeTelefonu s2;
  late DenemeTelefonu y;
  late String alan;
  late List<DenemeTelefonu> hepsi;

  setUp(() async {
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    Future<DenemeTelefonu> gir(String kisi, int tohum) => DenemeTelefonu.gir(
      sunucu,
      () => simdi,
      tohum: tohum,
      kisi: kisi,
      anahtar: kisi == 'sefa' ? denemeAnahtari : baskaAnahtar,
    );
    hepsi = [
      s1 = await gir('sefa', 1),
      s2 = await gir('sefa', 2),
      y = await gir('ayse', 3),
    ];
    final davet = await ornekDavet(_ortakAnahtar);
    alan = const Uuid().v4();
    final acilan = await s1.baglanti.alanAc(
      alan,
      iz: (await Sifreleme.kur(_ortakAnahtar, yer: Yer.ortak)).iz,
      davet: davet.istek,
    );
    await y.baglanti.davetKatil(davet.istek.no, kanit: davet.gizli.kanit);
    for (final t in hepsi) {
      await t.ortakOl(acilan, _ortakAnahtar);
    }
  });
  tearDown(() async {
    for (final t in hepsi) {
      await t.kapat();
    }
  });

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);

  /// Herkes eşitlenir; sonunda bir kişinin telefonları aynıdır.
  Future<void> durul() async {
    for (var i = 0; i < 3; i++) {
      for (final t in hepsi) {
        await t.esitle();
        ilerle();
      }
    }
    expect(await s2.veri(), await s1.veri());
    expect(await y.ortakVeri(), await s1.ortakVeri());
    for (final t in hepsi) {
      expect(await t.birlestirici.gonderilecekVar(), isFalse);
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

  Future<String> ekle(DenemeTelefonu t, String ad, [String? liste]) async =>
      (await t.gorevler.ekle(Cozum(ad: ad, liste: liste))).kimlik;

  /// Ad ve ortak mı.
  Future<List<(String, bool)>> isler(DenemeTelefonu t) async => [
    for (final s
        in await t.vt
            .customSelect('SELECT ad, ortak FROM gorev ORDER BY ad, ortak')
            .get())
      (s.read('ad'), s.read('ortak')),
  ];

  /// Ortak alana giden istekler [hata]yla döner.
  void ortakBozuk(DenemeTelefonu t, SunucuHatasi? hata, {String? ne}) =>
      t.baglanti.alanHatasi = hata == null
      ? null
      : (istek, a) => a == alan && (ne ?? istek) == istek ? hata : null;

  test('paylaşılan liste karşıya, onun değişikliği geri gider', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', ev);
    await ekle(s1, 'benim');
    await durul();
    expect(await isler(y), [('süt', true)]);
    await y.gorevler.guncelle(g, ad: 'yoğurt');
    await durul();
    expect(await isler(s1), [('benim', false), ('yoğurt', true)]);
    expect((await y.hesap()).sonEsitleme, isNotNull);
  });

  group('taşıma her istekte kopsa da iş eksilmez', () {
    for (final (ad, kaybolan) in [
      ('istek gitmeden', false),
      ('yanıt kaybolunca', true),
    ]) {
      for (final yon in ['ortağa', 'kişisele', 'liste çıkarken']) {
        test('$yon, $ad', () async {
          var bitti = false;
          for (var kopma = 1; !bitti; kopma++) {
            expect(kopma, lessThan(30));
            final ev = await liste(s1, 'Ev$kopma', ortak: yon != 'ortağa');
            final g = await ekle(s1, 'süt$kopma', ev);
            await s1.altlar.ekle(g, 'alt');
            await s1.gorevler.etiketle(g, ['market']);
            await durul();
            switch (yon) {
              case 'ortağa':
                await s1.listeler.ortakYap(ev);
              case 'kişisele':
                await s1.gorevler.listeyeTasi(g, null);
              case _:
                await s1.listeler.ortakliktanCikar(ev);
            }
            var yazma = 0;
            if (kaybolan) {
              s1.baglanti.yazarken = () async {
                if (++yazma == kopma) throw const Ulasilamadi();
              };
            } else {
              s1.baglanti.kalanIstek = kopma;
            }
            bitti = await s1.esitleyici.esitle() is Bitti;
            s1.baglanti
              ..yazarken = null
              ..kalanIstek = null;
            Future<void> tekMi(DenemeTelefonu t, {bool ara = false}) async {
              final ayni = [
                for (final (ad, _) in await isler(t))
                  if (ad == 'süt$kopma') ad,
              ];
              // Kişisele dönerken öbür telefon arada iki kopya görebilir.
              expect(
                ayni,
                hasLength(ara && yon != 'ortağa' ? inInclusiveRange(1, 2) : 1),
                reason: 'kopma $kopma',
              );
            }

            await tekMi(s1);
            await s2.esitle();
            await tekMi(s2, ara: true);
            await durul();
            await tekMi(s1);
            await tekMi(s2);
            expect(
              [for (final (ad, _) in await isler(y)) ad],
              yon == 'kişisele'
                  ? isNot(contains('süt$kopma'))
                  : contains('süt$kopma'),
            );
            final altlar = await s2.vt.select(s2.vt.altGorevler).get();
            expect(altlar, hasLength(kopma));
            final son = await s2.gorevler.gorev(g).first;
            expect(son!.etiketler.single.ad, 'market');
          }
        });
      }
    }
  });

  test('1. okunurken taşınan iş bir an bile kaybolmaz', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final g = await ekle(s1, 'süt', ev);
    await durul();
    for (final kacinci in [1, 2]) {
      await s1.gorevler.listeyeTasi(g, kacinci.isOdd ? null : ev);
      await ekle(y, 'yeni$kacinci', ev);
      await y.esitle();
      var okuma = 0;
      s2.baglanti.okurken = () async {
        if (++okuma == 1) await s1.esitle();
      };
      await s2.esitle();
      s2.baglanti.okurken = null;
      expect(await isler(s2), contains(('süt', kacinci.isEven)));
      await durul();
    }
  });

  test('ortak alan okunamazken kişiselde de görünen liste kaybolmaz', () async {
    final ev = await liste(s1, 'Ev');
    await ekle(s1, 'süt', ev);
    await durul();
    await s1.listeler.ortakYap(ev);
    await s1.esitle();
    sunucu.yedektenDon();
    await s2.esitle();
    ortakBozuk(s1, const Ulasilamadi());
    expect(await s1.esitleyici.esitle(), isA<Olmadi>());
    ortakBozuk(s1, null);
    await y.baglanti.alanSil(alan);
    for (final t in [s1, s2, s1, s2]) {
      await t.esitle();
      ilerle();
    }
    expect(await s1.veri(), await s2.veri());
    expect(await isler(s1), [('süt', false)]);
    expect(await s1.vt.select(s1.vt.listeler).get(), hasLength(1));
  });

  test(
    'ortak alan okunamazken yeniden açılan listenin sırası unutulmaz',
    () async {
      await liste(s1, 'İş');
      final ev = await liste(s1, 'Ev');
      await durul();
      await s2.listeler.ortakYap(ev);
      await s2.listeler.ortakListeSil(ev);
      await s2.esitle();
      ilerle();
      // s1 çıkarıldığını bilmeden paylaşır.
      await s1.listeler.ortakYap(ev);
      await s1.esitle();
      ilerle();
      Future<(bool, int)> sira(DenemeTelefonu t) async {
        final l = await (t.vt.select(
          t.vt.listeler,
        )..where((l) => l.kimlik.equals(ev))).getSingle();
        return (l.ortak, l.sira);
      }

      final once = await sira(s1);
      expect(once.$1, isTrue);
      ortakBozuk(s2, const Ulasilamadi());
      await s2.esitleyici.esitle();
      ortakBozuk(s2, null);
      await durul();
      for (final t in [s1, s2]) {
        expect(await sira(t), once);
      }
    },
  );

  group('12. ortaklık', () {
    setUp(() async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await ekle(s1, 'süt', ev);
      await durul();
      await ekle(s2, 'un', ev);
    });

    test('alan silinince biter, işler iki kişide de kalır', () async {
      await y.baglanti.alanSil(alan);
      for (var i = 0; i < 2; i++) {
        for (final t in [s2, s1, y]) {
          await t.esitle();
          ilerle();
        }
      }
      expect(await isler(s1), [('süt', false), ('un', false)]);
      expect(await s2.veri(), await s1.veri());
      expect(await isler(y), [('süt', false)]);
      for (final t in hepsi) {
        final o = await t.ortaklik();
        expect((o.alan, o.karsiUye, o.sira, o.biten), (null, null, 0, alan));
        expect(o.kisisel, (await t.hesap()).alan);
        expect(await t.birlestirici.gonderilecekVar(), isFalse);
      }
      // Yeni ortaklıkta eskisinden bir şey kalmaz.
      s1.baglanti.istekler.clear();
      await s1.esitle();
      expect(s1.baglanti.istekler, ['oku']);
    });

    for (final once in ['ekleyen', 'paylaşan']) {
      for (final ulasti in [true, false]) {
        test('biterken paylaşılan işe eklenen durur: önce $once, '
            'paylaşma ${ulasti ? 'ulaşmış' : 'ulaşmamış'}', () async {
          final l = await liste(s1, 'Pazar');
          final g = await ekle(s1, 'ekmek', l);
          await durul();
          await s2.gorevler.guncelle(g, not: 'iki tane');
          await s2.altlar.ekle(g, 'kepekli');
          await s1.listeler.ortakYap(l);
          if (ulasti) await s1.esitle();
          await y.baglanti.alanSil(alan);
          if (once == 'paylaşan') await s1.esitle();
          await s2.esitle();
          expect(await isler(s2), contains(('ekmek', false)));
          for (final t in [s1, s2, s1]) {
            await t.esitle();
          }
          expect(await s2.veri(), await s1.veri());
          final tek = (await s1.gorevler.hepsi().first).singleWhere(
            (g) => g.ad == 'ekmek',
          );
          expect([for (final a in tek.altGorevler) a.ad], ['kepekli']);
          expect(tek.not, 'iki tane');
        });
      }
    }

    test('ortak okunamazken bitirilen iş, alan bitince eksik gitmez', () async {
      final l = await liste(s1, 'Pazar');
      final g = await ekle(s1, 'ekmek', l);
      await durul();
      await s1.listeler.ortakYap(l);
      await s1.esitle();
      ortakBozuk(s2, const Ulasilamadi());
      await s2.esitleyici.esitle();
      ilerle();
      await s2.gorevler.tamamla(g);
      ortakBozuk(s2, null);
      await y.baglanti.alanSil(alan);
      for (final t in [s2, s1, s2, s1]) {
        await t.esitle();
      }
      expect(await s2.veri(), await s1.veri());
      expect(await isler(s1), contains(('ekmek', false)));
    });

    test('yalnız alan “yok” diyorsa bitmez', () async {
      ortakBozuk(s2, const Yok());
      expect(await s2.esitleyici.esitle(), isA<Olmadi>());
      expect(await isler(s2), [('süt', true), ('un', true)]);
      ortakBozuk(s2, null);
      await durul();
      expect((await s1.ortaklik()).biten, isNull);
      expect(await isler(y), hasLength(2));
    });

    test('hesaba sorulamıyorsa bitmez', () async {
      await y.baglanti.alanSil(alan);
      for (final hata in <SunucuHatasi>[
        const Ulasilamadi(),
        const Ulasilamadi(internetYok: true),
      ]) {
        s2.baglanti.benHatasi = hata;
        expect(await s2.esitleyici.esitle(), isA<Olmadi>());
      }
      expect(await isler(s2), [('süt', true), ('un', true)]);
      s2.baglanti.benHatasi = null;
      await s2.esitle();
      expect(await isler(s2), [('süt', false), ('un', false)]);
    });

    test('sunucu hata verirken veya internetsizken bitmez', () async {
      ortakBozuk(s2, const Ulasilamadi());
      expect(await s2.esitleyici.esitle(), isA<Olmadi>());
      ortakBozuk(s2, null);
      s2.baglanti.hata = const Ulasilamadi(internetYok: true);
      expect(await s2.esitleyici.esitle(), isA<Olmadi>());
      s2.baglanti.hata = null;
      expect((await s1.ortaklik()).biten, isNull);
      expect(await isler(s2), [('süt', true), ('un', true)]);
    });
  });

  group('14. ortak alan eşitlenemezken kişisel gider', () {
    late String ev;
    setUp(() async {
      ev = await liste(s1, 'Ev', ortak: true);
      await durul();
      await ekle(s1, 'ortak', ev);
      await ekle(s1, 'benim');
    });

    Future<void> dene(EsitlemeSonu Function() son) async {
      final biten = await s1.esitleyici.esitle();
      expect(biten.runtimeType, son().runtimeType);
      await s2.esitle();
      expect(await isler(s2), [('benim', false)]);
      expect(await isler(s1), [('benim', false), ('ortak', true)]);
      ortakBozuk(s1, null);
      await durul();
      expect(await isler(y), [('ortak', true)]);
      expect((await s1.hesap()).durum, isNull);
    }

    test('okunamıyorsa', () async {
      ortakBozuk(s1, const Ulasilamadi());
      await dene(() => const Olmadi());
    });

    test('yazılamıyorsa', () async {
      ortakBozuk(s1, const CokBuyuk(), ne: 'yaz');
      await dene(() => const Olmadi());
    });

    test('doluysa', () async {
      ortakBozuk(s1, const AlanDolu(), ne: 'yaz');
      await s1.esitleyici.esitle();
      expect((await s1.hesap()).durum, HesapDurumu.dolu.name);
      await dene(() => const Durdu());
    });

    test('anahtarı yoksa', () async {
      final anahtar = s1.ortakSifreleme;
      s1.ortakSifreleme = null;
      await s1.esitle();
      await s2.esitle();
      expect(await isler(s2), [('benim', false)]);
      s1.ortakSifreleme = anahtar;
      await durul();
      expect(await isler(y), [('ortak', true)]);
    });

    test('anahtarı tutmuyorsa hesap durmaz', () async {
      s1.ortakSifreleme = await Sifreleme.kur(baskaAnahtar, yer: Yer.ortak);
      await s1.esitle();
      expect((await s1.hesap()).durum, isNull);
      await s2.esitle();
      expect(await isler(s2), [('benim', false)]);
    });
  });

  test('dolu ortak alanda silmeler yer açar', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    final eski = await ekle(s1, 'eski', ev);
    await durul();
    await ekle(s1, 'yeni', ev);
    await s1.gorevler.sil(eski);
    await s1.cop.bosalt([eski]);
    sunucu.enCokBayt = sunucu.ortakAlan(alan).bayt;
    await s1.esitle();
    expect((await s1.hesap()).durum, isNull);
    expect(await s1.birlestirici.gonderilecekVar(), isFalse);
    await durul();
    expect(await isler(y), [('yeni', true)]);
  });

  test('işareti ortak okunamazken öğrenen telefonun işi kaybolmaz', () async {
    final ev = await liste(s1, 'Ev', ortak: true);
    await durul();
    // s1 listeyi, s2'nin o sırada eklediğini görmeden çıkarıyor ve kopuyor.
    await s1.listeler.ortakliktanCikar(ev);
    await ekle(s2, 'ekmek', ev);
    var ilk = true;
    s1.baglanti.yazarken = () async {
      if (ilk) {
        ilk = false;
        await s2.esitle();
      }
      if (s1.baglanti.yazilanAlanlar.last == alan) throw const Ulasilamadi();
    };
    expect(await s1.esitleyici.esitle(), isA<Olmadi>());
    s1.baglanti.yazarken = null;
    expect(await isler(s1), isEmpty);
    ortakBozuk(s2, const Ulasilamadi());
    await s2.esitleyici.esitle();
    ortakBozuk(s2, null);
    await y.esitle();
    await s2.esitle();
    await durul();
    expect(await isler(s1), [('ekmek', false)]);
    expect(await isler(s2), [('ekmek', false)]);
  });

  group('sunucu yedekten dönünce', () {
    test('iki alan da eksiksiz yeniden dolar', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await ekle(s1, 'süt', ev);
      await ekle(y, 'un');
      await ekle(s1, 'benim');
      await durul();
      final once = [for (final t in hepsi) await t.veri()];
      sunucu.yedektenDon();
      await ekle(s2, 'ekmek', ev);
      await durul();
      expect(await isler(y), [('ekmek', true), ('süt', true), ('un', false)]);
      await s1.gorevler.sil(
        (await s1.gorevler.hepsi().first)
            .singleWhere((g) => g.ad == 'ekmek')
            .kimlik,
      );
      await durul();
      expect((await s1.veri())['liste'], once.first['liste']);
      expect((await s1.ortaklik()).biten, isNull);
    });

    test('kapanmış listenin işini öbür telefon bırakmaz', () async {
      final ev = await liste(y, 'Ev', ortak: true);
      await ekle(y, 'süt', ev);
      await y.esitle();
      await s1.esitle();
      await y.listeler.ortakliktanCikar(ev);
      await y.esitle();
      // Yedekten sonra y listenin yalnız kapandığını bilir, işini göndermez.
      sunucu.yedektenDon();
      await y.esitle();
      await s2.esitle();
      await y.baglanti.alanSil(alan);
      for (final t in [s1, s2, s1]) {
        await t.esitle();
        expect(await isler(s1), [('süt', false)]);
      }
      expect(await s2.veri(), await s1.veri());
    });

    test('13. bitmiş ortak alan yeniden silinir', () async {
      final ev = await liste(s1, 'Ev', ortak: true);
      await ekle(s1, 'süt', ev);
      await durul();
      await s1.baglanti.alanSil(alan);
      for (final t in [s1, s2, y, s1]) {
        await t.esitle();
      }
      sunucu
        ..yedektenDon()
        ..ortakAlaniDirilt(alan);
      // Silinemezse sonra yeniden dener.
      s1.baglanti.benHatasi = const Ulasilamadi();
      expect(await s1.esitleyici.esitle(), isA<Olmadi>());
      expect(sunucu.ortakAlanlar, [alan]);
      s1.baglanti.benHatasi = null;
      await s1.esitle();
      expect(sunucu.ortakAlanlar, isEmpty);
      for (final t in [s2, y, s1]) {
        await t.esitle();
      }
      expect(await s2.veri(), await s1.veri());
      expect(await isler(s1), [('süt', false)]);
      expect(await isler(y), [('süt', false)]);
    });
  });
}
