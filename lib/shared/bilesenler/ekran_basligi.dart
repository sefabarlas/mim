import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Sekme ekranının büyük başlığı ve altındaki bilgi.
class EkranBasligi extends StatelessWidget {
  /// Başlığı kurar.
  const new({required this.ad, this.alt, this.eylem, super.key});

  /// Ekranın adı.
  final String ad;

  /// Tarih veya sayı gibi tek satırlık bilgi.
  final String? alt;

  /// Sağdaki yuvarlak düğme.
  final Widget? eylem;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MimBosluk.b5,
        MimBosluk.b3,
        MimBosluk.b4,
        MimBosluk.b4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MimBoyut.dokunmaMin),
            child: Row(
              spacing: MimBosluk.b2,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      ad,
                      style: MimYazi.buyukBaslik.copyWith(color: r.metin),
                      // Başlık zaten büyük; 2 kat yazıda 44'te durur.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 1.3),
                    ),
                  ),
                ),
                ?eylem,
              ],
            ),
          ),
          if (alt case final alt?)
            Text(
              alt,
              style: MimYazi.zaman.copyWith(
                height: 20 / 15,
                fontWeight: FontWeight.w400,
                fontVariations: const [FontVariation('wght', 400)],
                fontFeatures: const [],
                color: r.metinIkincil,
              ),
            ),
        ],
      ),
    );
  }
}
