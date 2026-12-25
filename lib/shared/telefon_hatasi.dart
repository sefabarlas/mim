import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bildirim, widget veya kısayol tarafında bir iş yapılamadı. Asıl hatanın
/// metni görevin adını taşıyabilir; yalnız türü ve kodu tutulur.
final class TelefonHatasi implements Exception {
  /// Asıl hatadan.
  new(Object neden)
    : tur = '${neden.runtimeType}',
      kod = neden is PlatformException ? neden.code : null;

  /// Asıl hatanın türü.
  final String tur;

  /// Telefonun hata kodu.
  final String? kod;

  /// [neden]i görev adı olmadan bildirir.
  static void bildir(Object neden, StackTrace iz) => FlutterError.reportError(
    FlutterErrorDetails(
      exception: TelefonHatasi(neden),
      stack: iz,
      library: 'mim',
    ),
  );

  @override
  String toString() => 'TelefonHatasi($tur, ${kod ?? 'kodsuz'})';
}
