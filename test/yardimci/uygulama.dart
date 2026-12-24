import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bellek içi veritabanı; akışları, testin sonunda zamanlayıcı bırakmaz.
Veritabani bellekVeritabani() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// [ekran]'ı sağlayıcılar, Mim teması ve Türkçe ile açar.
Future<void> uygulamaKur(
  WidgetTester tester,
  Widget ekran, {
  required Veritabani vt,
  required DateTime Function() simdi,
  double yazi = 1,
  Size boyut = const Size(390, 844),
  TargetPlatform platform = TargetPlatform.android,
  Brightness parlaklik = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = boyut;
  addTearDown(tester.view.reset);
  final tema = parlaklik == Brightness.light ? MimTema.acik() : MimTema.koyu();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        saatSaglayici.overrideWithValue(simdi),
        veritabaniSaglayici.overrideWithValue(vt),
      ],
      child: MaterialApp(
        theme: tema.copyWith(platform: platform),
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: yazi,
          maxScaleFactor: yazi,
          child: child!,
        ),
        home: ekran,
      ),
    ),
  );
}
