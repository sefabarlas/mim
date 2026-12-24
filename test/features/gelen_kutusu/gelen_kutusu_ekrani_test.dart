import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester) =>
      mimAc(tester, vt: vt, simdi: () => simdi);
  Future<void> gelen(WidgetTester tester) async {
    await tester.tap(find.text('Gelen'));
    await tester.pumpAndSettle();
  }

  int rozet(WidgetTester tester) =>
      tester.widget<SekmeCubugu>(find.byType(SekmeCubugu)).gelenSayisi;
  List<(String, String?)> satirlar(WidgetTester tester) => [
    for (final s in tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)))
      (s.ad, s.zaman),
  ];

  testWidgets('tarihsiz görevler, yenisi üstte ve zaman sütunu olmadan', (
    tester,
  ) async {
    await depo.ekle(const Cozum(ad: 'pasaport'));
    await depo.ekle(const Cozum(ad: 'raf'));
    await depo.ekle(const Cozum(ad: 'bugünkü', tarih: Gun(2026, 12, 24)));
    await ac(tester);
    await gelen(tester);
    expect(find.text('Gelen kutusu'), findsOneWidget);
    expect(find.text('Zamanı olmayan 2 görev'), findsOneWidget);
    expect(satirlar(tester), [('raf', null), ('pasaport', null)]);
  });

  testWidgets('rozet Gelen kutusu’ndaki görev sayısıdır, sıfırsa görünmez', (
    tester,
  ) async {
    await depo.ekle(const Cozum(ad: 'pasaport'));
    await depo.ekle(const Cozum(ad: 'raf'));
    await ac(tester);
    expect(rozet(tester), 2);
    expect(find.text('2'), findsOneWidget);

    await gelen(tester);
    for (final ad in ['raf', 'pasaport']) {
      await tester.fling(find.text(ad), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
    }
    expect(rozet(tester), 0);
    expect(find.text('0'), findsNothing);
    expect(find.text('Gelen kutusu boş'), findsOneWidget);
  });

  testWidgets('sola kaydırınca yarına gider', (tester) async {
    await depo.ekle(const Cozum(ad: 'raf'));
    await ac(tester);
    await gelen(tester);
    await tester.fling(find.text('raf'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Yarına alındı: raf'), findsOneWidget);
    expect(
      (await vt.select(vt.gorevler).getSingle()).tarih,
      const Gun(2026, 12, 25),
    );
  });

  testWidgets('yalnız iki sekme vardır; geri tuşu Bugün’e döner', (
    tester,
  ) async {
    await ac(tester);
    expect(find.text('Yaklaşan'), findsNothing);
    expect(find.text('Listeler'), findsNothing);
    await gelen(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('24 Aralık Perşembe'), findsOneWidget);
  });

  testWidgets('+ düğmesinden yazılan görev hemen listede görünür', (
    tester,
  ) async {
    await ac(tester);
    await gelen(tester);
    await tester.tap(find.bySemanticsLabel('Görev ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kitap al');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(satirlar(tester), [('kitap al', null)]);
    expect(rozet(tester), 1);
  });
}
