import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late DateTime simdi;
  late Veritabani vt;
  late SahteTelefon telefon;

  setUp(() async {
    // 24 Aralık 2026 Perşembe, 20:00.
    simdi = DateTime(2026, 12, 24, 20);
    vt = bellekVeritabani();
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
    await ritimKapat(vt);
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester, {double yazi = 1}) =>
      mimAc(tester, vt: vt, simdi: () => simdi, telefon: telefon, yazi: yazi);

  final alan = find.byType(TextField);
  String metin(WidgetTester tester) =>
      tester.widget<TextField>(alan).controller!.text;

  Future<void> dokun(WidgetTester tester, String yazi) async {
    await tester.ensureVisible(find.text(yazi));
    await tester.pumpAndSettle();
    await tester.tap(find.text(yazi));
    await tester.pumpAndSettle();
  }

  Future<void> kapat(WidgetTester tester) async {
    await tester.tapAt(const Offset(200, 5));
    await tester.pumpAndSettle();
  }

  const ayse = 'yarın 15’te Ayşe’yi ara';
  const plan = 'her pazartesi 9’da haftalık plan';
  const camasir = '2 saat sonra çamaşırı as';

  testWidgets('üç örnek ve o ana göre anlaşılan zaman', (tester) async {
    await ac(tester);
    for (final (cumle, zaman) in [
      (ayse, 'Yarın 15:00'),
      (plan, 'Her pazartesi 09:00'),
      (camasir, 'Bugün 22:00'),
    ]) {
      expect(find.text(cumle), findsOneWidget);
      expect(find.text(zaman), findsOneWidget);
    }
    expect(
      find.text('Hesap gerekmez, görevlerin bu telefonda durur.'),
      findsOneWidget,
    );
    expect(find.text('İlk görevi yaz'), findsOneWidget);
  });

  testWidgets('gece geç saatte örneğin zamanı yarına geçer', (tester) async {
    simdi = DateTime(2026, 12, 24, 23);
    await ac(tester);
    expect(find.text('Yarın 01:00'), findsOneWidget);
  });

  testWidgets('örnek yazma alanına gelir, kaydedilmez', (tester) async {
    await ac(tester);
    await dokun(tester, ayse);
    expect(metin(tester), ayse);
    // Çip ve arkadaki örnek.
    expect(find.text('Yarın 15:00'), findsNWidgets(2));
    expect(await vt.select(vt.gorevler).get(), isEmpty);

    await tester.tap(find.bySemanticsLabel('Kaydet'));
    await tester.pumpAndSettle();
    await kapat(tester);
    expect((await vt.select(vt.gorevler).get()).single.ad, 'Ayşe’yi ara');
    expect(find.text(plan), findsNothing);
  });

  testWidgets('yarım kalan yazının üstüne yazılmaz', (tester) async {
    await ac(tester);
    await dokun(tester, 'İlk görevi yaz');
    await tester.enterText(alan, 'yarım kalan');
    await kapat(tester);
    await dokun(tester, ayse);
    expect(metin(tester), 'yarım kalan');
    expect(find.text('Yarım kalan görevin duruyor.'), findsOneWidget);
  });

  testWidgets('dokunulmamış örnek yarım kalan yazı değildir', (tester) async {
    await ac(tester);
    await dokun(tester, ayse);
    await kapat(tester);
    await dokun(tester, camasir);
    expect(metin(tester), camasir);
    expect(find.text('Yarım kalan görevin duruyor.'), findsNothing);
  });

  testWidgets('dokunulmamış örnek sesle eklemeyi durdurmaz', (tester) async {
    telefon.ses.hal = SesDurumu.hazir;
    await ac(tester);
    await dokun(tester, ayse);
    await kapat(tester);
    telefon.hizli.iste('sesle');
    await tester.pumpAndSettle();
    expect(find.text('Dinliyorum'), findsOneWidget);
    expect(metin(tester), isEmpty);
    telefon.ses.bit(SesSonu.duyulmadi);
    await tester.pumpAndSettle();
  });

  testWidgets('değiştirilen örnek yarım kalan yazıdır', (tester) async {
    telefon.ses.hal = SesDurumu.hazir;
    await ac(tester);
    await dokun(tester, ayse);
    await tester.enterText(alan, '$ayse ve Ali’yi');
    await kapat(tester);
    telefon.hizli.iste('sesle');
    await tester.pumpAndSettle();
    expect(metin(tester), '$ayse ve Ali’yi');
    expect(telefon.ses.baslayan, 0);
  });

  testWidgets('mikrofon varsa söylemeyi de önerir', (tester) async {
    const yazarak = 'Zamanını da yazarsan vakti gelince üç kez hatırlatır.';
    const sesle =
        'Yaz ya da söyle. Zamanını da eklersen vakti gelince üç kez '
        'hatırlatır.';
    await ac(tester);
    expect(find.text(yazarak), findsOneWidget);

    telefon.ses.hal = SesDurumu.hazir;
    await tester.pumpWidget(const SizedBox.shrink());
    await ac(tester);
    expect(find.text(sesle), findsOneWidget);
    expect(find.text(yazarak), findsNothing);
  });

  testWidgets('küçük ve yan çevrilmiş telefonda taşmaz, kayar', (tester) async {
    await ac(tester);
    for (final boyut in [
      const Size(360, 592),
      const Size(320, 568),
      const Size(844, 390),
    ]) {
      tester.view.physicalSize = boyut;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$boyut');
    }
    await dokun(tester, camasir);
    expect(metin(tester), camasir);
  });

  testWidgets('örnekler dokunulacak boydadır, 2 kat yazıda taşmaz', (
    tester,
  ) async {
    await ac(tester);
    final boy = tester.getSize(
      find.ancestor(of: find.text(plan), matching: find.byType(InkWell)),
    );
    expect(boy.height, greaterThanOrEqualTo(60));
    await tester.pumpWidget(const SizedBox.shrink());
    await ac(tester, yazi: 2);
    await dokun(tester, camasir);
    expect(find.byType(HizliEkleme), findsOneWidget);
  });
}
