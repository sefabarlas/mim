import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/sahte_sunucu.dart';

void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;
  late DenemeTelefonu a;
  late DenemeTelefonu b;

  setUp(() async {
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    a = await DenemeTelefonu.gir(sunucu, () => simdi);
    b = await DenemeTelefonu.gir(sunucu, () => simdi, tohum: 2);
  });
  tearDown(() async {
    await a.kapat();
    await b.kapat();
  });

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);
  Future<String> ekle(DenemeTelefonu t, String ad) async =>
      (await t.gorevler.ekle(Cozum(ad: ad))).kimlik;
  Future<List<String>> adlar(DenemeTelefonu t) async =>
      [for (final g in await t.gorevler.hepsi().first) g.ad]..sort();
  Future<HesapDurumu?> durum(DenemeTelefonu t) async =>
      HesapDurumu.oku((await t.hesap()).durum);

  group('ilk gönderim', () {
    test(
      '1.000 iş, ortada kopunca yeniden açılan Mim kaldığı yerden sürer',
      () async {
        for (var i = 0; i < 1000; i++) {
          await ekle(a, 'iş $i');
        }
        var kac = 0;
        a.baglanti.yazarken = () async {
          if (++kac == 3) {
            a.baglanti.hata = const Ulasilamadi(internetYok: true);
          }
        };
        await a.esitleyici.esitle();
        expect(a.esitleyici.etkinlik.value, isA<Ulasamadi>());
        final kalan = await a.bekleyen();
        expect(kalan, inExclusiveRange(0, 1000));

        a.baglanti
          ..hata = null
          ..yazarken = null
          ..yazilanlar.clear();
        final yeni = a.yeniEsitleyici();
        await yeni.esitle();
        expect({
          for (final y in a.baglanti.yazilanlar)
            for (final d in y.degerler) '${d.kayit}',
        }, hasLength(kalan));
        expect(await a.bekleyen(), 0);
        await b.esitle();
        expect(await adlar(b), hasLength(1000));
        expect((await a.hesap()).sonEsitleme, isNotNull);
      },
    );

    test(
      'yanıtı kaybolan istek yinelenmez, ulaştığı okununca görülür',
      () async {
        await ekle(a, 'süt');
        a.baglanti.kaybolacakYanit = 1;
        await a.esitleyici.esitle();
        expect(a.esitleyici.etkinlik.value, isA<Ulasamadi>());
        final son = sunucu.hesaplar.single.alan.son;
        ilerle();
        await a.yeniEsitleyici().esitle();
        expect(a.baglanti.yazilanlar, hasLength(1));
        expect(sunucu.hesaplar.single.alan.son, son);
        expect(await a.bekleyen(), 0);
      },
    );
  });

  test('sürerken istenen eşitleme bitince bir kez daha çalışır', () async {
    await ekle(a, 'bir');
    Future<void>? ikinci;
    a.baglanti.yazarken = () async {
      a.baglanti.yazarken = null;
      await ekle(a, 'iki');
      ikinci = a.esitleyici.esitle();
      expect(a.esitleyici.esitle(), same(ikinci));
    };
    await a.esitleyici.esitle();
    await ikinci;
    await b.esitle();
    expect(await adlar(b), ['bir', 'iki']);
  });

  group('sunucunun yanıtı', () {
    late String ortak;
    setUp(() async {
      ortak = await ekle(a, 'ortak');
      for (final t in [a, b]) {
        await t.esitle();
      }
      ilerle();
    });

    Future<void> ikisiAyni(List<String> beklenen) async {
      for (final t in [a, b, a]) {
        await t.esitle();
      }
      expect(await adlar(a), beklenen);
      expect(await b.veri(), await a.veri());
      expect((await durum(a), await durum(b)), (null, null));
    }

    test('baştan: eksik kopyaya eldeki her şey yeniden gider', () async {
      final h = sunucu.hesaplar.single;
      await a.baglanti.sifirla(h.alan.id, nesil: h.nesil);
      await ekle(a, 'yeni');
      await b.gorevler.guncelle(ortak, not: 'b');
      await ikisiAyni(['ortak', 'yeni']);
      expect((await a.gorevler.gorev(ortak).first)!.not, 'b');
    });

    test('baştan, ama başka anahtarla: okumadan durur', () async {
      final h = sunucu.hesaplar.single;
      await a.baglanti.sifirla(h.alan.id, nesil: h.nesil);
      final c = await DenemeTelefonu.gir(
        sunucu,
        () => simdi,
        tohum: 3,
        anahtar: baskaAnahtar,
      );
      addTearDown(c.kapat);
      await ekle(c, 'c');
      await c.esitle();
      await b.esitleyici.esitle();
      expect(await durum(b), HesapDurumu.acilamadi);
      expect(await b.vt.select(b.vt.yabancilar).get(), isEmpty);
      expect(await adlar(b), ['ortak']);
      b.baglanti.istekler.clear();
      await b.esitleyici.esitle();
      expect(b.baglanti.istekler, isEmpty, reason: 'anahtar gelene kadar');
    });

    test('geride: uzun kapalı kalan telefon sıfırdan okur', () async {
      final silinen = await ekle(a, 'silinen');
      await ikisiAyni(['ortak', 'silinen']);
      await a.gorevler.sil(silinen);
      await a.cop.bosalt([silinen]);
      await a.esitle();
      ilerle(const Duration(days: 100));
      sunucu.bakim();
      await b.gorevler.guncelle(silinen, not: 'geç');
      await ekle(b, 'yeni');
      await ikisiAyni(['ortak', 'yeni']);
    });

    test('ileri saat: zaman düzelir, sonraki değişiklik ezilmez', () async {
      a.saatFarki = const Duration(hours: 5);
      await a.gorevler.guncelle(ortak, ad: 'ileri');
      await a.esitle();
      ilerle();
      await b.esitle();
      await b.gorevler.guncelle(ortak, ad: 'son');
      await ikisiAyni(['son']);
    });

    test('başka anahtar: yazılmaz, anahtar aranmak üzere durur', () async {
      final c = await DenemeTelefonu.gir(
        sunucu,
        () => simdi,
        tohum: 3,
        anahtar: baskaAnahtar,
      );
      addTearDown(c.kapat);
      await ekle(c, 'c');
      await c.esitleyici.esitle();
      expect(await durum(c), HesapDurumu.acilamadi);
      expect(await adlar(c), ['c']);
      await ikisiAyni(['ortak']);
    });

    test('çok büyük: istek küçülür', () async {
      for (var i = 0; i < 20; i++) {
        await ekle(a, 'iş $i');
      }
      a.baglanti.enCokDeger = 7;
      await a.esitle();
      expect(await a.bekleyen(), 0);
      await b.esitle();
      expect(await adlar(b), hasLength(21));
    });

    test('dolu: silmeler tek başına gider, yer açılınca kalanı da', () async {
      final eski = await ekle(a, 'eski');
      await a.gorevler.guncelle(eski, not: 'x' * 20000);
      await ikisiAyni(['eski', 'ortak']);
      sunucu.enCokBayt = sunucu.hesaplar.single.bayt + 100;
      final yeni = await ekle(a, 'yeni');
      await a.gorevler.guncelle(yeni, not: 'y' * 15000);
      await a.esitleyici.esitle();
      expect(await durum(a), HesapDurumu.dolu);
      expect(await adlar(a), ['eski', 'ortak', 'yeni']);

      await a.gorevler.sil(eski);
      await a.cop.bosalt([eski]);
      await ikisiAyni(['ortak', 'yeni']);
    });

    test('giriş gerekli: durur, görevler kalır', () async {
      await ekle(a, 'yeni');
      await b.baglanti.cihazSil((await a.hesap()).cihaz);
      await a.esitleyici.esitle();
      expect(await durum(a), HesapDurumu.cikarildi);
      expect(await adlar(a), ['ortak', 'yeni']);
      a.baglanti.istekler.clear();
      await a.esitleyici.esitle();
      expect(a.baglanti.istekler, isEmpty);
    });

    test('güncelle: her seferinde yeniden dener', () async {
      await ekle(a, 'yeni');
      a.baglanti.hata = const Guncelle();
      await a.esitleyici.esitle();
      expect(await durum(a), HesapDurumu.guncelle);
      a.baglanti.hata = null;
      await ikisiAyni(['ortak', 'yeni']);
    });

    test('yavaşla: süre dolmadan istek gitmez', () async {
      await ekle(a, 'yeni');
      a.baglanti.hata = const Yavasla(Duration(seconds: 90));
      await a.esitleyici.esitle();
      a.baglanti
        ..hata = null
        ..istekler.clear();
      ilerle();
      await a.esitleyici.esitle();
      expect(a.baglanti.istekler, isEmpty);
      expect(a.esitleyici.etkinlik.value, isA<Ulasamadi>());
      ilerle();
      await ikisiAyni(['ortak', 'yeni']);
    });

    test('bozuk istek sonsuza kadar yinelenmez', () async {
      await ekle(a, 'yeni');
      a.baglanti
        ..istekler.clear()
        ..hata = const GecersizIstek();
      await a.esitleyici.esitle();
      expect(a.baglanti.istekler, hasLength(1));
      expect(a.esitleyici.etkinlik.value, isA<Ulasamadi>());
    });
  });

  group('bekleme sınırı', () {
    test('saat geri alınınca eşitleme durmaz', () async {
      a.baglanti.hata = const Yavasla(Duration(seconds: 60));
      await a.esitleyici.esitle();
      a.baglanti.hata = null;
      ilerle(const Duration(days: -30));
      expect(await a.esitleyici.esitle(), isA<Bitti>());
    });

    test('sunucu ne derse desin on beş dakikayı geçmez', () async {
      a.baglanti.hata = const Yavasla(Duration(days: 30));
      final son = await a.esitleyici.esitle();
      expect((son as Olmadi).bekle, const Duration(minutes: 15));
      a.baglanti.hata = null;
      ilerle(const Duration(minutes: 15));
      expect(await a.esitleyici.esitle(), isA<Bitti>());
    });
  });

  test('geri çevrilen paket hemen yinelenmez, okuma sürer', () async {
    await ekle(a, 'yeni');
    a.baglanti.yazmaHatasi = const GecersizIstek();
    expect(await a.esitleyici.esitle(), isA<Olmadi>());
    ilerle();
    await ekle(b, 'öbür');
    await b.esitle();
    a.baglanti.istekler.clear();
    expect(await a.esitleyici.esitle(), isA<Olmadi>());
    expect(a.baglanti.istekler, ['oku', 'ben']);
    expect(await adlar(a), ['yeni', 'öbür']);
    a.baglanti.yazmaHatasi = null;
    ilerle(const Duration(minutes: 15));
    expect(await a.esitleyici.esitle(), isA<Bitti>());
    await b.esitle();
    expect(await adlar(b), ['yeni', 'öbür']);
  });

  test('dolu hesapta büyük bulunan silme paketi küçülür', () async {
    final isler = [for (var i = 0; i < 12; i++) await ekle(a, 'iş $i')];
    await a.esitle();
    sunucu.enCokBayt = 100;
    for (var i = 0; i < 3; i++) {
      await ekle(a, 'yeni $i ${'x' * 200}');
    }
    await a.esitleyici.esitle();
    expect(await durum(a), HesapDurumu.dolu);
    ilerle();
    for (final k in isler) {
      await a.gorevler.sil(k);
    }
    await a.cop.bosalt(isler);
    a.baglanti.enCokDeger = 8;
    expect(await a.esitleyici.esitle(), isA<Durdu>());
    expect(sunucu.hesaplar.single.silinenler, hasLength(12));
  });

  test('dolu hesaba her denemede bütün paket gitmez', () async {
    await a.esitle();
    for (var i = 0; i < 40; i++) {
      await ekle(a, 'iş $i');
    }
    sunucu.enCokBayt = sunucu.hesaplar.single.bayt;
    await a.esitleyici.esitle();
    expect(await durum(a), HesapDurumu.dolu);
    a.baglanti.yazilanlar.clear();
    ilerle();
    await a.esitleyici.esitle();
    expect(await durum(a), HesapDurumu.dolu);
    expect(a.baglanti.yazilanlar, hasLength(1));
    expect({
      for (final v in a.baglanti.yazilanlar.single.degerler) '${v.kayit}',
    }, hasLength(1));
    sunucu.enCokBayt = 1 << 30;
    ilerle();
    expect(await a.esitleyici.esitle(), isA<Bitti>());
    expect(await a.bekleyen(), 0);
  });

  test(
    'ilk okumanın ne kadarının geldiği görünür, sonrakilerin değil',
    () async {
      for (var i = 0; i < 5; i++) {
        await ekle(a, 'iş $i');
      }
      await a.esitle();
      final oranlar = <double>[];
      b.esitleyici.etkinlik.addListener(() {
        if (b.esitleyici.etkinlik.value case Aliyor(:final oran)) {
          oranlar.add(oran);
        }
      });
      sunucu.parca = 4;
      await b.esitle();
      expect(oranlar.length, greaterThan(2));
      expect(oranlar.first, 0);
      expect(oranlar, [...oranlar]..sort());
      expect(oranlar.last, inExclusiveRange(0.5, 1));

      oranlar.clear();
      for (var i = 0; i < 5; i++) {
        await ekle(a, 'yeni $i');
      }
      await a.esitle();
      await b.esitle();
      expect(oranlar, [0]);
    },
  );

  test('ilerlemeyen okuma sonsuza kadar sürmez', () async {
    await ekle(a, 'süt');
    await a.esitle();
    final son = sunucu.hesaplar.single.alan.son;
    a.baglanti.takilanOkuma = true;
    await a.vt.customStatement('UPDATE hesap SET sira = $son');
    a.baglanti.istekler.clear();
    await a.esitleyici.esitle();
    expect(a.baglanti.istekler, hasLength(1));
    expect(a.esitleyici.etkinlik.value, isA<Ulasamadi>());
  });

  test('okurken yazılan iş kaybolmaz', () async {
    final g = await ekle(a, 'süt');
    await a.esitle();
    await b.esitle();
    ilerle();
    await b.gorevler.guncelle(g, not: 'iki');
    await b.esitle();
    a.baglanti.okurken = () async {
      a.baglanti.okurken = null;
      await a.gorevler.guncelle(g, ad: 'yoğurt');
    };
    await a.esitleyici.esitle();
    await b.esitle();
    final son = (await b.gorevler.gorev(g).first)!;
    expect((son.ad, son.not), ('yoğurt', 'iki'));
  });

  test('eşitlerken bildirim düğmesi başka bağlantıdan yazar', () async {
    final klasor = Directory.systemTemp.createTempSync('mim_esitle');
    addTearDown(() => klasor.deleteSync(recursive: true));
    final dosya = File('${klasor.path}/mim.sqlite');
    final c = await DenemeTelefonu.gir(
      sunucu,
      () => simdi,
      tohum: 3,
      vt: dosyaVeritabani(dosya),
    );
    addTearDown(c.kapat);
    final dugmeninki = dosyaVeritabani(dosya);
    addTearDown(dugmeninki.close);
    final dugme = c.depo(dugmeninki);
    final isler = [for (var i = 0; i < 40; i++) await ekle(c, 'iş $i')];

    final bitirme = () async {
      for (final g in isler) {
        await dugme.tamamla(g);
      }
    }();
    await c.esitleyici.esitle();
    await bitirme;
    await c.esitle();
    await b.esitle();
    expect(await b.gorevler.tamamlananlar().first, hasLength(40));
  });

  test('çıkış yapılırsa süren eşitleme yazmaz', () async {
    await ekle(a, 'süt');
    await a.esitle();
    await ekle(b, 'b');
    b.baglanti.okurken = () async {
      b.baglanti.okurken = null;
      await b.vt.delete(b.vt.hesaplar).go();
    };
    await b.esitleyici.esitle();
    expect(await adlar(b), ['b']);
    expect(b.esitleyici.etkinlik.value, isA<Duruyor>());
    await b.esitleyici.esitle();
    expect(b.baglanti.istekler.where((i) => i == 'oku'), hasLength(1));
  });
}
