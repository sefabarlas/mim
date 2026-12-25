import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Günün yedeğini alır ve çöpte süresi dolanları siler: açılınca, öne gelince
/// ve uygulama açıkken gün dönünce. Görevler yalnız Mim açılınca veya bildirim
/// düğmesiyle değiştiği için arka planda ayrıca çalışmaz.
final korumaBekcisiSaglayici = Provider<void>((ref) {
  final yedekci = ref.watch(yedekciSaglayici);
  final cop = ref.watch(copDeposuSaglayici);

  // Önce yedek: süresi dolan, son kez bugünün yedeğinde bulunur.
  void koru() {
    Future<void> yap(Future<void> Function() yapilacak) =>
        yapilacak().then((_) {}, onError: TelefonHatasi.bildir);
    unawaited(
      yap(yedekci.gunlukAl).whenComplete(() => yap(cop.suresiDolanlariSil)),
    );
  }

  final yasam = AppLifecycleListener(onResume: koru);
  ref
    ..onDispose(yasam.dispose)
    ..listen(bugunkuGunSaglayici, (_, _) => koru());
  koru();
});
