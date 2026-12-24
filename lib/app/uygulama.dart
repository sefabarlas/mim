import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/hatirlatma_bekcisi.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/shared/tema/mim_theme.dart';

const _turkce = Locale('tr', 'TR');

/// Uygulamanın kökü: dili Türkçedir, açık ve koyu temada telefonu izler.
class MimUygulamasi extends ConsumerWidget {
  /// Uygulamayı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(hatirlatmaBekcisiSaglayici);
    return MaterialApp.router(
      title: 'Mim',
      debugShowCheckedModeBanner: false,
      theme: MimTema.acik(),
      darkTheme: MimTema.koyu(),
      locale: _turkce,
      supportedLocales: const [_turkce],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(yonlendirmeSaglayici),
    );
  }
}
