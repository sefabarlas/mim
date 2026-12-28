import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Süren işin ne kadarının bittiği; ince çubuk.
class IlerlemeCubugu extends StatelessWidget {
  /// Çubuğu kurar.
  const new({required this.ad, required this.oran, super.key});

  /// Ekran okuyucunun okuduğu ad.
  final String ad;

  /// Bitenin bütüne oranı, 0–1.
  final double oran;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return LinearProgressIndicator(
      value: oran,
      semanticsLabel: ad,
      minHeight: 6,
      color: r.metinMarka,
      backgroundColor: r.cizgi,
      borderRadius: BorderRadius.circular(MimKose.tam),
    );
  }
}
