import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Ekranların gösterdiği an: her dakika başında ve uygulama öne gelince
/// yenilenir. Kayıt yaparken bunun yerine [saatSaglayici] okunur.
final anSaglayici = NotifierProvider<AnDenetimi, DateTime>(AnDenetimi.new);

/// Bugün; yalnız gün dönünce değişir.
final bugunkuGunSaglayici = Provider<Gun>(
  (ref) => Gun.an(ref.watch(anSaglayici)),
);

/// [anSaglayici]'yı yeniler.
class AnDenetimi extends Notifier<DateTime> {
  Timer? _dakika;

  @override
  DateTime build() {
    final yasam = AppLifecycleListener(onResume: _yenile);
    ref.onDispose(() {
      _dakika?.cancel();
      yasam.dispose();
    });
    final an = ref.watch(saatSaglayici)();
    _kur(an);
    return an;
  }

  void _yenile() {
    final an = ref.read(saatSaglayici)();
    _kur(an);
    state = an;
  }

  void _kur(DateTime an) {
    _dakika?.cancel();
    final gecen = Duration(
      seconds: an.second,
      milliseconds: an.millisecond,
      microseconds: an.microsecond,
    );
    _dakika = Timer(const Duration(minutes: 1) - gecen, _yenile);
  }
}
