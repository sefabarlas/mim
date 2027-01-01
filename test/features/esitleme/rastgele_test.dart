import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';

import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/ortak_deneme.dart';
import '../../yardimci/rastgele_deneme.dart';
import '../../yardimci/sahte_sunucu.dart';

class _SahteOrtam implements DenemeOrtami {
  late final SahteSunucu _sunucu;
  var _acildi = false;

  @override
  Future<DenemeTelefonu> telefon(
    DateTime Function() saat,
    int tohum, {
    String kisi = '',
    Uint8List? anahtar,
  }) {
    if (!_acildi) _sunucu = SahteSunucu(saat, parca: 40);
    _acildi = true;
    return DenemeTelefonu.gir(
      _sunucu,
      saat,
      tohum: tohum,
      kisi: 'kisi$kisi',
      anahtar: anahtar,
    );
  }

  @override
  Future<void> bakim(Duration sure) async => _sunucu.bakim();

  @override
  void yanitiKaybet(DenemeTelefonu t) => t.baglanti.kaybolacakYanit = 1;

  @override
  void kopar(DenemeTelefonu t, int? istek) => t.baglanti
    ..kalanIstek = istek
    ..kaybolacakYanit = 0;

  @override
  void bozuk(DenemeTelefonu t, String? alan) => t.baglanti.alanHatasi =
      alan == null ? null : (_, a) => a == alan ? const Ulasilamadi() : null;

  @override
  Future<void> yedektenDon() async => _sunucu.yedektenDon();
}

/// Uzun deneme: `MIM_TOHUM=1000 MIM_TUR=500 fvm flutter test …`. Düşen tur,
/// adındaki tohumla tek başına yinelenir.
void main() {
  final ilk = int.parse(Platform.environment['MIM_TOHUM'] ?? '1');
  final kac = int.parse(Platform.environment['MIM_TUR'] ?? '12');
  final basla = DateTime(2026, 12, 28, 9);
  for (var tohum = ilk; tohum < ilk + kac; tohum++) {
    final sifirlama = tohum % 4 == 0;
    test('tohum $tohum${sifirlama ? ', sıfırlamalı' : ''}', () async {
      await rastgeleDeneme(
        _SahteOrtam(),
        tohum: tohum,
        basla: basla,
        sifirlama: sifirlama,
      );
    });
    test('ortak tohum $tohum${sifirlama ? ', yedekli' : ''}', () async {
      await ortakDeneme(
        _SahteOrtam(),
        tohum: tohum,
        basla: basla,
        yedek: sifirlama,
      );
    });
  }
}
