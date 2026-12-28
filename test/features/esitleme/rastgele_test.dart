import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/rastgele_deneme.dart';
import '../../yardimci/sahte_sunucu.dart';

class _SahteOrtam implements DenemeOrtami {
  late final SahteSunucu _sunucu;
  var _acildi = false;

  @override
  Future<DenemeTelefonu> telefon(DateTime Function() saat, int tohum) {
    if (!_acildi) _sunucu = SahteSunucu(saat, parca: 40);
    _acildi = true;
    return DenemeTelefonu.gir(_sunucu, saat, tohum: tohum);
  }

  @override
  Future<void> bakim(Duration sure) async => _sunucu.bakim();

  @override
  void yanitiKaybet(DenemeTelefonu t) => t.baglanti.kaybolacakYanit = 1;
}

/// Uzun deneme: `MIM_TOHUM=1000 MIM_TUR=500 fvm flutter test …`. Düşen tur,
/// adındaki tohumla tek başına yinelenir.
void main() {
  final ilk = int.parse(Platform.environment['MIM_TOHUM'] ?? '1');
  final kac = int.parse(Platform.environment['MIM_TUR'] ?? '12');
  for (var tohum = ilk; tohum < ilk + kac; tohum++) {
    final sifirlama = tohum % 4 == 0;
    test('tohum $tohum${sifirlama ? ', sıfırlamalı' : ''}', () async {
      await rastgeleDeneme(
        _SahteOrtam(),
        tohum: tohum,
        basla: DateTime(2026, 12, 28, 9),
        sifirlama: sifirlama,
      );
    });
  }
}
