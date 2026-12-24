import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/uygulama.dart';

void main() {
  // Yayın derlemesinde kullanılmayan ikon dosyaları pakete girmesin.
  LucideIcons.forceCompileTimeTreeShaking();
  runApp(const ProviderScope(child: MimUygulamasi()));
}
