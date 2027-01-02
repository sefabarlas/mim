import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';

import '../../yardimci/ornek_veri.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/sahte_yedek.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late DateTime simdi;
  late Veritabani vt;
  late SahteTelefon telefon;

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 3, 10);
    vt = bellekVeritabani();
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
    await ritimKapat(vt);
  });
  tearDown(() => vt.close());

  Future<void> bas(WidgetTester tester, String metin) async {
    final yer = find.text(metin);
    if (yer.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        yer,
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    await tester.ensureVisible(yer);
    await tester.pumpAndSettle();
    await tester.tap(yer);
    await tester.pumpAndSettle();
  }

  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      yazi: yazi,
    );
    await bas(tester, 'Listeler');
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await bas(tester, 'Yedek');
    expect(find.byType(YedekEkrani), findsOneWidget);
  }

  /// Ekranı kapatıp açar.
  Future<void> yenidenAc(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await bas(tester, 'Yedek');
  }

  String? deger(WidgetTester tester, String ad) =>
      tester.widget<AyarSatiri>(find.widgetWithText(AyarSatiri, ad)).deger;

  List<String> yedekler(WidgetTester tester) => [
    for (final s in tester.widgetList<AyarSatiri>(find.byType(AyarSatiri)))
      if (s.aciklama case final a?) '${s.ad}: $a',
  ];

  Future<List<String>> adlar() async => [
    for (final g in await vt.select(vt.gorevler).get()) g.ad,
  ];

  group('Android', () {
    testWidgets('klasör seçilmemişken seçtirir ve hemen yedek alır', (
      tester,
    ) async {
      await testDeposu(vt, () => simdi).ekle(const Cozum(ad: 'a'));
      await ac(tester);
      expect(deger(tester, 'Klasör'), 'Seçilmedi');
      expect(
        find.text('Yedek alınması için önce bir klasör seç.'),
        findsOneWidget,
      );
      expect(telefon.yedek.islemler, isEmpty);

      await bas(tester, 'Klasör');
      expect(deger(tester, 'Klasör'), 'Belgeler/Mim');
      expect(yedekler(tester), ['24 Aralık, 03:10: 1 görev']);
      expect(
        find.text(
          'Yedek dosyasını iPhone’a taşıyıp orada da '
          'yükleyebilirsin.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('klasör seçmekten vazgeçilince bir şey değişmez', (
      tester,
    ) async {
      telefon.yedek.secilecek = null;
      await ac(tester);
      await bas(tester, 'Klasör');
      await bas(tester, 'Şimdi yedekle');
      expect(deger(tester, 'Klasör'), 'Seçilmedi');
      expect(telefon.yedek.adlar, isEmpty);
    });

    testWidgets('klasörsüz “Şimdi yedekle” önce klasörü seçtirir', (
      tester,
    ) async {
      await AyarDeposu(vt).yaz(Ayar.gunlukYedek, acik: false);
      await ac(tester);
      await bas(tester, 'Şimdi yedekle');
      expect(telefon.yedek.adlar, ['mim-elle-2026-12-24-031000.json']);
      expect(find.text('Yedek alındı'), findsOneWidget);
    });

    testWidgets('günlük yedek kapanıp açılır; açılınca hemen alır', (
      tester,
    ) async {
      await AyarDeposu(vt).yaz(Ayar.gunlukYedek, acik: false);
      await ac(tester);
      await bas(tester, 'Klasör');
      expect(telefon.yedek.adlar, isEmpty);
      expect(find.text('Henüz yedek yok.'), findsOneWidget);
      await bas(tester, 'Günlük yedek');
      expect(telefon.yedek.adlar, hasLength(1));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });
  });

  testWidgets('iPhone’da klasör satırı yoktur, yerini söyler', (tester) async {
    telefon = SahteTelefon(yedek: SahteYedekKlasoru(secilir: false));
    await ac(tester);
    expect(find.text('Klasör'), findsNothing);
    expect(yedekler(tester), ['24 Aralık, 03:10: 0 görev']);
    expect(
      find.text(
        'Yedekler Dosyalar’daki Mim klasöründedir. Android telefona '
        'taşıyıp orada da yükleyebilirsin.',
      ),
      findsOneWidget,
    );
  });

  group('klasörü seçilmiş', () {
    /// Örnek veriyle bir yedek alınmış, sonra veri değişmiş.
    Future<void> hazirla(WidgetTester tester) async {
      await ornekVeriYaz(vt);
      await ac(tester);
      await bas(tester, 'Klasör');
      simdi = DateTime(2026, 12, 24, 15);
      await testDeposu(vt, () => simdi).guncelle('g-plan', ad: 'değişti');
      await tester.pumpAndSettle();
    }

    testWidgets('şimdi yedekler ve listeyi yeniler', (tester) async {
      await hazirla(tester);
      await bas(tester, 'Şimdi yedekle');
      expect(find.text('Yedek alındı'), findsOneWidget);
      expect(yedekler(tester), [
        '24 Aralık, 15:00: 4 görev',
        '24 Aralık, 03:10: 4 görev',
      ]);
    });

    testWidgets('yükleme önce sorar; vazgeçince bir şey olmaz', (tester) async {
      await hazirla(tester);
      await bas(tester, '24 Aralık, 03:10');
      expect(find.text('24 Aralık yedeği yüklensin mi?'), findsOneWidget);
      expect(
        find.text(
          'İçinde 4 görev, 2 liste ve 2 etiket var. Şu anki '
          'görevlerinin ve ayarlarının yerine geçer.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Önce bugünkü hâlin yedeklenir, istersen ona dönersin.'),
        findsOneWidget,
      );
      await bas(tester, 'Vazgeç');
      expect(await adlar(), contains('değişti'));
      expect(telefon.yedek.adlar, hasLength(1));
    });

    testWidgets('yükler, önceki hâli listede durur ve ona dönülür', (
      tester,
    ) async {
      await hazirla(tester);
      await bas(tester, '24 Aralık, 03:10');
      await bas(tester, 'Yedekten yükle');
      expect(find.text('Yedek yüklendi'), findsOneWidget);
      expect(await adlar(), isNot(contains('değişti')));
      // Örnek verideki tema da geldi.
      expect(
        Theme.of(tester.element(find.byType(YedekEkrani))).brightness,
        Brightness.dark,
      );
      expect(yedekler(tester), [
        '24 Aralık, 15:00: 4 görev, yükleme öncesi',
        '24 Aralık, 03:10: 4 görev',
      ]);

      simdi = DateTime(2026, 12, 24, 15, 1);
      await bas(tester, '24 Aralık, 15:00');
      await bas(tester, 'Yedekten yükle');
      expect(await adlar(), contains('değişti'));
    });

    testWidgets('dosyadan yükler', (tester) async {
      await hazirla(tester);
      telefon.yedek.secilenDosya = null;
      await bas(tester, 'Dosyadan yükle');
      expect(find.text('Yedekten yükle'), findsNothing);

      telefon.yedek.secilenDosya =
          telefon.yedek.klasorler['content://mim']!.values.first;
      await bas(tester, 'Dosyadan yükle');
      await bas(tester, 'Yedekten yükle');
      expect(await adlar(), isNot(contains('değişti')));
    });

    testWidgets('yüklenemeyecek dosyada nedenini söyler', (tester) async {
      await hazirla(tester);
      final tam = telefon.yedek.klasorler['content://mim']!.values.first;
      for (final (icerik, sorun) in [
        (utf8.encode('fatura'), YedekSorunu.yabanci),
        (tam.sublist(0, 500), YedekSorunu.bozuk),
        (
          utf8.encode(
            utf8
                .decode(tam)
                .replaceFirst(
                  '"bicim":$yedekBicimi',
                  '"bicim":${yedekBicimi + 1}',
                ),
          ),
          YedekSorunu.yeni,
        ),
      ]) {
        telefon.yedek.secilenDosya = icerik;
        await bas(tester, 'Dosyadan yükle');
        // İki satırlık neden, okunacak kadar durur.
        await tester.pump(const Duration(seconds: 7));
        await tester.pumpAndSettle();
        expect(find.text(sorun.metin), findsOneWidget);
        expect(find.text('Yedekten yükle'), findsNothing);
      }
      expect(await adlar(), contains('değişti'));
    });

    testWidgets('önceki hâl yedeklenemezse yüklemez ve söyler', (tester) async {
      await hazirla(tester);
      await bas(tester, '24 Aralık, 03:10');
      telefon.yedek.dolu = true;
      await bas(tester, 'Yedekten yükle');
      expect(
        find.text('Şimdiki hâlin yedeklenemedi, bu yüzden yükleme başlamadı.'),
        findsOneWidget,
      );
      expect(await adlar(), contains('değişti'));
      expect(find.text('Yedek alınamadı'), findsOneWidget);
      expect(
        find.text(
          'Dosya klasöre yazılamadı. Son yedek bugünden. Telefonda yer '
          'olduğundan emin ol.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('klasöre ulaşılamayınca söyler, yeniden seçince düzelir', (
      tester,
    ) async {
      await hazirla(tester);
      telefon.yedek.kopuk = true;
      simdi = DateTime(2026, 12, 26, 9);
      await tester.pump(const Duration(minutes: 1));
      await bas(tester, 'Şimdi yedekle');
      expect(find.text('Yedek alınamadı'), findsOneWidget);
      expect(
        find.text(
          'Seçtiğin klasöre ulaşılamıyor. Son yedek 24 Aralık’tan. '
          'Klasörü yeniden seç.',
        ),
        findsOneWidget,
      );
      expect(deger(tester, 'Klasör'), 'Ulaşılamıyor');
      expect(yedekler(tester), isEmpty);

      telefon.yedek.kopuk = false;
      await bas(tester, 'Klasör');
      expect(find.text('Yedek alınamadı'), findsNothing);
      expect(deger(tester, 'Klasör'), 'Belgeler/Mim');
      expect(yedekler(tester), hasLength(2));
    });

    testWidgets(
      'yedek alınmadan klasör kaybolduysa ekran açılınca belli olur',
      (tester) async {
        await hazirla(tester);
        telefon.yedek.kopuk = true;
        await yenidenAc(tester);
        expect(find.text('Klasöre ulaşılamıyor'), findsOneWidget);
        expect(deger(tester, 'Klasör'), 'Ulaşılamıyor');
      },
    );

    testWidgets('Ayarlar’da son yedek veya sorunu yazar', (tester) async {
      await hazirla(tester);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(deger(tester, 'Yedek'), 'Bugün 03:10');

      await AyarDeposu(vt).yaz(Ayar.gunlukYedek, acik: false);
      await tester.pumpAndSettle();
      expect(deger(tester, 'Yedek'), 'Kapalı');

      await bas(tester, 'Yedek');
      telefon.yedek.dolu = true;
      await bas(tester, 'Şimdi yedekle');
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(deger(tester, 'Yedek'), 'Alınamadı');
    });
  });

  testWidgets('Ayarlar’da klasör seçilmemişse seçtirir', (tester) async {
    await ac(tester);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(deger(tester, 'Yedek'), 'Klasör seç');
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await ornekVeriYaz(vt);
    await ac(tester, yazi: 2);
    await bas(tester, 'Klasör');
    telefon.yedek.kopuk = true;
    await bas(tester, 'Şimdi yedekle');
    expect(tester.takeException(), isNull);
    telefon.yedek.kopuk = false;
    await bas(tester, 'Klasör');
    await bas(tester, '24 Aralık, 03:10');
    expect(tester.takeException(), isNull);
  });
}
