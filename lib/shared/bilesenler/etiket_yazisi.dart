import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Etiket: renkli nokta ve ad.
class EtiketYazisi extends StatelessWidget {
  /// Etiketi kurar.
  const new({required this.ad, this.renk = Renk.gri, super.key});

  /// Etiketin adı.
  final String ad;

  /// Noktanın rengi; seçilmemişse gri.
  final Renk renk;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: renk.tema(r),
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
        Flexible(
          child: Text(
            ad,
            style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
        ),
      ],
    );
  }
}
