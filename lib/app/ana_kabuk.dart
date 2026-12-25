import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/features/yazma/presentation/yazma_istegi.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';

/// Sekmelerin ortak çerçevesi: yüzen çubuk, + düğmesi ve geri al çubuğunun
/// yeri. Bildirimin istediği yazma alanını da bu açar.
class AnaKabuk extends ConsumerStatefulWidget {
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
  ConsumerState<AnaKabuk> createState() => _AnaKabukDurumu();
}

class _AnaKabukDurumu extends ConsumerState<AnaKabuk> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(yazmaIstegiSaglayici, (_, istendi) {
      if (istendi) _kareSonunda(_istegiKarsila);
    }, fireImmediately: true);
  }

  /// Bugün'e dönüş çizildikten sonra; alan onun üstüne açılır.
  void _kareSonunda(VoidCallback yap) => WidgetsBinding.instance
    ..addPostFrameCallback((_) => yap())
    ..ensureVisualUpdate();

  void _istegiKarsila() {
    if (mounted && ref.read(yazmaIstegiSaglayici.notifier).al()) _yaz();
  }

  void _yaz() => unawaited(yazmaAlaniAc(context, ref));

  @override
  Widget build(BuildContext context) => PopScope(
    // Geri tuşu önce Bugün'e döner, oradan çıkar.
    canPop: widget.secili == 0,
    onPopInvokedWithResult: (cikti, _) {
      if (!cikti) widget.onSec(0);
    },
    child: Scaffold(
      extendBody: true,
      body: widget.child,
      bottomNavigationBar: SekmeCubugu(
        secili: widget.secili,
        onSec: widget.onSec,
        gelenSayisi: ref.watch(gelenKutusuSaglayici).value?.length ?? 0,
        onEkle: _yaz,
      ),
    ),
  );
}
