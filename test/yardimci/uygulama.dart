import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim_saglayicilari.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/shared/paylasim.dart';
import 'package:mim/shared/tema/mim_theme.dart';

import 'sahte_telefon.dart';

/// Bellek içi veritabanı; akışları, testin sonunda zamanlayıcı bırakmaz.
Veritabani bellekVeritabani() => Veritabani(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Bildirimleri, izinleri, widget'ı, yedek klasörünü ve sesi [telefon] ile
/// değiştirir.
List<Override> telefonla(SahteTelefon telefon) => [
  bildirimlerSaglayici.overrideWithValue(telefon),
  telefonIzinleriSaglayici.overrideWithValue(telefon),
  hizliErisimSaglayici.overrideWithValue(telefon.hizli),
  yedekKlasoruSaglayici.overrideWithValue(telefon.yedek),
  sesDinleyiciSaglayici.overrideWithValue(telefon.ses),
  paylasimSaglayici.overrideWithValue(telefon.paylasim),
];

/// [ekran]'ı sağlayıcılar, Mim teması ve Türkçe ile açar.
Future<void> uygulamaKur(
  WidgetTester tester,
  Widget ekran, {
  required Veritabani vt,
  required DateTime Function() simdi,
  SahteTelefon? telefon,
  double yazi = 1,
  Size boyut = const Size(390, 844),
  TargetPlatform platform = TargetPlatform.android,
  Brightness parlaklik = Brightness.light,
  List<Override> ekler = const [],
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
        ...telefonla(telefon ?? SahteTelefon()),
        ...ekler,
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

/// Uygulamanın kendisini, bellek içi veritabanı ve verilen saatle açar.
Future<void> mimAc(
  WidgetTester tester, {
  required Veritabani vt,
  required DateTime Function() simdi,
  SahteTelefon? telefon,
  double yazi = 1,
  bool hareketAz = false,
  bool ekranOkuyucu = false,
  List<Override> ekler = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  tester.platformDispatcher
    ..textScaleFactorTestValue = yazi
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: hareketAz,
      accessibleNavigation: ekranOkuyucu,
    );
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        saatSaglayici.overrideWithValue(simdi),
        veritabaniSaglayici.overrideWithValue(vt),
        ...telefonla(telefon ?? SahteTelefon()),
        ...ekler,
      ],
      child: const MimUygulamasi(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Hatırlatma kontrolü kendiliğinden bir daha açılmaz.
Future<void> kontrolGorulsun(Veritabani vt) =>
    AyarDeposu(vt).yaz(Ayar.kontrolGoruldu, acik: true);

/// Sabah özeti, akşam sorusu ve haftalık bakış kurulmaz; yalnız görevler.
Future<void> ritimKapat(Veritabani vt) async {
  final ayarlar = AyarDeposu(vt);
  for (final a in [Ayar.sabahOzeti, Ayar.aksamSorusu, Ayar.haftalikBakis]) {
    await ayarlar.yaz(a, acik: false);
  }
}

/// Kimlikleri k1, k2… olan depo.
GorevDeposu testDeposu(Veritabani vt, DateTime Function() simdi) {
  var no = 0;
  return GorevDeposu(vt, simdi: simdi, kimlikUret: () => 'k${++no}');
}

/// Kimlikleri l1, l2… olan liste ve etiket deposu.
ListeDeposu testListeDeposu(Veritabani vt, DateTime Function() simdi) {
  var no = 0;
  return ListeDeposu(vt, simdi: simdi, kimlikUret: () => 'l${++no}');
}

/// Kimlikleri a1, a2… olan alt görev deposu.
AltGorevDeposu testAltDeposu(Veritabani vt, DateTime Function() simdi) {
  var no = 0;
  return AltGorevDeposu(vt, simdi: simdi, kimlikUret: () => 'a${++no}');
}
