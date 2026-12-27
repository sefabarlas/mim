import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../../yardimci/sahte_ses.dart';
import '../../../yardimci/sahte_telefon.dart';
import '../../../yardimci/uygulama.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);
  late Veritabani vt;
  late SahteTelefon telefon;
  late SahteSes ses;
  late List<String> titresimler;

  setUp(() async {
    vt = bellekVeritabani();
    await kontrolGorulsun(vt);
    telefon = SahteTelefon();
    ses = telefon.ses..hal = SesDurumu.hazir;
    titresimler = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (c) async {
          if (c.method == 'HapticFeedback.vibrate') {
            titresimler.add('${c.arguments}');
          }
          return null;
        });
  });
  tearDown(() => vt.close());

  final alan = find.byType(TextField);
  Finder mikrofon() => find.bySemanticsLabel('Sesle ekle');
  Finder kaydet() => find.bySemanticsLabel('Kaydet');
  Finder bitir() => find.bySemanticsLabel('Dinlemeyi bitir');
  Finder yeniden() => find.bySemanticsLabel('Yeniden söyle');

  bool klavye(WidgetTester tester) => tester.testTextInput.isVisible;
  String metin(WidgetTester tester) =>
      tester.widget<TextField>(alan).controller!.text;
  Future<List<GorevKaydi>> gorevler() => vt.select(vt.gorevler).get();

  Future<void> ac(WidgetTester tester, {bool sesle = false}) async {
    await tester.tap(find.text(sesle ? 'sesle aç' : 'aç'));
    await tester.pumpAndSettle();
  }

  Future<void> kur(
    WidgetTester tester, {
    bool sesle = false,
    double yazi = 1,
  }) async {
    await uygulamaKur(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => Column(
            children: [
              TextButton(
                onPressed: () => yazmaAlaniAc(context, ref),
                child: const Text('aç'),
              ),
              TextButton(
                onPressed: () => yazmaAlaniAc(context, ref, sesle: true),
                child: const Text('sesle aç'),
              ),
            ],
          ),
        ),
      ),
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      yazi: yazi,
    );
    await ac(tester, sesle: sesle);
  }

  Future<void> dinlet(WidgetTester tester) async {
    await tester.tap(mikrofon());
    await tester.pumpAndSettle();
  }

  Future<void> soyle(WidgetTester tester, String metin) async {
    ses.soyle(metin);
    await tester.pumpAndSettle();
  }

  Future<void> bit(WidgetTester tester, SesSonu sonu, {String? metin}) async {
    ses.bit(sonu, metin: metin);
    await tester.pumpAndSettle();
  }

  Future<void> kapat(WidgetTester tester) async {
    await tester.tapAt(const Offset(200, 5));
    await tester.pumpAndSettle();
  }

  group('mikrofon', () {
    testWidgets('boş alanda vardır, ilk harfte Kaydet olur', (tester) async {
      await kur(tester);
      expect(mikrofon(), findsOneWidget);
      expect(kaydet(), findsNothing);
      expect(klavye(tester), isTrue);

      await tester.enterText(alan, 's');
      await tester.pumpAndSettle();
      expect(mikrofon(), findsNothing);
      expect(kaydet(), findsOneWidget);

      await tester.enterText(alan, '');
      await tester.pumpAndSettle();
      expect(mikrofon(), findsOneWidget);
    });

    testWidgets('telefon Türkçe tanımıyorsa yoktur, Kaydet kapalıdır', (
      tester,
    ) async {
      ses.hal = SesDurumu.yok;
      await kur(tester);
      expect(mikrofon(), findsNothing);
      expect(
        tester.getSemantics(kaydet()).flagsCollection.isEnabled.toBoolOrNull(),
        isFalse,
      );
    });
  });

  testWidgets('basınca dinler: klavye kapanır, telefon titrer', (tester) async {
    await kur(tester);
    await dinlet(tester);
    expect(find.text('Dinliyorum'), findsOneWidget);
    expect(klavye(tester), isFalse);
    expect(ses.dinliyor, isTrue);
    expect(titresimler, hasLength(1));
    expect(bitir(), findsOneWidget);
    // Simgelerin yerini ses düzeyi alır.
    expect(find.bySemanticsLabel('Zaman seç'), findsNothing);
    expect(find.bySemanticsLabel('Liste seç'), findsNothing);
  });

  testWidgets('sözler alana yazılır, saat çip olur; bitince Kaydet gelir', (
    tester,
  ) async {
    await kur(tester);
    await dinlet(tester);
    await soyle(tester, 'yarın akşam');
    expect(metin(tester), 'yarın akşam');
    await soyle(tester, 'yarın akşam sekizde annemi ara');
    expect(find.text('Yarın 20:00'), findsOneWidget);
    expect(yeniden(), findsNothing);

    await bit(tester, SesSonu.tamam);
    expect(klavye(tester), isFalse);
    expect(kaydet(), findsOneWidget);
    expect(yeniden(), findsOneWidget);
    expect(titresimler, hasLength(2));
    // Hiçbir şey kendiliğinden kaydedilmez.
    expect(await gorevler(), isEmpty);

    await tester.tap(kaydet());
    await tester.pumpAndSettle();
    final g = (await gorevler()).single;
    expect(
      (g.ad, g.tarih, g.saat?.metin),
      ('annemi ara', const Gun(2026, 12, 25), '20:00'),
    );
    expect(metin(tester), isEmpty);
    expect(klavye(tester), isFalse);
    expect(mikrofon(), findsOneWidget);
    expect(yeniden(), findsNothing);
  });

  testWidgets('Dinlemeyi bitir telefona iletilir, son söz yine yazılır', (
    tester,
  ) async {
    await kur(tester);
    await dinlet(tester);
    await soyle(tester, 'iki ekmek');
    await tester.tap(bitir());
    await tester.pump();
    expect(ses.bitirildi, isTrue);
    await bit(tester, SesSonu.tamam, metin: 'iki ekmek al');
    expect(metin(tester), 'iki ekmek al');
  });

  testWidgets('bitir denince hiç söz yoksa duyulmadı denir', (tester) async {
    await kur(tester);
    await dinlet(tester);
    await tester.tap(bitir());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(
      find.text('Bir şey duyulmadı. Yeniden söyle ya da yaz.'),
      findsOneWidget,
    );
    expect(ses.birakilan, 1);
  });

  testWidgets('bitir denen telefon susarsa alan takılı kalmaz', (tester) async {
    await kur(tester);
    await dinlet(tester);
    await soyle(tester, 'iki ekmek al');
    await tester.tap(bitir());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(kaydet(), findsOneWidget);
    expect(ses.birakilan, 1);
  });

  testWidgets('altmış saniyede kendiliğinden biter', (tester) async {
    await kur(tester);
    await dinlet(tester);
    await tester.pump(const Duration(seconds: 59));
    expect(ses.bitirildi, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(ses.bitirildi, isTrue);
    await bit(tester, SesSonu.tamam, metin: 'su');
  });

  testWidgets('izin penceresi açıkken süre işlemez, telefon titremez', (
    tester,
  ) async {
    ses.izinSoruluyor = true;
    await kur(tester);
    await dinlet(tester);
    expect(titresimler, isEmpty);
    await tester.pump(const Duration(seconds: 90));
    expect(ses.bitirildi, isFalse);
    expect(ses.dinliyor, isTrue);

    ses.hazirOl();
    await tester.pumpAndSettle();
    expect(titresimler, hasLength(1));
    await soyle(tester, 'su al');
    expect(titresimler, hasLength(1));
    await tester.pump(const Duration(seconds: 60));
    expect(ses.bitirildi, isTrue);
    await bit(tester, SesSonu.tamam);
  });

  testWidgets(
    'sesle gelen cümlenin sonundaki nokta atılır, yazılanınki kalır',
    (tester) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.tamam, metin: 'İki ekmek al.');
      expect(metin(tester), 'İki ekmek al');
      await tester.enterText(alan, 'Üç ekmek al.');
      await tester.pumpAndSettle();
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect((await gorevler()).single.ad, 'Üç ekmek al.');
    },
  );

  testWidgets('telefonun noktalı saati düzeltmeden sonra da anlaşılır', (
    tester,
  ) async {
    await kur(tester);
    await dinlet(tester);
    await bit(tester, SesSonu.tamam, metin: 'yarın 8.15 servis');
    expect(find.text('Yarın 08:15'), findsOneWidget);
    await tester.enterText(alan, 'yarın 8.15 okul servisi');
    await tester.pumpAndSettle();
    expect(find.text('Yarın 08:15'), findsOneWidget);
  });

  group('Yeniden söyle', () {
    testWidgets('metni siler, elle seçilen kalır', (tester) async {
      await kur(tester);
      await tester.tap(find.bySemanticsLabel('Öncelik ver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yüksek'));
      await tester.pumpAndSettle();
      await dinlet(tester);
      await bit(tester, SesSonu.tamam, metin: 'yarın iki ekmek al');

      await tester.tap(yeniden());
      await tester.pumpAndSettle();
      expect(metin(tester), isEmpty);
      expect(find.text('Dinliyorum'), findsOneWidget);
      expect(find.text('Yarın'), findsNothing);
      expect(ses.baslayan, 2);

      await bit(tester, SesSonu.tamam, metin: 'üç ekmek al');
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      final g = (await gorevler()).single;
      expect((g.ad, g.oncelik), ('üç ekmek al', Oncelik.yuksek));
    });

    testWidgets('metin elle değişince kalkar', (tester) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.tamam, metin: 'iki ekmek al');
      await tester.enterText(alan, 'iki ekmek al.');
      await tester.pumpAndSettle();
      expect(yeniden(), findsNothing);
      expect(kaydet(), findsOneWidget);
    });

    testWidgets('seçim sayfasından dönünce durur, klavye açılmaz', (
      tester,
    ) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.tamam, metin: 'iki ekmek al');
      await tester.tap(find.bySemanticsLabel('Öncelik ver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yüksek'));
      await tester.pumpAndSettle();
      expect(yeniden(), findsOneWidget);
      expect(klavye(tester), isFalse);

      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect(await gorevler(), hasLength(1));
      expect(klavye(tester), isFalse);
    });
  });

  group('sesle açılınca', () {
    testWidgets('hemen dinler', (tester) async {
      await kur(tester, sesle: true);
      expect(find.text('Dinliyorum'), findsOneWidget);
      expect(klavye(tester), isFalse);
      expect(ses.baslayan, 1);
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('yarım kalan metin varsa dinlemez ve üstüne yazmaz', (
      tester,
    ) async {
      await kur(tester);
      await tester.enterText(alan, 'yarım kalan');
      await kapat(tester);
      await ac(tester, sesle: true);
      expect(ses.baslayan, 0);
      expect(metin(tester), 'yarım kalan');
      expect(find.text('Yarım kalan görevin duruyor.'), findsOneWidget);
      expect(klavye(tester), isTrue);

      await tester.enterText(alan, 'yarım kalan iş');
      await tester.pumpAndSettle();
      expect(find.text('Yarım kalan görevin duruyor.'), findsNothing);
    });

    testWidgets('telefon Türkçe tanımıyorsa klavyeyle açılır', (tester) async {
      ses.hal = SesDurumu.yok;
      await kur(tester, sesle: true);
      expect(find.text('Aklında ne var?'), findsOneWidget);
      expect(klavye(tester), isTrue);
      expect(ses.baslayan, 0);
    });
  });

  group('dinlenemeyince', () {
    testWidgets('duyulmadıysa söyler, klavye kapalı kalır', (tester) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.duyulmadi);
      expect(
        find.text('Bir şey duyulmadı. Yeniden söyle ya da yaz.'),
        findsOneWidget,
      );
      expect(klavye(tester), isFalse);
      expect(mikrofon(), findsOneWidget);
      await dinlet(tester);
      expect(
        find.text('Bir şey duyulmadı. Yeniden söyle ya da yaz.'),
        findsNothing,
      );
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('söz geldikten sonra duyulmadı derse söz kalır', (
      tester,
    ) async {
      await kur(tester);
      await dinlet(tester);
      await soyle(tester, 'iki ekmek');
      await bit(tester, SesSonu.duyulmadi);
      expect(metin(tester), 'iki ekmek');
      expect(kaydet(), findsOneWidget);
      expect(yeniden(), findsOneWidget);
    });

    testWidgets('izin kapalıysa ayarlara götürür; sonradan kapanınca da', (
      tester,
    ) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.tamam, metin: 'su al');
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      // Bir kez çalıştı, sonra izin telefondan kapatıldı.
      await dinlet(tester);
      await bit(tester, SesSonu.izinYok);
      expect(
        find.text('Sesle eklemek için mikrofon izni gerekir.'),
        findsOneWidget,
      );
      expect(klavye(tester), isTrue);
      await tester.tap(find.text('Ayarları aç'));
      expect(ses.ayarlarAcildi, isTrue);

      await dinlet(tester);
      expect(ses.baslayan, 3);
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('ayarlardan dönünce izin yazısı kalkar', (tester) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.izinYok);
      for (final hal in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(hal);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(
        find.text('Sesle eklemek için mikrofon izni gerekir.'),
        findsNothing,
      );
      expect(mikrofon(), findsOneWidget);
    });

    testWidgets('telefon durumu söyleyemezse yine de dinlemeyi dener', (
      tester,
    ) async {
      ses.hal = SesDurumu.bilinmiyor;
      await kur(tester);
      await dinlet(tester);
      expect(ses.baslayan, 1);
      await bit(tester, SesSonu.hata);
      expect(
        find.text('Şu an dinlenemiyor. Yazarak ekleyebilirsin.'),
        findsOneWidget,
      );
    });

    testWidgets('hata olursa yazarak eklenir', (tester) async {
      await kur(tester);
      await dinlet(tester);
      await bit(tester, SesSonu.hata);
      expect(
        find.text('Şu an dinlenemiyor. Yazarak ekleyebilirsin.'),
        findsOneWidget,
      );
      expect(klavye(tester), isTrue);
      await tester.enterText(alan, 'su al');
      await tester.pumpAndSettle();
      expect(
        find.text('Şu an dinlenemiyor. Yazarak ekleyebilirsin.'),
        findsNothing,
      );
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect((await gorevler()).single.ad, 'su al');
    });
  });

  group('Türkçe paketi', () {
    const yok =
        'Telefonunda Türkçe ses paketi yok. Bir kez indirince internetsiz '
        'çalışır.';
    const iniyor =
        'Türkçe ses paketi iniyor. Bu sırada yazarak ekleyebilirsin.';

    testWidgets('yoksa indirilir, inince yazı kalkar', (tester) async {
      ses.hal = SesDurumu.paketYok;
      await kur(tester);
      await dinlet(tester);
      expect(find.text(yok), findsOneWidget);
      expect(klavye(tester), isTrue);
      expect(ses.baslayan, 0);

      await tester.tap(find.text('Paketi indir'));
      await tester.pumpAndSettle();
      expect(find.text(iniyor), findsOneWidget);
      // Alan kapanıp açılınca ve mikrofona basınca da sürer.
      await kapat(tester);
      await ac(tester);
      expect(find.text(iniyor), findsOneWidget);
      await dinlet(tester);
      expect(find.text(iniyor), findsOneWidget);

      ses
        ..hal = SesDurumu.hazir
        ..inen!.complete(true);
      await tester.pumpAndSettle();
      expect(find.text(iniyor), findsNothing);
      await dinlet(tester);
      expect(ses.baslayan, 1);
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('inmezse yeniden denenir', (tester) async {
      ses.hal = SesDurumu.paketYok;
      await kur(tester);
      await dinlet(tester);
      await tester.tap(find.text('Paketi indir'));
      await tester.pumpAndSettle();
      ses.inen!.complete(false);
      await tester.pumpAndSettle();
      expect(find.text('Paket inmedi.'), findsOneWidget);
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(find.text(iniyor), findsOneWidget);
      ses.inen!.complete(true);
      await tester.pumpAndSettle();
    });
  });

  group('özellikle denenen', () {
    testWidgets('kapattıktan sonra gelen söz boş alana yazılmaz', (
      tester,
    ) async {
      await kur(tester);
      await dinlet(tester);
      await kapat(tester);
      expect(ses.birakilan, 1);
      expect(ses.dinliyor, isFalse);
      await ac(tester);
      expect(metin(tester), isEmpty);
      expect(find.text('Aklında ne var?'), findsOneWidget);
    });

    testWidgets('mikrofona iki kez basınca tek dinleme başlar', (tester) async {
      await kur(tester);
      final yer = tester.getCenter(mikrofon());
      await tester.tapAt(yer);
      await tester.tapAt(yer);
      await tester.pumpAndSettle();
      expect(ses.baslayan, 1);
      expect(ses.dinliyor, isTrue);
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('ekran okuyucu dinlerken konuşmaz', (tester) async {
      final tutamak = tester.ensureSemantics();
      await kur(tester);
      await dinlet(tester);
      expect(find.bySemanticsLabel(RegExp('Dinliyorum')), findsNothing);
      await soyle(tester, 'iki ekmek');
      expect(
        tester
            .getSemantics(find.byType(HizliEkleme))
            .flagsCollection
            .isLiveRegion,
        isFalse,
      );
      await bit(tester, SesSonu.duyulmadi);
      tutamak.dispose();
    });

    testWidgets('Mim arka plana gidince durur, sözler kalır', (tester) async {
      await kur(tester);
      await dinlet(tester);
      await soyle(tester, 'iki ekmek');
      for (final hal in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(hal);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(ses.birakilan, 1);
      expect(metin(tester), 'iki ekmek');
      expect(kaydet(), findsOneWidget);
    });

    testWidgets('izin sorusu dinlemeyi kesmez', (tester) async {
      await kur(tester);
      await dinlet(tester);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(ses.dinliyor, isTrue);
      await bit(tester, SesSonu.duyulmadi);
    });

    testWidgets('kart dışarıdan kapanınca durur, sözler taslakta kalır', (
      tester,
    ) async {
      await kur(tester);
      await dinlet(tester);
      await soyle(tester, 'iki ekmek');
      Navigator.of(
        tester.element(find.text('sesle aç', skipOffstage: false)),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();
      expect(alan, findsNothing);
      expect(ses.birakilan, 1);
      await ac(tester);
      expect(metin(tester), 'iki ekmek');
    });
  });

  testWidgets('dinlerken metne dokununca durur ve klavye açılır', (
    tester,
  ) async {
    await kur(tester);
    await dinlet(tester);
    await soyle(tester, 'iki ekmek');
    await tester.tap(alan);
    await tester.pumpAndSettle();
    expect(ses.dinliyor, isFalse);
    expect(klavye(tester), isTrue);
    expect(metin(tester), 'iki ekmek');
  });

  testWidgets('2 kat yazıda dinleme ve mesaj taşmaz', (tester) async {
    ses.hal = SesDurumu.paketYok;
    await kur(tester, yazi: 2);
    await dinlet(tester);
    expect(find.text('Paketi indir'), findsOneWidget);
    ses.hal = SesDurumu.hazir;
    await dinlet(tester);
    await soyle(tester, 'yarın akşam sekizde annemi ara');
    expect(find.byIcon(LucideIcons300.square), findsOneWidget);
    await bit(tester, SesSonu.tamam);
  });

  testWidgets('dokunma alanları en az 48', (tester) async {
    await kur(tester);
    expect(tester.getSize(mikrofon()).shortestSide, greaterThanOrEqualTo(48));
    await dinlet(tester);
    expect(tester.getSize(bitir()).shortestSide, greaterThanOrEqualTo(48));
    await bit(tester, SesSonu.tamam, metin: 'su');
    expect(tester.getSize(yeniden()).shortestSide, greaterThanOrEqualTo(48));
  });
}
