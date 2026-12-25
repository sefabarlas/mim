import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Yazma alanını ekran dışından açtırır: bildirim istek bırakır, sekmelerin
/// çerçevesi görünür olunca karşılar. Uygulama daha açılıyor olabilir.
final yazmaIstegiSaglayici = NotifierProvider<YazmaIstegi, bool>(
  YazmaIstegi.new,
);

/// Karşılanmayı bekleyen istek var mı.
class YazmaIstegi extends Notifier<bool> {
  @override
  bool build() => false;

  /// Yazma alanı açılsın.
  void iste() => state = true;

  /// Bekleyen isteği alır; yoksa `false` döner.
  bool al() {
    final vardi = state;
    state = false;
    return vardi;
  }
}
