import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Alt ekranların üst çubuğu: solda geri, sağda en çok bir düğme.
class UstCubuk extends StatelessWidget {
  /// Çubuğu kurar.
  const new({this.ad, this.sag, super.key});

  /// Ekranın adı; büyük başlığı olan ekranda yoktur.
  final String? ad;

  /// Sağdaki düğme.
  final Widget? sag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: MimBosluk.b4,
      vertical: MimBosluk.b1,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MimBoyut.ustBar),
      child: Row(
        spacing: MimBosluk.b2,
        children: [
          const GeriDugmesi(),
          Expanded(
            child: ad == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(left: MimBosluk.b1),
                    child: Semantics(
                      header: true,
                      child: Text(
                        ad!,
                        style: MimYazi.ustBarBasligi.copyWith(
                          color: context.mimRenkler.metin,
                        ),
                      ),
                    ),
                  ),
          ),
          ?sag,
        ],
      ),
    ),
  );
}

/// Önceki ekrana döner.
class GeriDugmesi extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context) => UstDugme(
    ad: 'Geri',
    ikon: LucideIcons300.chevronLeft,
    onBas: () => Navigator.maybePop(context),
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
