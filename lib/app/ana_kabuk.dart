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
  late final AppLifecycleListener _yasam;

  @override
  void initState() {
    super.initState();
    _yasam = AppLifecycleListener(onResume: _istegiKarsila);
    ref.listenManual(yazmaIstegiSaglayici, (_, istek) {
      if (istek != null) _istegiKarsila();
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _yasam.dispose();
    super.dispose();
  }

  /// İstek, uygulama önde ve Bugün'e dönüş çizilmişken karşılanır. Android,
  /// pencere odağı almadan istenen klavyeyi göstermez.
  void _istegiKarsila() => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      final hal = WidgetsBinding.instance.lifecycleState;
      final onde = hal == null || hal == AppLifecycleState.resumed;
      if (!mounted || !onde) return;
      final yol = ref.read(yazmaIstegiSaglayici.notifier).al();
      if (yol != null) _yaz(sesle: yol == YazmaYolu.ses);
    })
    ..ensureVisualUpdate();

  void _yaz({bool sesle = false}) =>
      unawaited(yazmaAlaniAc(context, ref, sesle: sesle));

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
