import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/hazirlik.dart';
import 'package:mim/app/uygulama.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Yayın derlemesinde kullanılmayan ikon dosyaları pakete girmesin.
  LucideIcons.forceCompileTimeTreeShaking();
  lisanslariEkle();
  final kap = ProviderContainer();
  await tercihleriBekle(kap);
  runApp(
    UncontrolledProviderScope(container: kap, child: const MimUygulamasi()),
  );
}
