import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

void main() {
  Future<BuildContext> ac(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MimUygulamasi()));
    return tester.element(find.text('Bugün'));
  }

  testWidgets('uygulama Bugün başlığıyla açılır', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MimUygulamasi()));

    expect(find.text('Bugün'), findsOneWidget);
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
    final koyu = tester.element(find.text('Bugün'));
    expect(Theme.of(koyu).brightness, Brightness.dark);
    expect(koyu.mimRenkler, MimRenkler.koyu);
  });
}
