import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _turkce = Locale('tr', 'TR');

/// Uygulamanın kökü: dili Türkçedir, açık ve koyu temada telefonu izler.
class MimUygulamasi extends ConsumerWidget {
  /// Uygulamayı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Mim',
    debugShowCheckedModeBanner: false,
    // Mim teması Görev 2'de gelir.
    theme: ThemeData(brightness: Brightness.light),
    darkTheme: ThemeData(brightness: Brightness.dark),
    locale: _turkce,
    supportedLocales: const [_turkce],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(appBar: AppBar(title: const Text('Bugün'))),
  );
}
