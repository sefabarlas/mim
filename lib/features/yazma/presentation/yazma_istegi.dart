import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Yazma alanı neyle açılsın.
enum YazmaYolu {
  /// Klavyeyle.
  klavye,

  /// Dinleyerek.
  ses,
}

/// Yazma alanını ekran dışından açtırır: bildirim istek bırakır, sekmelerin
/// çerçevesi görünür olunca karşılar. Uygulama daha açılıyor olabilir.
final yazmaIstegiSaglayici = NotifierProvider<YazmaIstegi, YazmaYolu?>(
  YazmaIstegi.new,
);

/// Karşılanmayı bekleyen istek; yoksa `null`.
class YazmaIstegi extends Notifier<YazmaYolu?> {
  @override
  YazmaYolu? build() => null;

  /// Yazma alanı açılsın.
  void iste({bool sesle = false}) =>
      state = sesle ? YazmaYolu.ses : YazmaYolu.klavye;

  /// Bekleyen isteği alır.
  YazmaYolu? al() {
    final yol = state;
    state = null;
    return yol;
  }
}
