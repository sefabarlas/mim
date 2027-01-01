import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final haberci =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => haberci.setMockMethodCallHandler(hesapKanali, null));

  test('telefonun adı; alınamazsa genel ad', () async {
    Future<String> ad(Object? yanit) {
      haberci.setMockMethodCallHandler(hesapKanali, (c) async {
        expect(c.method, 'telefonAdi');
        if (yanit is Exception) throw yanit;
        return yanit;
      });
      return telefonAdi();
    }

    expect(await ad(' Redmi Note 15 '), 'Redmi Note 15');
    expect(await ad('x' * 200), 'x' * 60);
    for (final yok in ['  ', null, PlatformException(code: 'kasa')]) {
      expect(await ad(yok), 'Android telefon');
    }
  });
}
