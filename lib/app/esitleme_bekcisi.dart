import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Uygulama açık kaldıkça hesabı kendiliğinden eşitler. Hesapsız derlemede ve
/// girilmemişken ağa çıkılmaz.
final esitlemeBekcisiSaglayici = Provider<void>((ref) {
  final hesap = ref.watch(hesapSaglayici);
  if (hesap == null) return;
  final bekci = _Bekci(
    ref.watch(veritabaniSaglayici),
    hesap,
    ref.watch(saatSaglayici),
  );
  ref.onDispose(bekci.kapat);
});

/// Ne zaman eşitleneceğine karar verir: açılınca, öne gelince ve girilince
/// hemen; yazınca [_yazinca] sonra; çıkarken beklemeden; açık durdukça
/// [_acikken] arayla. Olmazsa [_olmayinca] kadar bekler; kişiyi bekleyen
/// hesabı en uzunuyla dener. Arkadayken durur.
class _Bekci {
  new(this._vt, this._hesap, this._simdi) {
    // Mim açılırken çıkılmış olabilir.
    _arkada = const {
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    }.contains(WidgetsBinding.instance.lifecycleState);
    // Bildirim perdesi ve izin pencereleri öne gelmek sayılmaz.
    _yasam = AppLifecycleListener(onHide: _arkaya, onShow: _one);
    _dinlenenler = [
      _vt
          .tableUpdates(
            TableUpdateQuery.onAllTables([_vt.degisiklikler, _vt.ayarlar]),
          )
          .listen((_) => _yazildi()),
      _hesap.oturumAcildi.listen((_) {
        _olmayan = 0;
        _esitle();
      }),
    ];
    _esitle();
  }

  static const _yazinca = Duration(seconds: 2);
  static const _acikken = Duration(minutes: 1);

  /// Öne gelince anahtara yeniden bakmak için geçmesi gereken süre.
  static const _bakma = Duration(minutes: 10);
  static const _olmayinca = [
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  final Veritabani _vt;
  final Hesap _hesap;
  final DateTime Function() _simdi;

  late final List<StreamSubscription<void>> _dinlenenler;

  late final AppLifecycleListener _yasam;

  Timer? _sonraki;
  Timer? _yazinki;
  var _arkada = false;
  var _kapali = false;

  var _suruyor = false;

  /// Eşitleme sürerken bir daha istendi.
  var _yeniden = false;

  /// Eşitleme sürerken bir şey yazıldı; eşitlemenin kendisi de yazar.
  var _arada = false;

  /// Üst üste kaç kez olmadı.
  var _olmayan = 0;

  /// Anahtara en son bakılan an.
  DateTime? _bakilan;

  void kapat() {
    _kapali = true;
    _durdur();
    _yasam.dispose();
    for (final d in _dinlenenler) {
      unawaited(d.cancel());
    }
  }

  void _durdur() {
    _sonraki?.cancel();
    _yazinki?.cancel();
    _yazinki = null;
  }

  void _one() {
    _arkada = false;
    _olmayan = 0;
    // Anahtarı bulamayan telefon "eski telefonunda Mim'i bir kez aç" der.
    if (_bakilan case final an?) {
      if (!_hesap.anahtarYerinde || _simdi().difference(an) >= _bakma) {
        _bakilan = null;
      }
    }
    _esitle();
  }

  /// Telefon Mim'i birazdan durdurabilir; bekleyen varsa hemen gider.
  void _arkaya() {
    _arkada = true;
    _durdur();
    _calistir(() async {
      if (await _hesap.gonderilecekVar() && _arkada) _esitle();
    });
  }

  void _yazildi() {
    if (_suruyor) {
      _arada = true;
    } else if (!_arkada) {
      _yazinki?.cancel();
      _yazinki = Timer(_yazinca, _yazilaniGonder);
    }
  }

  void _yazilaniGonder() => _calistir(() async {
    if (!await _hesap.gonderilecekVar() || _arkada) return;
    _olmayan = 0;
    _esitle();
  });

  void _esitle() {
    if (_kapali) return;
    if (_suruyor) {
      _yeniden = true;
      return;
    }
    _suruyor = true;
    _arada = false;
    _durdur();
    _calistir(() async {
      EsitlemeSonu son = const Olmadi();
      try {
        son = await _hesap.esitle();
      } finally {
        _suruyor = false;
        _bitti(son);
      }
    });
  }

  void _bitti(EsitlemeSonu son) {
    if (_kapali) return;
    final yeniden = _yeniden;
    _yeniden = false;
    var bekle = _acikken;
    switch (son) {
      case Bitti():
        _olmayan = 0;
      case Durdu():
        _olmayan = 0;
        bekle = _olmayinca.last;
      case Olmadi(bekle: final enAz):
        bekle = _olmayinca[min(_olmayan, _olmayinca.length - 1)];
        if (enAz != null && enAz > bekle) bekle = enAz;
        _olmayan++;
    }
    if (son is! Olmadi) _calistir(_anahtaraBak);
    if (yeniden) return _esitle();
    if (_arkada) return;
    _sonraki = Timer(bekle, _esitle);
    if (_arada) _yazildi();
  }

  Future<void> _anahtaraBak() async {
    final an = _simdi();
    if (_bakilan case final eski? when Gun.an(eski) == Gun.an(an)) return;
    _bakilan = an;
    await _hesap.anahtariKoru();
  }

  void _calistir(Future<void> Function() yap) =>
      unawaited(yap().then((_) {}, onError: TelefonHatasi.bildir));
}
