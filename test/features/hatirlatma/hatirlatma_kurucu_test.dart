import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/ayar_deposu.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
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

  setUp(() {
    an = DateTime(2026, 12, 24, 14);
    vt = Veritabani(NativeDatabase.memory());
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
    await kur();
    FlutterError.onError = eski;

    expect(telefon.kurulu, hasLength(2));
    expect('${hatalar.single.exception}', 'BildirimHatasi(StateError, kodsuz)');
    // Kurulamayan, hatırlatacak diye bilinmez.
    expect((await gorev(k)).$3, {1, 2});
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
}

typedef GorevOzeti = (Gun?, GunSaati?, Set<int>);
