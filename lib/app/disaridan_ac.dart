import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/yazma/presentation/yazma_istegi.dart';

/// Ekran dışından gelen isteğin yerini açar: bildirim, widget, kutucuk,
/// kısayol ve Siri. Hepsi Bugün'ün üstüne açılır ki geri dönülecek yer belli
/// olsun.
class DisaridanAcici {
  /// Yönlendirmeyi ve depoyu [_ref]'ten okur.
  const new(this._ref);

  final Ref _ref;

  /// Dokunulan bildirimin yeri.
  Future<void> bildirim(BildirimYaniti y) async {
    switch (y.tur) {
      case BildirimTuru.gorev:
        await _gorev(y.gorev, ek: '?bildirim');
      case BildirimTuru.deneme:
        _ustune('/kontrol?geldi');
      case BildirimTuru.aksamSorusu:
        _yaz();
      case BildirimTuru.haftalikBakis:
        _ustune('/haftalik');
      case BildirimTuru.sabahOzeti || BildirimTuru.uygulamayiAc:
        _bugun();
    }
  }

  /// Widget, kutucuk, kısayol veya Siri'nin isteği: "yaz", "sesle",
  /// `gorev/<kimlik>` veya "bugun".
  Future<void> istek(String istek) async {
    switch (istek.split('/')) {
      case ['yaz']:
        _yaz();
      case ['sesle']:
        _yaz(sesle: true);
      case ['gorev', final kimlik]:
        await _gorev(kimlik);
      case _:
        _bugun();
    }
  }

  void _bugun() {
    final yollar = _ref.read(yonlendirmeSaglayici);
    // Alttan açılmış sayfa, dönülen ekranın üstünde kalmasın.
    yollar.routerDelegate.navigatorKey.currentState?.popUntil(
      (yol) => yol.settings is Page,
    );
    yollar.go('/');
  }

  void _yaz({bool sesle = false}) {
    _bugun();
    _ref.read(yazmaIstegiSaglayici.notifier).iste(sesle: sesle);
  }

  void _ustune(String yol) {
    _bugun();
    unawaited(_ref.read(yonlendirmeSaglayici).push(yol));
  }

  /// Bildirim veya widget eski kalmış olabilir; olmayan görevin ekranı
  /// açılmaz.
  Future<void> _gorev(String? kimlik, {String ek = ''}) async {
    _bugun();
    if (kimlik == null) return;
    if (await _ref.read(gorevDeposuSaglayici).varMi(kimlik)) {
      unawaited(_ref.read(yonlendirmeSaglayici).push('/gorev/$kimlik$ek'));
    }
  }
}
