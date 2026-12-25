import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 15:05.
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad, {Gun? tarih}) async =>
      (await depo.ekle(Cozum(ad: ad, tarih: tarih))).kimlik;
  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await tester.tap(find.text('Listeler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ara'));
    await tester.pumpAndSettle();
  }

  Future<void> ara(WidgetTester tester, String metin) async {
    await tester.enterText(find.byType(TextField), metin);
    await tester.pumpAndSettle();
  }

  List<(String, int?)> basliklar(WidgetTester tester) => [
    for (final b in tester.widgetList<BolumBasligi>(find.byType(BolumBasligi)))
      (b.ad, b.sayi),
  ];
  List<String> adlar(WidgetTester tester) => [
    for (final s in tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)))
      s.ad,
  ];

  testWidgets('klavyeyle açılır; yazdıkça bulur, silineni göstermez', (
    tester,
  ) async {
    await ekle('elektrik faturası');
    await depo.tamamla(await ekle('su faturası'));
    await depo.sil(await ekle('gaz faturası'));
    await ekle('market');
    await ac(tester);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.text('Görev, not veya alt görev ara'), findsOneWidget);
    expect(find.byType(GorevSatiri), findsNothing);

    await ara(tester, 'FATURA');
    expect(basliklar(tester), [('Açık', 1), ('Tamamlanan', 1)]);
    expect(adlar(tester), ['elektrik faturası', 'su faturası']);
  });

  testWidgets('bulunamayınca aranan yazılır', (tester) async {
    await ekle('market');
    await ac(tester);
    await ara(tester, ' vergi ');
    expect(find.text('“vergi” bulunamadı'), findsOneWidget);
    expect(
      find.text('Görev adında, notta ve alt görevlerde arandı.'),
      findsOneWidget,
    );
  });

  testWidgets('görevden geri dönünce aranan durur', (tester) async {
    await ekle('elektrik faturası');
    await ac(tester);
    await ara(tester, 'fatura');
    await tester.tap(find.text('elektrik faturası'));
    await tester.pumpAndSettle();
    expect(find.text('Zaman'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('fatura'), findsOneWidget);
    expect(adlar(tester), ['elektrik faturası']);
  });

  testWidgets('biten iş Tamamlanan bölümüne geçer, geri alınca döner', (
    tester,
  ) async {
    await ekle('elektrik faturası', tarih: const Gun(2026, 12, 24));
    await ac(tester);
    await ara(tester, 'fatura');
    await tester.fling(
      find.text('elektrik faturası'),
      const Offset(300, 0),
      1500,
    );
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('Tamamlanan', 1)]);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('Açık', 1)]);
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await ekle('elektrik faturası');
    await ac(tester, yazi: 2);
    await ara(tester, 'fatura');
    expect(tester.takeException(), isNull);
    await ara(tester, 'uzun bir şey aranıyor ve hiç bulunamıyor');
    expect(tester.takeException(), isNull);
  });
}
