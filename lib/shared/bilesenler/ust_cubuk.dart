import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Alt ekranların üst çubuğu: solda geri, sağda en çok bir düğme.
class UstCubuk extends StatelessWidget {
  /// Çubuğu kurar.
  const new({this.sag, super.key});

  /// Sağdaki düğme.
  final Widget? sag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: MimBosluk.b4,
      vertical: MimBosluk.b1,
    ),
    child: SizedBox(
      height: MimBoyut.ustBar,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          UstDugme(
            ad: 'Geri',
            ikon: LucideIcons300.chevronLeft,
            onBas: () => Navigator.maybePop(context),
          ),
          ?sag,
        ],
      ),
    ),
  );
}

/// Üst çubuktaki yuvarlak düğme.
class UstDugme extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({
    required this.ad,
    required this.ikon,
    required this.onBas,
    super.key,
  });

  /// Ekran okuyucunun okuduğu ad.
  final String ad;

  /// İkonu.
  final IconData ikon;

  /// Dokununca.
  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return IconButton(
      tooltip: ad,
      style: IconButton.styleFrom(
        backgroundColor: r.zeminYukseltilmis,
        foregroundColor: r.metin,
        fixedSize: const Size.square(MimBoyut.dokunmaMin),
      ),
      onPressed: onBas,
      icon: Icon(ikon, size: 24),
    );
  }
}
