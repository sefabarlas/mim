import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Liste veya etiketin renk noktası. Anlamı yanındaki ad taşır.
class RenkNoktasi extends StatelessWidget {
  /// Noktayı kurar.
  const new({required this.renk, this.boy = 12, super.key});

  /// Noktanın rengi.
  final Renk renk;

  /// Çapı; çip ve satırda 8.
  final double boy;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: renk.tema(context.mimRenkler),
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(dimension: boy),
  );
}
