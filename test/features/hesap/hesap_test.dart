import 'dart:async';

import 'package:drift/drift.dart'
    show Table, TableInfo, TableUpdateQuery, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/kasa.dart';
import 'package:mim/features/hesap/data/kimlik.dart';

import '../../yardimci/hesap_telefonu.dart';
import '../../yardimci/sahte_hesap.dart';
import '../../yardimci/sahte_sunucu.dart';

void main() {
  late DateTime simdi;
  late SahteSunucu sunucu;
  late Map<String, SahteDolap> drivelar;
  late SahteDolap drive;
  late HesapTelefonu a;
  late HesapTelefonu b;

  HesapTelefonu telefon(int tohum, {SahteDolap? icloud, String? ad}) {
    final t = HesapTelefonu(
      sunucu,
      (h) => drivelar[h] ??= SahteDolap(),
      () => simdi,
      tohum: tohum,
      icloud: icloud,
      ad: ad ?? 'Redmi Note 15',
    );
    addTearDown(t.kapat);
    return t;
  }

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    drive = SahteDolap();
    drivelar = {'kisi@ornek.test': drive};
    a = telefon(1);
    b = telefon(2, ad: 'Pixel 7');
  });

  void ilerle() => simdi = simdi.add(const Duration(minutes: 1));

  /// Girer, sorulursa birleştirir ve eşitler.
  Future<void> gir(HesapTelefonu t, [Saglayici s = Saglayici.google]) async {
    var sonuc = await t.hesap.gir(s);
    if (sonuc is Birlesecek) sonuc = await t.hesap.birlestir();
    expect(sonuc, isA<Girdi>());
    await t.hesap.esitle();
    ilerle();
  }

  Future<void> ikisiAyni(List<String> adlar) async {
    for (final t in [a, b, a, b]) {
      await t.hesap.esitle();
      ilerle();
    }
    expect(await a.adlar(), adlar);
    expect(await b.adlar(), adlar);
  }

  Future<EsitlemeHali> hal(HesapTelefonu t) async =>
      ((await t.bilgi()) as Girilmis).hal;

  Future<void> girilmedi(HesapTelefonu t) async {
    expect(t.kasa.icerik, isNull);
    expect(await t.satir(), isNull);
    expect(await t.bilgi(), isA<Girilmemis>());
  }

  /// Silerek çıkmanın durduğu yer.
  Future<GonderilmemisVar> gonderilmemis(HesapTelefonu t) async {
    try {
      await t.hesap.cik(sil: true);
    } on GonderilmemisVar catch (h) {
      return h;
    }
    fail('Sormadan sildi');
  }

  int telefonKaydi() =>
      sunucu.hesaplar.fold(0, (t, h) => t + h.cihazlar.length);

  group('giriş', () {
    test('görevler gider, ikinci telefonda hepsi gelir', () async {
      await a.ekle('süt');
      expect(await a.bilgi(), isA<Girilmemis>());
      expect(a.istekler, isEmpty);
      expect(await a.hesap.gir(Saglayici.google), isA<Girdi>());
      await a.hesap.esitle();
      expect(await hal(a), isA<Esitlendi>());
      expect(drive.dosyalar, hasLength(1));

      expect(await b.hesap.gir(Saglayici.google), isA<Girdi>());
      await b.hesap.esitle();
      expect(await b.adlar(), ['süt']);
      expect(drive.dosyalar, hasLength(1));
      expect(b.kasa.icerik!.anahtar, a.kasa.icerik!.anahtar);

      // Mim kapanıp açılınca kaldığı yerden sürer.
      b.yenidenAc();
      await b.ekle('ekmek');
      await ikisiAyni(['ekmek', 'süt']);
    });

    test('girilmişken yeniden girilmez', () async {
      await gir(a);
      await expectLater(a.hesap.gir(Saglayici.google), throwsStateError);
      expect(telefonKaydi(), 1);
    });

    test('başlamazsa geriye hiçbir şey kalmaz', () async {
      await a.ekle('süt');
      Future<void> dene(void Function() boz, Object beklenen) async {
        a.kimlik
          ..googleHesabi = 'kisi@ornek.test'
          ..driveOnayi = true
          ..izinliler.clear()
          ..hata = null;
        a
          ..internet(var_: true)
          ..kasa.kapali = false;
        drive.hata = null;
        sunucu.kayitAcik = true;
        boz();
        expect(await a.hesap.gir(Saglayici.google), beklenen);
        a.kasa.kapali = false;
        await girilmedi(a);
        expect(telefonKaydi(), 0);
        expect(await a.adlar(), ['süt']);
      }

      Matcher neden(GirisSorunu n) =>
          isA<Girilemedi>().having((g) => g.neden, 'neden', n);

      await dene(() => a.kimlik.googleHesabi = null, isA<Vazgecildi>());
      await dene(() => a.kimlik.driveOnayi = false, neden(GirisSorunu.izinYok));
      await dene(
        () => a.kimlik.hata = const KimlikHatasi(),
        neden(GirisSorunu.saglayici),
      );
      await dene(() => a.internet(var_: false), neden(GirisSorunu.baglanamadi));
      await dene(
        () => a.sunucuBozuk(const Guncelle()),
        neden(GirisSorunu.guncelle),
      );
      await dene(
        () => drive.hata = const AnahtarYerineUlasilamadi(),
        neden(GirisSorunu.saglayici),
      );
      await dene(
        () => sunucu.kayitAcik = false,
        neden(GirisSorunu.kayitKapali),
      );
      // Buraya kadar sunucuda hesap da açılmadı.
      expect(sunucu.hesaplar, isEmpty);
      await dene(() => a.kasa.kapali = true, neden(GirisSorunu.telefon));
      await dene(
        () => drive.yazmadanOnce = () async => drive.hata = const YerDolu(),
        neden(GirisSorunu.yerDolu),
      );
      drive.hata = null;
      expect(drive.dosyalar, isEmpty);
    });

    test('iPhone: Apple ile girince anahtar iCloud’a konur', () async {
      final icloud = SahteDolap()..hata = const IcloudKapali();
      final i = telefon(3, icloud: icloud, ad: 'iPhone');
      final sonuc = await i.hesap.gir(Saglayici.apple);
      expect((sonuc as Girilemedi).neden, GirisSorunu.icloudKapali);
      await girilmedi(i);
      expect(sunucu.hesaplar, isEmpty);

      i.kimlik.appleOnayi = false;
      icloud.hata = null;
      expect(await i.hesap.gir(Saglayici.apple), isA<Vazgecildi>());
      i.kimlik.appleOnayi = true;
      await gir(i, Saglayici.apple);
      expect(icloud.dosyalar, hasLength(1));
      expect(drive.dosyalar, isEmpty);
      expect(((await i.bilgi()) as Girilmis).girisler, {Saglayici.apple});
    });

    test(
      'ilk kez aynı anda giren iki telefon aynı anahtarda buluşur',
      () async {
        await a.ekle('a');
        await b.ekle('b');
        await a.hesap.gir(Saglayici.google);
        // b bakarken a'nınki daha görünmüyordu.
        final (dosya, icerik) = drive.dosyalar.removeLast();
        await b.hesap.gir(Saglayici.google);
        drive.ekle(dosya.ad, icerik, olusma: DateTime.utc(2026));
        expect(b.kasa.icerik!.anahtar, isNot(a.kasa.icerik!.anahtar));
        await ikisiAyni(['a', 'b']);
        expect(b.kasa.icerik!.anahtar, a.kasa.icerik!.anahtar);
        // Kendiliğinden aranırken pencere açılmaz.
        expect(b.kimlik.sorulanlar.last, isFalse);
      },
    );
  });

  group('birleşme sorusu', () {
    test('sayı açık görevlerindir; vazgeçince telefon hesaba girmez', () async {
      await a.ekle('a');
      await gir(a);
      await b.ekle('b1');
      await b.ekle('b2');
      await b.gorevler.tamamla(await b.ekle('biten'));
      await b.gorevler.sil(await b.ekle('çöpte'));

      final soru = await b.hesap.gir(Saglayici.google);
      expect((soru as Birlesecek).gorev, 2);
      expect(await b.bilgi(), isA<Girilmemis>());
      await b.hesap.esitle();
      expect(b.istekler, isNot(contains('oku')));
      await b.hesap.vazgec();
      await girilmedi(b);
      expect(telefonKaydi(), 1);
      expect(await b.adlar(), ['b1', 'b2', 'biten']);

      await b.hesap.gir(Saglayici.google);
      expect(await b.hesap.birlestir(), isA<Girdi>());
      await ikisiAyni(['a', 'b1', 'b2', 'biten']);
    });

    test('hesap veya telefon boşsa sorulmaz', () async {
      await a.ekle('a');
      expect(await a.hesap.gir(Saglayici.google), isA<Girdi>());
      await a.hesap.esitle();
      await b.gorevler.tamamla(await b.ekle('biten'));
      expect(await b.hesap.gir(Saglayici.google), isA<Girdi>());
    });

    test('soru yanıtsız kalıp yeniden girilirse eski kayıt kalmaz', () async {
      await a.ekle('a');
      await gir(a);
      await b.ekle('b');
      await b.hesap.gir(Saglayici.google);
      expect(await b.hesap.gir(Saglayici.google), isA<Birlesecek>());
      expect(telefonKaydi(), 2);
      await b.hesap.birlestir();
      await ikisiAyni(['a', 'b']);
    });

    test('soru açıkken Mim kapanırsa girilmemiş sayılır', () async {
      await a.ekle('a');
      await gir(a);
      await b.ekle('b');
      expect(await b.hesap.gir(Saglayici.google), isA<Birlesecek>());
      b.yenidenAc();
      await b.hesap.esitle();
      await girilmedi(b);
      expect(await b.adlar(), ['b']);
    });
  });

  test('hesapta kalıcı silinmiş ama telefonda duran iş geri döner', () async {
    final is_ = await a.ekle('ortak');
    await gir(a);
    await gir(b);
    await b.hesap.cik(sil: false);
    ilerle();
    await a.kaliciSil(is_);
    await a.hesap.esitle();
    ilerle();
    expect(sunucu.hesaplar.single.silinenler, hasLength(1));
    await gir(b);
    await ikisiAyni(['ortak']);
  });

  group('anahtar bulunamıyor', () {
    test('beklenir; yeni anahtar üretilmez, hiçbir şey gitmez', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.ekle('b');
      await b.hesap.gir(Saglayici.google);
      expect(await b.hesap.birlestir(), isA<Girdi>());
      await b.hesap.esitle();
      expect(await hal(b), isA<Acilamadi>());
      expect(drive.dosyalar, isEmpty);
      expect(b.istekler, isNot(contains('yaz')));
      expect(b.istekler, isNot(contains('oku')));
      expect(await b.adlar(), ['b']);

      expect(await b.hesap.anahtariYenidenAra(), isFalse);
      b.yenidenAc();
      expect(await hal(b), isA<Acilamadi>());

      // Eski telefon anahtarı yerine koyar.
      await a.hesap.anahtariKoru();
      expect(drive.dosyalar, hasLength(1));
      expect(await b.hesap.anahtariYenidenAra(), isTrue);
      await ikisiAyni(['a', 'b']);
    });

    test('sıfırdan başla: anahtar dönmüşse hiçbir şey silinmez', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.ekle('b');
      await b.hesap.gir(Saglayici.google);
      await b.hesap.birlestir();
      final nesil = sunucu.hesaplar.single.nesil;
      // Başka bir hesabın eski anahtarı da orada durabilir.
      await AnahtarYeri(drive).koy(ornekAnahtar());
      await a.hesap.anahtariKoru();

      await b.hesap.sifirla();
      expect(sunucu.hesaplar.single.nesil, nesil);
      await b.hesap.esitle();
      expect(await b.adlar(), ['a', 'b']);
    });

    test('sıfırlananı önce eski telefon yazarsa da buluşurlar', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.ekle('b');
      await b.hesap.gir(Saglayici.google);
      await b.hesap.birlestir();
      await b.hesap.sifirla();
      await a.hesap.esitle();
      await ikisiAyni(['a', 'b']);
      expect(a.kasa.icerik!.anahtar, b.kasa.icerik!.anahtar);
    });

    test('Drive’a o an ulaşılamadıysa sonraki eşitlemede aranır', () async {
      await a.ekle('a');
      await b.ekle('b');
      await a.hesap.gir(Saglayici.google);
      final (dosya, icerik) = drive.dosyalar.removeLast();
      await b.hesap.gir(Saglayici.google);
      drive.ekle(dosya.ad, icerik, olusma: DateTime.utc(2026));
      await a.hesap.esitle();
      drive.hata = const AnahtarYerineUlasilamadi();
      await b.hesap.esitle();
      expect(await hal(b), isA<Acilamadi>());
      drive.hata = null;
      await b.hesap.esitle();
      expect(await b.adlar(), ['a', 'b']);
    });

    test('Mim açılınca bir kez aranır, sonra kişiyi bekler', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.hesap.gir(Saglayici.google);
      b.yenidenAc();
      await b.hesap.esitle();
      final istek = b.istekler.length;
      await b.hesap.esitle();
      expect(b.istekler, hasLength(istek));
      await a.hesap.anahtariKoru();
      b.yenidenAc();
      await b.hesap.esitle();
      expect(await b.adlar(), ['a']);
    });

    test('anahtar yokken her şey gönderilmemiş sayılır', () async {
      Future<int> bekleyen(HesapTelefonu t) async =>
          ((await t.bilgi()) as Girilmis).bekleyen;
      await a.ekle('a');
      await gir(a);
      await gir(b);
      expect(await bekleyen(a), 0);
      expect(await bekleyen(b), 0);
      // Girişte bulunamayan.
      await b.hesap.cik(sil: false);
      drive.dosyalar.clear();
      await b.hesap.gir(Saglayici.google);
      await b.hesap.birlestir();
      expect(await bekleyen(b), 1);
      // Girilmişken değişen.
      await b.hesap.sifirla();
      await b.hesap.esitle();
      drive.dosyalar.clear();
      await a.hesap.esitle();
      expect(await hal(a), isA<Acilamadi>());
      expect(await bekleyen(a), 1);
    });

    test('sıfırdan başla: görevler yeni anahtarla gider', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.ekle('b');
      await b.hesap.gir(Saglayici.google);
      await b.hesap.birlestir();
      final eski = a.kasa.icerik!.anahtar;

      // Anahtar konamıyorsa sunucudaki kopya da silinmez.
      drive.hata = const YerDolu();
      await expectLater(b.hesap.sifirla(), throwsA(isA<YerDolu>()));
      expect(sunucu.hesaplar.single.degerSayisi, isPositive);
      expect(await hal(b), isA<Acilamadi>());
      drive.hata = null;

      await b.hesap.sifirla();
      await b.hesap.esitle();
      expect(await hal(b), isA<Esitlendi>());
      expect(b.kasa.icerik!.anahtar, isNot(eski));
      ilerle();
      await ikisiAyni(['a', 'b']);
      expect(a.kasa.icerik!.anahtar, b.kasa.icerik!.anahtar);
    });
  });

  group('çıkış', () {
    test('telefondan silmek hesaptan silmez', () async {
      await a.ekle('süt');
      final biten = await a.ekle('ekmek');
      await a.gorevler.tamamla(biten);
      await gir(a);
      await gir(b);
      await b.gorevler.sil(await b.ekle('çöpte'));
      await b.hesap.esitle();
      final yazma = sunucu.hesaplar.single.alan.son;
      await b.gorevler.etiketle(biten, ['ev']);
      final vt = b.vt;
      await vt
          .into(vt.listeler)
          .insert(ListelerCompanion.insert(kimlik: 'l', ad: 'Ev', sira: 0));
      await vt
          .into(vt.altGorevler)
          .insert(
            AltGorevlerCompanion.insert(
              kimlik: 'x',
              gorev: biten,
              ad: 'alt',
              sira: 0,
            ),
          );
      await vt
          .into(vt.hatirlatmalar)
          .insert(
            HatirlatmalarCompanion.insert(
              gorev: biten,
              gorevAni: simdi,
              sira: 0,
            ),
          );
      await vt
          .into(vt.yabancilar)
          .insert(
            YabancilarCompanion.insert(
              kayit: ornekAnahtar(),
              etiket: ornekAnahtar(),
              zaman: 1,
              veri: ornekAnahtar(),
            ),
          );

      final Girilmis(:bekleyen) = (await b.bilgi()) as Girilmis;
      expect(bekleyen, greaterThan(0));
      await b.hesap.cik(sil: true, bekleyen: bekleyen);
      await pumpEventQueue();
      await girilmedi(b);
      expect(b.silindi, 1);
      for (final t in <TableInfo<Table, Object?>>[
        ...[b.vt.gorevler, b.vt.altGorevler, b.vt.gorevEtiketleri],
        ...[b.vt.listeler, b.vt.etiketler, b.vt.hatirlatmalar],
        ...[b.vt.degisiklikler, b.vt.esitlenenler, b.vt.yabancilar],
        b.vt.cihazlar,
      ]) {
        expect(await b.vt.select(t).get(), isEmpty, reason: t.actualTableName);
      }
      expect(sunucu.hesaplar.single.alan.son, yazma);
      expect(sunucu.hesaplar.single.silinenler, isEmpty);
      expect(telefonKaydi(), 1);
      expect(b.kimlik.cikislar, 1);
      await a.hesap.esitle();
      expect(await a.adlar(), ['ekmek', 'süt']);

      await gir(b);
      expect(await b.adlar(), ['ekmek', 'süt']);
    });

    test('hesap başka telefondan silindiyse son kopya silinmez', () async {
      await a.ekle('süt');
      await gir(a);
      await gir(b);
      await b.hesap.hesapSil();
      await expectLater(a.hesap.cik(sil: true), throwsA(isA<GirisGerekli>()));
      expect(await a.adlar(), ['süt']);
      expect(await hal(a), isA<Cikarildi>());
      // İnternet sonradan gitse de bilinen unutulmaz.
      a.internet(var_: false);
      await expectLater(a.hesap.cik(sil: true), throwsA(isA<GirisGerekli>()));
      expect(await a.adlar(), ['süt']);
      await a.hesap.cik(sil: false);
      expect(await a.adlar(), ['süt']);
    });

    test('hesaptaki kopya sıfırlandıysa sorulmadan silinmez', () async {
      await a.ekle('süt');
      await gir(a);
      await gir(b);
      drive.dosyalar.clear();
      await b.hesap.sifirla();
      // Öbür telefon daha göndermedi; buradaki tek kopya olabilir.
      final h = await gonderilmemis(a);
      expect(h.bekleyen, greaterThan(0));
      expect(await a.adlar(), ['süt']);
      expect(await a.bilgi(), isA<Girilmis>());
      await a.hesap.cik(sil: true, bekleyen: h.bekleyen);
      expect(await a.adlar(), isEmpty);
    });

    test('silinirken yazılan iş sorulmadan silinmez', () async {
      await a.ekle('süt');
      await gir(a);
      final baglanti = a.baglantilar.last;
      baglanti.benden = () async {
        baglanti.benden = null;
        await a.ekle('ekmek');
      };
      final h = await gonderilmemis(a);
      expect(h.bekleyen, 1);
      expect(await a.adlar(), ['ekmek', 'süt']);
      expect(await a.bilgi(), isA<Girilmis>());
      expect(a.silindi, 0);
      // Kabul edilen sayı geçilmedikçe silinir.
      await a.hesap.cik(sil: true, bekleyen: h.bekleyen);
      expect(await a.adlar(), isEmpty);
      await girilmedi(a);
    });

    test('internetsiz de silerek çıkılır', () async {
      await a.ekle('süt');
      await gir(a);
      a.internet(var_: false);
      await a.hesap.cik(sil: true);
      await girilmedi(a);
      expect(await a.adlar(), isEmpty);
    });

    test('kalınca arada yapılanlar yeniden girince gider', () async {
      final duzenlenen = await a.ekle('eski');
      final silinen = await a.ekle('silinecek');
      await a.ekle('duran');
      await gir(a);
      await gir(b);
      b.internet(var_: false);
      await b.hesap.cik(sil: false);
      await girilmedi(b);
      expect(b.silindi, 0);
      ilerle();
      await b.gorevler.guncelle(duzenlenen, ad: 'yeni');
      await b.kaliciSil(silinen);
      await b.ekle('çevrimdışı');
      b.baglantilar.clear();
      await b.hesap.esitle();
      expect(b.istekler, isEmpty);
      ilerle();
      await a.ekle('a');
      await a.hesap.esitle();

      b.internet(var_: true);
      await gir(b);
      await ikisiAyni(['a', 'duran', 'yeni', 'çevrimdışı']);
    });

    test('başka hesaba girince eskisinden iz kalmaz', () async {
      await a.ekle('süt');
      await gir(a);
      // Gönderilmiş ama yanıtı gelmemiş değerler eski anahtarla şifrelidir.
      await a.ekle('yarım');
      a.baglantilar.last.kaybolacakYanit = 1;
      await a.hesap.esitle();
      await a.hesap.cik(sil: false);
      for (final d in await a.vt.select(a.vt.degisiklikler).get()) {
        expect(d.hazir, isNull);
        expect(d.tur, isNot('cihaz'));
      }

      a.kimlik.googleHesabi = 'baska@ornek.test';
      await gir(a);
      expect(sunucu.hesaplar, hasLength(2));
      expect(await hal(a), isA<Esitlendi>());
      expect(await a.adlar(), ['süt', 'yarım']);
      b.kimlik.googleHesabi = 'baska@ornek.test';
      await gir(b);
      expect(await b.adlar(), ['süt', 'yarım']);
      expect(((await b.bilgi()) as Girilmis).telefonlar, hasLength(2));
    });
  });

  group('kasa ile hesap tutmuyor', () {
    test('telefon yedeğinden dönen Mim girilmemiş sayılır', () async {
      await a.ekle('süt');
      await gir(a);
      for (final kasa in [
        null,
        const KasaIcerigi(cihaz: 'baska', jeton: 'j'),
      ]) {
        await gir(b);
        b.kasa.icerik = kasa;
        b
          ..yenidenAc()
          ..baglantilar.clear();
        await b.hesap.esitle();
        await girilmedi(b);
        expect(b.istekler, isEmpty);
        expect(await b.adlar(), ['süt']);
      }
    });

    test('silinip yeniden kurulan iPhone’da kasa boşaltılır', () async {
      b.kasa.icerik = KasaIcerigi(
        cihaz: 'eski',
        jeton: 'j',
        anahtar: ornekAnahtar(),
      );
      expect(await b.bilgi(), isA<Girilmemis>());
      await girilmedi(b);
      expect(b.istekler, isEmpty);
      // Bildirim eklentisinin jetonu da silinen Mim'den kalmıştır.
      expect(b.adres.eklenti, [null]);
    });

    test('kasa o an açılamıyorsa hiçbir şey temizlenmez', () async {
      await a.ekle('süt');
      await gir(a);
      a
        ..yenidenAc()
        ..kasa.kapali = true;
      await a.hesap.esitle();
      expect(await a.bilgi(), isA<Girilmis>());
      expect(await a.satir(), isNotNull);
      a.kasa.kapali = false;
      expect(a.kasa.icerik, isNotNull);
      await a.ekle('ekmek');
      await a.hesap.esitle();
      await gir(b);
      expect(await b.adlar(), ['ekmek', 'süt']);
    });
  });

  test('hesap silme: önce sunucu, sonra anahtar ve telefon', () async {
    await a.ekle('süt');
    await gir(a);
    a.internet(var_: false);
    await expectLater(a.hesap.hesapSil(), throwsA(isA<Ulasilamadi>()));
    expect(a.kasa.icerik, isNotNull);
    expect(await a.satir(), isNotNull);
    expect(drive.dosyalar, hasLength(1));

    a.internet(var_: true);
    await gir(b);
    // Mim anahtarı silerken kapansa da telefon hesaptan çıkmıştır.
    var bakildi = false;
    drive.silmedenOnce = () async {
      await girilmedi(a);
      bakildi = true;
    };
    await a.hesap.hesapSil();
    expect(bakildi, isTrue);
    await girilmedi(a);
    expect(sunucu.hesaplar, isEmpty);
    expect(drive.dosyalar, isEmpty);
    expect(await a.adlar(), ['süt']);

    await b.hesap.esitle();
    expect(await hal(b), isA<Cikarildi>());
    expect(await b.adlar(), ['süt']);
    // Silinmiş hesabın anahtarı geri konmaz.
    await b.hesap.anahtariKoru();
    expect(drive.dosyalar, isEmpty);
  });

  group('Google’ı da ekle', () {
    late HesapTelefonu i;
    late SahteDolap icloud;

    setUp(() async {
      icloud = SahteDolap();
      i = telefon(3, icloud: icloud, ad: 'iPhone');
      await i.ekle('süt');
      await gir(i, Saglayici.apple);
    });

    test('önce bağlanır, sonra anahtar konur; Android’de açılır', () async {
      expect(await i.hesap.googleEkle(), isA<Girdi>());
      expect(((await i.bilgi()) as Girilmis).girisler, {...Saglayici.values});
      expect(drive.dosyalar, hasLength(1));
      await gir(a);
      expect(await a.adlar(), ['süt']);

      await i.hesap.hesapSil();
      expect(icloud.dosyalar, isEmpty);
      expect(drive.dosyalar, isEmpty);
    });

    test('hesaptan çıkarılmışsa ulaşılamadı denmez', () async {
      await sunucu.baglan(i.kasa.icerik!.jeton).cihazSil(i.kasa.icerik!.cihaz);
      await expectLater(i.hesap.googleEkle(), throwsA(isA<GirisGerekli>()));
      expect(await hal(i), isA<Cikarildi>());
    });

    test('bağlanamazsa Drive’a yazılmaz', () async {
      i.kimlik.googleHesabi = null;
      expect(await i.hesap.googleEkle(), isA<Vazgecildi>());
      i.kimlik
        ..googleHesabi = 'kisi@ornek.test'
        ..driveOnayi = false;
      final izin = await i.hesap.googleEkle();
      expect((izin as Girilemedi).neden, GirisSorunu.izinYok);
      i.kimlik.driveOnayi = true;
      i.internet(var_: false);
      final ag = await i.hesap.googleEkle();
      expect((ag as Girilemedi).neden, GirisSorunu.baglanamadi);
      i.internet(var_: true);
      expect(drive.dosyalar, isEmpty);

      await gir(a);
      final duran = [...drive.dosyalar];
      final baska = await i.hesap.googleEkle();
      expect((baska as Girilemedi).neden, GirisSorunu.kullaniliyor);
      expect(drive.dosyalar, duran);
      expect(((await i.bilgi()) as Girilmis).girisler, {Saglayici.apple});
      expect(i.kasa.icerik!.googleHesabi, isNull);
    });

    test('yanıt kaybolursa anahtar yine konur', () async {
      i.baglantilar.last.kaybolacakYanit = 1;
      final sonuc = await i.hesap.googleEkle();
      expect((sonuc as Girilemedi).neden, GirisSorunu.baglanamadi);
      await i.hesap.anahtariKoru();
      expect(drive.dosyalar, isEmpty);
      // Bağlandığı sonradan öğrenilir.
      i.yenidenAc();
      await i.hesap.tazele();
      await i.hesap.anahtariKoru();
      expect(drive.dosyalar, hasLength(1));
      await gir(a);
      expect(await a.adlar(), ['süt']);
    });

    test('başkasının iPhone’unda Google ile girince onun iCloud’u', () async {
      await i.hesap.googleEkle();
      final baskasi = SahteDolap();
      await AnahtarYeri(baskasi).koy(ornekAnahtar());
      final duran = [...baskasi.dosyalar];
      final j = telefon(4, icloud: baskasi, ad: 'iPhone');
      await gir(j);
      await j.hesap.tazele();
      await j.hesap.anahtariKoru();
      expect(baskasi.dosyalar, duran);
      await j.hesap.hesapSil();
      expect(baskasi.dosyalar, duran);
      expect(drive.dosyalar, isEmpty);
    });

    test('anahtar konamazsa sonra konur', () async {
      drive.yazmadanOnce = () async => drive.hata = const YerDolu();
      expect(await i.hesap.googleEkle(), isA<Girdi>());
      drive.hata = null;
      expect(drive.dosyalar, isEmpty);
      i.yenidenAc();
      await i.hesap.anahtariKoru();
      expect(drive.dosyalar, hasLength(1));
      expect(i.kimlik.sorulanlar.last, isFalse);
    });
  });

  group('telefonlar', () {
    Future<List<(String?, bool)>> telefonlar(HesapTelefonu t) async => [
      for (final c in ((await t.bilgi()) as Girilmis).telefonlar) (c.ad, c.bu),
    ];

    test('adları eşitlenir, bu telefon önce gelir', () async {
      await gir(a);
      await gir(b);
      await a.hesap.esitle();
      await a.hesap.tazele();
      await b.hesap.tazele();
      expect(await telefonlar(a), [
        ('Redmi Note 15', true),
        ('Pixel 7', false),
      ]);
      expect(await telefonlar(b), [
        ('Pixel 7', true),
        ('Redmi Note 15', false),
      ]);
      final obur = ((await a.bilgi()) as Girilmis).telefonlar.last;
      expect(obur.sonEsitleme, isNotNull);

      // Ad telefonda değişince öbüründe de değişir; internetsiz de görünür.
      b
        ..ad = 'Yeni ad'
        ..yenidenAc();
      await b.hesap.esitle();
      ilerle();
      await a.hesap.esitle();
      a
        ..yenidenAc()
        ..internet(var_: false);
      expect(await telefonlar(a), [
        ('Redmi Note 15', true),
        ('Yeni ad', false),
      ]);
    });

    test('çıkarılan telefonda eşitleme durur, görevler kalır', () async {
      await a.ekle('süt');
      await gir(a);
      await gir(b);
      await a.hesap.esitle();
      ilerle();
      await a.hesap.telefonCikar(b.kasa.icerik!.cihaz);
      expect(await telefonlar(a), [('Redmi Note 15', true)]);
      await a.hesap.esitle();
      await b.ekle('geç');
      await b.hesap.esitle();
      expect(await hal(b), isA<Cikarildi>());
      expect(await b.adlar(), ['geç', 'süt']);

      // Vazgeçen giriş "çıkarıldı" bilgisini silmez.
      expect(await b.hesap.gir(Saglayici.google), isA<Birlesecek>());
      await b.hesap.vazgec();
      expect(await hal(b), isA<Cikarildi>());
      b.yenidenAc();
      expect(await hal(b), isA<Cikarildi>());

      await gir(b);
      await ikisiAyni(['geç', 'süt']);
      await a.hesap.tazele();
      expect(await telefonlar(a), hasLength(2));
    });

    test('zaten çıkmış telefon da çıkarılır', () async {
      await gir(a);
      await gir(b);
      await a.hesap.esitle();
      final cihaz = b.kasa.icerik!.cihaz;
      await b.hesap.cik(sil: false);
      await pumpEventQueue();
      await a.hesap.telefonCikar(cihaz);
      expect(await telefonlar(a), [('Redmi Note 15', true)]);
    });

    test('çıkarıldığını yenilerken öğrenir', () async {
      await gir(a);
      await gir(b);
      await a.hesap.telefonCikar(b.kasa.icerik!.cihaz);
      await expectLater(b.hesap.tazele(), throwsA(isA<GirisGerekli>()));
      expect(await hal(b), isA<Cikarildi>());
    });

    test('çıkan telefonun adı öbüründen kalkar', () async {
      await gir(a);
      await gir(b);
      await a.hesap.esitle();
      await b.hesap.cik(sil: false);
      await pumpEventQueue();
      await a.hesap.tazele();
      expect(await telefonlar(a), [('Redmi Note 15', true)]);
      expect(await a.vt.select(a.vt.cihazlar).get(), hasLength(1));
    });
  });

  test('telefonlar yenilenirken çıkılırsa iz kalmaz', () async {
    await gir(a);
    await gir(b);
    await a.hesap.esitle();
    await b.hesap.cik(sil: false);
    await pumpEventQueue();
    final baglanti = a.baglantilar.last;
    // Çıkış da sorar; kanca bir kez çalışır.
    baglanti.benden = () {
      baglanti.benden = null;
      return a.hesap.cik(sil: true);
    };
    await a.hesap.tazele();
    await girilmedi(a);
    expect(await a.vt.select(a.vt.degisiklikler).get(), isEmpty);
  });

  test('eşitlerken çıkılırsa okunan işlenmez', () async {
    await a.ekle('süt');
    await gir(a);
    await b.hesap.gir(Saglayici.google);
    b.baglantilar.last.okurken = () => b.hesap.cik(sil: true);
    await b.hesap.esitle();
    await girilmedi(b);
    expect(await b.adlar(), isEmpty);
  });

  group('bekçiye', () {
    test('eşitlemenin nasıl bittiği söylenir', () async {
      expect(await a.hesap.esitle(), isA<Durdu>());
      await a.ekle('a');
      expect(await a.hesap.gir(Saglayici.google), isA<Girdi>());
      expect(await a.hesap.esitle(), isA<Bitti>());

      a.internet(var_: false);
      expect(
        await a.hesap.esitle(),
        isA<Olmadi>().having((s) => s.bekle, 'bekle', isNull),
      );
      a.sunucuBozuk(const Yavasla(Duration(seconds: 90)));
      expect(
        await a.hesap.esitle(),
        isA<Olmadi>().having(
          (s) => s.bekle,
          'bekle',
          const Duration(seconds: 90),
        ),
      );
      a.internet(var_: true);
      ilerle();
      expect(
        await a.hesap.esitle(),
        isA<Olmadi>().having(
          (s) => s.bekle,
          'bekle',
          const Duration(seconds: 30),
        ),
      );
      ilerle();
      expect(await a.hesap.esitle(), isA<Bitti>());

      await gir(b);
      await a.hesap.tazele();
      await b.hesap.telefonCikar(a.kasa.icerik!.cihaz);
      expect(await a.hesap.esitle(), isA<Durdu>());
    });

    test('aranan anahtara ulaşılamadıysa yeniden denenecek', () async {
      await a.ekle('a');
      await gir(a);
      final duran = [...drive.dosyalar];
      drive.dosyalar.clear();
      await b.hesap.gir(Saglayici.google);
      b
        ..yenidenAc()
        ..internet(var_: false);
      expect(await b.hesap.esitle(), isA<Olmadi>());
      b.internet(var_: true);
      expect(await b.hesap.esitle(), isA<Durdu>());
      drive.dosyalar.addAll(duran);
      b.yenidenAc();
      expect(await b.hesap.esitle(), isA<Bitti>());
    });

    test('oturum açılınca haber verilir, Mim açılınca verilmez', () async {
      var acilan = 0;
      void dinle(HesapTelefonu t) =>
          t.hesap.oturumAcildi.listen((_) => acilan++);
      dinle(a);
      await a.ekle('a');
      await gir(a);
      expect(acilan, 1);
      a.yenidenAc();
      dinle(a);
      await a.hesap.esitle();
      expect(acilan, 1);

      dinle(b);
      await b.ekle('b');
      expect(await b.hesap.gir(Saglayici.google), isA<Birlesecek>());
      expect(acilan, 1);
      // Haber geldiğinde oturum açıktır.
      final sonuc = b.hesap.oturumAcildi.first.then((_) => b.hesap.esitle());
      await b.hesap.birlestir();
      expect(await sonuc, isA<Bitti>());
      expect(acilan, 2);
    });

    test('gönderilecek var mı: görev, ayar ve silme', () async {
      Future<bool> var_() => a.hesap.gonderilecekVar();
      await a.ekle('a');
      expect(await var_(), isFalse);
      await gir(a);
      expect(await var_(), isFalse);
      final k = await a.ekle('b');
      expect(await var_(), isTrue);
      await a.hesap.esitle();
      expect(await var_(), isFalse);
      await AyarDeposu(a.vt).yaz(Ayar.sabahOzeti, acik: false);
      expect(await var_(), isTrue);
      await a.hesap.esitle();
      expect(await var_(), isFalse);
      await a.kaliciSil(k);
      expect(await var_(), isTrue);
      await a.hesap.cik(sil: false);
      expect(await var_(), isFalse);
    });

    test('anahtarın yerinde olduğu söylenir; izin düşmüşse sorulmaz', () async {
      expect(a.hesap.anahtarYerinde, isTrue);
      await gir(a);
      await a.hesap.anahtariKoru();
      expect(a.hesap.anahtarYerinde, isTrue);
      drive.dosyalar.clear();
      a.kimlik
        ..izinliler.clear()
        ..sorulanlar.clear();
      await a.hesap.anahtariKoru();
      expect(a.hesap.anahtarYerinde, isFalse);
      expect(a.kimlik.sorulanlar, isNotEmpty);
      expect(a.kimlik.sorulanlar, everyElement(isFalse));
      a.kimlik.izinliler.add('kisi@ornek.test');
      await a.hesap.anahtariKoru();
      expect(a.hesap.anahtarYerinde, isTrue);
      expect(drive.dosyalar, hasLength(1));
    });

    test('Google eklenirken ve sıfırlanınca konamayan da bilinir', () async {
      final i = telefon(3, icloud: SahteDolap(), ad: 'iPhone');
      await gir(i, Saglayici.apple);
      drive.hata = const AnahtarYerineUlasilamadi();
      expect(await i.hesap.googleEkle(), isA<Girdi>());
      expect(i.hesap.anahtarYerinde, isFalse);
      await i.hesap.cik(sil: false);
      expect(i.hesap.anahtarYerinde, isTrue);

      drive.hata = null;
      a.kimlik.googleHesabi = 'baska@ornek.test';
      await gir(a);
      final h = sunucu.hesaplar.last;
      await sunucu
          .baglan(a.kasa.icerik!.jeton)
          .sifirla(h.alan.id, nesil: h.nesil);
      drivelar['baska@ornek.test']!.hata = const AnahtarYerineUlasilamadi();
      await a.ekle('a');
      await a.hesap.esitle();
      expect(a.hesap.anahtarYerinde, isFalse);
    });

    test('anahtar aranırken de sunucunun istediği kadar beklenir', () async {
      await a.ekle('a');
      await gir(a);
      drive.dosyalar.clear();
      await b.hesap.gir(Saglayici.google);
      b
        ..yenidenAc()
        ..sunucuBozuk(const Yavasla(Duration(seconds: 120)));
      final son = await b.hesap.esitle();
      expect((son as Olmadi).bekle, const Duration(seconds: 120));
      b.internet(var_: true);
      ilerle();
      final istek = b.istekler.length;
      final yine = await b.hesap.esitle();
      expect((yine as Olmadi).bekle, const Duration(seconds: 60));
      expect(b.istekler, hasLength(istek));
      ilerle();
      await a.hesap.anahtariKoru();
      expect(await b.hesap.esitle(), isA<Bitti>());
    });

    test('çıkınca hiçbir istek gitmez', () async {
      await a.ekle('a');
      await gir(a);
      await a.hesap.cik(sil: false);
      await pumpEventQueue();
      final istek = a.istekler.length;
      await a.ekle('b');
      expect(await a.hesap.esitle(), isA<Durdu>());
      expect(await a.hesap.gonderilecekVar(), isFalse);
      await a.hesap.anahtariKoru();
      await a.hesap.tazele();
      expect(a.istekler, hasLength(istek));
    });

    test('hiç gidemeyen not eşitlemeyi yeniden başlatmaz', () async {
      await gir(a);
      final k = await a.ekle('uzun');
      await a.vt.customStatement(
        'UPDATE gorev SET not_metni = ? WHERE kimlik = ?',
        ['ş' * 40000, k],
      );
      await a.vt.batch(
        (d) => d.degisti(Yer.kisisel, 'gorev', k, ['not_metni'], simdi),
      );
      await a.hesap.esitle();
      expect(await a.hesap.gonderilecekVar(), isTrue);
      await pumpEventQueue();
      var yazilan = 0;
      final dinleme = a.vt
          .tableUpdates(TableUpdateQuery.onTable(a.vt.degisiklikler))
          .listen((_) => yazilan++);
      expect(await a.hesap.esitle(), isA<Bitti>());
      await pumpEventQueue();
      expect(yazilan, 0);
      await dinleme.cancel();
    });

    test('aynı anda ilk kez girilip anahtar değişse de ayar gelir', () async {
      await AyarDeposu(a.vt).yaz(Ayar.sabahOzeti, acik: false);
      await a.hesap.gir(Saglayici.google);
      // Drive’ın listesi gecikince öbür telefon da anahtar üretir.
      final ilk = [...drive.dosyalar];
      drive.dosyalar.clear();
      await b.hesap.gir(Saglayici.google);
      drive.dosyalar
        ..clear()
        ..addAll(ilk);
      await a.hesap.esitle();
      ilerle();
      await b.hesap.esitle();
      expect(b.kasa.icerik!.anahtar, a.kasa.icerik!.anahtar);
      expect(await AyarDeposu(b.vt).acik(Ayar.sabahOzeti), isFalse);
    });

    test('ilk eşitlemede gelen ayar, bakılınca değişmiş sayılmaz', () async {
      await AyarDeposu(a.vt).yaz(Ayar.sabahOzeti, acik: false);
      await gir(a);
      ilerle();
      await b.hesap.gir(Saglayici.google);
      // Her adımda bir bakış başlar; biri gelenin yazılmasıyla çakışır.
      final bakislar = <Future<bool>>[];
      b.baglantilar.last.okurken = () async {
        b.baglantilar.last.okurken = null;
        unawaited(() async {
          for (var i = 0; i < 200; i++) {
            bakislar.add(b.hesap.gonderilecekVar());
            await Future<void>.value();
          }
        }());
      };
      await b.hesap.esitle();
      expect(bakislar, hasLength(200));
      await Future.wait(bakislar);
      final ayar = [
        for (final d in await b.vt.select(b.vt.degisiklikler).get())
          if (d.tur == 'ayar' && d.alan == 'tercihler') d,
      ];
      expect(await AyarDeposu(b.vt).acik(Ayar.sabahOzeti), isFalse);
      expect(ayar.single.zaman, lessThan(simdi.millisecondsSinceEpoch));
    });

    test('bekleyen sayısı yazdıkça değişir', () async {
      await gir(a);
      final sayilar = <int>[];
      final dinleme = a.hesap.izle().listen(
        (b) => sayilar.add((b as Girilmis).bekleyen),
      );
      await pumpEventQueue();
      await a.ekle('a');
      await pumpEventQueue();
      expect(sayilar.last, 1);
      await dinleme.cancel();
    });
  });

  group('bildirim adresi', () {
    test('girilmeden istenmez, girince bir kez söylenir', () async {
      await a.hesap.esitle();
      expect(a.adres.alindi, 0);
      await gir(a);
      expect(a.baglantilar.last.adres, ('adres-1', true));
      await a.hesap.esitle();
      expect(a.istekler.where((i) => i == 'bildirimAdresi'), hasLength(1));
      await a.hesap.cik(sil: false);
      expect(a.adres.birakildi, 1);
    });

    test('adres veya ayar değişince yeniden söylenir', () async {
      await gir(a);
      a.adres.adres = 'adres-2';
      await a.hesap.esitle();
      expect(a.baglantilar.last.adres, ('adres-2', true));
      await AyarDeposu(a.vt).yaz(Ayar.haberler, acik: false);
      await a.hesap.esitle();
      expect(a.baglantilar.last.adres, ('adres-2', false));
      a.adres.adres = null;
      await a.hesap.esitle();
      expect(a.baglantilar.last.adres, (null, false));
    });

    test('alınamaması veya söylenememesi eşitlemeyi bozmaz', () async {
      a.adres.bozuk = true;
      await gir(a);
      expect(await a.hesap.esitle(), isA<Bitti>());
      expect(a.istekler, isNot(contains('bildirimAdresi')));
      a.adres.bozuk = false;
      a.baglantilar.last.adresHatasi = const Ulasilamadi();
      expect(await a.hesap.esitle(), isA<Bitti>());
      a.baglantilar.last.adresHatasi = null;
      await a.hesap.esitle();
      expect(a.baglantilar.last.adres, ('adres-1', true));
    });

    test('çıkarılan telefon adresini bırakır', () async {
      await gir(a);
      await gir(b);
      await b.hesap.telefonCikar((await a.satir())!.cihaz);
      await a.hesap.esitle();
      expect(a.adres.birakildi, 1);
    });
  });

  test('açık Mim ile arkadaki Mim aynı anda eşitlemez', () async {
    await gir(a);
    final on = a.hesap;
    final onBag = a.baglantilar.last;
    final arka = a.yenidenAc();
    await arka.esitle();
    var icerde = 0;
    var gorulen = 0;
    for (final b in [onBag, a.baglantilar.last]) {
      b.okurken = () async {
        gorulen++;
        expect(++icerde, 1);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        icerde--;
      };
    }
    await [arka.esitle(), on.esitle()].wait;
    expect(gorulen, 2);
  });
}
