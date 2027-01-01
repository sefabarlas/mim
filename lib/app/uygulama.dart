import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/esitleme_bekcisi.dart';
import 'package:mim/app/hatirlatma_bekcisi.dart';
import 'package:mim/app/koruma_bekcisi.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/shared/tema/mim_theme.dart';

const _turkce = Locale('tr', 'TR');

/// Uygulamanın kökü: dili Türkçedir; teması seçilmediyse telefonu izler.
class MimUygulamasi extends ConsumerWidget {
  /// Uygulamayı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(hatirlatmaBekcisiSaglayici)
      ..watch(korumaBekcisiSaglayici)
      ..watch(esitlemeBekcisiSaglayici);
    return MaterialApp.router(
      title: 'Mim',
      debugShowCheckedModeBanner: false,
      theme: MimTema.acik(),
      darkTheme: MimTema.koyu(),
      themeMode: switch (ref.watch(
        tercihlerSaglayici.select((t) => t.value?.tema),
      )) {
        TemaSecimi.acik => ThemeMode.light,
        TemaSecimi.koyu => ThemeMode.dark,
        TemaSecimi.telefon || null => ThemeMode.system,
      },
      locale: _turkce,
      supportedLocales: const [_turkce],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(yonlendirmeSaglayici),
      builder: (context, child) => AnnotatedRegion(
        value: _cubuklar(Theme.of(context).brightness),
        child: child!,
      ),
    );
  }
}

/// Telefonun saat ve gezinme çubuklarındaki simgeler. Seçilen tema telefonun
/// temasına ters olabilir; simgeler ekranın zeminine uyar.
SystemUiOverlayStyle _cubuklar(Brightness tema) {
  final simge = tema == Brightness.light ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarBrightness: tema,
    statusBarIconBrightness: simge,
    systemNavigationBarIconBrightness: simge,
  );
}
