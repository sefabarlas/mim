import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Sekmelerin üstüne açılan ekran: geri düğmesi, küçük başlık ve kaydırılan
/// içerik ya da boş durum.
class AltEkran extends StatelessWidget {
  /// Ekranı kurar.
  const new({
    required this.cubuk,
    this.icerik = const [],
    this.bos,
    this.onEkle,
    this.altCubuk,
    super.key,
  });

  /// Üstteki çubuk.
  final Widget cubuk;

  /// Kaydırılan parçalar.
  final List<Widget> icerik;

  /// Verilirse içerik yerine ortada durur.
  final BosDurum? bos;

  /// Verilirse sağ altta + düğmesi yüzer.
  final VoidCallback? onEkle;

  /// Altta yüzen çubuk; + düğmesiyle birlikte verilmez.
  final Widget? altCubuk;

  @override
  Widget build(BuildContext context) {
    final alt = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      bottomNavigationBar: altCubuk,
      floatingActionButtonLocation: const _SagAlt(),
      floatingActionButton: switch (onEkle) {
        final onEkle? => EkleDugmesi(onBas: onEkle),
        null => null,
      },
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cubuk,
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  if (bos case final bos?)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom:
                              MediaQuery.viewInsetsOf(context).bottom +
                              MimBoyut.ustBar,
                        ),
                        child: Center(child: bos),
                      ),
                    )
                  else ...[
                    ...icerik,
                    // Son görev, + düğmesinin veya geri al çubuğunun altında
                    // kalmaz.
                    SliverPadding(
                      padding: EdgeInsets.only(
                        bottom:
                            MediaQuery.viewInsetsOf(context).bottom +
                            alt +
                            (onEkle == null && altCubuk == null
                                ? MimBosluk.b10
                                : MimBoyut.kontrol + 2 * MimBosluk.b8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tasarımdaki yeri: sağdan 20, alttan 32. Geri al çubuğu düğmenin üstünde
/// açılır.
class _SagAlt extends FloatingActionButtonLocation {
  const new();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) {
    final alt = max(MimBosluk.b8, g.minViewPadding.bottom);
    return Offset(
      g.scaffoldSize.width - g.floatingActionButtonSize.width - MimBosluk.b5,
      g.scaffoldSize.height - g.floatingActionButtonSize.height - alt,
    );
  }
}
