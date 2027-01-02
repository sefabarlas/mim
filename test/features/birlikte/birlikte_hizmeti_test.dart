import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';

import '../../yardimci/hesap_telefonu.dart';
import '../../yardimci/sahte_hesap.dart';
import '../../yardimci/sahte_sunucu.dart';

const _internetYok = Ulasilamadi(internetYok: true);

void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;
  late Map<String, SahteDolap> drivelar;

  /// Sefa'nın iki telefonu ve Ayşe'ninki.
  late HesapTelefonu s1;
  late HesapTelefonu s2;
  late HesapTelefonu y;

  HesapTelefonu telefon(int tohum, String hesap) {
    final t = HesapTelefonu(
      sunucu,
      (h) => drivelar[h] ??= SahteDolap(),
      () => simdi,
      tohum: tohum,
    )..kimlik.googleHesabi = hesap;
    addTearDown(t.kapat);
    return t;
  }

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);

  Future<void> gir(HesapTelefonu t) async {
    var sonuc = await t.hesap.gir(Saglayici.google);
    if (sonuc is Birlesecek) sonuc = await t.hesap.birlestir();
    expect(sonuc, isA<Girdi>());
    await t.hesap.esitle();
    ilerle();
  }

  Future<void> esitle(List<HesapTelefonu> telefonlar) async {
    for (final t in telefonlar) {
      await t.hesap.esitle();
      ilerle();
    }
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    drivelar = {};
    s1 = telefon(1, 'sefa@ornek.test');
    s2 = telefon(2, 'sefa@ornek.test');
    y = telefon(3, 'ayse@ornek.test');
    for (final t in [s1, s2, y]) {
      await gir(t);
    }
  });

  Future<String> liste(
    HesapTelefonu t,
    String ad, [
    List<String>? isler,
  ]) async {
    final l = (await t.listeler.listeAc(ad, Renk.cam))!.kimlik;
    for (final ad in isler ?? const <String>[]) {
      await t.gorevler.ekle(Cozum(ad: ad, liste: l));
    }
    return l;
  }

  DavetBaglantisi oku(Uri b) =>
      DavetBaglantisi.oku(b, sunucu: HesapTelefonu.davetAdresi)!;

  /// s1 "Ev"i paylaşır, Ayşe katılır, s1 öğrenir.
  Future<String> birlikteOl() async {
    final ev = await liste(s1, 'Ev', ['süt']);
    final baglanti = await s1.birlikte.davetEt(ev, ad: 'Sefa');
    ilerle();
    await y.birlikte.katil(oku(baglanti), ad: 'Ayşe');
    ilerle();
    await esitle([s1, s2]);
    return ev;
  }

  /// Ortak hiçbir şey kalmadı; "süt" ve listesi kişisel duruyor.
  Future<void> kisiselKaldi(HesapTelefonu t) async {
    expect(await t.listeAdlari(), [('Ev', false)]);
    expect(await t.isler(), [('süt', false, 'Ev')]);
  }

  Matcher birlikte(String? ad, {required bool yeni}) => isA<Birlikte>()
      .having((b) => b.ad, 'ad', ad)
      .having((b) => b.yeni, 'yeni', yeni);
  Matcher davetEden({required bool mi}) =>
      isA<Birlikte>().having((b) => b.davetEden, 'davetEden', mi);
  Matcher yalniz([String? ayrilan]) =>
      isA<Yalniz>().having((b) => b.ayrilan, 'ayrilan', ayrilan);

  group('davet ve katılma', () {
    test(
      'iki kişide de haberi bir kez çıkar, telefonlar arasında kapanır',
      () async {
        expect(await s1.birlikteBilgisi(), yalniz());
        final ev = await liste(s1, 'Ev', ['süt']);
        await liste(s1, 'İş', ['rapor']);
        final baglanti = await s1.birlikte.davetEt(ev, ad: 'Sefa');
        expect(
          await s1.birlikteBilgisi(),
          isA<DavetBekliyor>()
              .having(
                (b) => b.bitis,
                'bitis',
                simdi.add(const Duration(days: 1)),
              )
              .having((b) => b.adim, 'adim', 'Sefa'),
        );
        await esitle([s2]);
        expect(await s2.birlikteBilgisi(), isA<DavetBekliyor>());
        expect(await s2.birlikte.yenidenGonder(), baglanti);

        final bakis = await y.birlikte.davetBak(oku(baglanti));
        expect(bakis, (ad: 'Sefa', liste: 'Ev', renk: 'cam', sayi: 1));
        expect(await y.isler(), isEmpty);
        await y.birlikte.katil(oku(baglanti), ad: 'Ayşe');
        expect(await y.isler(), [('süt', true, 'Ev')]);
        expect(await y.birlikteBilgisi(), birlikte('Sefa', yeni: true));

        await esitle([s1, s2]);
        for (final t in [s1, s2]) {
          expect(await t.birlikteBilgisi(), birlikte('Ayşe', yeni: true));
        }
        await s2.birlikte.haberiKapat();
        await esitle([s2, s1]);
        for (final t in [s1, s2]) {
          expect(await t.birlikteBilgisi(), birlikte('Ayşe', yeni: false));
          expect(await t.birlikteBilgisi(), davetEden(mi: true));
        }
        expect(await y.birlikteBilgisi(), davetEden(mi: false));
        await s1.birlikte.adDegistir('Sefacan');
        await esitle([s1, y, s2]);
        expect(await y.birlikteBilgisi(), birlikte('Sefacan', yeni: true));
        expect((await s2.birlikteBilgisi()).adim, 'Sefacan');
      },
    );

    test(
      'katılanın ilk değişikliği davet edene tek eşitlemede gelir',
      () async {
        final ev = await liste(s1, 'Ev', ['süt', 'kira']);
        final baglanti = await s1.birlikte.davetEt(ev, ad: 'Sefa');
        ilerle();
        await y.birlikte.katil(oku(baglanti), ad: 'Ayşe');
        // Katıldığını öğrenmeden önce ve öğrendikten sonra.
        for (final ad in ['süt', 'kira']) {
          final g = (await y.vt.select(y.vt.gorevler).get()).firstWhere(
            (g) => g.ad == ad,
          );
          await y.gorevler.tamamla(g.kimlik);
          await y.hesap.esitle();
          await s1.hesap.esitle();
          final k = await (s1.vt.select(
            s1.vt.gorevler,
          )..where((t) => t.kimlik.equals(g.kimlik))).getSingle();
          expect(k.tamamlanma, isNotNull, reason: ad);
        }
      },
    );

    test('gönderilemezse liste kişisel kalır', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      s1.internet(var_: false);
      await expectLater(
        s1.birlikte.davetEt(ev, ad: 'Sefa'),
        throwsA(
          isA<Ulasilamadi>().having((h) => h.internetYok, 'internetYok', true),
        ),
      );
      await kisiselKaldi(s1);
      expect(await s1.birlikteBilgisi(), yalniz());
      s1.internet(var_: true);
      await s1.hesap.esitle();
      expect(sunucu.ortakAlanlar, isEmpty);
    });

    test('yanıt kaybolursa yineleyince ikinci alan açılmaz', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      await s1.hesap.esitle();
      s1.baglantilar.last.kaybolacakYanit = 1;
      await expectLater(
        s1.birlikte.davetEt(ev, ad: 'Sefa'),
        throwsA(isA<Ulasilamadi>()),
      );
      expect(sunucu.ortakAlanlar, hasLength(1));
      await kisiselKaldi(s1);
      expect(await s1.birlikteBilgisi(), yalniz());
      final b = await s1.birlikte.davetEt(ev, ad: 'Sefa');
      expect(sunucu.ortakAlanlar, hasLength(1));
      await y.birlikte.katil(oku(b), ad: 'Ayşe');
      expect(await y.isler(), [('süt', true, 'Ev')]);
    });

    test('yarım kalan açmanın alanı eşitlenince silinir', () async {
      final ev = await liste(s1, 'Ev');
      await s1.hesap.esitle();
      s1.baglantilar.last.kaybolacakYanit = 1;
      await expectLater(
        s1.birlikte.davetEt(ev, ad: 'Sefa'),
        throwsA(isA<Ulasilamadi>()),
      );
      s1.yenidenAc();
      await s1.hesap.esitle();
      expect(sunucu.ortakAlanlar, isEmpty);
      // Artığı olan kişi öbür telefonundan da davet edebilir.
      s1.baglantilar.last.kaybolacakYanit = 1;
      await expectLater(
        s1.birlikte.davetEt(ev, ad: 'Sefa'),
        throwsA(isA<Ulasilamadi>()),
      );
      await esitle([s2]);
      await s2.birlikte.davetEt(
        (await s2.listeler.listeler().first).single.liste.kimlik,
        ad: 'Sefa',
      );
      await esitle([s1, s2, s1]);
      for (final t in [s1, s2]) {
        expect(await t.birlikteBilgisi(), isA<DavetBekliyor>());
        expect(await t.listeAdlari(), [('Ev', true)]);
      }
    });

    test('katılırken Mim kapanırsa açılınca tamamlanır', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      final b = await s1.birlikte.davetEt(ev, ad: 'Sefa');
      y.baglantilar.last.kaybolacakYanit = 1;
      await expectLater(
        y.birlikte.katil(oku(b), ad: 'Ayşe'),
        throwsA(isA<Ulasilamadi>()),
      );
      expect(await y.birlikteBilgisi(), yalniz());
      y.yenidenAc();
      await y.hesap.esitle();
      expect(await y.isler(), [('süt', true, 'Ev')]);
      await esitle([s1]);
      expect(await s1.birlikteBilgisi(), birlikte('Ayşe', yeni: true));
    });

    group('yanıtı kaybolan katılma', () {
      late DavetBaglantisi b;
      setUp(() async {
        final ev = await liste(s1, 'Ev', ['süt']);
        b = oku(await s1.birlikte.davetEt(ev, ad: 'Sefa'));
        y.baglantilar.last.kaybolacakYanit = 1;
        await expectLater(
          y.birlikte.katil(b, ad: 'Ayşe'),
          throwsA(isA<Ulasilamadi>()),
        );
      });

      test('yeniden Katıl denince olmuş sayılır', () async {
        await y.birlikte.katil(b, ad: 'Ayşe');
        expect(await y.isler(), [('süt', true, 'Ev')]);
      });

      test('arada eşitleme tamamladıysa da olmuş sayılır', () async {
        await esitle([y]);
        await y.birlikte.katil(b, ad: 'Ayşe');
        expect(await y.isler(), [('süt', true, 'Ev')]);
      });

      test('vazgeçilirse çıkılır, arkadan katılınmaz', () async {
        y.internet(var_: false);
        await y.birlikte.katilmaktanVazgec();
        y.internet(var_: true);
        await esitle([y, y, s1]);
        expect(await y.isler(), isEmpty);
        expect(await y.birlikteBilgisi(), yalniz());
        expect(sunucu.ortakAlanlar, isEmpty);
        await kisiselKaldi(s1);
      });
    });

    test('ulaşmamış katılmadan vazgeçince davet durur', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      final b = oku(await s1.birlikte.davetEt(ev, ad: 'Sefa'));
      // Önizleme gelir, katılma isteği gidemez.
      y.baglantilar.last.kalanIstek = 2;
      await expectLater(
        y.birlikte.katil(b, ad: 'Ayşe'),
        throwsA(isA<Ulasilamadi>()),
      );
      y.baglantilar.last.kalanIstek = null;
      await y.birlikte.katilmaktanVazgec();
      await esitle([y, s1]);
      expect(await y.birlikteBilgisi(), yalniz());
      expect(await s1.birlikteBilgisi(), isA<DavetBekliyor>());
      await y.birlikte.katil(b, ad: 'Ayşe');
      expect(await y.isler(), [('süt', true, 'Ev')]);
      // Katılmış olan vazgeçemez; o bırakır.
      await y.birlikte.katilmaktanVazgec();
      await esitle([y, s1]);
      expect(await s1.birlikteBilgisi(), isA<Birlikte>());
    });

    test('yarım katılmanın daveti artık geçmiyorsa iz kalmaz', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      final b = await s1.birlikte.davetEt(ev, ad: 'Sefa');
      final sayi = y.baglantilar.last.istekler.length;
      // Önizleme gelir, katılma isteği gidemez.
      y.baglantilar.last.alanHatasi = null;
      y.baglantilar.last.kalanIstek = 2;
      await expectLater(
        y.birlikte.katil(oku(b), ad: 'Ayşe'),
        throwsA(isA<Ulasilamadi>()),
      );
      expect(y.baglantilar.last.istekler.length, greaterThan(sayi));
      expect(
        (await y.vt.select(y.vt.ortakliklar).getSingle()).davet,
        isNotNull,
      );
      y.baglantilar.last.kalanIstek = null;
      await s1.birlikte.davetIptal();
      await y.hesap.esitle();
      final o = await y.vt.select(y.vt.ortakliklar).getSingle();
      expect(
        (o.durum, o.davet, o.davetGizlisi, o.anahtar, o.alan),
        (null, null, null, null, null),
      );
      expect(await y.birlikteBilgisi(), yalniz());
      await kisiselKaldi(s1);
    });

    test('geçmeyen, kendi ve ikinci davet', () async {
      final ev = await liste(s1, 'Ev');
      final b = oku(await s1.birlikte.davetEt(ev, ad: 'Sefa'));
      for (final t in [s1, s2]) {
        await expectLater(t.birlikte.davetBak(b), throwsA(isA<KendiDavetin>()));
      }
      final baska = telefon(4, 'can@ornek.test');
      await gir(baska);
      final c = await liste(baska, 'Can');
      final cb = oku(await baska.birlikte.davetEt(c, ad: 'Can'));
      await expectLater(
        s1.birlikte.katil(cb, ad: 'Sefa'),
        throwsA(isA<ZatenBirlikte>()),
      );
      expect(await s1.birlikteBilgisi(), isA<DavetBekliyor>());

      ilerle(const Duration(days: 2));
      await expectLater(y.birlikte.davetBak(b), throwsA(isA<DavetYok>()));
      await expectLater(
        y.birlikte.katil(b, ad: 'Ayşe'),
        throwsA(isA<DavetYok>()),
      );
      expect(await y.birlikteBilgisi(), yalniz());
      await esitle([s2]);
      final yeni = oku((await s2.birlikte.davetiYenile())!);
      await y.birlikte.katil(yeni, ad: 'Ayşe');
      expect(await y.listeAdlari(), [('Ev', true)]);
    });

    test('iptal edilince liste kişisele döner, haber çıkmaz', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      await s1.birlikte.davetEt(ev, ad: 'Sefa');
      await esitle([s2]);
      expect(await s2.birlikte.davetIptal(), isTrue);
      expect(sunucu.ortakAlanlar, isEmpty);
      await esitle([s1, s2]);
      for (final t in [s1, s2]) {
        await kisiselKaldi(t);
        expect(await t.birlikteBilgisi(), yalniz());
        expect((await t.birlikteBilgisi()).adim, 'Sefa');
      }
    });

    test('iptal sırasında biri katıldıysa hiçbir şey silinmez', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      final b = await s1.birlikte.davetEt(ev, ad: 'Sefa');
      await y.birlikte.katil(oku(b), ad: 'Ayşe');
      expect(await s1.birlikte.davetIptal(), isFalse);
      expect(await s1.birlikteBilgisi(), birlikte('Ayşe', yeni: true));
      expect(await s1.isler(), [('süt', true, 'Ev')]);
      // Yenilerken de öyle.
      expect(await s1.birlikte.davetiYenile(), isNull);
    });
  });

  group('ortak listeler', () {
    test('artık alan silinirken biri katıldıysa dokunulmaz', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      final b = oku(await s1.birlikte.davetEt(ev, ad: 'Sefa'));
      final yol = await liste(s2, 'Yol');
      // s2 eşitlendikten sonra, kişinin alanlarını sorarken Ayşe katılır.
      await s2.hesap.esitle();
      await s2.vt.delete(s2.vt.ortakliklar).go();
      await s2.vt.delete(s2.vt.ortaklikKayitlari).go();
      s2.baglantilar.last.benden = () async {
        s2.baglantilar.last.benden = null;
        await y.birlikte.katil(b, ad: 'Ayşe');
      };
      await expectLater(
        s2.birlikte.davetEt(yol, ad: 'Sefa'),
        throwsA(isA<ZatenBirlikte>()),
      );
      expect(sunucu.ortakAlanlar, hasLength(1));
      await esitle([y]);
      expect(await y.isler(), [('süt', true, 'Ev')]);
    });

    test('ikinci liste paylaşılır, kişisel olan karşıya geçmez', () async {
      await birlikteOl();
      final yol = await liste(s2, 'Yol', ['bilet']);
      await liste(s2, 'Özel', ['gizli']);
      await s2.birlikte.paylas(yol);
      await esitle([s2, y, s1]);
      expect(await y.isler(), [('bilet', true, 'Yol'), ('süt', true, 'Ev')]);
      expect(await s1.listeAdlari(), contains(('Yol', true)));
    });

    test('ortaklık yokken paylaşılmaz', () async {
      final ev = await liste(s1, 'Ev', ['süt']);
      await expectLater(s1.birlikte.paylas(ev), throwsA(isA<Yok>()));
      await kisiselKaldi(s1);
    });

    test('çıkarmadan önce karşıdakinin eklediği alınır', () async {
      final ev = await birlikteOl();
      await y.gorevler.ekle(Cozum(ad: 'un', liste: ev));
      await y.hesap.esitle();
      await s1.birlikte.ortakliktanCikar(ev);
      await esitle([s1, y, s2, s1]);
      for (final t in [s1, s2, y]) {
        expect(await t.isler(), [('süt', false, 'Ev'), ('un', false, 'Ev')]);
        expect(await t.birlikteBilgisi(), isA<Birlikte>());
      }
    });

    test(
      'katıldığı bilinmeden internetsiz çıkarılan liste karşıda kalır',
      () async {
        final ev = await liste(s1, 'Ev', ['süt']);
        final b = await s1.birlikte.davetEt(ev, ad: 'Sefa');
        await y.birlikte.katil(oku(b), ad: 'Ayşe');
        await y.hesap.esitle();
        s1.internet(var_: false);
        await s1.birlikte.listeSil(ev);
        s1.internet(var_: true);
        await esitle([s1, y, s1]);
        for (final t in [s1, y]) {
          expect(await t.isler(), [('süt', false, null)]);
        }
      },
    );
  });

  group('bırakma', () {
    test(
      'haberi yalnız karşıda çıkar, bir telefonda kapanınca biter',
      () async {
        await birlikteOl();
        await s1.birlikte.haberiKapat();
        await y.birlikte.birak();
        expect(sunucu.ortakAlanlar, isEmpty);
        await kisiselKaldi(y);
        expect(await y.birlikteBilgisi(), yalniz());
        await esitle([s1, s2]);
        for (final t in [s1, s2]) {
          await kisiselKaldi(t);
          expect(await t.birlikteBilgisi(), yalniz('Ayşe'));
        }
        await s1.birlikte.haberiKapat();
        expect(await s1.birlikteBilgisi(), yalniz());
        await esitle([s1, s2]);
        expect(await s2.birlikteBilgisi(), yalniz());
      },
    );

    test('bırakanın öbür telefonunda haber çıkmaz', () async {
      await birlikteOl();
      await s1.birlikte.birak();
      await esitle([s2, y, s2]);
      await kisiselKaldi(s2);
      expect(await s2.birlikteBilgisi(), yalniz());
      expect(await y.birlikteBilgisi(), yalniz('Sefa'));
      // Yeniden davet eden eskisini görmez.
      final b = await y.birlikte.davetEt(
        (await y.listeler.listeler().first).single.liste.kimlik,
        ad: 'Ayşe',
      );
      expect(await y.birlikteBilgisi(), isA<DavetBekliyor>());
      await s2.birlikte.katil(oku(b), ad: 'Sefa');
      await esitle([s1]);
      for (final t in [s1, s2]) {
        expect(await t.birlikteBilgisi(), birlikte('Ayşe', yeni: true));
        expect(await t.listeAdlari(), [('Ev', false), ('Ev', true)]);
      }
    });

    test('internetsiz bırakılmaz', () async {
      await birlikteOl();
      s1.internet(var_: false);
      await expectLater(s1.birlikte.birak(), throwsA(isA<Ulasilamadi>()));
      s1.internet(var_: true);
      await esitle([s1, y]);
      expect(await s1.birlikteBilgisi(), isA<Birlikte>());
      expect(sunucu.ortakAlanlar, hasLength(1));
    });

    for (final hata in const [AlanDolu(), CokBuyuk(), GecersizIstek()]) {
      test('ortak alana yazılamasa da bırakılır: $hata', () async {
        final ev = await birlikteOl();
        final ortak = sunucu.ortakAlanlar.single;
        await s1.gorevler.ekle(Cozum(ad: 'un', liste: ev));
        s1.baglantilar.last.alanHatasi = (ne, alan) =>
            ne == 'yaz' && alan == ortak ? hata : null;
        await s1.birlikte.birak();
        expect(sunucu.ortakAlanlar, isEmpty);
        expect(await s1.birlikteBilgisi(), yalniz());
        expect(await s1.isler(), [('süt', false, 'Ev'), ('un', false, 'Ev')]);
        await esitle([y]);
        await kisiselKaldi(y);
      });
    }

    test('karar gidemeden koparsa vazgeçilir', () async {
      await birlikteOl();
      await s1.hesap.esitle();
      s1.baglantilar.last.yazmaHatasi = _internetYok;
      await expectLater(s1.birlikte.birak(), throwsA(isA<Ulasilamadi>()));
      s1.baglantilar.last.yazmaHatasi = null;
      await esitle([s1, s2, y]);
      expect(await s2.birlikteBilgisi(), isA<Birlikte>());
      expect(sunucu.ortakAlanlar, hasLength(1));
    });

    test('yarıda kalanı kişinin öbür telefonu sürdürür', () async {
      await birlikteOl();
      await s1.hesap.esitle();
      s1.baglantilar.last.alanHatasi = (ne, _) =>
          ne == 'alanSil' ? _internetYok : null;
      await expectLater(s1.birlikte.birak(), throwsA(isA<Ulasilamadi>()));
      expect(sunucu.ortakAlanlar, hasLength(1));
      await esitle([s2]);
      expect(sunucu.ortakAlanlar, isEmpty);
      s1.baglantilar.last.alanHatasi = null;
      await esitle([s1, y]);
      for (final t in [s1, s2]) {
        await kisiselKaldi(t);
        expect(await t.birlikteBilgisi(), yalniz());
      }
      expect(await y.birlikteBilgisi(), yalniz('Sefa'));
    });
  });

  group('hesap', () {
    test('çıkıp aynı hesaba girince ortaklık sürer', () async {
      final ev = await birlikteOl();
      await s1.hesap.cik(sil: false);
      expect(await s1.birlikteBilgisi(), yalniz());
      expect(await s1.listeAdlari(), [('Ev', true)]);
      await s1.gorevler.ekle(Cozum(ad: 'un', liste: ev));
      await y.gorevler.ekle(Cozum(ad: 'tuz', liste: ev));
      await esitle([y]);
      await gir(s1);
      await esitle([y, s1]);
      expect(await s1.birlikteBilgisi(), isA<Birlikte>());
      final hepsi = [
        ('süt', true, 'Ev'),
        ('tuz', true, 'Ev'),
        ('un', true, 'Ev'),
      ];
      expect(await s1.isler(), hepsi);
      expect(await y.isler(), hepsi);
    });

    test('o arada biten ortaklık girince kişisele döner', () async {
      await birlikteOl();
      await s1.hesap.cik(sil: false);
      await y.birlikte.birak();
      await gir(s1);
      await kisiselKaldi(s1);
      expect(await s1.birlikteBilgisi(), yalniz('Ayşe'));
    });

    test('silip yeniden giren telefona ortaklık geri gelir', () async {
      await birlikteOl();
      await s1.hesap.cik(sil: true);
      expect(await s1.isler(), isEmpty);
      expect(await s1.vt.select(s1.vt.ortakliklar).get(), isEmpty);
      expect(await s1.vt.select(s1.vt.ortaklikKayitlari).get(), isEmpty);
      await gir(s1);
      expect(await s1.isler(), [('süt', true, 'Ev')]);
      expect(await s1.birlikteBilgisi(), isA<Birlikte>());
    });

    test('karşıdaki bırakmışken çıkıp silmek listeyi götürmez', () async {
      await s2.hesap.cik(sil: false);
      await birlikteOl();
      await y.birlikte.birak();
      await s1.hesap.cik(sil: true);
      await gir(s1);
      await kisiselKaldi(s1);
    });

    test('ortak alan sorulamazken çıkıp silmek önce uyarır', () async {
      await birlikteOl();
      await y.birlikte.birak();
      s1.internet(var_: false);
      late int bekleyen;
      await expectLater(
        s1.hesap.cik(sil: true),
        throwsA(
          isA<GonderilmemisVar>().having(
            (h) => bekleyen = h.bekleyen,
            'bekleyen',
            greaterThan(0),
          ),
        ),
      );
      expect(await s1.listeAdlari(), [('Ev', true)]);
      // Bilerek silen silebilir.
      await s1.hesap.cik(sil: true, bekleyen: bekleyen);
      expect(await s1.isler(), isEmpty);
    });

    test('başka hesaba girince ortak işler kişisel olur', () async {
      final ev = await birlikteOl();
      await s1.hesap.cik(sil: false);
      await s1.gorevler.ekle(Cozum(ad: 'un', liste: ev));
      s1.kimlik.googleHesabi = 'baska@ornek.test';
      await gir(s1);
      expect(await s1.isler(), [('süt', false, 'Ev'), ('un', false, 'Ev')]);
      expect(await s1.birlikteBilgisi(), yalniz());
      await esitle([s2, y]);
      expect(await y.isler(), [('süt', true, 'Ev')]);
      expect(await s2.birlikteBilgisi(), isA<Birlikte>());
    });

    test('hesap silinince iki kişide de listeler kalır', () async {
      await birlikteOl();
      await s1.hesap.hesapSil();
      await kisiselKaldi(s1);
      expect(await s1.vt.select(s1.vt.ortakliklar).get(), isEmpty);
      await esitle([y]);
      await kisiselKaldi(y);
      expect(await y.birlikteBilgisi(), yalniz('Sefa'));
    });

    test('yeni anahtara geçince ortak anahtar yeniden sarılır', () async {
      await birlikteOl();
      drivelar['sefa@ornek.test']!.dosyalar.clear();
      await s1.hesap.sifirla();
      await esitle([s1, s2, s1]);
      for (final t in [s1, s2]) {
        expect(await t.birlikteBilgisi(), isA<Birlikte>());
        expect(await t.isler(), [('süt', true, 'Ev')]);
      }
      // Yeni giren telefon da açar.
      final s3 = telefon(5, 'sefa@ornek.test');
      await gir(s3);
      expect(await s3.isler(), [('süt', true, 'Ev')]);
    });

    test('ortak anahtarı bilen telefon yoksa açılamaz, bırakılır', () async {
      await birlikteOl();
      final anahtarsiz = drivelar['sefa@ornek.test']!..dosyalar.clear();
      final s3 = telefon(5, 'sefa@ornek.test');
      await s3.hesap.gir(Saglayici.google);
      await s3.hesap.sifirla();
      expect(anahtarsiz.dosyalar, hasLength(1));
      await s3.hesap.esitle();
      // Hesap sıfırlandı; ortaklığı yalnız sunucu biliyor.
      expect(await s3.birlikteBilgisi(), isA<Acilamiyor>());
      await s3.birlikte.birak();
      expect(sunucu.ortakAlanlar, isEmpty);
      expect(await s3.birlikteBilgisi(), yalniz());
      await esitle([y]);
      await kisiselKaldi(y);
    });
  });
}
