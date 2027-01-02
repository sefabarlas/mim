import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late DateTime an;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;

  setUp(() async {
    an = DateTime(2026, 12, 24, 14, 5);
    vt = bellekVeritabani();
    await ritimKapat(vt);
    depo = testDeposu(vt, () => an);
    telefon = SahteTelefon();
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad) async => (await depo.ekle(
    Cozum(ad: ad, tarih: const Gun(2026, 12, 24), saat: const GunSaati(15, 0)),
  )).kimlik;

  Future<void> ac(WidgetTester tester) =>
      mimAc(tester, vt: vt, simdi: () => an, telefon: telefon);

  group('widget’ın özeti', () {
    testWidgets('açılınca, görev ve ayar değişince yazılır', (tester) async {
      await ekle('ara');
      await ac(tester);
      expect(telefon.hizli.adlar, ['ara']);

      await tester.tap(find.bySemanticsLabel('Tamamla').first);
      await tester.pumpAndSettle();
      expect(telefon.hizli.adlar, isEmpty);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(telefon.hizli.adlar, ['ara']);

      expect(telefon.hizli.ozetler.last, contains('"gizli":false'));
      await AyarDeposu(vt).yaz(Ayar.adiGizle, acik: true);
      await tester.pumpAndSettle();
      expect(telefon.hizli.ozetler.last, contains('"gizli":true'));
    });

    testWidgets('kurulan hatırlatmanın saati gelince iş başa geçer', (
      tester,
    ) async {
      await depo.ekle(const Cozum(ad: 'eski', tarih: Gun(2026, 12, 23)));
      await ekle('ara');
      await ac(tester);
      final ozet =
          jsonDecode(telefon.hizli.ozetler.last) as Map<String, dynamic>;
      expect(
        [
          for (final k in (ozet['kareler'] as List).take(3))
            (((k as Map)['isler'] as List).first as Map)['ad'],
        ],
        ['eski', 'ara', 'eski'],
      );
    });

    testWidgets('mikrofon, telefon Türkçe tanıyorsa görünür', (tester) async {
      await ac(tester);
      expect(telefon.hizli.ozetler.last, contains('"ses":false'));

      telefon.ses.hal = SesDurumu.paketYok;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
      expect(telefon.hizli.ozetler.last, contains('"ses":true'));

      // Bir kez yanıt alınamadı diye mikrofon kaybolmaz.
      telefon.ses.hal = SesDurumu.bilinmiyor;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
      expect(telefon.hizli.ozetler.last, contains('"ses":true'));
      final kap = ProviderScope.containerOf(
        tester.element(find.byType(Navigator).first),
      );
      expect(kap.read(sesDurumuSaglayici).value, SesDurumu.paketYok);
    });

    testWidgets('içerik aynıysa yeniden yazılmaz', (tester) async {
      await ac(tester);
      final sayi = telefon.hizli.ozetler.length;
      an = an.add(const Duration(minutes: 3));
      [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
      expect(telefon.hizli.ozetler, hasLength(sayi));
    });

    testWidgets('yazılamaması hatırlatmaları durdurmaz ve adı sızdırmaz', (
      tester,
    ) async {
      final hatalar = <String>[];
      final eski = FlutterError.onError;
      FlutterError.onError = (h) => hatalar.add('${h.exception}');
      telefon.hizli.bozuk = true;
      await ekle('ara');
      await ac(tester);
      FlutterError.onError = eski;
      expect(telefon.kurulu, hasLength(3));
      expect(hatalar.toSet(), {'TelefonHatasi(StateError, kodsuz)'});
    });

    test('uygulama kapalıyken bildirimin düğmesi de yazar', () async {
      final k = await ekle('ara');
      await ekle('yaz');
      // Düğmenin motoru sesi bilemez; son bilinen kalır.
      await AyarDeposu(vt).yaz(Ayar.mikrofonVar, acik: true);
      final kap = ProviderContainer(
        overrides: [
          saatSaglayici.overrideWithValue(() => an),
          veritabaniSaglayici.overrideWithValue(vt),
          ...telefonla(telefon),
        ],
      );
      addTearDown(kap.dispose);
      await dugmeyiUygula(kap, (
        tur: BildirimTuru.gorev,
        gorev: k,
        eylem: BildirimEylemi.tamamla,
      ));
      expect(telefon.hizli.adlar, ['yaz']);
      expect(telefon.hizli.ozetler.last, contains('"ses":true'));
      expect(telefon.kurulu, hasLength(3));
      // Hesap yokken hiçbir yere gidilmez.
      expect(telefon.hizli.gonderme, 0);
    });

    test('hesaptaki telefonda düğme, yapılanı hemen göndertir', () async {
      final k = await ekle('ara');
      await vt
          .into(vt.hesaplar)
          .insert(HesaplarCompanion.insert(cihaz: 'c', alan: 'a', nesil: 'n'));
      final kap = ProviderContainer(
        overrides: [
          saatSaglayici.overrideWithValue(() => an),
          veritabaniSaglayici.overrideWithValue(vt),
          ...telefonla(telefon),
        ],
      );
      addTearDown(kap.dispose);
      await dugmeyiUygula(kap, (
        tur: BildirimTuru.gorev,
        gorev: k,
        eylem: BildirimEylemi.tamamla,
      ));
      expect(telefon.hizli.gonderme, 1);
      expect(telefon.kurulu, isEmpty);
    });

    test('gönderme istenemese de biten iş susar', () async {
      final hatalar = <String>[];
      final eski = FlutterError.onError;
      FlutterError.onError = (h) => hatalar.add('${h.exception}');
      addTearDown(() => FlutterError.onError = eski);
      final k = await ekle('ara');
      await vt
          .into(vt.hesaplar)
          .insert(HesaplarCompanion.insert(cihaz: 'c', alan: 'a', nesil: 'n'));
      final kap = ProviderContainer(
        overrides: [
          saatSaglayici.overrideWithValue(() => an),
          veritabaniSaglayici.overrideWithValue(vt),
          ...telefonla(telefon),
        ],
      );
      addTearDown(kap.dispose);
      await kap.read(telefonEsitleyiciSaglayici).esitle();
      expect(telefon.kurulu, hasLength(3));
      telefon.hizli.gondermeBozuk = true;
      await dugmeyiUygula(kap, (
        tur: BildirimTuru.gorev,
        gorev: k,
        eylem: BildirimEylemi.tamamla,
      ));
      FlutterError.onError = eski;
      expect(telefon.kurulu, isEmpty);
      expect(hatalar, ['TelefonHatasi(StateError, kodsuz)']);
    });
  });

  group('istek', () {
    final yazma = find.byType(HizliEkleme);
    final bugun = find.text('24 Aralık Perşembe');

    testWidgets('“yaz” uygulama kapalıyken yazma alanını klavyesiyle açar', (
      tester,
    ) async {
      telefon.hizli.bekleyen = 'yaz';
      await ac(tester);
      expect(yazma, findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);
      // İstek bir kez karşılanır.
      expect(telefon.hizli.bekleyen, isNull);
    });

    testWidgets(
      '“yaz” açık uygulamada ekranların üstüne açılır, taslak durur',
      (tester) async {
        final k = await ekle('ara');
        await ac(tester);
        telefon.hizli.iste('gorev/$k');
        await tester.pumpAndSettle();
        expect(tester.widget<GorevEkrani>(find.byType(GorevEkrani)).kimlik, k);

        telefon.hizli.iste('yaz');
        await tester.pumpAndSettle();
        expect(find.byType(GorevEkrani), findsNothing);
        expect(yazma, findsOneWidget);

        await tester.enterText(find.byType(TextField), 'yarım kalan');
        telefon.hizli.iste('yaz');
        await tester.pumpAndSettle();
        expect(yazma, findsOneWidget);
        expect(find.text('yarım kalan'), findsOneWidget);
      },
    );

    group('“sesle”', () {
      setUp(() => telefon.ses.hal = SesDurumu.hazir);

      testWidgets('uygulama kapalıyken dinleyerek açar, bir kez karşılanır', (
        tester,
      ) async {
        telefon.hizli.bekleyen = 'sesle';
        await ac(tester);
        expect(find.text('Dinliyorum'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
        expect(telefon.ses.baslayan, 1);
        expect(telefon.hizli.bekleyen, isNull);

        telefon.ses.bit(SesSonu.duyulmadi);
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(200, 5));
        await tester.pumpAndSettle();
        // Sonraki + klavyeyle açılır.
        await tester.tap(find.byType(EkleDugmesi));
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);
        expect(telefon.ses.baslayan, 1);
      });

      testWidgets('açık uygulamada ekranların üstünde dinler', (tester) async {
        final k = await ekle('ara');
        await ac(tester);
        telefon.hizli.iste('gorev/$k');
        await tester.pumpAndSettle();
        telefon.hizli.iste('sesle');
        await tester.pumpAndSettle();
        expect(find.byType(GorevEkrani), findsNothing);
        expect(find.text('Dinliyorum'), findsOneWidget);

        // Dinlerken yeniden istenirse baştan, tek dinleme olur.
        telefon.hizli.iste('sesle');
        await tester.pumpAndSettle();
        expect(find.text('Dinliyorum'), findsOneWidget);
        expect(telefon.ses.dinliyor, isTrue);
        telefon.ses.bit(SesSonu.duyulmadi);
        await tester.pumpAndSettle();
      });

      testWidgets('yarım kalan yazının üstüne dinlemez', (tester) async {
        await ac(tester);
        telefon.hizli.iste('yaz');
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'yarım kalan');
        telefon.hizli.iste('sesle');
        await tester.pumpAndSettle();
        expect(find.text('yarım kalan'), findsOneWidget);
        expect(find.text('Yarım kalan görevin duruyor.'), findsOneWidget);
        expect(telefon.ses.baslayan, 0);
      });

      testWidgets('telefon Türkçe tanımıyorsa klavyeyle açar', (tester) async {
        telefon.ses.hal = SesDurumu.yok;
        telefon.hizli.bekleyen = 'sesle';
        await ac(tester);
        expect(yazma, findsOneWidget);
        expect(tester.testTextInput.isVisible, isTrue);
      });
    });

    testWidgets('“görev” bildirimden açılmış gibi davranmaz', (tester) async {
      telefon.hizli.bekleyen = 'gorev/${await ekle('ara')}';
      await ac(tester);
      final ekran = tester.widget<GorevEkrani>(find.byType(GorevEkrani));
      expect(ekran.bildirimden, isFalse);
    });

    testWidgets('silinmiş görev ve tanınmayan istek Bugün’ü açar', (
      tester,
    ) async {
      final k = await ekle('ara');
      await depo.sil(k);
      await ac(tester);
      await tester.tap(find.byType(EkleDugmesi));
      await tester.pumpAndSettle();
      for (final istek in ['gorev/$k', 'bugun', 'baska']) {
        telefon.hizli.iste(istek);
        await tester.pumpAndSettle();
        expect(bugun, findsOneWidget);
        expect(yazma, findsNothing);
        expect(find.byType(GorevEkrani), findsNothing);
      }
    });
  });

  test('Android’de özet, uygulamanın klasörüne bütün olarak yazılır', () async {
    final kok = Directory.systemTemp.createTempSync('mim');
    addTearDown(() => kok.deleteSync(recursive: true));
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => kok.path,
        );
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await const TelefonHizliErisimi().ozetYaz('bir');
    await const TelefonHizliErisimi().ozetYaz('iki');
    final dosyalar = Directory('${kok.path}/widget').listSync();
    expect(dosyalar.single.path, endsWith('/widget/ozet.json'));
    expect(File(dosyalar.single.path).readAsStringSync(), 'iki');
  });
}
