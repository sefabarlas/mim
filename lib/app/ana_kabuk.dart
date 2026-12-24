import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';

/// Sekmelerin ortak çerçevesi: yüzen çubuk, + düğmesi ve geri al çubuğunun
/// yeri.
class AnaKabuk extends ConsumerWidget {
  /// Çerçeveyi kurar.
  const new({
    required this.secili,
    required this.onSec,
    required this.child,
    super.key,
  });

  /// Seçili sekmenin sırası.
  final int secili;

  /// Sekme seçilince çalışır.
  final ValueChanged<int> onSec;

  /// Seçili ekran.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope(
    // Geri tuşu önce Bugün'e döner, oradan çıkar.
    canPop: secili == 0,
    onPopInvokedWithResult: (cikti, _) {
      if (!cikti) onSec(0);
    },
    child: Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: SekmeCubugu(
        secili: secili,
        onSec: onSec,
        // Yaklaşan ve Listeler dördüncü dilimde açılır.
        sekmeler: const [Sekme.bugun, Sekme.gelen],
        gelenSayisi: ref.watch(gelenKutusuSaglayici).value?.length ?? 0,
        onEkle: () => unawaited(yazmaAlaniAc(context, ref)),
      ),
    ),
  );
}
