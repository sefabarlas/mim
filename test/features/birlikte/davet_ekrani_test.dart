import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/davet_ekrani.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/paylasim.dart';
import 'package:mim/shared/renk.dart';

import '../../yardimci/sahte_birlikte.dart';
import '../../yardimci/sahte_ekran_hesabi.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  final sunucu = Uri.parse('https://mim.ornek.test');
  final baglanti = DavetBaglantisi(
    no: '0b9e7a52-7a0c-4f43-9d2a-6a1f0d1c2b3a',
    gizli: Uint8List(32),
  ).yaz(sunucu);
  late Veritabani vt;
  late SahteEkranHesabi hesap;
  late SahteBirlikte birlikte;
  late SahteTelefon telefon;

  setUp(() async {
    vt = bellekVeritabani();
    hesap = SahteEkranHesabi(ornekGirilmis());
    birlikte = SahteBirlikte();
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester, {bool hesapli = true}) => mimAc(
    tester,
    vt: vt,
    simdi: () => simdi,
    telefon: telefon,
    ekler: [
      if (hesapli) ...[
        hesapAyariSaglayici.overrideWithValue((
          sunucu: sunucu,
          google: (sunucu: 'web', iphone: null),
        )),
        hesapSaglayici.overrideWithValue(hesap),
        birlikteSaglayici.overrideWithValue(birlikte),
      ],
    ],
  );

  Future<void> iste(WidgetTester tester, Object adres) async {
    telefon.hizli.iste('$adres');
    await tester.pumpAndSettle();
  }

  Future<void> bas(WidgetTester tester, String metin) async {
    await tester.tap(find.text(metin).last);
    await tester.pumpAndSettle();
  }

  final katil = find.text('Sefa seninle bir liste paylaşıyor');
  final bugun = find.text('24 Aralık Perşembe');

  GoRouter yollar(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(DavetEkrani)));

  testWidgets('Mim kapalıyken dokununca Katıl açılır, altında Bugün durur', (
    tester,
  ) async {
    telefon.hizli.bekleyen = '$baglanti';
    await ac(tester);
    expect(katil, findsOneWidget);
    expect(find.text('6 görev'), findsOneWidget);
    expect(birlikte.istenenler, ['bak']);
    // Gizli, yolda durmaz.
    final yol = '${yollar(tester).state.uri}';
    expect(yol, isNot(contains('AAAA')));
    await bas(tester, 'Şimdi değil');
    expect(bugun, findsOneWidget);
    expect(birlikte.istenenler, ['bak']);
  });

  testWidgets('açıkken de aynı ekran; yazılmakta olan taslak durur', (
    tester,
  ) async {
    await ac(tester);
    await tester.tap(find.byType(EkleDugmesi));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'yarım kalan');
    await iste(tester, baglanti);
    expect(katil, findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EkleDugmesi));
    await tester.pumpAndSettle();
    expect(find.text('yarım kalan'), findsOneWidget);
  });

  testWidgets('sayfadaki düğmenin adresi de aynı ekranı açar', (tester) async {
    await ac(tester);
    await iste(
      tester,
      'com.sefabarlas.mim://davet/${baglanti.pathSegments.last}'
      '/${baglanti.fragment}',
    );
    expect(katil, findsOneWidget);
    await iste(tester, 'com.sefabarlas.mim://davet');
    expect(find.text('Bu davet artık geçerli değil'), findsOneWidget);
    await bas(tester, 'Bugün’e dön');
    expect(bugun, findsOneWidget);
  });

  testWidgets('bozuk ve başka adresli bağlantı Bugün’ü açar', (tester) async {
    await ac(tester);
    for (final adres in [
      '$baglanti'.substring(0, '$baglanti'.length - 1),
      baglanti.replace(host: 'baska.ornek.test'),
      baglanti.replace(scheme: 'http'),
      sunucu.resolve('/davet/x#y'),
      'com.sefabarlas.mim://davet/x/y',
      'https://[',
    ]) {
      await iste(tester, adres);
      expect(bugun, findsOneWidget, reason: '$adres');
      expect(find.byType(DavetEkrani), findsNothing, reason: '$adres');
    }
    expect(birlikte.istenenler, isEmpty);
  });

  testWidgets('hesapsız derlemede bağlantı yalnız Mim’i açar', (tester) async {
    await ac(tester, hesapli: false);
    await iste(tester, baglanti);
    expect(bugun, findsOneWidget);
    expect(find.byType(DavetEkrani), findsNothing);
  });

  testWidgets('önce giriş, sonra Katıl; vazgeçince davet unutulur', (
    tester,
  ) async {
    hesap.goster(const Girilmemis());
    await ac(tester);
    await iste(tester, baglanti);
    expect(find.text('Bir listeye davet edildin'), findsOneWidget);
    expect(katil, findsNothing);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    hesap.goster(ornekGirilmis());
    await tester.pumpAndSettle();
    expect(bugun, findsOneWidget);
    expect(birlikte.istenenler, isEmpty);

    hesap.goster(const Girilmemis());
    await tester.pumpAndSettle();
    await iste(tester, baglanti);
    await bas(tester, 'Google ile giriş yap');
    hesap.goster(ornekGirilmis());
    await tester.pumpAndSettle();
    expect(katil, findsOneWidget);
    expect(birlikte.istenenler, ['bak']);
  });

  testWidgets('Katıl, yazılan adla bir kez katılır ve listeyi açar', (
    tester,
  ) async {
    birlikte.sonra = const Birlikte('Sefa', yeni: true, adim: 'Ayşe');
    await ac(tester);
    // Bakarken bilgi değişmesin.
    birlikte.sonra = null;
    await iste(tester, baglanti);
    FilledButton dugme() =>
        tester.widget(find.widgetWithText(FilledButton, 'Katıl'));
    expect(dugme().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Ayşe');
    await tester.pump();
    birlikte
      ..is_ = () async {
        final listeler = testListeDeposu(vt, () => simdi);
        await listeler.listeAc('Ev', Renk.cam);
        await vt.customStatement('UPDATE liste SET ortak = 1');
      }
      ..sonra = const Birlikte('Sefa', yeni: true, adim: 'Ayşe');
    await tester.tap(find.text('Katıl'));
    // Halka dönerken ekran durulmaz; liste bulununca açılır.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pumpAndSettle();
    expect(birlikte.istenenler, ['bak', 'katıl Ayşe']);
    expect(find.text('Sefa ile birliktesin'), findsOneWidget);
    expect(find.text('Sefa ile birlikte'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(bugun, findsOneWidget);
  });

  testWidgets('katılma olmazsa nedeni yazar, ad durur', (tester) async {
    birlikte.goster(const Yalniz(adim: 'Ayşe'));
    await ac(tester);
    await iste(tester, baglanti);
    birlikte.is_ = () async => throw const Ulasilamadi(internetYok: true);
    await bas(tester, 'Katıl');
    expect(find.text('Katılma tamamlanamadı'), findsOneWidget);
    expect(find.text('İnternet yok. Bağlanınca yeniden dene.'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Ayşe'), findsOneWidget);
    birlikte.is_ = () async => throw const DavetYok();
    await bas(tester, 'Katıl');
    expect(find.text('Bu davet artık geçerli değil'), findsOneWidget);
  });

  group('yanıtı kaybolan katılma', () {
    Future<void> kaybet(WidgetTester tester) async {
      birlikte.goster(const Yalniz(adim: 'Ayşe'));
      await ac(tester);
      await iste(tester, baglanti);
      birlikte.is_ = () async => throw const Ulasilamadi();
      await bas(tester, 'Katıl');
      expect(find.text('Katılma tamamlanamadı'), findsOneWidget);
      birlikte
        ..is_ = (() async {})
        ..istenenler.clear();
    }

    testWidgets('arkadan tamamlanınca listeyi açar', (tester) async {
      await kaybet(tester);
      await testListeDeposu(vt, () => simdi).listeAc('Ev', Renk.cam);
      await vt.customStatement('UPDATE liste SET ortak = 1');
      birlikte.goster(const Birlikte('Sefa', yeni: true, adim: 'Ayşe'));
      await tester.pumpAndSettle();
      expect(find.text('Sefa ile birliktesin'), findsOneWidget);
      expect(find.byType(DavetEkrani), findsNothing);
      expect(birlikte.istenenler, isEmpty);
    });

    for (final (ad, kapat) in [
      ('Şimdi değil', (WidgetTester t) => t.tap(find.text('Şimdi değil'))),
      ('geri', (WidgetTester t) => t.tap(find.byTooltip('Geri'))),
    ]) {
      testWidgets('$ad denince katılmaktan vazgeçer', (tester) async {
        await kaybet(tester);
        await kapat(tester);
        await tester.pumpAndSettle();
        expect(bugun, findsOneWidget);
        expect(birlikte.istenenler, ['vazgeç']);
      });
    }
  });

  testWidgets('bilgi okunamazsa halka yerine hata görünür', (tester) async {
    birlikte.bozul();
    await ac(tester);
    await iste(tester, baglanti);
    expect(find.text('Davet açılamadı'), findsOneWidget);
    expect(find.byType(DonenHalka), findsNothing);
  });

  group('katılınamaz', () {
    for (final (ad, bilgi, hata, baslik) in [
      (
        'geçmeyen davet',
        const Yalniz(),
        const DavetYok(),
        'Bu davet artık geçerli değil',
      ),
      (
        'kendi daveti',
        DavetBekliyor(DateTime(2026, 12, 25)),
        const KendiDavetin(),
        'Bu davet senin',
      ),
      (
        'kendi açık daveti varken',
        DavetBekliyor(DateTime(2026, 12, 25)),
        const ZatenBirlikte(),
        'Açık bir davetin var',
      ),
      (
        'internet yokken',
        const Yalniz(),
        const Ulasilamadi(internetYok: true),
        'Davet açılamadı',
      ),
      (
        'biriyle birlikteyken',
        const Birlikte('Ayşe', yeni: false),
        null,
        'Zaten Ayşe ile birliktesin',
      ),
    ]) {
      testWidgets(ad, (tester) async {
        birlikte.goster(bilgi);
        if (hata != null) birlikte.is_ = () async => throw hata;
        await ac(tester);
        await iste(tester, baglanti);
        expect(find.text(baslik), findsOneWidget);
        expect(katil, findsNothing);
        expect(birlikte.istenenler, bilgi is Birlikte ? isEmpty : ['bak']);
      });
    }
  });

  test('paylaşma penceresi metni telefonun kanalına verir', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final gelen = <MethodCall>[];
    const kanal = MethodChannel('mim/paylasim');
    final ileti =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(kanal, (c) async {
            gelen.add(c);
            return null;
          });
    addTearDown(() => ileti.setMockMethodCallHandler(kanal, null));
    await const TelefonPaylasimi().ac('metin');
    expect(gelen.single.method, 'ac');
    expect(gelen.single.arguments, 'metin');
  });
}
