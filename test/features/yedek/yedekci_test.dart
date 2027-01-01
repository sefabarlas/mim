import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';

import '../../yardimci/ornek_veri.dart';
import '../../yardimci/sahte_yedek.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late DateTime simdi;
  late Veritabani vt;
  late SahteYedekKlasoru klasor;
  late Yedekci yedekci;
  late int yuklenen;

  Yedekci kur() => Yedekci(
    vt,
    klasor,
    simdi: () => simdi,
    surum: '0.7.0',
    onceEsitle: () async => true,
    yuklendi: () async => yuklenen++,
  );

  setUp(() {
    simdi = DateTime(2026, 12, 24, 3, 10);
    vt = Veritabani(NativeDatabase.memory());
    klasor = SahteYedekKlasoru();
    yuklenen = 0;
    yedekci = kur();
  });
  tearDown(() => vt.close());

  Future<YedekDurumu> durum() => yedekci.durum().first;

  /// Başka bir andan kalma, içi boş yedek.
  List<int> yedek(DateTime an, {YedekTuru tur = YedekTuru.gunluk}) =>
      utf8.encode(
        yedekYaz(
          {
            for (final t in [
              'liste',
              'etiket',
              'gorev',
              'alt_gorev',
              'gorev_etiket',
              'ayar',
            ])
              t: const [],
          },
          tur: tur,
          an: an,
          surum: '0.7.0',
        ),
      );

  Matcher ariza(YedekAriza a) =>
      throwsA(isA<YedekAlinamadi>().having((h) => h.ariza, 'arıza', a));

  group('günlük yedek', () {
    test('klasör seçilince hemen, sonra günde bir kez alınır', () async {
      expect(await yedekci.klasorSec(), isTrue);
      expect(klasor.adlar, ['mim-gunluk-2026-12-24-031000.json']);

      simdi = DateTime(2026, 12, 24, 23, 59);
      await yedekci.gunlukAl();
      expect(klasor.adlar, hasLength(1));

      simdi = DateTime(2026, 12, 25, 0, 1);
      // Uygulama bu arada kapanıp açılmış olabilir.
      yedekci = kur();
      await yedekci.gunlukAl();
      expect(klasor.adlar.last, 'mim-gunluk-2026-12-25-000100.json');
      expect(klasor.adlar, hasLength(2));
      final d = await durum();
      expect((d.son, d.ariza), (simdi, null));
    });

    test('aynı anda iki kez istenirse bir kez alınır', () async {
      await yedekci.klasorSec();
      simdi = DateTime(2026, 12, 25, 8);
      await Future.wait([yedekci.gunlukAl(), yedekci.gunlukAl()]);
      expect(klasor.adlar, hasLength(2));
    });

    test('elle alınan günlüğün yerini tutmaz', () async {
      await yedekci.klasorSec();
      simdi = DateTime(2026, 12, 25, 8);
      await yedekci.elleAl();
      await yedekci.gunlukAl();
      expect(klasor.adlar, [
        'mim-elle-2026-12-25-080000.json',
        'mim-gunluk-2026-12-24-031000.json',
        'mim-gunluk-2026-12-25-080000.json',
      ]);
    });

    test('kapalıyken alınmaz; açılınca alınır', () async {
      final ayarlar = AyarDeposu(vt);
      await ayarlar.yaz(Ayar.gunlukYedek, acik: false);
      await yedekci.klasorSec();
      expect(klasor.adlar, isEmpty);
      expect((await durum()).gunluk, isFalse);
      await ayarlar.yaz(Ayar.gunlukYedek, acik: true);
      await yedekci.gunlukAl();
      expect(klasor.adlar, hasLength(1));
    });

    test('Android’de klasör seçilmeden denenmez, hata da sayılmaz', () async {
      await yedekci.gunlukAl();
      expect(klasor.islemler, isEmpty);
      final d = await durum();
      expect((d.yeriVar, d.son, d.ariza), (false, null, null));
    });

    test('iPhone’da klasör seçilmez, yeri bellidir', () async {
      klasor = SahteYedekKlasoru(secilir: false);
      yedekci = kur();
      await yedekci.gunlukAl();
      expect(klasor.adlar, ['mim-gunluk-2026-12-24-031000.json']);
      expect((await durum()).yeriVar, isTrue);
    });

    test('klasör seçmekten vazgeçilince eskisi durur', () async {
      await yedekci.klasorSec();
      klasor.secilecek = null;
      expect(await yedekci.klasorSec(), isFalse);
      final d = await durum();
      expect((d.klasor, d.klasorAdi), ('content://mim', 'Belgeler/Mim'));
    });

    test('yeni klasöre o gün yeniden alınır', () async {
      await yedekci.klasorSec();
      klasor.klasorler['content://yeni'] = {};
      klasor.secilecek = (adres: 'content://yeni', ad: 'Yeni');
      await yedekci.klasorSec();
      expect(klasor.klasorler['content://yeni'], hasLength(1));
      expect(klasor.adlar, hasLength(1));
    });
  });

  group('temizlik', () {
    setUp(() async {
      await yedekci.klasorSec();
      klasor
        ..klasorler['content://mim']!.clear()
        ..islemler.clear();
    });

    Future<void> gunler(int n) async {
      for (var i = 1; i <= n; i++) {
        simdi = DateTime(2026, 12, 24 + i, 8);
        await yedekci.gunlukAl();
      }
    }

    test('son 14 günlük yedek kalır, en eskisi silinir', () async {
      await gunler(14);
      expect(klasor.adlar, hasLength(14));
      expect(klasor.islemler.where((i) => i.startsWith('sil')), isEmpty);
      simdi = DateTime(2027, 1, 8, 8);
      await yedekci.gunlukAl();
      expect(klasor.adlar, hasLength(14));
      expect(klasor.islemler.where((i) => i.startsWith('sil')), [
        'sil mim-gunluk-2026-12-25-080000.json',
      ]);
    });

    test('klasördeki başka hiçbir dosyaya dokunmaz', () async {
      final eski = DateTime(2020);
      final baskalari = <String, List<int>>{
        // Mim'in yazdığı ama günlük olmayanlar.
        yedekAdi(YedekTuru.elle, eski): yedek(eski, tur: YedekTuru.elle),
        yedekAdi(YedekTuru.yuklemeOncesi, eski): yedek(
          eski,
          tur: YedekTuru.yuklemeOncesi,
        ),
        // Kopyalar ve adı değiştirilenler.
        'mim-gunluk-2020-01-01-000000 (1).json': yedek(eski),
        'mim-gunluk-2020-01-01-000000.json.bak': yedek(eski),
        'sakla mim-gunluk-2020-01-01-000000.json': yedek(eski),
        // Adı tıpatıp günlük yedek, içi değil.
        'mim-gunluk-2020-01-02-000000.json': utf8.encode('{"not": "benim"}'),
        'mim-gunluk-2020-01-03-000000.json': const [],
        'mim-gunluk-2020-01-04-000000.json': yedek(eski, tur: YedekTuru.elle),
        // Kullanıcının dosyaları.
        'fatura.pdf': const [1, 2, 3],
        'mim-notlarim.json': utf8.encode('{}'),
        'a.json': const [],
      };
      for (final MapEntry(key: ad, :value) in baskalari.entries) {
        klasor.koy(ad, value);
      }
      await gunler(30);

      final icerik = klasor.klasorler['content://mim']!;
      for (final MapEntry(key: ad, :value) in baskalari.entries) {
        expect(icerik[ad], value, reason: ad);
      }
      expect(icerik, hasLength(baskalari.length + 14));
      expect(
        klasor.islemler.where((i) => i.startsWith('sil')),
        everyElement(
          matches(r'^sil mim-gunluk-202[67]-\d\d-\d\d-080000\.json$'),
        ),
      );
    });

    test('telefonun saati geri alınınca yeni yazılan silinmez', () async {
      await gunler(14);
      simdi = DateTime(2026, 6, 1, 8);
      await yedekci.gunlukAl();
      expect(klasor.adlar, contains('mim-gunluk-2026-06-01-080000.json'));
      expect(klasor.adlar, hasLength(14));
    });

    test('elle alınan ve yükleme öncesi alınan temizlemez', () async {
      for (var i = 0; i < 20; i++) {
        final an = DateTime(2026, 1, 1 + i);
        klasor.koy(yedekAdi(YedekTuru.gunluk, an), yedek(an));
      }
      await yedekci.elleAl();
      expect(klasor.adlar, hasLength(21));
    });

    test('eski dosya silinemezse yedek yine de alınmış sayılır', () async {
      await gunler(14);
      klasor.silinemez = true;
      simdi = DateTime(2027, 1, 8, 8);
      await yedekci.gunlukAl();
      final d = await durum();
      expect((d.son, d.ariza), (simdi, null));
      expect(klasor.adlar, hasLength(15));
    });
  });

  group('alınamayan yedek', () {
    setUp(() => yedekci.klasorSec());

    test('ulaşılamayan klasör yazılır, son yedeğin anı durur, sonraki '
        'başarıda kalkar', () async {
      final ilk = simdi;
      klasor.kopuk = true;
      simdi = DateTime(2026, 12, 25, 8);
      await yedekci.gunlukAl();
      var d = await durum();
      expect((d.ariza, d.son), (YedekAriza.klasor, ilk));

      klasor.kopuk = false;
      simdi = DateTime(2026, 12, 25, 9);
      await yedekci.gunlukAl();
      d = await durum();
      expect((d.ariza, d.son), (null, simdi));
    });

    test('yazılamayınca neden yazma arızasıdır', () async {
      klasor.dolu = true;
      await expectLater(yedekci.elleAl(), ariza(YedekAriza.yazma));
      expect((await durum()).ariza, YedekAriza.yazma);
    });

    test('yarım yazılan yedek alınmamış sayılır ve silinir', () async {
      final once = klasor.adlar;
      klasor.yarim = 100;
      simdi = DateTime(2026, 12, 25, 8);
      await yedekci.gunlukAl();
      expect((await durum()).ariza, YedekAriza.yazma);
      expect(klasor.adlar, once);
    });

    test('yarım yazılınca eski yedekler silinmez', () async {
      for (var i = 0; i < 13; i++) {
        final an = DateTime(2026, 12, 1 + i);
        klasor.koy(yedekAdi(YedekTuru.gunluk, an), yedek(an));
      }
      final once = klasor.adlar;
      expect(once, hasLength(14));
      klasor.yarim = 100;
      simdi = DateTime(2026, 12, 25, 8);
      await yedekci.gunlukAl();
      expect(klasor.adlar, once);
    });

    test('klasör yeniden seçilince arıza kalkar', () async {
      klasor.kopuk = true;
      simdi = DateTime(2026, 12, 25, 8);
      await yedekci.gunlukAl();
      klasor.kopuk = false;
      await yedekci.klasorSec();
      expect((await durum()).ariza, isNull);
    });
  });

  group('yedekler', () {
    test('yeniden eskiye; Mim yedeği olmayan görünmez', () async {
      await yedekci.klasorSec();
      final eski = DateTime(2026, 12, 20, 4);
      klasor
        ..koy('mim-elle-kopya.json', yedek(eski, tur: YedekTuru.elle))
        ..koy('mim-sahte.json', utf8.encode('{}'))
        ..koy('fatura.pdf', const [1]);
      expect(
        [
          for (final y in await yedekci.yedekler())
            (y.ozet.tur, y.ozet.an.toLocal()),
        ],
        [(YedekTuru.gunluk, simdi), (YedekTuru.elle, eski)],
      );
    });

    test('klasör yokken boş, ulaşılamayınca hatadır', () async {
      expect(await yedekci.yedekler(), isEmpty);
      await yedekci.klasorSec();
      klasor.kopuk = true;
      await expectLater(yedekci.yedekler(), throwsA(isA<KlasorHatasi>()));
    });
  });

  group('yükleme', () {
    late YedekVerisi eski;
    setUp(() async {
      await ornekVeriYaz(vt);
      await yedekci.klasorSec();
      eski = await yedekVerisiOku(vt);
      await testDeposu(vt, () => simdi).guncelle('g-plan', ad: 'değişti');
      simdi = DateTime(2026, 12, 24, 15);
    });

    Future<YuklenecekYedek> ilk() async =>
        await yedekci.ac((await yedekci.yedekler()).last.kimlik);

    test(
      'önce şimdiki veriyi yedekler, sonra yükler; o yedekle geri dönülür',
      () async {
        final onceki = await yedekVerisiOku(vt);
        final y = await ilk();
        expect((y.ozet.gorev, y.ozet.liste, y.ozet.etiket), (4, 2, 2));
        expect(
          await yedekVerisiOku(vt),
          onceki,
          reason: 'açmak yüklemek değil',
        );

        await yedekci.yukle(y);
        expect(await yedekVerisiOku(vt), kisiselHali(eski));
        expect(yuklenen, 1);
        expect(klasor.adlar.last, 'mim-yukleme-oncesi-2026-12-24-150000.json');

        final donus = (await yedekci.yedekler()).firstWhere(
          (y) => y.ozet.tur == YedekTuru.yuklemeOncesi,
        );
        simdi = DateTime(2026, 12, 24, 15, 1);
        await yedekci.yukle(await yedekci.ac(donus.kimlik));
        expect(await yedekVerisiOku(vt), kisiselHali(onceki));
      },
    );

    test('şimdiki veri yedeklenemezse yükleme başlamaz', () async {
      final y = await ilk();
      final once = await butunSatirlar(vt);
      for (final (boz, neden) in [
        (() => klasor.kopuk = true, YedekAriza.klasor),
        (() => klasor.dolu = true, YedekAriza.yazma),
        (() => klasor.yarim = 200, YedekAriza.yazma),
      ]) {
        klasor
          ..kopuk = false
          ..dolu = false;
        boz();
        await expectLater(yedekci.yukle(y), ariza(neden));
        final sonra = await butunSatirlar(vt);
        expect({...sonra}..remove('ayar'), {...once}..remove('ayar'));
        expect(yuklenen, 0);
      }
    });

    test('Android’de klasör seçilmeden yükleme başlamaz', () async {
      final y = await ilk();
      final once = await yedekVerisiOku(vt);
      await (vt.delete(
        vt.ayarlar,
      )..where((a) => a.ad.equals('yedekKlasoru'))).go();
      await expectLater(yedekci.yukle(y), throwsA(isA<YedekAlinamadi>()));
      expect(await yedekVerisiOku(vt), once);
    });

    test('bozuk dosya açılamaz ve veriye dokunmaz', () async {
      final once = await butunSatirlar(vt);
      final tam = await klasor.oku((await yedekci.yedekler()).last.kimlik);
      for (final (icerik, sorun) in [
        (tam.sublist(0, tam.length ~/ 2), YedekSorunu.bozuk),
        (const [0xFF, 0xD8], YedekSorunu.yabanci),
        (
          utf8.encode(utf8.decode(tam).replaceAll('hafta/2/1,3', 'hafta/x')),
          YedekSorunu.bozuk,
        ),
      ]) {
        klasor.secilenDosya = icerik;
        await expectLater(
          yedekci.dosyadanAc(),
          throwsA(isA<YedekHatasi>().having((h) => h.sorun, 'sorun', sorun)),
        );
      }
      expect(await butunSatirlar(vt), once);
    });

    test('dosyadan yükler; vazgeçilirse bir şey olmaz', () async {
      expect(await yedekci.dosyadanAc(), isNull);
      klasor.secilenDosya = yedek(DateTime(2026));
      await yedekci.yukle((await yedekci.dosyadanAc())!);
      expect(await vt.select(vt.gorevler).get(), isEmpty);
    });

    test('yükleme bu telefonun yedek ayarlarını değiştirmez', () async {
      final once = await durum();
      await yedekci.yukle(await ilk());
      final d = await durum();
      expect((d.klasor, d.klasorAdi), (once.klasor, once.klasorAdi));
      expect(d.son, simdi);
    });
  });

  test('yedekte görev metni durur, durumda ve hatada durmaz', () async {
    await yedekci.klasorSec();
    await testDeposu(vt, () => simdi).ekle(const Cozum(ad: 'gizli iş'));
    klasor.dolu = true;
    try {
      await yedekci.elleAl();
      fail('alındı');
    } on YedekAlinamadi catch (h) {
      expect('$h', isNot(contains('gizli')));
    }
  });
}
