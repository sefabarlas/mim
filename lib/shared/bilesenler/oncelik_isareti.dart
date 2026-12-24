import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Öncelik düzeyi: dolu çubuk sayısı ve sözcük. Renk kullanmaz.
class OncelikIsareti extends StatelessWidget {
  /// İşareti kurar; [Oncelik.yok] için çizilmez.
  const new({required this.duzey, super.key})
    : assert(duzey != Oncelik.yok, 'Önceliği olmayan görevde gösterilmez');

  /// Öncelik.
  final Oncelik duzey;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final yuksek = duzey == Oncelik.yuksek;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        OncelikCubuklari(duzey: duzey),
        Text(
          duzey.metin,
          style: MimYazi.ikincil.copyWith(
            color: yuksek ? r.metin : r.metinIkincil,
            fontWeight: yuksek ? FontWeight.w600 : null,
            fontVariations: yuksek ? const [FontVariation('wght', 600)] : null,
          ),
        ),
      ],
    );
  }
}

/// Önceliğin dolu çubukları, sözcüksüz.
class OncelikCubuklari extends StatelessWidget {
  /// Çubukları kurar.
  const new({required this.duzey, super.key});

  /// Öncelik.
  final Oncelik duzey;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        for (final (i, boy) in const [5.0, 8.5, 12.0].indexed)
          Container(
            width: 3,
            height: boy,
            decoration: BoxDecoration(
              color: i < duzey.index ? r.metin : r.cizgi,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
