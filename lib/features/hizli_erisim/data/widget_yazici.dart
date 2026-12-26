import 'dart:convert';

import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim.dart';
import 'package:mim/features/hizli_erisim/domain/widget_ozeti.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Widget'ın özetini görevlerle eşitler.
class WidgetYazici {
  /// `simdi` şu anki yerel zamanı verir.
  new(this._depo, this._ayarlar, this._telefon, {required this._simdi});

  final GorevDeposu _depo;
  final AyarDeposu _ayarlar;
  final HizliErisim _telefon;
  final DateTime Function() _simdi;

  Future<void>? _calisan;
  var _yeniden = false;
  String? _son;

  /// Özeti yazar; içerik aynıysa telefona dokunmaz. Çalışırken gelen istekler
  /// birleşir. Hata hatırlatmaları durdurmasın diye yalnız bildirilir.
  Future<void> yaz() {
    if (_calisan case final c?) {
      _yeniden = true;
      return c;
    }
    return _calisan = _dongu().whenComplete(() => _calisan = null);
  }

  Future<void> _dongu() async {
    do {
      _yeniden = false;
      try {
        await _yaz();
      } on Object catch (e, iz) {
        TelefonHatasi.bildir(e, iz);
      }
    } while (_yeniden);
  }

  Future<void> _yaz() async {
    final simdi = _simdi();
    final gorevler = await _depo.tarihliler(
      once: Gun.an(simdi).ekle(ozetSuresi),
    );
    final adiGizle = await _ayarlar.acik(Ayar.adiGizle);
    final ses = await _ayarlar.acik(Ayar.mikrofonVar);
    final ozet = jsonEncode(
      widgetOzeti(gorevler, simdi, adiGizle: adiGizle, ses: ses).json,
    );
    if (ozet == _son) return;
    await _telefon.ozetYaz(ozet);
    _son = ozet;
  }
}
