import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

const _turkce = Locale('tr', 'TR');

/// Uygulamanın kökü: dili Türkçedir, açık ve koyu temada telefonu izler.
class MimUygulamasi extends ConsumerWidget {
  /// Uygulamayı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Mim',
    debugShowCheckedModeBanner: false,
    theme: MimTema.acik(),
    darkTheme: MimTema.koyu(),
    locale: _turkce,
    supportedLocales: const [_turkce],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    // Bugün ekranı Görev 10'da gelir; o zamana dek yalnız yazma alanı açılır.
    home: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Bugün')),
        floatingActionButton: EkleDugmesi(
          onBas: () => unawaited(yazmaAlaniAc(context, ref)),
        ),
      ),
    ),
  );
}
