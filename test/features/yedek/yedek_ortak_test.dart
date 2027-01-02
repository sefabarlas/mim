import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/hesap_telefonu.dart';
import '../../yardimci/sahte_hesap.dart';
import '../../yardimci/sahte_sunucu.dart';
import '../../yardimci/sahte_yedek.dart';

void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;
  late Map<String, SahteDolap> drivelar;

  /// Sefa'nın iki telefonu ve Ayşe'ninki.
  late HesapTelefonu s1;
  late HesapTelefonu s2;
  late HesapTelefonu y;

  /// Dosyalar telefonlar arasında taşınabilir.
  late SahteYedekKlasoru klasor;

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);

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

  Yedekci yedekci(HesapTelefonu t) => Yedekci(
    t.vt,
    klasor,
    simdi: () => simdi,
    surum: '0.10.0',
    // Girilmemişse beklenecek bir şey yoktur; uygulamada da öyledir.
    onceEsitle: () async =>
        await t.hesap.izle().first is! Girilmis ||
        await t.hesap.esitle() is Bitti,
    yuklendi: () async {},
  );

  /// Yedek alır; verdiği işlev onu istenen telefona yükler.
  Future<Future<void> Function(HesapTelefonu)> yedekAl(HesapTelefonu t) async {
    await yedekci(t).elleAl();
    final kimlik = (await yedekci(t).yedekler()).first.kimlik;
    ilerle();
    Future<void> yukle(HesapTelefonu hedef) async {
      final h = yedekci(hedef);
      await h.yukle(await h.ac(kimlik));
      ilerle();
    }

    return yukle;
  }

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

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    drivelar = {};
    klasor = SahteYedekKlasoru(secilir: false);
    s1 = telefon(1, 'sefa@ornek.test');
    s2 = telefon(2, 'sefa@ornek.test');
    y = telefon(3, 'ayse@ornek.test');
  });

  Future<String> liste(HesapTelefonu t, String ad) async =>
      (await t.listeler.listeAc(ad, Renk.cam))!.kimlik;

  Future<String> ekle(
    HesapTelefonu t,
    String ad, {
    String? liste,
    List<String> etiketler = const [],
    Tekrar? tekrar,
  }) async => (await t.gorevler.ekle(
    Cozum(
      ad: ad,
      liste: liste,
      etiketler: etiketler,
      tekrar: tekrar,
      tarih: tekrar == null ? null : const Gun(2026, 12, 28),
    ),
  )).kimlik;

  Future<void> altEkle(HesapTelefonu t, String gorev, String ad) => t.vt
      .into(t.vt.altGorevler)
      .insert(
        AltGorevlerCompanion.insert(
          kimlik: '0197a000-0000-7000-8000-000000000001',
          gorev: gorev,
          ad: ad,
          sira: 0,
        ),
      );

  Future<void> paylas(String l) async {
    final b = await s1.birlikte.davetEt(l, ad: 'Sefa');
    await y.birlikte.katil(
      DavetBaglantisi.oku(b, sunucu: HesapTelefonu.davetAdresi)!,
      ad: 'Ayşe',
    );
    ilerle();
    await esitle([s1, s2]);
  }

  Future<void> girsinler() async {
    for (final t in [s1, s2, y]) {
      await gir(t);
    }
  }

  /// Bütün telefonlar durulunca: kişinin iki telefonu aynı, veritabanı sağlam.
  Future<void> durulsun() async {
    await esitle([s1, s2, y, s1, s2, y]);
    expect(await s2.isler(), await s1.isler());
    expect(await s2.listeAdlari(), await s1.listeAdlari());
    for (final t in [s1, s2, y]) {
      expect(
        await t.vt.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    }
  }

  test(
    'ortak liste ve işler yüklemeden etkilenmez, kişiseller geri döner',
    () async {
      await girsinler();
      final ev = await liste(s1, 'Ev');
      final is_ = await liste(s1, 'İş');
      final sut = await ekle(s1, 'süt', liste: ev);
      final un = await ekle(s1, 'un', liste: ev);
      final rapor = await ekle(s1, 'rapor', liste: is_);
      await ekle(s1, 'silinecek', liste: is_);
      await paylas(ev);
      final yukle = await yedekAl(s1);

      // Yedekten sonra: ortakta biri değişti, biri silindi, biri eklendi.
      await y.gorevler.guncelle(sut, ad: 'iki süt', not: 'yarım yağlı');
      await y.kaliciSil(un);
      await ekle(y, 'tuz', liste: ev);
      await esitle([y, s1]);
      await s1.gorevler.etiketle(sut, ['market']);
      await s1.gorevler.guncelle(rapor, ad: 'başka rapor');
      await s1.kaliciSil(
        (await s1.gorevler.hepsi().first)
            .singleWhere((g) => g.ad == 'silinecek')
            .kimlik,
      );
      await ekle(s1, 'sonradan');
      await esitle([s1, s2, y]);

      await yukle(s1);
      await durulsun();
      expect(await s1.isler(), [
        ('iki süt', true, 'Ev'),
        ('rapor', false, 'İş'),
        ('silinecek', false, 'İş'),
        ('tuz', true, 'Ev'),
      ]);
      expect(await y.isler(), [('iki süt', true, 'Ev'), ('tuz', true, 'Ev')]);
      for (final t in [s1, s2]) {
        final g = (await t.gorevler.gorev(sut).first)!;
        expect([for (final e in g.etiketler) e.ad], ['market']);
        expect(g.not, 'yarım yağlı');
      }
      expect(await s1.birlikteBilgisi(), isA<Birlikte>());
    },
  );

  test(
    'aynı adla yeniden açılmış etiket ortak işte dosyadakine bağlanır',
    () async {
      await girsinler();
      final ev = await liste(s1, 'Ev');
      final sut = await ekle(s1, 'süt', liste: ev);
      await ekle(s1, 'rapor', etiketler: ['acil']);
      await paylas(ev);
      final yukle = await yedekAl(s1);
      final eski = (await s1.vt.select(s1.vt.etiketler).getSingle()).kimlik;
      await s1.listeler.etiketSil(eski);
      await s1.gorevler.etiketle(sut, ['Acil']);
      await esitle([s1, s2]);
      await yukle(s1);
      await durulsun();
      for (final t in [s1, s2]) {
        expect((await t.vt.select(t.vt.etiketler).getSingle()).kimlik, eski);
        expect(
          (await t.gorevler.gorev(sut).first)!.etiketler.single.kimlik,
          eski,
        );
      }
    },
  );

  test(
    'yedekteyken kişisel olan iş sonradan ortak olduysa iki kez gelmez',
    () async {
      await girsinler();
      final ev = await liste(s1, 'Ev');
      final is_ = await liste(s1, 'İş');
      await ekle(s1, 'süt', liste: ev);
      final tasinan = await ekle(s1, 'un', liste: is_);
      final silinen = await ekle(s1, 'tuz', liste: ev, etiketler: ['acil']);
      final biten = await ekle(s1, 'ekmek', liste: ev);
      await s1.gorevler.tamamla(biten);
      final yukle = await yedekAl(s1);
      await paylas(ev);
      await s1.gorevler.listeyeTasi(tasinan, ev);
      await s1.kaliciSil(silinen);
      await esitle([s1, s2, y]);

      await yukle(s1);
      await durulsun();
      // Silinen iş yedekteki gibi kişisel döner; ortak listeye konmaz.
      expect(await s1.isler(), [
        ('ekmek', false, 'Ev'),
        ('süt', true, 'Ev'),
        ('tuz', false, null),
        ('un', true, 'Ev'),
      ]);
      expect(await s1.listeAdlari(), [('Ev', true), ('İş', false)]);
      expect(await y.isler(), [('süt', true, 'Ev'), ('un', true, 'Ev')]);
      final tuz = (await s1.gorevler.hepsi().first).singleWhere(
        (g) => g.ad == 'tuz',
      );
      expect([for (final e in tuz.etiketler) e.ad], ['acil']);
    },
  );

  test('sonradan ortak olan serinin eski seferi açılmaz', () async {
    await girsinler();
    final ev = await liste(s1, 'Ev');
    final cop = await ekle(
      s1,
      'çöpü çıkar',
      liste: ev,
      tekrar: const GunlukTekrar(),
    );
    final yukle = await yedekAl(s1);
    await s1.gorevler.tamamla(cop);
    await paylas(ev);
    await yukle(s1);
    await durulsun();
    final seferler = await s1.vt.select(s1.vt.gorevler).get();
    expect(
      [
        for (final g in seferler)
          if (g.tamamlanma == null) g.ortak,
      ],
      [true],
    );
    expect(seferler, hasLength(2));
  });

  group('yedekteki ortak liste', () {
    late Future<void> Function(HesapTelefonu) yukle;
    late String ev;
    late String sut;

    Future<void> hazirla() async {
      await girsinler();
      ev = await liste(s1, 'Ev');
      sut = await ekle(
        s1,
        'süt',
        liste: ev,
        etiketler: ['market'],
        tekrar: const GunlukTekrar(),
      );
      await altEkle(s1, sut, 'yarım yağlı');
      await paylas(ev);
      yukle = await yedekAl(s1);
    }

    Future<void> kisisel(HesapTelefonu t) async {
      expect(await t.listeAdlari(), [('Ev', false)]);
      expect(await t.isler(), [('süt', false, 'Ev')]);
      final g = (await t.gorevler.hepsi().first).single;
      expect([for (final e in g.etiketler) e.ad], ['market']);
      expect(
        (await t.vt.select(t.vt.altGorevler).getSingle()).ad,
        'yarım yağlı',
      );
    }

    test('girilmemiş telefonda kişisel gelir', () async {
      await hazirla();
      final yeni = telefon(4, 'baska@ornek.test');
      await yukle(yeni);
      await kisisel(yeni);
      // Yeniden yüklemek çoğaltmaz; hesaba girince de durur.
      await yukle(yeni);
      await kisisel(yeni);
      await gir(yeni);
      await kisisel(yeni);
    });

    test('sonra aynı hesaba girilirse ortaktakiyle iki kez görünmez', () async {
      await hazirla();
      await y.gorevler.guncelle(sut, ad: 'iki süt');
      await y.hesap.esitle();
      ilerle();
      final yeni = telefon(4, 'sefa@ornek.test');
      await yukle(yeni);
      await gir(yeni);
      await esitle([yeni]);
      expect(await yeni.listeAdlari(), [('Ev', true)]);
      expect(await yeni.isler(), [('iki süt', true, 'Ev')]);
      await durulsun();
      expect(await s1.isler(), [('iki süt', true, 'Ev')]);
    });

    test('girmeden önce yapılan düzenleme ortaktakine eklenir', () async {
      await hazirla();
      await y.gorevler.guncelle(sut, ad: 'iki süt');
      await y.hesap.esitle();
      ilerle();
      final yeni = telefon(4, 'sefa@ornek.test');
      await yukle(yeni);
      await yeni.gorevler.guncelle(sut, not: 'soğuk');
      ilerle();
      await gir(yeni);
      await durulsun();
      for (final t in [yeni, s1, y]) {
        final g = (await t.gorevler.hepsi().first).single;
        expect((g.ad, g.not), ('iki süt', 'soğuk'));
      }
    });

    test('ortakta silinmişse girince de yedekten gelen durur', () async {
      await hazirla();
      await y.birlikte.listeSil(ev);
      await esitle([y, s1, s2]);
      // İşin yeni kimliği kişiseldedir; iki kişi de onu siler.
      for (final t in [s1, y]) {
        await t.hesap.esitle();
        final k = (await t.gorevler.hepsi().first).single.kimlik;
        await t.gorevler.sil(k);
        await t.cop.bosalt([k]);
        await t.hesap.esitle();
      }
      ilerle();
      final yeni = telefon(4, 'sefa@ornek.test');
      await yukle(yeni);
      await gir(yeni);
      await esitle([yeni]);
      await durulsun();
      await kisisel(yeni);
      await kisisel(s1);
      expect(await y.isler(), isEmpty);
    });

    test('ortaklık bittiyse kişisel kopyanın üstüne gelir', () async {
      await hazirla();
      await y.birlikte.birak();
      await esitle([s1, s2]);
      final kopya = (await s1.gorevler.hepsi().first).single;
      await s1.gorevler.guncelle(kopya.kimlik, ad: 'başka');
      await yukle(s1);
      await kisisel(s1);
      expect((await s1.gorevler.hepsi().first).single.kimlik, kopya.kimlik);
      await durulsun();
      await kisisel(s2);
    });

    test(
      'paylaşılmadan önceki yedek, çıkarılan listenin yerine gelir',
      () async {
        await girsinler();
        ev = await liste(s1, 'Ev');
        sut = await ekle(s1, 'süt', liste: ev);
        yukle = await yedekAl(s1);
        await paylas(ev);
        await s1.birlikte.ortakliktanCikar(ev);
        // Ayşe daha öğrenmedi; ortak alanda eskisi duruyor.
        await yukle(s1);
        await durulsun();
        for (final t in [s1, s2, y]) {
          expect(await t.listeAdlari(), [('Ev', false)]);
          expect(await t.isler(), [('süt', false, 'Ev')]);
        }
      },
    );

    test('artık ortak değilse, ortaklık sürse de kişisel gelir', () async {
      await hazirla();
      final baska = await liste(s1, 'Yol');
      await s1.birlikte.paylas(baska);
      await s1.birlikte.listeSil(ev);
      await esitle([y, s1, s2]);
      await yukle(s1);
      await durulsun();
      expect(await s1.listeAdlari(), [('Ev', false), ('Yol', true)]);
      expect(await s1.isler(), [('süt', false, 'Ev')]);
      expect(await y.listeAdlari(), [('Yol', true)]);
    });

    test(
      'ortaktan çıkarılmış iş, listesi hâlâ ortakken durduğu gibi kalır',
      () async {
        await hazirla();
        final is_ = await liste(s1, 'İş');
        await s1.gorevler.listeyeTasi(sut, is_);
        await esitle([s1, s2, y]);
        await yukle(s1);
        await durulsun();
        // "İş" yedekten sonra açıldığı için kalkar, iş durur.
        expect(await s1.listeAdlari(), [('Ev', true)]);
        expect(await s1.isler(), [('süt', false, null)]);
        expect(await y.isler(), isEmpty);
      },
    );

    test('aynı adlı kişisel liste varsa onunla birleşir', () async {
      await hazirla();
      await s1.vt
          .into(s1.vt.listeler)
          .insert(
            ListelerCompanion.insert(
              kimlik: '0197a000-0000-7000-8000-000000000002',
              ad: 'ev',
              sira: 5,
              ortak: const Value(false),
            ),
          );
      await ekle(s1, 'tuz', liste: '0197a000-0000-7000-8000-000000000002');
      final ikinci = await yedekAl(s1);
      final yeni = telefon(4, 'baska@ornek.test');
      await ikinci(yeni);
      expect(await yeni.listeAdlari(), [('ev', false)]);
      expect(await yeni.isler(), [('süt', false, 'ev'), ('tuz', false, 'ev')]);
    });
  });
}
