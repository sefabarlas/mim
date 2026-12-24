import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

import '../yardimci/uygulama.dart';

void main() {
  late Veritabani vt;
  setUp(() => vt = bellekVeritabani());
  tearDown(() => vt.close());

  // Tarih yalnız Bugün başlığının altında yazar; "Bugün" sekmede de var.
  final baslik = find.text('24 Aralık Perşembe');

  Future<BuildContext> ac(WidgetTester tester) async {
    await mimAc(tester, vt: vt, simdi: () => DateTime(2026, 12, 24, 15, 5));
    return tester.element(baslik);
  }

  testWidgets('uygulama Bugün başlığıyla açılır', (tester) async {
    await ac(tester);

    expect(baslik, findsOneWidget);
  });

  testWidgets('+ düğmesi yazma alanını açar', (tester) async {
    await ac(tester);
    await tester.tap(find.byType(EkleDugmesi));
    await tester.pumpAndSettle();
    expect(find.text('Aklında ne var?'), findsOneWidget);
  });

  testWidgets('telefonun dili başka olsa da uygulama Türkçedir', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    final context = await ac(tester);

    expect(Localizations.localeOf(context), const Locale('tr', 'TR'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'İptal');
  });

  testWidgets('tema telefonun açık ve koyu ayarını izler', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final context = await ac(tester);
    expect(Theme.of(context).brightness, Brightness.light);
    expect(context.mimRenkler, MimRenkler.acik);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    final koyu = tester.element(baslik);
    expect(Theme.of(koyu).brightness, Brightness.dark);
    expect(koyu.mimRenkler, MimRenkler.koyu);
  });
}
