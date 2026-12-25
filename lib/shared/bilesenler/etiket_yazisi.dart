import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Renk noktalı etiket adı.
class EtiketYazisi extends StatelessWidget {
  /// Görev satırındaki etiketi kurar.
  const new({
    required this.ad,
    this.renk = Renk.gri,
    this.kalin = false,
    super.key,
  }) : _cipte = false;

  /// Çipin içindeki etiket; yazısı çipten gelir.
  const new cip({required this.ad, required this.renk, super.key})
    : _cipte = true,
      kalin = false;

  /// Yazıldığı gibi ad.
  final String ad;

  /// Noktanın rengi.
  final Renk renk;

  /// Kalın mı; görev ekranındaki değer gibi.
  final bool kalin;

  final bool _cipte;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      RenkNoktasi(renk: renk, boy: 8),
      Flexible(
        child: Text(
          ad,
          style: _cipte
              ? null
              : MimYazi.ikincil.copyWith(
                  color: context.mimRenkler.metinIkincil,
                  fontWeight: kalin ? FontWeight.w600 : null,
                  fontVariations: kalin
                      ? const [FontVariation('wght', 600)]
                      : null,
                ),
        ),
      ),
    ],
  );
}
