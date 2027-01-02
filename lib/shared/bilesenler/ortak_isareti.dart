import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

/// "Bu görev öbür telefonda da görünür" diyen iki kişi simgesi.
class OrtakIsareti extends StatelessWidget {
  /// İşareti kurar.
  const new({required this.ad, required this.renk, this.boy = 16, super.key});

  /// Ekran okuyucunun okuduğu: "Ayşe ile birlikte".
  final String ad;

  /// Çizginin rengi.
  final Color renk;

  /// Eni ve boyu.
  final double boy;

  /// Aynı anlamdaki düğme ve satırların simgesi.
  static const IconData simge = LucideIcons300.usersRound;

  @override
  Widget build(BuildContext context) =>
      Icon(simge, size: boy, color: renk, semanticLabel: ad);
}
