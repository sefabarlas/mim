import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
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
  late AyarDeposu ayarlar;
  late SahteTelefon telefon;
  late HatirlatmaKurucu kurucu;

  void telefonKur([int kapasite = 390]) {
    telefon = SahteTelefon(kapasite: kapasite);
    kurucu = HatirlatmaKurucu(vt, depo, telefon, simdi: () => an);
  }

  setUp(() {
    // Perşembe, 07:00.
    an = DateTime(2026, 12, 24, 7);
    vt = Veritabani(NativeDatabase.memory());
    depo = testDeposu(vt, () => an);
    ayarlar = AyarDeposu(vt);
    telefonKur();
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad, {Gun? tarih, GunSaati? saat}) async =>
      (await depo.ekle(Cozum(ad: ad, tarih: tarih, saat: saat))).kimlik;

  Future<List<String>> kur({bool tazele = false}) async {
    telefon.islemler.clear();
    await kurucu.kur(tazele: tazele);
    return [...telefon.islemler];
  }

  /// Kurulu günlük bildirimler: "24 08:30 Bugün 1 işin var".
  List<String> gunlukler([BildirimTuru? tur]) => [
    for (final b in telefon.kurulu.values)
      if (tur == null ? b.tur.gunluk : b.tur == tur)
        [
          ...b.an.toIso8601String().substring(8, 16).split('T'),
          b.baslik,
        ].join(' '),
  ]..sort();

  int ozetNo(DateTime a) => ozetBildirimleri[a.weekday - 1];

  test('üçü de kurulur; ikinci çalıştırma bir şey yapmaz', () async {
    await ekle('kitap');
    await ekle('rapor', tarih: bugun);
    await kur();
    expect(gunlukler(), [
      '24 08:30 Bugün 1 işin var',
      '24 21:00 Aklında kalan bir şey var mı?',
      '25 08:30 Bugün 1 işin var',
      '26 08:30 Bugün 1 işin var',
      '27 08:30 Bugün 1 işin var',
      '27 19:00 1 işin tarihi yok',
      '28 08:30 Bugün 1 işin var',
      '29 08:30 Bugün 1 işin var',
      '30 08:30 Bugün 1 işin var',
    ]);
    expect(
      telefon.kurulu[uygulamayiAcBildirimi]!.an,
      DateTime(2026, 12, 30, 12),
    );
    expect(await kur(), isEmpty);
  });

  test('geldikten sonra akşam ve haftalık bakış yeniden kurulmaz', () async {
    await ekle('kitap');
    await kur();
    an = DateTime(2026, 12, 27, 19, 1);
    telefon.gelsin(an);
    expect(await kur(), isEmpty);
    expect(telefon.ekranda, {aksamBildirimi, haftalikBildirimi});
  });

  test('iş veya ayar değişince yalnız değişen yenilenir', () async {
    final k = await ekle('rapor', tarih: bugun);
    await ekle('liste', tarih: const Gun(2026, 12, 29));
    await kur();

    await depo.tamamla(k);
    final yapilan = await kur();
    expect(yapilan, isNot(contains(contains('Aklında kalan'))));
    expect(gunlukler(BildirimTuru.sabahOzeti), [
      '29 08:30 Bugün 1 işin var',
      '30 08:30 Bugün 1 işin var',
    ]);

    await ayarlar.saatYaz(SaatAyari.aksamSorusu, const GunSaati(20, 15));
    expect(await kur(), ['kur Aklında kalan bir şey var mı? 20:15']);
    await ayarlar.yaz(Ayar.aksamSorusu, acik: false);
    expect(await kur(), ['kaldır $aksamBildirimi']);
  });

  test('bildirim izni yoksa hiçbiri kurulmaz', () async {
    await ekle('kitap');
    await ekle('rapor', tarih: bugun);
    telefon.ayarlar[Izin.bildirim] = false;
    await kur();
    expect(telefon.kurulu, isEmpty);
  });

  for (final (kapasite, toplam) in [(390, 400), (54, 64)]) {
    test('dolu telefonda toplam $toplam; deneme beklerken de', () async {
      telefonKur(kapasite);
      await ekle('tarihsiz');
      for (var i = 0; i < 60; i++) {
        await depo.ekle(
          Cozum(
            ad: 'g$i',
            tarih: bugun,
            saat: GunSaati(9 + i ~/ 60, i % 60),
            tekrar: const GunlukTekrar(),
          ),
        );
      }
      await kur();
      expect(telefon.kurulu, hasLength(toplam));

      telefon.enCok = toplam;
      final deneme = an.add(const Duration(minutes: 1));
      await kurucu.denemeKur(deneme);
      expect(telefon.kurulu, hasLength(toplam));
      expect(telefon.kurulu[denemeBildirimi]!.an, deneme);
      expect(await kur(), isEmpty);

      await kurucu.denemeyiKaldir();
      expect(telefon.kurulu, hasLength(toplam));
      expect(telefon.kurulu.containsKey(denemeBildirimi), isFalse);
    });
  }

  test('adı gizle, kurulu hatırlatmalara ve özete uygulanır', () async {
    await ekle('Doktoru ara', tarih: bugun, saat: const GunSaati(15, 0));
    await kur();
    expect(telefon.kurulu.values.map((b) => b.baslik), contains('Doktoru ara'));

    await ayarlar.yaz(Ayar.adiGizle, acik: true);
    await kur();
    final gorevler = [
      for (final b in telefon.kurulu.values)
        if (b.tur == BildirimTuru.gorev) b,
    ];
    expect({for (final b in gorevler) b.baslik}, {'Bir hatırlatman var'});
    expect(gorevler, hasLength(3));
    for (final b in telefon.kurulu.values) {
      expect('${b.baslik} ${b.govde}', isNot(contains('Doktor')));
    }
  });

  test('günlük bildirimler Rahatsız Etmeyin’i delmez', () async {
    await ayarlar.yaz(Ayar.odaktaGoster, acik: true);
    await ekle('kitap');
    await ekle('rapor', tarih: bugun, saat: const GunSaati(15, 0));
    await kur();
    for (final b in telefon.kurulu.values) {
      if (b.tur.gunluk) expect(b.odakta, isFalse, reason: b.baslik);
      if (b.tur == BildirimTuru.gorev) expect(b.odakta, isTrue);
    }
  });

  group('sabah özeti', () {
    test(
      'telefon kapalıyken kaçan bugünkü durur, gelecek hafta ezmez',
      () async {
        await ekle('rapor', tarih: bugun);
        await kur();
        // Telefon 10:00'da açıldı; 08:30 özeti hâlâ kurulu.
        an = DateTime(2026, 12, 24, 10);
        expect(await kur(tazele: true), contains('tazele'));
        final no = ozetNo(an);
        expect(telefon.kurulu[no]!.an, DateTime(2026, 12, 24, 8, 30));
        // 31 Aralık'ın yeri dolu; uyarı ondan önce gelir.
        expect(
          telefon.kurulu[uygulamayiAcBildirimi]!.an,
          DateTime(2026, 12, 30, 12),
        );

        telefon.gelsin(an);
        await kur();
        expect(telefon.kurulu[no]!.an, DateTime(2026, 12, 31, 8, 30));
        expect(telefon.ekranda, {no});
      },
    );

    test('dünkü kaçan gelmez', () async {
      await ekle('rapor', tarih: bugun);
      await kur();
      an = DateTime(2026, 12, 25, 7);
      await kur(tazele: true);
      expect(
        telefon.kurulu[ozetNo(DateTime(2026, 12, 24))]!.an,
        DateTime(2026, 12, 31, 8, 30),
      );
    });

    test('dünkü ekrandan kalkar, kurulu olan durur', () async {
      await ekle('rapor', tarih: bugun);
      await kur();
      an = DateTime(2026, 12, 24, 9);
      telefon.gelsin(an);
      await kur();
      expect(telefon.ekranda, {ozetNo(an)});
      an = DateTime(2026, 12, 25, 7);
      await kur();
      expect(telefon.ekranda, isEmpty);
      expect(gunlukler(BildirimTuru.sabahOzeti), hasLength(7));
    });

    test('Mim açılınca ekrandaki ve kaçan kalkar', () async {
      await ekle('rapor', tarih: bugun);
      await kur();
      an = DateTime(2026, 12, 24, 10);
      await kurucu.acildi();
      await kur(tazele: true);
      expect(telefon.kurulu[ozetNo(an)]!.an, DateTime(2026, 12, 31, 8, 30));

      telefon.ekranda.addAll([ozetNo(an), uygulamayiAcBildirimi, 99]);
      await kurucu.acildi();
      expect(telefon.ekranda, {99});
      await kur();
      expect(gunlukler(BildirimTuru.sabahOzeti), hasLength(7));
    });
  });

  test('kaçan akşam sorusu sabah gelmez', () async {
    await kur();
    an = DateTime(2026, 12, 25, 7);
    await kur(tazele: true);
    expect(telefon.kurulu[aksamBildirimi]!.an, DateTime(2026, 12, 25, 21));
  });

  test('tarihsiz iş kalmayınca ekrandaki haftalık bakış kalkar', () async {
    final k = await ekle('kitap');
    await kur();
    an = DateTime(2026, 12, 27, 20);
    telefon.gelsin(an);
    await depo.sil(k);
    await kur();
    expect(telefon.ekranda, isNot(contains(haftalikBildirimi)));
    expect(telefon.kurulu, isNot(contains(haftalikBildirimi)));
  });
}
