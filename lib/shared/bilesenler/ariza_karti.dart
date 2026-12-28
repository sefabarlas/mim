import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bir şeyin neden olmadığı ve ne yapılacağı.
class ArizaKarti extends StatelessWidget {
  /// Kartı kurar.
  const new({required this.ad, required this.metin, super.key});

  /// Ne olmadığı.
  final String ad;

  /// Nedeni ve yapılacak.
  final String metin;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: r.hataZemin,
          borderRadius: BorderRadius.circular(MimKose.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MimBosluk.b5,
            vertical: MimBosluk.b4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MimBosluk.b3,
            children: [
              Icon(LucideIcons300.triangleAlert, size: 24, color: r.hata),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      ad,
                      style: MimYazi.etiket.copyWith(
                        color: r.hata,
                        height: 22 / 16,
                        fontVariations: const [FontVariation('wght', 650)],
                      ),
                    ),
                    Text(metin, style: MimYazi.ikincil.copyWith(color: r.hata)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
