import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';

void main() {
  final adres = TelefonAdresi(Uri.parse('https://mim.ornek.test'));

  testWidgets('yanıt vermeyen Firebase beklenmez', (t) async {
    final kanallar = t.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        haberKanali,
        (_) => Completer<String?>().future,
      );
    addTearDown(() => kanallar.setMockMethodCallHandler(haberKanali, null));
    Object? hata;
    unawaited(
      adres.al().then<void>(
        (_) {},
        onError: (Object h) {
          hata = h;
        },
      ),
    );
    await t.pump(const Duration(seconds: 11));
    expect(hata, isA<TimeoutException>());
  });
}
