import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Yazma alanını açan + düğmesi.
class EkleDugmesi extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({required this.onBas, this.golgeli = true, super.key});

  /// Dokununca çalışır.
  final VoidCallback onBas;

  /// Tek başına yüzerken gölgesi vardır, sekme çubuğunda yoktur.
  final bool golgeli;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: golgeli ? context.mimGolge.lg : null,
    ),
    child: FloatingActionButton(
      // Birden çok ekranda durur; ortak geçiş hareketi çakışır.
      heroTag: null,
      onPressed: onBas,
      child: const Icon(
        LucideIcons300.plus,
        size: 28,
        semanticLabel: 'Görev ekle',
      ),
    ),
  );
}
