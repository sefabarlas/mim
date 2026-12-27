import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../../yardimci/uygulama.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 15:05.
  final simdi = DateTime(2026, 12, 24, 15, 5);
  const dun = Gun(2026, 12, 23);
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

  late Veritabani vt;
  late GorevDeposu depo;

  GorevDeposu depoKur(Veritabani vt) {
    var no = 0;
    return GorevDeposu(vt, simdi: () => simdi, kimlikUret: () => 'k${++no}');
  }

  setUp(() {
    vt = Veritabani(NativeDatabase.memory());
    depo = depoKur(vt);
  });
  tearDown(() => vt.close());

  Future<Gorev> ekle(
    String ad, {
    Gun? tarih,
    GunSaati? saat,
    Oncelik oncelik = Oncelik.yok,
    List<String> etiketler = const [],
  }) => depo.ekle(
    Cozum(
      ad: ad,
      tarih: tarih,
      saat: saat,
      oncelik: oncelik,
      etiketler: etiketler,
    ),
  );

  List<String> adlar(List<Gorev> gorevler) => [for (final g in gorevler) g.ad];
  Future<BugunListesi> liste() => depo.bugun(simdi).first;

  /// Yazılmış değişiklikler: "gorev k1 ad".
  Future<List<String>> degisiklikler() async => [
    for (final d in await vt.select(vt.degisiklikler).get())
      '${d.tur} ${d.kayit} ${d.alan}',
  ];

  group('yanıt bekleyen', () {
    /// Görevin üç hatırlatması da telefona kurulmuş gibi yazar.
    Future<void> kurulduYaz(String kimlik, DateTime gorevAni) async {
      for (var sira = 0; sira < 3; sira++) {
        await vt
            .into(vt.hatirlatmalar)
            .insert(
              HatirlatmalarCompanion.insert(
                bildirim: Value(100 + sira),
                gorev: kimlik,
                gorevAni: gorevAni.toUtc(),
                sira: sira,
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    }

    test('hatırlatması gelen iş, eski gecikenden önce bloktadır', () async {
      final g = await ekle('ilaç', tarih: bugun, saat: const GunSaati(15, 0));
      await ekle('eski', tarih: dun);
      expect((await liste()).siradaki?.ad, 'eski');

      await kurulduYaz(g.kimlik, DateTime(2026, 12, 24, 15));
      final l = await liste();
      expect((l.siradaki?.ad, l.neden), ('ilaç', SiradakiNeden.bekliyor));
      expect(adlar(l.kalan), ['eski']);
      expect(hatirlatmaHali(l.siradaki!, simdi), (
        gorevAni: DateTime(2026, 12, 24, 15),
        son: DateTime(2026, 12, 24, 15),
        sonraki: DateTime(2026, 12, 24, 15, 10),
      ));
      expect(yanitBekliyor(l.siradaki!, simdi), isTrue);
    });

    test(
      'iki iş bekliyorsa eskisi bloktadır, öteki listedeki yerinde',
      () async {
        await ekle('dünkü', tarih: dun);
        for (final (ad, dakika) in [('b', 4), ('a', 1)]) {
          final g = await ekle(ad, tarih: bugun, saat: GunSaati(15, dakika));
          await vt
              .into(vt.hatirlatmalar)
              .insert(
                HatirlatmalarCompanion.insert(
                  gorev: g.kimlik,
                  gorevAni: DateTime(2026, 12, 24, 15, dakika).toUtc(),
                  sira: 0,
                ),
              );
        }
        final l = await liste();
        expect(l.siradaki?.ad, 'a');
        expect(adlar(l.kalan), ['dünkü', 'b']);
        expect(yanitBekliyor(l.kalan.last, simdi), isTrue);
        expect(gecikenMi(l.kalan.last, simdi), isFalse);
      },
    );

    test('hatırlatması kurulmamış veya daha gelmemiş iş beklemez', () async {
      final a = await ekle('a', tarih: bugun, saat: const GunSaati(15, 0));
      expect((await liste()).neden, SiradakiNeden.saatli);
      expect(hatirlatmaHali(a, simdi), isNull);

      final b = await ekle('b', tarih: bugun, saat: const GunSaati(15, 6));
      await kurulduYaz(b.kimlik, DateTime(2026, 12, 24, 15, 6));
      expect((await liste()).neden, SiradakiNeden.saatli);
    });

    test('görevin saati değişince eski hatırlatma sayılmaz', () async {
      final g = await ekle('ilaç', tarih: bugun, saat: const GunSaati(15, 0));
      await kurulduYaz(g.kimlik, DateTime(2026, 12, 24, 15));
      await depo.guncelle(g.kimlik, zaman: (bugun, const GunSaati(14, 50)));
      expect((await liste()).neden, SiradakiNeden.saatli);
    });

    test('gece yarısını aşan hatırlatma da yanıt bekler', () async {
      final g = await ekle('ışıklar', tarih: dun, saat: const GunSaati(23, 50));
      await kurulduYaz(g.kimlik, DateTime(2026, 12, 23, 23, 50));

      final gece = DateTime(2026, 12, 24, 0, 5);
      final l = await depo.bugun(gece).first;
      expect(l.neden, SiradakiNeden.bekliyor);
      expect(gecikenMi(l.siradaki!, gece), isFalse);
      expect(hatirlatmaHali(l.siradaki!, gece)?.son, DateTime(2026, 12, 24));

      final sonra = DateTime(2026, 12, 24, 0, 50);
      final s = await depo.bugun(sonra).first;
      expect(s.neden, SiradakiNeden.geciken);
      expect(gecikenMi(s.siradaki!, sonra), isTrue);
      // Üçüncü hatırlatma da geldi; artık sonraki yoktur.
      expect(hatirlatmaHali(s.siradaki!, sonra)?.sonraki, isNull);
    });

    test('etiketler ve hatırlatmalar birbirini çoğaltmaz', () async {
      final g = await ekle(
        'ilaç',
        tarih: bugun,
        saat: const GunSaati(15, 0),
        etiketler: ['ev', 'sağlık'],
      );
      await kurulduYaz(g.kimlik, DateTime(2026, 12, 24, 15));
      final s = (await liste()).siradaki!;
      expect([for (final e in s.etiketler) e.ad], ['ev', 'sağlık']);
      expect(s.hatirlatmalar, {0, 1, 2});
    });
  });

  test('hatırlatılacaklar: saatli açık görevler, dünden başlayarak', () async {
    const dokuz = GunSaati(9, 0);
    await ekle('saatsiz', tarih: bugun);
    await ekle('eski', tarih: const Gun(2026, 12, 22), saat: dokuz);
    await ekle('dün', tarih: dun, saat: dokuz);
    await ekle('yarın', tarih: yarin, saat: dokuz);
    final biten = await ekle('biten', tarih: yarin, saat: dokuz);
    final silinen = await ekle('silinen', tarih: yarin, saat: dokuz);
    await depo.tamamla(biten.kimlik);
    await depo.sil(silinen.kimlik);

    expect(await depo.hatirlatilacaklar(), [
      (kimlik: 'k3', ad: 'dün', an: DateTime(2026, 12, 23, 9)),
      (kimlik: 'k4', ad: 'yarın', an: DateTime(2026, 12, 25, 9)),
    ]);
  });

  group('bugün', () {
    test('görev yoksa sıradaki iş yoktur', () async {
      final l = await liste();
      expect((l.siradaki, l.neden), (null, null));
      expect(l.kalan, isEmpty);
    });

    test('gecikme, saatin üstünden bir saat geçince başlar', () async {
      Future<SiradakiNeden?> neden(Gun tarih, GunSaati? saat) async {
        final g = await ekle('iş', tarih: tarih, saat: saat);
        final n = (await liste()).neden;
        await depo.guncelle(g.kimlik, zaman: (null, null));
        return n;
      }

      const geciken = SiradakiNeden.geciken;
      const saatli = SiradakiNeden.saatli;
      expect(await neden(dun, null), geciken);
      expect(await neden(dun, const GunSaati(23, 30)), geciken);
      expect(await neden(bugun, const GunSaati(13, 0)), geciken);
      expect(await neden(bugun, const GunSaati(14, 5)), geciken);
      expect(await neden(bugun, const GunSaati(14, 6)), saatli);
      expect(await neden(bugun, const GunSaati(15, 0)), saatli);
      expect(await neden(bugun, null), SiradakiNeden.saatsiz);
    });

    test('sıradaki: en eski geciken, sonra ilk saatli, sonra saatsiz, '
        've listede yinelenmez', () async {
      await ekle('saatsiz', tarih: bugun);
      await ekle('akşam', tarih: bugun, saat: const GunSaati(18, 30));
      await ekle('dünkü', tarih: dun);
      await ekle('eski', tarih: const Gun(2026, 12, 20));

      final cikan = <(String, SiradakiNeden)>[];
      while (true) {
        final l = await liste();
        final s = l.siradaki;
        if (s == null) break;
        expect(adlar(l.kalan), isNot(contains(s.ad)));
        cikan.add((s.ad, l.neden!));
        await depo.guncelle(s.kimlik, zaman: (yarin, null));
      }
      expect(cikan, [
        ('eski', SiradakiNeden.geciken),
        ('dünkü', SiradakiNeden.geciken),
        ('akşam', SiradakiNeden.saatli),
        ('saatsiz', SiradakiNeden.saatsiz),
      ]);
    });

    test('kalan: gecikenler, saatliler, önceliğe göre saatsizler', () async {
      await ekle('önceliksiz', tarih: bugun);
      await ekle('düşük', tarih: bugun, oncelik: Oncelik.dusuk);
      await ekle('yüksek', tarih: bugun, oncelik: Oncelik.yuksek);
      await ekle('önceliksiz 2', tarih: bugun);
      await ekle('18:30', tarih: bugun, saat: const GunSaati(18, 30));
      await ekle('15:00', tarih: bugun, saat: const GunSaati(15, 0));
      await ekle('bugün 13:00', tarih: bugun, saat: const GunSaati(13, 0));
      await ekle('dün saatsiz', tarih: dun);
      await ekle('dün 22:00', tarih: dun, saat: const GunSaati(22, 0));
      await ekle('en eski', tarih: const Gun(2026, 12, 1));

      final l = await liste();
      expect(l.siradaki?.ad, 'en eski');
      expect(adlar(l.kalan), [
        'dün 22:00',
        'dün saatsiz',
        'bugün 13:00',
        '15:00',
        '18:30',
        'yüksek',
        'düşük',
        'önceliksiz',
        'önceliksiz 2',
      ]);
    });

    test(
      'yarının ve tarihsiz görevler görünmez, gün değişince gelir',
      () async {
        await ekle('yarınki', tarih: yarin);
        await ekle('tarihsiz');
        expect((await liste()).siradaki, isNull);

        final ertesi = await depo.bugun(DateTime(2026, 12, 25, 0, 1)).first;
        expect(ertesi.siradaki?.ad, 'yarınki');
      },
    );
  });

  test('gelen kutusunda yalnız tarihsiz görevler, yeni olan üstte', () async {
    await ekle('ilk');
    await ekle('bugünkü', tarih: bugun);
    await ekle('ikinci');
    expect(adlar(await depo.gelenKutusu().first), ['ikinci', 'ilk']);
  });

  test('akışlar değişikliği kendiliğinden yayar', () async {
    final gelen = depo.gelenKutusu().map(adlar);
    final beklenti = expectLater(
      gelen,
      emitsInOrder([
        <String>[],
        ['süt'],
        ['ekmek'],
        <String>[],
      ]),
    );
    await pumpEventQueue();
    final g = await ekle('süt');
    await pumpEventQueue();
    await depo.guncelle(g.kimlik, ad: 'ekmek');
    await pumpEventQueue();
    await depo.guncelle(g.kimlik, zaman: (bugun, null));
    await beklenti;
  });

  group('ekle', () {
    test('çözülen her bilgi saklanır', () async {
      final eklenen = await ekle(
        'rapor',
        tarih: yarin,
        saat: const GunSaati(9, 5),
        oncelik: Oncelik.yuksek,
        etiketler: ['iş', 'acil'],
      );
      final okunan = (await depo.gorev(eklenen.kimlik).first)!;
      for (final g in [eklenen, okunan]) {
        expect(g.ad, 'rapor');
        expect(g.not, isNull);
        expect((g.tarih, g.saat), (yarin, const GunSaati(9, 5)));
        expect(g.oncelik, Oncelik.yuksek);
        expect([for (final e in g.etiketler) e.ad], ['iş', 'acil']);
        expect(g.etiketler.first.renk, Renk.gri);
      }
      expect(okunan.kimlik, eklenen.kimlik);
    });

    test('var olan etiket büyük küçük harfe bakmadan kullanılır', () async {
      final ilk = await ekle('a', etiketler: ['İş']);
      final ikinci = await ekle('b', etiketler: ['iş', 'ev']);

      expect(ikinci.etiketler.first.kimlik, ilk.etiketler.single.kimlik);
      expect([for (final e in ikinci.etiketler) e.ad], ['İş', 'ev']);
      expect(await vt.select(vt.etiketler).get(), hasLength(2));
    });

    test('adsız görev eklenmez', () async {
      await expectLater(ekle('  '), throwsArgumentError);
      expect(await vt.select(vt.gorevler).get(), isEmpty);
    });
  });

  test('yazılan sayısı: biten ve silinen de, seri bir kez', () async {
    Future<int> sayi() => depo.yazilanSayisi().first;
    expect(await sayi(), 0);
    final a = await ekle('a');
    final b = await ekle('b');
    final seri = await depo.ekle(
      const Cozum(ad: 'plan', tekrar: GunlukTekrar()),
    );
    await depo.tamamla(a.kimlik);
    await depo.sil(b.kimlik);
    await depo.tamamla(seri.kimlik);
    expect(await vt.select(vt.gorevler).get(), hasLength(4));
    expect(await sayi(), 3);
  });

  group('gün özeti', () {
    Future<GunOzeti> ozet() => depo.gunOzeti(simdi).first;

    test('hiç görev yazılmamışken ilk açılıştır; silinen de sayılır', () async {
      expect(await ozet(), (ilk: true, biten: 0, yarin: 0));
      final g = await ekle('a');
      await depo.sil(g.kimlik);
      expect(await ozet(), (ilk: false, biten: 0, yarin: 0));
    });

    test('bugün bitenleri ve yarının açık işlerini sayar', () async {
      // Yerel gün 24'ü iken bitenler; önceki geceninki sayılmaz.
      Future<void> bitir(String ad, DateTime an) async {
        final g = await ekle(ad, tarih: bugun);
        await GorevDeposu(
          vt,
          simdi: () => an,
          kimlikUret: () => '',
        ).tamamla(g.kimlik);
      }

      await bitir('gece yarısı', DateTime(2026, 12, 24));
      await bitir('şimdi', simdi);
      await bitir('dün gece', DateTime(2026, 12, 23, 23, 59));
      final silinen = await ekle('silinen', tarih: yarin);
      await depo.sil(silinen.kimlik);
      await ekle('yarın', tarih: yarin);
      await ekle('yarın saatli', tarih: yarin, saat: const GunSaati(9, 0));
      await ekle('öbür gün', tarih: const Gun(2026, 12, 26));
      expect(await ozet(), (ilk: false, biten: 2, yarin: 2));
    });
  });

  test('etiketler Türkçe sırayla okunur', () async {
    await ekle('a', etiketler: ['şarkı', 'İş', 'çarşı']);
    expect(
      [
        for (final e in await testListeDeposu(
          vt,
          () => simdi,
        ).etiketler().first)
          e.ad,
      ],
      ['çarşı', 'İş', 'şarkı'],
    );
  });

  test('yazma hatası görev metnini taşımaz', () async {
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE INSERT ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    Object? hata;
    try {
      await ekle('gizli iş');
    } on Object catch (e) {
      hata = e;
    }
    expect(hata, isA<KayitHatasi>());
    expect('$hata', isNot(contains('gizli')));
  });

  group('güncelle', () {
    test('yalnız verilen alan değişir', () async {
      final g = await ekle('ara', tarih: bugun, saat: const GunSaati(18, 0));
      await depo.guncelle(g.kimlik, ad: ' Ayşe’yi ara ');
      await depo.guncelle(g.kimlik, not: 'cep');
      await depo.guncelle(g.kimlik, zaman: (yarin, const GunSaati(10, 0)));

      final s = (await depo.gorev(g.kimlik).first)!;
      expect((s.ad, s.not), ('Ayşe’yi ara', 'cep'));
      expect((s.tarih, s.saat), (yarin, const GunSaati(10, 0)));
    });

    test('boş not notu siler, boş ad eski adı korur', () async {
      final g = await ekle('ara');
      await depo.guncelle(g.kimlik, not: 'cep');
      await depo.guncelle(g.kimlik, ad: ' ', not: ' ');
      final s = (await depo.gorev(g.kimlik).first)!;
      expect((s.ad, s.not), ('ara', null));
    });

    test('tarihsiz saat kabul edilmez', () async {
      final g = await ekle('ara', tarih: bugun);
      await expectLater(
        depo.guncelle(g.kimlik, zaman: (null, const GunSaati(9, 0))),
        throwsArgumentError,
      );
      expect((await depo.gorev(g.kimlik).first)?.tarih, bugun);
    });

    test('olmayan görev hiçbir şey yazmaz', () async {
      await depo.guncelle('yok', ad: 'x');
      expect(await degisiklikler(), isEmpty);
      expect(await depo.gorev('yok').first, isNull);
    });
  });

  group('değişiklik kaydı', () {
    test('eklemede dolu her alan için bir satır yazılır', () async {
      await ekle('süt');
      expect(await degisiklikler(), ['gorev k1 ad', 'gorev k1 sira']);
    });

    test('eklemede yeni etiketin de satırı vardır', () async {
      final g = await ekle(
        'rapor',
        tarih: yarin,
        saat: const GunSaati(9, 0),
        oncelik: Oncelik.orta,
        etiketler: ['iş'],
      );
      final e = g.etiketler.single.kimlik;
      expect(
        await degisiklikler(),
        unorderedEquals([
          for (final alan in [
            'ad',
            'sira',
            'tarih',
            'saat',
            'oncelik',
            'etiketler',
          ])
            'gorev ${g.kimlik} $alan',
          'etiket $e ad',
        ]),
      );
    });

    test('güncellemede yalnız gerçekten değişen alan yazılır', () async {
      final g = await ekle('ara', tarih: bugun, saat: const GunSaati(18, 0));
      await vt.delete(vt.degisiklikler).go();

      await depo.guncelle(
        g.kimlik,
        ad: 'ara',
        zaman: (yarin, const GunSaati(18, 0)),
      );
      expect(await degisiklikler(), ['gorev ${g.kimlik} tarih']);

      final satir = await vt.select(vt.degisiklikler).getSingle();
      expect(satir.an, simdi.toUtc());
      expect(satir.an.isUtc, isTrue);
    });

    test('kayıt yazılamazsa görev de yazılmaz', () async {
      final g = await ekle('eski');
      await vt.customStatement(
        'CREATE TRIGGER bozuk BEFORE INSERT ON degisiklik '
        "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
      );
      await expectLater(ekle('yeni', etiketler: ['iş']), throwsA(anything));
      await expectLater(
        depo.guncelle(g.kimlik, ad: 'başka'),
        throwsA(anything),
      );
      expect(adlar(await depo.gelenKutusu().first), ['eski']);
      expect(await vt.select(vt.etiketler).get(), isEmpty);
    });
  });

  test('başka bir bağlantı yazarken bekler, sonra okur ve yazar', () async {
    final klasor = Directory.systemTemp.createTempSync('mim_test');
    addTearDown(() => klasor.deleteSync(recursive: true));
    final dosya = File('${klasor.path}/mim.sqlite');
    final dosyadaki = Veritabani(
      NativeDatabase.createInBackground(dosya, setup: kilidiBekle),
    );
    addTearDown(dosyadaki.close);
    await dosyadaki.customSelect('SELECT 1').get();

    final oteki = sqlite3.open(dosya.path);
    addTearDown(oteki.close);
    void kilitle() {
      oteki.execute('BEGIN EXCLUSIVE');
      Timer(const Duration(milliseconds: 150), () => oteki.execute('COMMIT'));
    }

    kilitle();
    final g = await depoKur(dosyadaki).ekle(const Cozum(ad: 'ara'));
    expect(g.ad, 'ara');
    kilitle();
    expect(await dosyadaki.select(dosyadaki.gorevler).get(), hasLength(1));
    // Kurucunun toplu yazması.
    kilitle();
    await dosyadaki.batch(
      (b) => b.insert(
        dosyadaki.ayarlar,
        const AyarKaydi(ad: 'deneme', deger: 'evet'),
      ),
    );
  });

  test('uygulama kapanıp açılınca görevler durur', () async {
    final klasor = Directory.systemTemp.createTempSync('mim_test');
    addTearDown(() => klasor.deleteSync(recursive: true));
    final dosya = File('${klasor.path}/mim.sqlite');

    final ilk = Veritabani(NativeDatabase(dosya));
    await depoKur(ilk).ekle(const Cozum(ad: 'İğne yaptır', tarih: yarin));
    await ilk.close();

    final sonra = Veritabani(NativeDatabase(dosya));
    addTearDown(sonra.close);
    final l = await depoKur(sonra).bugun(DateTime(2026, 12, 25, 9)).first;
    expect(l.siradaki?.ad, 'İğne yaptır');
  });
}
