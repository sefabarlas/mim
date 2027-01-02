import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/data/telefon_esitleyici.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/hesap/data/haber_alici.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hizli_erisim/data/widget_yazici.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/hesap_telefonu.dart';
import '../../yardimci/sahte_hesap.dart';
import '../../yardimci/sahte_sunucu.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

const _internetYok = Ulasilamadi(internetYok: true);

/// Mim kapalıyken gelen bildirim: haber, iş ve hatırlatması;
/// `dilim-10-aldim.md`.
void main() {
  const gun = Gun(2026, 12, 28);
  late DateTime simdi;
  late SahteSunucu sunucu;
  late Map<String, SahteDolap> drivelar;
  late HesapTelefonu s;
  late HesapTelefonu y;
  late HesapTelefonu y2;
  late SahteTelefon ekran;
  late SahteTelefon ekran2;
  late String ev;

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

  Future<void> gir(HesapTelefonu t) async {
    var sonuc = await t.hesap.gir(Saglayici.google);
    if (sonuc is Birlesecek) sonuc = await t.hesap.birlestir();
    expect(sonuc, isA<Girdi>());
    await t.hesap.esitle();
    ilerle();
  }

  HaberAlici alici(HesapTelefonu t, SahteTelefon e) {
    final ayarlar = AyarDeposu(t.vt);
    return HaberAlici(
      t.hesap,
      t.gorevler,
      ayarlar,
      e,
      TelefonEsitleyici(
        HatirlatmaKurucu(t.vt, t.gorevler, e, simdi: () => simdi),
        WidgetYazici(t.gorevler, ayarlar, e.hizli, simdi: () => simdi),
      ),
      simdi: () => simdi,
    );
  }

  /// Sunucunun, [t]nin son gönderdiğinden çıkaracağı ileti.
  Future<Map<String, String>> ileti(HesapTelefonu t) async {
    final b = t.baglantilar.expand((b) => b.bildirimler).last;
    final o = await t.vt.select(t.vt.ortakliklar).getSingle();
    String b64(List<int> v) => base64Url.encode(v).replaceAll('=', '');
    return {
      'tur': b.tur.name,
      'alan': o.alan!,
      'nesil': o.nesil!,
      'kayit': b64(b.kayit),
      'sira': '${o.sira}',
      'veri': ?switch (b.veri) {
        final v? => b64(v),
        null => null,
      },
    };
  }

  List<(String, String?)> haberler(SahteTelefon e) => [
    for (final b in e.gosterilen.values) (b.baslik, b.govde),
  ];

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    drivelar = {};
    s = telefon(1, 'sefa@ornek.test');
    y = telefon(2, 'ayse@ornek.test');
    y2 = telefon(3, 'ayse@ornek.test');
    for (final t in [s, y, y2]) {
      await ritimKapat(t.vt);
      await gir(t);
    }
    ev = (await s.listeler.listeAc('Ev', Renk.cam))!.kimlik;
    final baglanti = await s.birlikte.davetEt(ev, ad: 'Sefa');
    ilerle();
    await y.birlikte.katil(
      DavetBaglantisi.oku(baglanti, sunucu: HesapTelefonu.davetAdresi)!,
      ad: 'Ayşe',
    );
    for (final t in [s, y, y2, s]) {
      ilerle();
      await t.hesap.esitle();
    }
    ekran = SahteTelefon();
    ekran2 = SahteTelefon();
  });

  group('iPhone eklentisine bırakılan', () {
    test('ortaklık varken bildirimi açmaya ve "ulaştı" demeye yeter', () async {
      final e = y.adres.eklenti.last!;
      final o = await y.vt.select(y.vt.ortakliklar).getSingle();
      final birlestirici = Birlestirici(
        y.vt,
        await Sifreleme.kur((await y.kasa.oku())!.anahtar!),
        cihaz: (await y.satir())!.cihaz,
        simdi: () => simdi,
      );
      expect(await birlestirici.ortagiAc(), isTrue);
      expect(e.anahtar, birlestirici.ortakSifreleme!.bildirimAnahtari);
      expect((e.alan, e.nesil), (o.alan, o.nesil));
      expect(e.jeton, (await y.kasa.oku())!.jeton);
      expect((e.karsiAd, e.gizli, e.odakta), ('Sefa', false, false));
    });

    test('değişmedikçe yeniden yazılmaz', () async {
      final once = y.adres.eklenti.length;
      await y.hesap.esitle();
      await y.hesap.eklentiyiYenile();
      expect(y.adres.eklenti, hasLength(once));
      await AyarDeposu(y.vt).yaz(Ayar.adiGizle, acik: true);
      await AyarDeposu(y.vt).yaz(Ayar.odaktaGoster, acik: true);
      await y.hesap.eklentiyiYenile();
      expect(y.adres.eklenti, hasLength(once + 1));
      final e = y.adres.eklenti.last!;
      expect((e.gizli, e.odakta), (true, true));
    });

    test('telefon hesaptan çıkarılınca yeniden yazılmaz', () async {
      y
        ..sunucuBozuk(const GirisGerekli())
        ..yenidenAc();
      await y.hesap.esitle();
      final once = y.adres.eklenti.length;
      await y.hesap.eklentiyiYenile();
      expect(y.adres.eklenti, hasLength(once));
    });

    test('birlikte kullanma bitince boşalır', () async {
      await y.birlikte.birak();
      await y.hesap.esitle();
      expect(y.adres.eklenti.last, isNull);
    });

    test('bırakılamazsa adres de söylenmez', () async {
      final t = telefon(9, 'yeni@ornek.test')..adres.bozuk = true;
      await gir(t);
      expect(t.istekler, isNot(contains('bildirimAdresi')));
    });
  });

  Future<String> ver({String ad = 'ilaç'}) async {
    final g = await s.gorevler.ekle(
      Cozum(
        ad: ad,
        tarih: gun,
        saat: const GunSaati(18, 0),
        liste: ev,
        kim: Kisi.karsi,
      ),
    );
    ilerle();
    await s.hesap.esitle();
    ilerle();
    return g.kimlik;
  }

  test('verilen iş kapalı telefonda görünür ve hatırlatması kurulur', () async {
    final k = await ver();
    expect(await alici(y, ekran).uyan(await ileti(s)), isTrue);
    expect(haberler(ekran), [('Sefa sana iş verdi', 'ilaç, bugün 18:00')]);
    expect(ekran.gosterilen.values.single.tur, BildirimTuru.verildi);
    expect(ekran.liste, ['ilaç 18:00', 'ilaç 18:10', 'ilaç 19:00']);
    await s.hesap.esitle();
    expect((await s.gorevler.gorev(k).first)!.kimde, Kimde.onda);
  });

  test('internet o an kesilse de haber görünür, iş sonra gelir', () async {
    await ver();
    final i = await ileti(s);
    y.sunucuBozuk(_internetYok);
    expect(await alici(y, ekran).uyan(i), isFalse);
    expect(haberler(ekran), hasLength(1));
    expect(ekran.kurulu, isEmpty);
    y.sunucuBozuk(null);
    ilerle(const Duration(minutes: 30));
    expect(await alici(y, ekran).uyan(null), isTrue);
    expect(haberler(ekran), hasLength(1));
    expect(ekran.kurulu, hasLength(3));
  });

  test('aynı bildirim iki kez gelince bir kez gösterilir', () async {
    await ver();
    final i = await ileti(s);
    await alici(y, ekran).uyan(i);
    await alici(y, ekran).uyan(i);
    expect(ekran.islemler.where((i) => i.startsWith('göster')), hasLength(1));
  });

  test('Aldım işten önce basılırsa iş gelince uygulanır', () async {
    final k = await ver();
    y.sunucuBozuk(_internetYok);
    await alici(y, ekran).uyan(await ileti(s));
    await eylemiUygula(y.gorevler, (
      tur: BildirimTuru.verildi,
      gorev: k,
      eylem: BildirimEylemi.aldim,
    ));
    expect(await gonderilecekVar(y.vt, y.gorevler), isTrue);
    y.sunucuBozuk(null);
    ilerle(const Duration(minutes: 30));
    expect(await alici(y, ekran).uyan(null), isTrue);
    expect(await gonderilecekVar(y.vt, y.gorevler), isFalse);
    expect(haberler(ekran), isEmpty);
    await alici(s, ekran2).uyan(await ileti(y));
    expect(haberler(ekran2), [('Ayşe aldı', 'ilaç')]);
    expect(ekran2.gosterilen.values.single.sessiz, isTrue);
    expect((await s.gorevler.gorev(k).first)!.kimde, Kimde.ondaAldi);
  });

  group('iPhone eklentisinin kurduğu hatırlatma', () {
    // Eklenti haberi açmış, üç hatırlatmayı kurmuş; Mim daha okumamıştır.
    void eklentiKurdu(String k, int sira, {int saat = 18}) {
      final an = DateTime(gun.yil, gun.ay, gun.gun, saat);
      for (final (i, aralik) in hatirlatmaAraliklari.indexed) {
        final b = Bildirim(
          no: hatirlatmaNo((kimlik: k, ad: 'ilaç', an: an), i),
          tur: BildirimTuru.gorev,
          baslik: 'ilaç',
          an: an.add(aralik),
          gorev: k,
          sira: sira,
        );
        ekran.kurulu[b.no] = b;
      }
    }

    Future<int> sira(HesapTelefonu t) async =>
        (await t.vt.select(t.vt.ortakliklar).getSingle()).sira;

    Future<void> bas(String k, BildirimEylemi e) =>
        eylemiUygula(y.gorevler, (tur: BildirimTuru.gorev, gorev: k, eylem: e));

    /// İş verilmiş, eklenti kurmuş, Mim'in interneti kesilmiştir.
    Future<String> verKur() async {
      final k = await ver();
      eklentiKurdu(k, await sira(s));
      y.sunucuBozuk(_internetYok);
      return k;
    }

    test('iş okunana kadar durur, okununca Mim’inki olur', () async {
      await verKur();
      final a = alici(y, ekran);
      expect(await a.uyan(null), isFalse);
      expect(ekran.liste, ['ilaç 18:00', 'ilaç 18:10', 'ilaç 19:00']);
      simdi = DateTime(2026, 12, 28, 18, 5);
      ekran.gelsin(simdi);
      expect(await a.uyan(null), isFalse);
      expect(ekran.ekranda, hasLength(1));
      expect(ekran.liste, ['ilaç 18:10', 'ilaç 19:00']);
      y.sunucuBozuk(null);
      ilerle();
      expect(await a.uyan(null), isTrue);
      expect(ekran.ekranda, hasLength(1));
      expect(ekran.liste, ['ilaç 18:10', 'ilaç 19:00']);
      expect(ekran.kurulu.values.map((b) => b.sira), [null, null]);
    });

    test('yeni saat okunmadan eski saate dönmez', () async {
      final k = await ver();
      final a = alici(y, ekran);
      await a.uyan(null);
      expect(ekran.liste.first, 'ilaç 18:00');
      await s.gorevler.guncelle(k, zaman: (gun, const GunSaati(20, 0)));
      ilerle();
      await s.hesap.esitle();
      ekran.kurulu.clear();
      eklentiKurdu(k, await sira(s), saat: 20);
      y.sunucuBozuk(_internetYok);
      await a.uyan(null);
      expect(ekran.liste, ['ilaç 20:00', 'ilaç 20:10', 'ilaç 21:00']);
      y.sunucuBozuk(null);
      ilerle();
      await a.uyan(null);
      expect(ekran.liste, ['ilaç 20:00', 'ilaç 20:10', 'ilaç 21:00']);
    });

    test('geri alınan işinki, okununca kalkar', () async {
      final k = await verKur();
      await s.gorevler.sil(k);
      ilerle();
      await s.hesap.esitle();
      y.sunucuBozuk(null);
      await alici(y, ekran).uyan(null);
      expect(ekran.kurulu, isEmpty);
    });

    test('birlikte kullanma bitince kalkar', () async {
      await verKur();
      y.sunucuBozuk(null);
      await s.birlikte.birak();
      ilerle();
      await alici(y, ekran).uyan(null);
      expect(ekran.kurulu, isEmpty);
    });

    test('Tamamla iş gelmeden basılırsa susar, iş gelince biter', () async {
      final k = await verKur();
      simdi = DateTime(2026, 12, 28, 18, 1);
      await bas(k, BildirimEylemi.tamamla);
      expect(await gonderilecekVar(y.vt, y.gorevler), isTrue);
      final a = alici(y, ekran);
      await a.uyan(null);
      expect(ekran.kurulu, isEmpty);
      y.sunucuBozuk(null);
      ilerle(const Duration(hours: 2));
      expect(await a.uyan(null), isTrue);
      expect(ekran.kurulu, isEmpty);
      expect(await gonderilecekVar(y.vt, y.gorevler), isFalse);
      await s.hesap.esitle();
      final g = (await s.gorevler.gorev(k).first)!;
      expect(g.tamamlanma?.toLocal(), DateTime(2026, 12, 28, 18, 1));
    });

    test('ertelemek basıldığı ana göredir; o zamana kadar susmaz', () async {
      for (final (e, beklenen) in [
        (BildirimEylemi.birSaat, (gun, const GunSaati(19, 1))),
        (BildirimEylemi.yarin, (gun.ekle(1), const GunSaati(18, 0))),
      ]) {
        simdi = DateTime(2026, 12, 28, 12);
        final k = await verKur();
        simdi = DateTime(2026, 12, 28, 18, 1);
        await bas(k, e);
        final a = alici(y, ekran);
        await a.uyan(null);
        expect(ekran.kurulu, isNotEmpty);
        y.sunucuBozuk(null);
        ilerle(const Duration(minutes: 30));
        await a.uyan(null);
        final g = (await y.gorevler.gorev(k).first)!;
        expect((g.tarih, g.saat), beklenen);
        ekran.kurulu.clear();
        await y.gorevler.tamamla(k);
        ilerle();
        await y.hesap.esitle();
        await s.hesap.esitle();
      }
    });

    test('bilinen iş bitirilince okunmamış hatırlatması da susar', () async {
      final k = await ver();
      await alici(y, ekran).uyan(null);
      eklentiKurdu(k, await sira(s) + 1);
      y.sunucuBozuk(_internetYok);
      await bas(k, BildirimEylemi.tamamla);
      await alici(y, ekran).uyan(null);
      expect(ekran.kurulu, isEmpty);
    });

    test('ortaklık yokken bilinmeyen işin düğmesi saklanmaz', () async {
      final t = telefon(9, 'yalniz@ornek.test');
      await eylemiUygula(t.gorevler, (
        tur: BildirimTuru.gorev,
        gorev: 'yok',
        eylem: BildirimEylemi.tamamla,
      ));
      expect(await t.gorevler.bekleyenDugmeVar(), isFalse);
    });
  });

  test('bir telefonda Aldım deyince öbüründeki bildirim kalkar', () async {
    final k = await ver();
    final i = await ileti(s);
    await alici(y, ekran).uyan(i);
    await alici(y2, ekran2).uyan(i);
    expect(haberler(ekran2), hasLength(1));
    await y.gorevler.aldim(k);
    ilerle();
    await y.hesap.esitle();
    ilerle();
    await alici(y2, ekran2).uyan(null);
    expect(haberler(ekran2), isEmpty);
    // Hatırlatması durur: iş hâlâ Ayşe'de.
    expect(ekran2.kurulu, hasLength(3));
  });

  test('iş alındıktan sonra gelen eski “sana iş verdi” gösterilmez', () async {
    final k = await ver();
    final i = await ileti(s);
    await y.hesap.esitle();
    await eylemiUygula(y.gorevler, (
      tur: BildirimTuru.verildi,
      gorev: k,
      eylem: BildirimEylemi.aldim,
    ));
    expect(await y.gorevler.bekleyenDugmeVar(), isFalse);
    await alici(y, ekran).uyan(i);
    // Bir an görünüp kalkmaz da: telefon hiç çalmaz.
    expect(ekran.islemler.where((i) => i.startsWith('göster')), isEmpty);
  });

  test('sessiz haberler Ayarlar’dan kapanır, sesliler gelir', () async {
    final k = await ver();
    await y.hesap.esitle();
    await y.gorevler.aldim(k);
    ilerle();
    await y.hesap.esitle();
    await AyarDeposu(s.vt).yaz(Ayar.haberler, acik: false);
    await alici(s, ekran).uyan(await ileti(y));
    expect(haberler(ekran), isEmpty);
    await s.gorevler.yarinaAl(k);
    ilerle();
    await s.hesap.esitle();
    await AyarDeposu(y.vt).yaz(Ayar.haberler, acik: false);
    await alici(y, ekran2).uyan(await ileti(s));
    expect(haberler(ekran2), [('Sefa saati değiştirdi', 'ilaç, yarın 18:00')]);
  });

  test('adı gizleyen telefonda işin adı yazmaz', () async {
    await AyarDeposu(y.vt).yaz(Ayar.adiGizle, acik: true);
    await ver();
    await alici(y, ekran).uyan(await ileti(s));
    expect(haberler(ekran), [('Sefa sana iş verdi', null)]);
  });

  test('izin yoksa gösterilmez ama iş yine gelir', () async {
    ekran.ayarlar[Izin.bildirim] = false;
    final k = await ver();
    expect(await alici(y, ekran).uyan(await ileti(s)), isTrue);
    expect(ekran.gosterilen, isEmpty);
    expect((await y.gorevler.gorev(k).first)!.ad, 'ilaç');
  });

  test('bozuk, yabancı veya boş ileti yalnız eşitletir', () async {
    final k = await ver();
    final i = await ileti(s);
    for (final bozuk in [
      {'tur': 'uyan', 'alan': i['alan']!},
      {...i, 'alan': '00000000-0000-4000-8000-000000000009'},
      {...i, 'veri': i['veri']!.replaceRange(20, 24, 'AAAA')},
      {...i, 'veri': '%%'},
      {...i, 'kayit': 'AAAA'},
      {...i, 'sira': 'x'},
      <String, String>{},
    ]) {
      expect(await alici(y, ekran).uyan(bozuk), isTrue);
      expect(haberler(ekran), isEmpty);
    }
    expect((await y.gorevler.gorev(k).first)!.ad, 'ilaç');
  });

  test('gösterilemeyen haber eşitlemeyi durdurmaz, adı sızdırmaz', () async {
    final hatalar = <String>[];
    final eski = FlutterError.onError;
    FlutterError.onError = (h) => hatalar.add('${h.exception}');
    addTearDown(() => FlutterError.onError = eski);
    ekran.haberBozuk = true;
    await ver(ad: 'gizli iş');
    expect(await alici(y, ekran).uyan(await ileti(s)), isTrue);
    FlutterError.onError = eski;
    expect(hatalar, ['TelefonHatasi(StateError, kodsuz)']);
    expect(ekran.kurulu, hasLength(3));
  });

  test('girilmemiş telefon hiçbir yere gitmez', () async {
    await ver();
    final bos = telefon(9, 'bos@ornek.test');
    expect(await alici(bos, ekran).uyan(await ileti(s)), isTrue);
    expect(haberler(ekran), isEmpty);
    expect(bos.istekler, isEmpty);
  });

  test('birlikte kullanma bitince haberler kalkar', () async {
    await ver();
    await alici(y, ekran).uyan(await ileti(s));
    expect(haberler(ekran), hasLength(1));
    await s.birlikte.birak();
    ilerle();
    await alici(y, ekran).uyan(null);
    expect(haberler(ekran), isEmpty);
  });

  test('çıkıp yeniden giren telefon, aldıklarını yeniden söyler', () async {
    await ver();
    await y.hesap.esitle();
    Future<int> ulastirilan() async =>
        (await y.vt.select(y.vt.ortakliklar).getSingle()).ulastirilan;
    expect(await ulastirilan(), isPositive);
    await y.hesap.cik(sil: false);
    ilerle();
    final sonuc = await y.hesap.gir(Saglayici.google);
    if (sonuc is Birlesecek) await y.hesap.birlestir();
    expect(await ulastirilan(), 0);
    await y.hesap.esitle();
    expect(await ulastirilan(), isPositive);
  });

  test('uyanan Mim, açık Mim’in yarıda kalan girişini silmez', () async {
    // Giriş sürerken kasa yazılmış, hesap satırı daha yazılmamıştır.
    final t = telefon(7, 'yeni@ornek.test');
    await gir(t);
    await t.vt.delete(t.vt.hesaplar).go();
    final kasada = await t.kasa.oku();
    await t.yenidenAc(arkada: true).esitle();
    expect(await t.kasa.oku(), kasada);
    await t.yenidenAc().esitle();
    expect(await t.kasa.oku(), isNull);
  });
}
