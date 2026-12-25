import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';

/// Telefonun ayarları; uygulama öne gelince yeniden okunur.
final izinlerSaglayici = AsyncNotifierProvider<IzinDenetimi, Izinler>(
  IzinDenetimi.new,
);

/// [izinlerSaglayici]'yı yeniler.
class IzinDenetimi extends AsyncNotifier<Izinler> {
  @override
  Future<Izinler> build() {
    final yasam = AppLifecycleListener(onResume: () => unawaited(yenile()));
    ref.onDispose(yasam.dispose);
    return ref.watch(telefonIzinleriSaglayici).oku();
  }

  /// Ayarları yeniden okur; bu sırada eskisi görünür.
  Future<void> yenile() async {
    final yeni = await AsyncValue.guard(ref.read(telefonIzinleriSaglayici).oku);
    if (ref.mounted) state = yeni;
  }

  /// İzni ister veya ayarını açar.
  Future<void> ac(Izin izin) async {
    await ref.read(telefonIzinleriSaglayici).ac(izin);
    await yenile();
  }
}

/// Rahatsız Etmeyin veya Odak açıkken de gösterilsin mi.
final odaktaGosterSaglayici = StreamProvider<bool>(
  (ref) => ref.watch(ayarDeposuSaglayici).izle(Ayar.odaktaGoster),
);

/// Bugün ekranında uyarılacak kapalı ayar; yoksa `null`. Hiç saatli görev
/// yazmamış ve kontrolü görmemiş olan uyarılmaz.
final uyariSaglayici = Provider<Izin?>((ref) {
  final gerekli =
      (ref.watch(_kontrolGorulduSaglayici).value ?? false) ||
      (ref.watch(_saatliVarSaglayici).value ?? false);
  return gerekli ? ref.watch(izinlerSaglayici).value?.eksik : null;
});

/// [uyariSaglayici]'nın dayandığı her şey okundu mu; okunana kadar `null`
/// “sorun yok” demek değildir.
final uyariBelliSaglayici = Provider<bool>(
  (ref) =>
      ref.watch(izinlerSaglayici)._okundu &&
      ref.watch(_kontrolGorulduSaglayici)._okundu &&
      ref.watch(_saatliVarSaglayici)._okundu,
);

extension<T> on AsyncValue<T> {
  bool get _okundu => hasValue || hasError;
}

final _kontrolGorulduSaglayici = StreamProvider<bool>(
  (ref) => ref.watch(ayarDeposuSaglayici).izle(Ayar.kontrolGoruldu),
);

final _saatliVarSaglayici = StreamProvider<bool>(
  (ref) => ref.watch(gorevDeposuSaglayici).saatliVar(),
);
