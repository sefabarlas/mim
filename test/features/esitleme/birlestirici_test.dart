import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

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

  /// İkisi de durulunca aynı veriyi gösterir, bekleyen kalmaz.
  Future<void> esitle() async {
    for (final t in [a, b, a, b]) {
      await t.esitle();
      ilerle();
    }
    expect(await b.veri(), await a.veri());
    expect((await a.bekleyen(), await b.bekleyen()), (0, 0));
    final once = sunucu.hesaplar.single.alan.son;
    await a.esitle();
    await b.esitle();
    expect(sunucu.hesaplar.single.alan.son, once, reason: 'durulmadı');
  }

  Future<List<GorevKaydi>> acik(DenemeTelefonu t) async => [
    for (final g in await t.vt.select(t.vt.gorevler).get())
      if (g.tamamlanma == null && g.silinme == null) g,
  ];
  Future<List<String>> altAdlari(DenemeTelefonu t, String gorev) async => [
    for (final x in await t.vt.select(t.vt.altGorevler).get())
      if (x.gorev == gorev) x.ad,
  ]..sort();
  Future<List<String>> listeAdlari(DenemeTelefonu t) async => [
    for (final (:liste, acik: _) in await t.listeler.listeler().first) liste.ad,
  ];

  test('her türün her alanı aynen geçer', () async {
    final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
    final g = await a.gorevler.ekle(
      Cozum(
        ad: 'Haftalık “plan” 🌙',
        tarih: const Gun(2026, 12, 29),
        saat: const GunSaati(9, 0),
        oncelik: Oncelik.yuksek,
        liste: ev,
        tekrar: HaftalikTekrar(const [1, 3], 2),
        etiketler: const ['iş', 'ığdır'],
      ),
    );
    await a.gorevler.guncelle(g.kimlik, not: 'bir\niki "üç" \\');
    final alt = (await a.altlar.ekle(g.kimlik, 'Takvime bak'))!;
    await a.altlar.ekle(g.kimlik, 'Üç iş seç');
    await a.altlar.isaretle(alt, tamam: true);
    await a.gorevler.birSaatErtele(g.kimlik);
    final biten = await a.gorevler.ekle(const Cozum(ad: 'biten'));
    await a.gorevler.tamamla(biten.kimlik);
    final cop = await a.gorevler.ekle(const Cozum(ad: 'çöpteki'));
    await a.gorevler.sil(cop.kimlik);
    await esitle();
    expect((await b.veri())['gorev'], hasLength(3));
    expect((await b.veri())['alt_gorev'], hasLength(2));

    // Boşaltılan alan boş gelir.
    await a.gorevler.guncelle(g.kimlik, not: '');
    await a.gorevler.tekrarla(g.kimlik, null);
    await a.gorevler.listeyeTasi(g.kimlik, null);
    await a.gorevler.etiketle(g.kimlik, []);
    await a.altlar.isaretle(alt, tamam: false);
    await esitle();
    final gelen = (await b.gorevler.gorev(g.kimlik).first)!;
    expect(
      (gelen.not, gelen.tekrar, gelen.liste, gelen.etiketler.length),
      (null, null, null, 0),
    );
  });

  test('ayrı alanlar birleşir, aynı alanda son yazan kalır', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    await esitle();
    await a.gorevler.guncelle(g, ad: 'yoğurt');
    await b.gorevler.guncelle(g, not: 'iki tane');
    ilerle();
    await b.gorevler.oncelikVer(g, Oncelik.orta);
    ilerle();
    await a.gorevler.oncelikVer(g, Oncelik.yuksek);
    await esitle();
    final son = (await b.gorevler.gorev(g).first)!;
    expect(
      (son.ad, son.not, son.oncelik),
      ('yoğurt', 'iki tane', Oncelik.yuksek),
    );
  });

  test('silme düzenlemeyi yener; geri alınan silme işi getirir', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt', etiketler: ['ev'])))
        .kimlik;
    await a.altlar.ekle(g, 'yarım yağlı');
    await esitle();
    await a.gorevler.sil(g);
    await a.cop.bosalt([g]);
    ilerle();
    await b.gorevler.guncelle(g, ad: 'yoğurt');
    await b.altlar.ekle(g, 'büyük boy');
    await esitle();
    expect((await a.veri())['gorev'], isEmpty);
    expect((await a.veri())['alt_gorev'], isEmpty);

    final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
    final is1 = (await a.gorevler.ekle(Cozum(ad: 'x', liste: ev))).kimlik;
    await esitle();
    final geri = (await a.listeler.listeSil(ev))!;
    await esitle();
    expect(await listeAdlari(b), isEmpty);
    await geri();
    await esitle();
    expect(await listeAdlari(b), ['Ev']);
    expect((await b.gorevler.gorev(is1).first)!.liste?.ad, 'Ev');
  });

  group('kurallar', () {
    test('aynı adlı liste ve etiketler birleşir', () async {
      final evA = (await a.listeler.listeAc('İş', Renk.cam))!.kimlik;
      await a.gorevler.ekle(
        Cozum(ad: 'a', liste: evA, etiketler: const ['fatura', 'ısı']),
      );
      ilerle();
      final evB = (await b.listeler.listeAc('iş', Renk.mor))!.kimlik;
      await b.gorevler.ekle(
        Cozum(ad: 'b', liste: evB, etiketler: const ['Isı', 'FATURA']),
      );
      await esitle();
      expect(await listeAdlari(a), ['İş']);
      expect(await a.vt.select(a.vt.etiketler).get(), hasLength(2));
      for (final g in await b.gorevler.hepsi().first) {
        expect(g.liste?.kimlik, evA, reason: g.ad);
        expect(g.etiketler, hasLength(2), reason: g.ad);
      }
    });

    test('birleşen listeye çevrimdışı konan iş, kalan listeye geçer', () async {
      final evA = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
      ilerle();
      final evB = (await b.listeler.listeAc('ev', Renk.mor))!.kimlik;
      await b.esitle();
      final g = (await b.gorevler.ekle(const Cozum(ad: 'sonra'))).kimlik;
      ilerle();
      await a.esitle();
      // a birleştirdi; b henüz görmeden silinen listesine iş koyuyor.
      await b.gorevler.listeyeTasi(g, evB);
      await esitle();
      expect((await a.gorevler.gorev(g).first)!.liste?.kimlik, evA);
    });

    test('silinen listenin işi listesiz, silinen etiket düşer', () async {
      final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await a.gorevler.ekle(const Cozum(ad: 'ilk', etiketler: ['x']));
      await esitle();
      final x = (await a.vt.select(a.vt.etiketler).getSingle()).kimlik;
      await a.listeler.listeSil(ev);
      await a.listeler.etiketSil(x);
      ilerle();
      final g = await b.gorevler.ekle(
        Cozum(ad: 'süt', liste: ev, etiketler: const ['x', 'y']),
      );
      await esitle();
      final son = (await a.gorevler.gorev(g.kimlik).first)!;
      expect(son.liste, isNull);
      expect([for (final e in son.etiketler) e.ad], ['y']);
    });

    test('iki telefonda biten tekrarlayan iş tek sonraki sefer açar', () async {
      final g = (await a.gorevler.ekle(
        const Cozum(
          ad: 'ilaç',
          tarih: Gun(2026, 12, 28),
          tekrar: GunlukTekrar(),
        ),
      )).kimlik;
      await a.altlar.ekle(g, 'su');
      await esitle();
      await a.gorevler.tamamla(g);
      ilerle(const Duration(days: 1));
      await b.gorevler.tamamla(g);
      await esitle();
      final kalan = (await acik(a)).single;
      expect(kalan.tarih, const Gun(2026, 12, 30));
      expect((await a.veri())['alt_gorev'], hasLength(2));
    });

    test('iki açık sefer kalırsa ileridekisi seride kalır', () async {
      final g = (await a.gorevler.ekle(
        const Cozum(
          ad: 'ilaç',
          tarih: Gun(2026, 12, 28),
          tekrar: GunlukTekrar(),
        ),
      )).kimlik;
      await a.gorevler.tamamla(g);
      await esitle();
      // a son seferi yeniden açar; b aynı anda sonrakini bitirir.
      final sonraki = (await acik(b)).single.kimlik;
      await a.gorevler.yenidenAc(g);
      ilerle(const Duration(days: 1));
      await b.gorevler.guncelle(sonraki, not: 'tok karnına');
      await b.gorevler.tamamla(sonraki);
      await esitle();
      final acikler = await acik(a);
      expect([
        for (final g in acikler)
          if (g.seri != null) g.seriTarih,
      ], hasLength(1));
      expect({for (final g in acikler) g.ad}, {'ilaç'});
    });

    test('biri geri alırken öteki bitirince seri ölmez', () async {
      final g = (await a.gorevler.ekle(
        const Cozum(
          ad: 'ilaç',
          tarih: Gun(2026, 12, 28),
          tekrar: GunlukTekrar(),
        ),
      )).kimlik;
      await esitle();
      final geri = (await a.gorevler.tamamla(g))!;
      await a.esitle();
      await geri();
      await a.esitle();
      ilerle();
      // b bunların hiçbirini görmeden aynı işi bitirir.
      await b.gorevler.tamamla(g);
      await esitle();
      expect((await acik(a)).single.seriTarih, const Gun(2026, 12, 29));
    });
  });

  group('aynı kimlikle yeniden açılan sefer', () {
    late String g;
    setUp(() async {
      g = (await a.gorevler.ekle(
        const Cozum(
          ad: 'ilaç',
          tarih: Gun(2026, 12, 28),
          tekrar: GunlukTekrar(),
        ),
      )).kimlik;
      await esitle();
    });

    test('öbür telefonun eski geri almasıyla silinmez', () async {
      final geri = (await a.gorevler.tamamla(g))!;
      await a.esitle();
      ilerle();
      await geri();
      // a eşitlemeden, b de aynı işi bitirir ve ilk o gönderir.
      ilerle();
      await b.gorevler.tamamla(g);
      await b.birlestirici.isle(
        kisisel: (gelen: const [], tamKopya: false, sira: 1),
      );
      await b.gonder();
      await esitle();
      expect((await acik(a)).single.seriTarih, const Gun(2026, 12, 29));
    });

    test('hiç gönderilmemiş geri alma da silmez', () async {
      await a.altlar.ekle(g, 'su');
      await a.altlar.ekle(g, 'tok karnına');
      await esitle();
      final geri = (await a.gorevler.tamamla(g))!;
      await geri();
      ilerle();
      await b.gorevler.tamamla(g);
      await b.esitle();
      await esitle();
      expect((await acik(a)).single.seriTarih, const Gun(2026, 12, 29));
      final sefer = (await acik(a)).single.kimlik;
      expect(await altAdlari(a, sefer), ['su', 'tok karnına']);
    });

    test('eksik gelen kayıt tarihsiz kalmaz', () async {
      await a.gorevler.tamamla(g);
      await esitle();
      final s = (await acik(a)).single.kimlik;
      await a.gorevler.sil(s);
      await a.cop.bosalt([s]);
      ilerle();
      await b.gorevler.guncelle(s, ad: 'vitamin', zaman: (null, null));
      await b.gorevler.guncelle(
        s,
        zaman: (const Gun(2027, 1, 3), const GunSaati(9, 0)),
      );
      await b.gorevler.oncelikVer(s, Oncelik.orta);
      await esitle();
    });

    test('eski seferin bitmişliği yeni açılana geçmez', () async {
      final yedek = await yedekVerisiOku(a.vt);
      await a.gorevler.tamamla(g);
      await a.gorevler.tamamla((await acik(a)).single.kimlik);
      await esitle();
      // Yedek, sonraki seferi kaldırır; aynı iş yeniden bitince o geri açılır.
      await yedekVerisiYaz(a.vt, yedek, an: a.simdi());
      ilerle();
      await a.gorevler.tamamla(g);
      await esitle();
      expect([
        for (final g in await acik(b)) g.seriTarih,
      ], contains(const Gun(2026, 12, 29)));
    });
  });

  group('tam kopya', () {
    test('orada olmayan eşitlenmiş iş gider, eşitlenmemiş durur', () async {
      final eski = (await a.gorevler.ekle(const Cozum(ad: 'eski'))).kimlik;
      final duran = (await a.gorevler.ekle(const Cozum(ad: 'duran'))).kimlik;
      await esitle();
      await a.gorevler.sil(eski);
      await a.cop.bosalt([eski]);
      await a.esitle();
      ilerle(const Duration(days: 100));
      sunucu.bakim();
      await b.gorevler.guncelle(eski, ad: 'geç kaldı');
      await b.gorevler.guncelle(duran, not: 'yeni not');
      await b.gorevler.ekle(const Cozum(ad: 'yeni'));
      await expectLater(b.al(), throwsA(isA<Geride>()));
      await b.vt.customStatement('UPDATE hesap SET sira = 0');
      await esitle();
      final adlar = [
        for (final g in await a.gorevler.hepsi().first) (g.ad, g.not),
      ];
      expect(adlar, [('duran', 'yeni not'), ('yeni', null)]);
    });

    test(
      'ilk okumada silinmiş görünen iş, telefonda duruyorsa döner',
      () async {
        final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
        await esitle();
        // b çıkıp görevleri tutuyor; a o arada kalıcı siliyor.
        await b.vt.customStatement('DELETE FROM esitlenen');
        await a.gorevler.sil(g);
        await a.cop.bosalt([g]);
        await a.esitle();
        ilerle();
        await b.birlestirici.hepsiBeklesin();
        await esitle();
        expect((await a.gorevler.hepsi().first).single.ad, 'süt');
      },
    );
  });

  group('çöpten dönen iş', () {
    late String g;
    setUp(() async {
      g = (await a.gorevler.ekle(const Cozum(ad: 'kira'))).kimlik;
      await a.altlar.ekle(g, 'dekont');
      await esitle();
      await a.gorevler.sil(g);
      await esitle();
      ilerle(const Duration(days: 2));
    });

    Future<void> duruyor() async {
      await esitle();
      final son = (await a.gorevler.hepsi().first).single;
      expect(son.ad, 'kira');
      expect(await altAdlari(a, g), ['dekont']);
    }

    test('uzun kapalı kalan telefonun çöp temizliğiyle silinmez', () async {
      await b.cop.geriGetir(g);
      await b.gorevler.guncelle(g, not: 'önemli');
      await b.esitle();
      ilerle(const Duration(days: 40));
      await a.cop.suresiDolanlariSil();
      expect(await a.gorevler.varMi(g), isFalse);
      await duruyor();
      expect((await a.gorevler.gorev(g).first)!.not, 'önemli');
    });

    test(
      'çöpteyken listesi değiştiyse de temizlik geri geleni silmez',
      () async {
        await b.cop.geriGetir(g);
        ilerle();
        final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
        await a.gorevler.listeyeTasi(g, ev);
        await b.esitle();
        ilerle(const Duration(days: 40));
        await a.cop.suresiDolanlariSil();
        await duruyor();
      },
    );

    test('çevrimdışı geri getirildiyse öbürünün temizliği silmez', () async {
      await b.cop.geriGetir(g);
      ilerle(const Duration(days: 40));
      await a.cop.suresiDolanlariSil();
      await a.esitle();
      await duruyor();
    });

    test('geri getirilmediyse temizlenir', () async {
      ilerle(const Duration(days: 40));
      await a.cop.suresiDolanlariSil();
      await esitle();
      expect(await b.gorevler.varMi(g), isFalse);
    });

    test('sonradan bilerek boşaltılan çöp dönmez', () async {
      await b.cop.geriGetir(g);
      ilerle();
      await a.cop.bosalt([g]);
      await esitle();
      expect(await a.gorevler.varMi(g), isFalse);
    });
  });

  group('silinip geri gelen kayda eklenen', () {
    test('alt görev durur', () async {
      final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
      await esitle();
      final yedek = await yedekVerisiOku(b.vt);
      for (final t in [a, b]) {
        await t.gorevler.sil(g);
        await t.cop.bosalt([g]);
      }
      await b.esitle();
      ilerle();
      await yedekVerisiYaz(b.vt, yedek, an: b.simdi());
      await b.altlar.ekle(g, 'yeni');
      await b.esitle();
      await esitle();
      expect(await altAdlari(a, g), ['yeni']);
    });

    test('iş listesinde kalır', () async {
      final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await esitle();
      await a.listeler.listeSil(ev);
      ilerle();
      final geri = (await b.listeler.listeSil(ev))!;
      await b.esitle();
      ilerle();
      await geri();
      await b.gorevler.ekle(Cozum(ad: 'yeni iş', liste: ev));
      await b.esitle();
      await esitle();
      expect((await a.gorevler.hepsi().first).single.liste?.ad, 'Ev');
    });
  });

  test('silineni öbür telefon geri getirdiyse geri al çakışmaz', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt', etiketler: ['x'])))
        .kimlik;
    final alt = (await a.altlar.ekle(g, 'büyük'))!;
    final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
    final x = (await a.vt.select(a.vt.etiketler).getSingle()).kimlik;
    final geriAlmalar = [
      (await a.altlar.sil(alt))!,
      (await a.listeler.listeSil(ev))!,
      (await a.listeler.etiketSil(x))!,
    ];
    // Eşitleme araya girip aynı kayıtları, adları değişmiş olarak getirdi.
    await a.vt.customStatement(
      "INSERT INTO liste VALUES ('$ev', 'Yuva', 'cam', 1, 0)",
    );
    await a.vt.customStatement("INSERT INTO etiket VALUES ('$x', 'y', 'gri')");
    await a.vt.customStatement(
      'INSERT INTO alt_gorev (kimlik, gorev, ad, sira) '
      "VALUES ('$alt', '$g', 'küçük', 1)",
    );
    for (final geri in geriAlmalar) {
      await geri();
    }
    expect((await a.vt.select(a.vt.altGorevler).getSingle()).ad, 'küçük');
    expect(await listeAdlari(a), ['Yuva']);
    expect((await a.gorevler.gorev(g).first)!.etiketler.single.ad, 'y');
  });

  test('tanınmayan etiket saklanır, tanıyınca işlenir', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    await esitle();
    // Yeni sürümün alanı ve bu sürümün çözemediği öncelik.
    final s = a.birlestirici.sifreleme;
    final h = await a.hesap();
    Future<void> yaz(Uint8List etiket, Object? deger, int zaman) async {
      final yer = (
        alan: kimlikBaytlari(h.alan),
        kayit: s.kayit('gorev', g),
        etiket: etiket,
        zaman: zaman,
      );
      await a.baglanti.yaz(
        h.alan,
        nesil: h.nesil,
        iz: s.iz,
        sonra: h.sira,
        canlandir: const [],
        degerler: [
          SunucuDegeri(
            kayit: yer.kayit,
            etiket: etiket,
            zaman: zaman,
            veri: await s.sifrele(yer, deger),
          ),
        ],
      );
    }

    final an = simdi.millisecondsSinceEpoch;
    await yaz(Uint8List(16), 'bilinmeyen', an);
    await yaz(s.etiket('gorev', 'oncelik'), 'acil', an + 1);
    await b.esitle();
    expect(await b.vt.select(b.vt.yabancilar).get(), hasLength(2));
    expect((await b.gorevler.gorev(g).first)!.oncelik, Oncelik.yok);

    // Tanıdığı bir değer sonradan gelince öbürü yerinde kalır.
    await yaz(s.etiket('gorev', 'oncelik'), 'orta', an + 2);
    await b.esitle();
    expect((await b.gorevler.gorev(g).first)!.oncelik, Oncelik.orta);
    expect(await b.vt.select(b.vt.yabancilar).get(), hasLength(1));

    // Eski sürümde saklanmış, bu sürümün tanıdığı değer.
    final yer = (
      alan: kimlikBaytlari(h.alan),
      kayit: s.kayit('gorev', g),
      etiket: s.etiket('gorev', 'not'),
      zaman: an + 3,
    );
    await b.vt
        .into(b.vt.yabancilar)
        .insert(
          YabanciKaydi(
            ortak: false,
            kayit: yer.kayit,
            etiket: yer.etiket,
            zaman: yer.zaman,
            veri: await s.sifrele(yer, 'eski sürümden'),
          ),
        );
    await b.yeniBirlestirici().isle(
      kisisel: (gelen: const [], tamKopya: false, sira: (await b.hesap()).sira),
    );
    expect((await b.gorevler.gorev(g).first)!.not, 'eski sürümden');
    expect(await b.vt.select(b.vt.yabancilar).get(), hasLength(1));
  });

  test('adı gelmemiş kayıt yazılmaz, tamamlanınca yazılır', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    await a.gorevler.guncelle(g, not: 'yarım yağlı');
    await a.esitle();
    final h = await b.hesap();
    final hepsi = (await b.baglanti.oku(
      h.alan,
      nesil: h.nesil,
      sonra: 0,
    )).degerler;
    final ad = b.birlestirici.sifreleme.etiket('gorev', 'ad');
    bool adMi(SunucuDegeri d) => '${d.etiket}' == '$ad';
    await b.birlestirici.isle(
      kisisel: (
        gelen: [...hepsi.where((d) => !adMi(d))],
        tamKopya: true,
        sira: 1,
      ),
    );
    expect(await b.gorevler.hepsi().first, isEmpty);
    await b.birlestirici.isle(
      kisisel: (gelen: [...hepsi.where(adMi)], tamKopya: false, sira: 2),
    );
    expect((await b.gorevler.hepsi().first).single.not, 'yarım yağlı');
  });

  group('adı açılamayan kayıt baştan okununca', () {
    /// Kaydın sunucudaki adını değiştirir; [ad] yoksa açılamayan bir değerle.
    Future<void> adiniYaz(String tur, String kimlik, {String? ad}) async {
      final s = a.birlestirici.sifreleme;
      final h = await a.hesap();
      final yer = (
        alan: kimlikBaytlari(h.alan),
        kayit: s.kayit(tur, kimlik),
        etiket: s.etiket(tur, 'ad'),
        zaman: simdi.millisecondsSinceEpoch,
      );
      await a.baglanti.yaz(
        h.alan,
        nesil: h.nesil,
        iz: s.iz,
        sonra: h.sira,
        canlandir: const [],
        degerler: [
          SunucuDegeri(
            kayit: yer.kayit,
            etiket: yer.etiket,
            zaman: yer.zaman,
            veri: ad == null ? Uint8List(40) : await s.sifrele(yer, ad),
          ),
        ],
      );
      ilerle();
    }

    Future<void> bastanOku(DenemeTelefonu t) async {
      await t.vt.customStatement('UPDATE hesap SET sira = 0');
      await t.esitle();
      ilerle();
    }

    test('gönderilmemiş alt görev ve not durur, öbür telefona gider', () async {
      final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
      await a.altlar.ekle(g, 'eski');
      await esitle();
      await adiniYaz('gorev', g);
      await b.altlar.ekle(g, 'yeni');
      await b.gorevler.guncelle(g, not: 'yarım yağlı');
      await bastanOku(b);
      await a.esitle();
      for (final t in [a, b]) {
        expect(await altAdlari(t, g), ['eski', 'yeni']);
        final gorev = (await t.gorevler.gorev(g).first)!;
        expect((gorev.ad, gorev.not), ('süt', 'yarım yağlı'));
      }
      expect(await b.bekleyen(), 0);
    });

    test('gönderilmemiş iş listesinde kalır', () async {
      final ev = (await a.listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await esitle();
      await adiniYaz('liste', ev);
      await b.gorevler.ekle(Cozum(ad: 'yeni iş', liste: ev));
      await bastanOku(b);
      await a.esitle();
      for (final t in [a, b]) {
        expect((await t.gorevler.hepsi().first).single.liste?.ad, 'Ev');
      }
    });

    test('ad sonradan açılınca yenisi yazılır', () async {
      final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
      await a.altlar.ekle(g, 'eski');
      await esitle();
      await adiniYaz('gorev', g);
      await bastanOku(b);
      expect((await b.gorevler.gorev(g).first)?.ad, 'süt');
      await adiniYaz('gorev', g, ad: 'ayran');
      await esitle();
      expect((await b.gorevler.gorev(g).first)!.ad, 'ayran');
      expect(await altAdlari(b, g), ['eski']);
      expect(await b.vt.select(b.vt.yabancilar).get(), isEmpty);
    });
  });

  test('telefonu bozacak değer yazılmaz, eşitleme sürer', () async {
    final x = await a.gorevler.ekle(
      const Cozum(ad: 'süt', etiketler: ['x'], tarih: Gun(2026, 12, 28)),
    );
    await esitle();
    final s = a.birlestirici.sifreleme;
    final h = await a.hesap();
    final e = x.etiketler.single.kimlik;
    final an = simdi.millisecondsSinceEpoch;
    for (final (alan, deger) in [
      ('etiketler', [e, e]),
      (
        'zaman',
        {
          'tarih': '2026-12-28',
          'saat': '09:00',
          'tekrar': 'gun/9223372036854775807',
          'seri': e,
          'seri_tarih': '2026-12-28',
          'seri_saat': '09:00',
        },
      ),
    ]) {
      final yer = (
        alan: kimlikBaytlari(h.alan),
        kayit: s.kayit('gorev', x.kimlik),
        etiket: s.etiket('gorev', alan),
        zaman: an,
      );
      await a.baglanti.yaz(
        h.alan,
        nesil: h.nesil,
        iz: s.iz,
        sonra: h.sira,
        canlandir: const [],
        degerler: [
          SunucuDegeri(
            kayit: yer.kayit,
            etiket: yer.etiket,
            zaman: an,
            veri: await s.sifrele(yer, deger),
          ),
        ],
      );
    }
    await a.gorevler.ekle(const Cozum(ad: 'sonraki'));
    await a.esitle();
    await b.esitle();
    expect(await b.vt.select(b.vt.yabancilar).get(), hasLength(2));
    final son = await b.gorevler.hepsi().first;
    expect([for (final g in son) g.ad], ['süt', 'sonraki']);
    expect(son.first.tekrar, isNull);
  });

  group('paket', () {
    test('bir kaydın değerleri bölünmez, sınırlar aşılmaz', () async {
      for (var i = 0; i < 40; i++) {
        await a.gorevler.ekle(
          Cozum(ad: 'iş $i', oncelik: Oncelik.orta, etiketler: const ['e']),
        );
      }
      final gorulen = <String>{};
      var kac = 0;
      while (true) {
        final p = await a.birlestirici.bekleyenler(Yer.kisisel, enCok: 30);
        if (p == null) break;
        kac++;
        expect(p.degerler.length, lessThanOrEqualTo(30));
        final kayitlar = {for (final d in p.degerler) '${d.kayit}'};
        expect(kayitlar.intersection(gorulen), isEmpty);
        gorulen.addAll(kayitlar);
        await a.birlestirici.gonderildi(Yer.kisisel, p, const []);
      }
      expect(gorulen, hasLength(41));
      expect(kac, greaterThan(5));
    });

    test('yinelenince aynı baytlar gider', () async {
      final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
      final p1 = (await a.birlestirici.bekleyenler(Yer.kisisel))!;
      final p2 = (await a.birlestirici.bekleyenler(Yer.kisisel))!;
      expect(
        [for (final d in p2.degerler) '${d.veri}'],
        [for (final d in p1.degerler) '${d.veri}'],
      );
      ilerle();
      await a.gorevler.guncelle(g, ad: 'yoğurt');
      final p3 = (await a.birlestirici.bekleyenler(Yer.kisisel))!;
      expect(
        {for (final d in p3.degerler) '${d.veri}'}
            .intersection({for (final d in p1.degerler) '${d.veri}'}),
        hasLength(1),
        reason: 'yalnız sıra aynı kalır',
      );
    });

    test('gönderirken yeniden değişen alan bekler', () async {
      final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
      await a.al();
      a.baglanti.yazarken = () async {
        a.baglanti.yazarken = null;
        expect(await a.bekleyen(), 1);
        await a.gorevler.guncelle(g, ad: 'yoğurt');
      };
      await a.gonder();
      expect(a.baglanti.yazilanlar, hasLength(2));
      expect(a.baglanti.yazilanlar.last.degerler, hasLength(1));
      await esitle();
      expect((await b.gorevler.hepsi().first).single.ad, 'yoğurt');
    });

    test('sunucunun alamayacağı kadar uzun not ötekileri durdurmaz', () async {
      final uzun = (await a.gorevler.ekle(const Cozum(ad: 'uzun'))).kimlik;
      await a.gorevler.guncelle(uzun, not: 'ş' * 40000);
      await a.gorevler.ekle(const Cozum(ad: 'kısa'));
      await a.esitle();
      await b.esitle();
      expect(
        [for (final g in await b.gorevler.hepsi().first) (g.ad, g.not)],
        [('uzun', null), ('kısa', null)],
      );
      expect(await a.bekleyen(), 1);
      expect((await a.gorevler.gorev(uzun).first)!.not, hasLength(40000));

      // Küçük paketlerde de.
      await a.gorevler.ekle(const Cozum(ad: 'üçüncü'));
      final p = await a.birlestirici.bekleyenler(Yer.kisisel, enCok: 1);
      expect(p?.degerler, isNotEmpty);

      // Sınırdaki not gider.
      await a.gorevler.guncelle(uzun, not: '€' * 20000);
      await esitle();
    });
  });

  test('ileri saatin zamanı bir kez düzeltilir', () async {
    a.saatFarki = const Duration(hours: 3);
    await a.gorevler.ekle(const Cozum(ad: 'süt'));
    await a.al();
    try {
      await a.gonder();
      fail('geçti');
    } on SaatIleri catch (h) {
      await a.birlestirici.saatiDuzelt(Yer.kisisel, h.enIleri);
    }
    await esitle();
    expect((await b.gorevler.hepsi().first).single.ad, 'süt');
  });

  test('saat düzelince görülmüş değişiklikten geriye düşülmez', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    await esitle();
    a.saatFarki = const Duration(minutes: 4);
    b.saatFarki = const Duration(minutes: 10);
    await a.gorevler.guncelle(g, ad: 'a yazdı');
    await a.esitle();
    await b.esitle();
    await b.gorevler.guncelle(g, ad: 'b sonra yazdı');
    await b.esitle();
    await esitle();
    expect((await a.gorevler.hepsi().first).single.ad, 'b sonra yazdı');
  });

  test('zamanı bilinmeyen alan, kaydın oluştuğu anı alır', () async {
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    final alt = (await a.altlar.ekle(g, 'büyük'))!;
    final olusma = simdi.millisecondsSinceEpoch;
    ilerle(const Duration(days: 30));
    // 0.8'den gelen alt görevin ana görevi için kayıt yoktur.
    await a.vt.customStatement(
      "DELETE FROM degisiklik WHERE kayit = '$alt' AND alan = 'gorev'",
    );
    await a.birlestirici.hepsiBeklesin();
    final satir = (await a.vt.select(a.vt.degisiklikler).get()).singleWhere(
      (d) => d.kayit == alt && d.alan == 'gorev',
    );
    expect((satir.zaman, satir.bekliyor), (olusma, true));
  });

  test('ayarlar yalnız yeni telefona, dokunulmamış olanlara gelir', () async {
    await a.ayarlar.temaYaz(TemaSecimi.koyu);
    await a.ayarlar.saatYaz(SaatAyari.sabah, const GunSaati(7, 15));
    await a.ayarlar.yaz(Ayar.widgetIpucuKapandi, acik: true);
    await a.esitle();
    await b.ayarlar.saatYaz(SaatAyari.sabah, const GunSaati(10, 0));
    await b.esitle();
    var gelen = await b.ayarlar.oku();
    expect(gelen.tema, TemaSecimi.koyu);
    expect(gelen.bolumler.sabah, const GunSaati(10, 0));
    expect(await b.ayarlar.acik(Ayar.widgetIpucuKapandi), isFalse);

    ilerle();
    await a.ayarlar.temaYaz(TemaSecimi.acik);
    await a.esitle();
    await b.esitle();
    gelen = await b.ayarlar.oku();
    expect(gelen.tema, TemaSecimi.koyu, reason: 'sonradan değişmez');
    expect(await a.bekleyen(), 0);
  });

  test('bekleyen sayısı kayıt sayar', () async {
    expect(await a.bekleyen(), 0);
    final g = (await a.gorevler.ekle(const Cozum(ad: 'süt'))).kimlik;
    await a.gorevler.guncelle(g, not: 'x');
    await a.ayarlar.temaYaz(TemaSecimi.koyu);
    expect(await a.bekleyen(), 1);
    await a.esitle();
    expect(await a.bekleyen(), 0);
  });
}
