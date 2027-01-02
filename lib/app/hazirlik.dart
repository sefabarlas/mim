import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';

/// Uygulamanın sürümü; `pubspec.yaml` ile aynıdır.
const surum = '0.10.0';

/// Tercihler okunana kadar bekler ki ilk kare seçilen temada çizilsin. Uzun
/// sürerse veya okunamazsa uygulama varsayılanlarla açılır.
Future<void> tercihleriBekle(ProviderContainer kap) async {
  final dinleyen = kap.listen(tercihlerSaglayici, (_, _) {});
  try {
    await kap
        .read(tercihlerSaglayici.future)
        .timeout(const Duration(seconds: 2));
  } on Object {
    // Ekranlar okuma hatasını kendileri söyler.
  } finally {
    dinleyen.close();
  }
}

/// Yazı tipinin lisansı; paketlerinkini Flutter kendisi ekler.
void lisanslariEkle() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(const [
    'Onest',
  ], await rootBundle.loadString('fonts/OFL.txt'));
});
