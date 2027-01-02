import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  late DateTime an;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;
  late HatirlatmaKurucu kurucu;

  setUp(() async {
    an = DateTime(2026, 12, 24, 14);
    vt = Veritabani(NativeDatabase.memory());
    await ritimKapat(vt);
    depo = testDeposu(vt, () => an);
    telefon = SahteTelefon();
    kurucu = HatirlatmaKurucu(vt, depo, telefon, simdi: () => an);
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad, int saat, [int dakika = 0]) async {
    final g = await depo.ekle(
      Cozum(ad: ad, tarih: bugun, saat: GunSaati(saat, dakika)),
    );
    return g.kimlik;
  }

  /// Kurar ve bu sırada yapılanları verir.
  Future<List<String>> kur({bool tazele = false}) async {
    telefon.islemler.clear();
    await kurucu.kur(tazele: tazele);
    return [...telefon.islemler];
  }

  void saat(int s, int d) => an = DateTime(2026, 12, 24, s, d);

  /// Saati ilerletir ve anı gelen bildirimleri gösterir.
  void gelsin(int s, int d) {
    saat(s, d);
    telefon.gelsin(an);
  }

  Future<GorevOzeti> gorev(String kimlik) async {
    final g = (await depo.gorev(kimlik).first)!;
    return (g.tarih, g.saat, g.hatirlatmalar);
  }

  test(
    'saatli görev üç kez kurulur; ikinci çalıştırma bir şey yapmaz',
    () async {
      final k = await ekle('Ayşe’yi ara', 15);
      await depo.ekle(const Cozum(ad: 'saatsiz', tarih: bugun));
      expect(await kur(), [
        'kur Ayşe’yi ara 15:00',
        'kur Ayşe’yi ara 15:10',
        'kur Ayşe’yi ara 16:00',
      ]);
      expect((await gorev(k)).$3, {0, 1, 2});
      expect(await kur(), isEmpty);
    },
  );

  // iPhone'da kapalı Mim'in hatırlatmasını bildirim eklentisi kurar; kaydını
  // Mim uyanınca yazar.
  test('eklentinin kurduğu, gelmiş de olsa bilinir', () async {
    final k = await ekle('ara', 15);
    await kur();
    await vt.delete(vt.hatirlatmalar).go();
    gelsin(15, 5);
    expect(await kur(), isEmpty);
    expect(telefon.ekranda, hasLength(1));
    expect((await gorev(k)).$3, {0, 1, 2});

    // Mim daha da geç uyanırsa yalnız sonuncusu kalır.
    await vt.delete(vt.hatirlatmalar).go();
    gelsin(15, 20);
    await kur();
    expect(telefon.ekranda, hasLength(1));
    expect((await gorev(k)).$3, {0, 1, 2});
  });

  test('ad veya saat değişince yenilenir', () async {
    final k = await ekle('ara', 15);
    await kur();
    await depo.guncelle(k, ad: 'Ayşe’yi ara');
    await kur();
    expect(telefon.liste, [
      'Ayşe’yi ara 15:00',
      'Ayşe’yi ara 15:10',
      'Ayşe’yi ara 16:00',
    ]);

    await depo.guncelle(k, zaman: (bugun, const GunSaati(18, 0)));
    await kur();
    expect(telefon.liste.first, 'Ayşe’yi ara 18:00');
    expect(telefon.kurulu, hasLength(3));
  });

  test(
    'tamamlanınca kurulular ve ekrandaki kalkar, geri alınca döner',
    () async {
      final k = await ekle('ara', 15);
      await kur();
      gelsin(15, 5);
      expect(telefon.ekranda, hasLength(1));

      final geri = await depo.tamamla(k);
      await kur();
      expect(telefon.kurulu, isEmpty);
      expect(telefon.ekranda, isEmpty);

      await geri!();
      await kur();
      expect(telefon.liste, ['ara 15:10', 'ara 16:00']);
      // 15:00 hatırlatması gelmişti; geri alınınca da öyle bilinir.
      expect((await gorev(k)).$3, {0, 1, 2});
    },
  );

  test('ekranda görevin yalnız son hatırlatması kalır', () async {
    await ekle('ara', 15);
    await kur();
    final [ilk, ikinci, _] = telefon.kurulu.keys.toList();
    gelsin(15, 0);
    await kur();
    expect(telefon.ekranda, {ilk});
    gelsin(15, 10);
    await kur();
    expect(telefon.ekranda, {ikinci});
  });

  test('sonraki hatırlatma kuruluysa öncekinin ömrü vardır', () async {
    await ekle('ara', 15);
    await kur();
    expect(
      [for (final b in telefon.kurulu.values) b.omur],
      [
        const Duration(minutes: 10, seconds: 5),
        const Duration(minutes: 50, seconds: 5),
        null,
      ],
    );
  });

  test('bildirim izni yoksa kurulmaz ve hatırlattı denmez', () async {
    final k = await ekle('ara', 15);
    telefon.ayarlar[Izin.bildirim] = false;
    expect(await kur(), isEmpty);
    expect((await gorev(k)).$3, isEmpty);

    telefon.ayarlar[Izin.bildirim] = true;
    await kur();
    expect(telefon.kurulu, hasLength(3));

    // İzin sonradan kapatılırsa kurulular da kalkar.
    telefon.ayarlar[Izin.bildirim] = false;
    await kur();
    expect(telefon.kurulu, isEmpty);
    expect((await gorev(k)).$3, isEmpty);
  });

  test('alarm izni yoksa yaklaşık kurulur, gelince kesin olur', () async {
    await ekle('ara', 15);
    telefon.ayarlar[Izin.alarm] = false;
    await kur();
    expect(telefon.kurulu, hasLength(3));
    for (final b in telefon.kurulu.values) {
      // Sonraki gecikebilir; önceki o gelmeden kalkmaz.
      expect((b.kesin, b.omur), (false, null));
    }

    telefon.ayarlar[Izin.alarm] = true;
    expect(await kur(), hasLength(3));
    expect(
      [for (final b in telefon.kurulu.values) b.kesin],
      [true, true, true],
    );
  });

  test('Rahatsız Etmeyin ayarı kurululara da uygulanır', () async {
    await ekle('ara', 15);
    await kur();
    await AyarDeposu(vt).yaz(Ayar.odaktaGoster, acik: true);
    await kur();
    expect(
      [for (final b in telefon.kurulu.values) b.odakta],
      [true, true, true],
    );
  });

  test('açılışta alarmlar, eşitlendikten sonra yeniden verilir', () async {
    await ekle('ara', 15);
    expect((await kur(tazele: true)).last, 'tazele');
    expect(await kur(tazele: true), ['tazele']);
    expect(await kur(), isEmpty);
  });

  test('telefon kapalıyken kaçanlardan yalnız sonuncusu bırakılır', () async {
    await ekle('ara', 15);
    final biten = await ekle('biten', 15, 1);
    await kur();
    final [_, ikinci, sonuncu] = [
      for (final b in telefon.kurulu.values)
        if (b.baslik == 'ara') b.no,
    ];
    await depo.tamamla(biten);
    // Telefon 15:30'da açıldı; kurulu listede hepsi duruyor.
    saat(15, 30);
    await kur(tazele: true);
    expect(telefon.kurulu.keys, unorderedEquals([ikinci, sonuncu]));

    // Bir gün geçtiyse hiçbiri.
    an = DateTime(2026, 12, 25, 16, 1);
    await kur(tazele: true);
    expect(telefon.kurulu, isEmpty);
    expect(await vt.select(vt.hatirlatmalar).get(), isEmpty);
  });

  test('deneme bildirimine dokunulmaz', () async {
    await telefon.kur(Bildirim.deneme(an, kesin: true, odakta: false));
    await kur();
    expect(telefon.kurulu.keys, [denemeBildirimi]);
  });

  test('sığmayan varsa “Mim’i bir kez aç” kurulur, sığınca kalkar', () async {
    telefon = SahteTelefon(kapasite: 1);
    kurucu = HatirlatmaKurucu(vt, depo, telefon, simdi: () => an);
    final a = await depo.ekle(
      const Cozum(ad: 'uzak', tarih: Gun(2026, 12, 28), saat: GunSaati(9, 0)),
    );
    await kur();
    final uyari = telefon.kurulu[uygulamayiAcBildirimi]!;
    expect(
      (uyari.baslik, uyari.govde),
      ('Mim’i bir kez aç', 'Sonraki hatırlatmalar ancak o zaman kurulabilir.'),
    );
    expect(uyari.an, DateTime(2026, 12, 27, 12));

    await depo.sil(a.kimlik);
    await kur();
    expect(telefon.kurulu, isEmpty);
  });

  test('bir bildirim kurulamazsa ötekiler kurulur, metin sızmaz', () async {
    final k = await ekle('gizli', 15);
    await kur();
    final ilk = telefon.kurulu.keys.first;
    telefon.kurulu.clear();
    telefon.bozuk.add(ilk);

    final hatalar = <FlutterErrorDetails>[];
    final eski = FlutterError.onError;
    FlutterError.onError = hatalar.add;
    expect(await kurucu.kur(), isFalse);
    FlutterError.onError = eski;

    expect(telefon.kurulu, hasLength(2));
    expect('${hatalar.single.exception}', 'TelefonHatasi(StateError, kodsuz)');
    // Kurulamayan, hatırlatacak diye bilinmez.
    expect((await gorev(k)).$3, {1, 2});
    telefon.bozuk.clear();
    expect(await kurucu.kur(), isTrue);
  });

  test('çalışırken gelen istekler tek turda birleşir', () async {
    final ilk = kurucu.kur();
    await ekle('ara', 15);
    await Future.wait([ilk, kurucu.kur(), kurucu.kur()]);
    expect(telefon.kurulu, hasLength(3));
    expect(telefon.islemler, hasLength(3));
  });

  test('bildirimin verisinde görevin adı yoktur', () async {
    await ekle('gizli iş', 15);
    await kur();
    for (final b in telefon.kurulu.values) {
      expect(b.veri, isNot(contains('gizli')));
      expect(yanitCoz(b.veri, 'yarin'), (
        tur: BildirimTuru.gorev,
        gorev: 'k1',
        eylem: BildirimEylemi.yarin,
      ));
      expect(yanitCoz(b.veri, null)?.eylem, isNull);
    }
    expect(yanitCoz('bozuk', null), isNull);
    expect(yanitCoz(null, null), isNull);
  });

  group('bildirim düğmesi', () {
    Future<void> bas(String k, BildirimEylemi e) async {
      await eylemiUygula(depo, (tur: BildirimTuru.gorev, gorev: k, eylem: e));
      await kur();
    }

    test('Tamamla bitirir ve kalan hatırlatmaları kaldırır', () async {
      final k = await ekle('ara', 15);
      await kur();
      gelsin(15, 0);
      await bas(k, BildirimEylemi.tamamla);
      expect(telefon.kurulu, isEmpty);
      expect((await depo.bugun(an).first).siradaki, isNull);
    });

    test('1 saat, şu andan bir saat sonraya alır', () async {
      final k = await ekle('ara', 15);
      await kur();
      gelsin(15, 7);
      await bas(k, BildirimEylemi.birSaat);
      expect(telefon.liste, ['ara 16:07', 'ara 16:17', 'ara 17:07']);
      expect(telefon.ekranda, isEmpty);
    });

    test('Yarın, ertesi gün aynı saate alır', () async {
      final k = await ekle('ara', 15);
      await kur();
      gelsin(15, 7);
      await bas(k, BildirimEylemi.yarin);
      final g = await gorev(k);
      expect((g.$1, g.$2), (const Gun(2026, 12, 25), const GunSaati(15, 0)));
      expect(telefon.kurulu.values.first.an, DateTime(2026, 12, 25, 15));
    });

    test('bitmiş veya silinmiş görevi değiştirmez', () async {
      final biten = await ekle('biten', 15);
      final silinen = await ekle('silinen', 15);
      await depo.tamamla(biten);
      await depo.sil(silinen);
      final once = await vt.select(vt.gorevler).get();
      for (final k in [biten, silinen, 'olmayan']) {
        for (final e in BildirimEylemi.values) {
          await bas(k, e);
        }
      }
      expect(await vt.select(vt.gorevler).get(), once);
    });
  });

  group('tekrarlayan görev', () {
    const dokuz = GunSaati(9, 0);

    /// Günlük görevi 24 Aralık 08:00'de kurar.
    Future<String> gunluk({Tekrar tekrar = const GunlukTekrar()}) async {
      saat(8, 0);
      final g = await depo.ekle(
        Cozum(ad: 'ilaç', tarih: bugun, saat: dokuz, tekrar: tekrar),
      );
      await kur();
      return g.kimlik;
    }

    /// Kurulu görev bildirimleri: "24 09:00".
    List<String> kurulu() => ([
      for (final b in telefon.kurulu.values)
        if (b.tur == BildirimTuru.gorev) b.an,
    ]..sort()).map((a) => a.toIso8601String().substring(8, 16)).toList();
    List<String> uc(int gun, [String saat = '09']) => [
      '${gun}T$saat:00',
      '${gun}T$saat:10',
      '${gun}T${saat == '09' ? '10' : '11'}:00',
    ];

    Future<GorevKaydi> acik() async => [
      for (final g in await vt.select(vt.gorevler).get())
        if (g.tamamlanma == null) g,
    ].single;

    Future<void> bas(BildirimEylemi e) async {
      final k = (await acik()).kimlik;
      await eylemiUygula(depo, (tur: BildirimTuru.gorev, gorev: k, eylem: e));
      await kur();
    }

    test('sonraki üç zamanı üçer kez kurulur', () async {
      await gunluk();
      expect(kurulu(), [...uc(24), ...uc(25), ...uc(26)]);
      expect(await kur(), isEmpty);
    });

    test('“bitince” seferi bitmeden yalnız kendisi', () async {
      await gunluk(tekrar: const BitinceTekrar(TekrarBirimi.gun, 3));
      expect(kurulu(), uc(24));
      gelsin(9, 5);
      await bas(BildirimEylemi.tamamla);
      expect(kurulu(), uc(27));
      expect(telefon.kurulu.containsKey(uygulamayiAcBildirimi), isFalse);
    });

    test('dördüncü zamandan önceki gün “Mim’i bir kez aç”', () async {
      await gunluk();
      expect(
        telefon.kurulu[uygulamayiAcBildirimi]!.an,
        DateTime(2026, 12, 26, 12),
      );
    });

    test('hatırlatmalar yeniden kurulunca o uyarı kalkar', () async {
      final k = await gunluk();
      an = DateTime(2026, 12, 26, 13);
      telefon.gelsin(an);
      expect(telefon.ekranda, contains(uygulamayiAcBildirimi));
      await kur();
      expect(telefon.ekranda, isNot(contains(uygulamayiAcBildirimi)));
      expect(telefon.kurulu[uygulamayiAcBildirimi], isNotNull);

      // Eskisi ekrandayken yenisi de kuruluysa yalnız eskisi gider.
      telefon.ekranda.add(uygulamayiAcBildirimi);
      await kur();
      expect(telefon.ekranda, isNot(contains(uygulamayiAcBildirimi)));
      expect(telefon.kurulu[uygulamayiAcBildirimi], isNotNull);
      await depo.sil(k);
      await kur();
      expect(telefon.kurulu, isEmpty);
    });

    test('Tamamla bitirir ve sonraki tekrarı kurar', () async {
      final k = await gunluk();
      gelsin(9, 0);
      await bas(BildirimEylemi.tamamla);
      expect((await acik()).kimlik, isNot(k));
      expect(kurulu(), [...uc(25), ...uc(26), ...uc(27)]);
      expect(telefon.ekranda, isEmpty);
    });

    test('1 saat yalnız o seferi kaydırır', () async {
      await gunluk();
      gelsin(9, 0);
      await bas(BildirimEylemi.birSaat);
      expect(kurulu(), [...uc(24, '10'), ...uc(25), ...uc(26)]);
      gelsin(10, 0);
      await bas(BildirimEylemi.tamamla);
      expect(kurulu().take(3), uc(25));
    });

    test('Yarın, ertesi günün seferiyle çakışmaz', () async {
      await gunluk();
      gelsin(9, 0);
      await bas(BildirimEylemi.yarin);
      expect(kurulu(), [...uc(25), ...uc(26), ...uc(27)]);
    });

    test('dünkü bitmeden bugünkü hatırlatırsa görev onu bekler', () async {
      final k = await gunluk();
      an = DateTime(2026, 12, 25, 9, 5);
      telefon.gelsin(an);

      // Uygulama açılmadan önce kurulanlardan okunur.
      final l = await depo.bugun(an).first;
      expect((l.siradaki!.kimlik, l.neden), (k, SiradakiNeden.bekliyor));
      final hal = hatirlatmaHali(l.siradaki!, an)!;
      expect(hal.son, DateTime(2026, 12, 25, 9));
      expect(hal.sonraki, DateTime(2026, 12, 25, 9, 10));

      // Dünkü bildirim kalkar, bugünküler kurulu kalır.
      await kur();
      expect(telefon.ekranda, hasLength(1));
      expect(kurulu(), [
        '25T09:10',
        '25T10:00',
        ...uc(26),
        ...uc(27),
        ...uc(28),
      ]);

      an = DateTime(2026, 12, 25, 10);
      final s = await depo.bugun(an).first;
      expect(s.neden, SiradakiNeden.geciken);
    });

    test('serinin saati değişince eskisi sayılmaz', () async {
      final k = await gunluk();
      an = DateTime(2026, 12, 25, 9, 5);
      telefon.gelsin(an);
      await depo.guncelle(k, zaman: (bugun, const GunSaati(12, 0)));
      expect((await depo.bugun(an).first).neden, SiradakiNeden.geciken);
      await kur();
      expect(telefon.ekranda, isEmpty);
      expect(kurulu().take(3), ['25T12:00', '25T12:10', '25T13:00']);
    });

    test('geri alınınca yeni seferin bildirimi kalmaz', () async {
      final k = await gunluk();
      final geri = await depo.tamamla(k);
      await kur();
      await geri!();
      await kur();
      expect({for (final b in telefon.kurulu.values) ?b.gorev}, {k});
      expect(kurulu(), [...uc(24), ...uc(25), ...uc(26)]);
    });

    test('kurulurken geri alınsa da yeni seferin bildirimi kalmaz', () async {
      final k = await gunluk();
      final geri = await depo.tamamla(k);
      late Future<void> sonra;
      telefon.kurulurken = () async {
        await geri!();
        // Görev değişince bekçi yeniden kurdurur.
        sonra = kurucu.kur();
      };
      await kurucu.kur();
      await sonra;
      expect({for (final b in telefon.kurulu.values) ?b.gorev}, {k});
      expect(kurulu(), [...uc(24), ...uc(25), ...uc(26)]);
    });

    test('silinince hiçbir zamanı kurulu kalmaz', () async {
      final k = await gunluk();
      await depo.sil(k);
      await kur();
      expect(telefon.kurulu, isEmpty);
    });

    test('iPhone’da 30 günlük görevle sınır aşılmaz', () async {
      saat(8, 0);
      telefon = SahteTelefon(kapasite: 54);
      kurucu = HatirlatmaKurucu(vt, depo, telefon, simdi: () => an);
      for (var i = 0; i < 30; i++) {
        await depo.ekle(
          Cozum(
            ad: 'g$i',
            tarih: bugun,
            saat: GunSaati(9, i),
            tekrar: const GunlukTekrar(),
          ),
        );
      }
      await kur();
      expect(kurulu(), hasLength(54));
      expect(kurulu().where((z) => z.startsWith('24T09')), hasLength(30));
      expect(telefon.kurulu, hasLength(55));
    });
  });
}

typedef GorevOzeti = (Gun?, GunSaati?, Set<int>);
