import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yedek/data/telefon_yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final cagrilar = <MethodCall>[];
  Object? Function(MethodCall) yanit = (_) => null;
  setUp(() {
    cagrilar.clear();
    yanit = (_) => null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(yedekKanali, (c) async {
          cagrilar.add(c);
          return yanit(c);
        });
  });

  Matcher hata({required bool ulasilamiyor}) => throwsA(
    isA<KlasorHatasi>().having(
      (h) => h.ulasilamiyor,
      'ulaşılamıyor',
      ulasilamiyor,
    ),
  );

  test('her telefon kendi klasörünü kullanır', () {
    for (final (platform, secilir) in [
      (TargetPlatform.android, true),
      (TargetPlatform.iOS, false),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      final kap = ProviderContainer();
      expect(kap.read(yedekKlasoruSaglayici).secilir, secilir);
      kap.dispose();
    }
    debugDefaultTargetPlatformOverride = null;
  });

  group('Android', () {
    const klasor = AndroidYedekKlasoru();

    test(
      'klasörün adı yolundan, yolu yoksa telefonun verdiği addandır',
      () async {
        for (final (belge, gorunen, ad) in [
          ('primary:Documents/Mim', 'Mim', 'Documents/Mim'),
          ('1A2B-3C4D:Yedekler', 'Yedekler', 'Yedekler'),
          ('primary:', 'Telefon', 'Telefon'),
          ('msd:42', 'Mim', 'Mim'),
          ('raw:/storage/emulated/0/Download/Mim', 'Mim', 'Mim'),
        ]) {
          yanit = (_) => {
            'adres': 'content://a',
            'belge': belge,
            'ad': gorunen,
          };
          expect(await klasor.sec(), (adres: 'content://a', ad: ad));
        }
        yanit = (_) => null;
        expect(await klasor.sec(), isNull);
      },
    );

    test('dosyalar, okuma, yazma ve silme telefona gider', () async {
      yanit = (c) => switch (c.method) {
        'dosyalar' => [
          ['content://a/1', 'x.json'],
        ],
        'oku' || 'dosyaSec' => Uint8List.fromList([1, 2]),
        'yaz' => 'content://a/2',
        _ => null,
      };
      expect(await klasor.dosyalar('content://a'), [
        (kimlik: 'content://a/1', ad: 'x.json'),
      ]);
      expect(await klasor.oku('content://a/1', enCok: 5), [1, 2]);
      expect(await klasor.dosyaSec(), [1, 2]);
      expect(await klasor.yaz('content://a', 'y.json', [3]), 'content://a/2');
      await klasor.sil('content://a/2');
      expect(
        [for (final c in cagrilar) (c.method, '${c.arguments}')],
        [
          ('dosyalar', '{klasor: content://a}'),
          ('oku', '{kimlik: content://a/1, enCok: 5}'),
          ('dosyaSec', 'null'),
          ('yaz', '{klasor: content://a, ad: y.json, icerik: [3]}'),
          ('sil', '{kimlik: content://a/2}'),
        ],
      );
    });

    test('telefonun hatası nedeniyle gelir', () async {
      yanit = (_) => throw PlatformException(code: 'klasor');
      await expectLater(
        klasor.dosyalar('content://a'),
        hata(ulasilamiyor: true),
      );
      yanit = (_) => throw PlatformException(code: 'dosya');
      await expectLater(klasor.oku('x'), hata(ulasilamiyor: false));
      await expectLater(klasor.dosyaSec(), hata(ulasilamiyor: false));
    });
  });

  group('iPhone', () {
    late Directory kok;
    late IphoneYedekKlasoru klasor;
    setUp(() {
      kok = Directory.systemTemp.createTempSync('mim-yedek');
      klasor = IphoneYedekKlasoru(() async => kok);
    });
    tearDown(() {
      if (kok.existsSync()) kok.deleteSync(recursive: true);
    });

    test('yazar, listeler, başını okur ve siler', () async {
      final kimlik = await klasor.yaz(null, 'a.json', [1, 2, 3]);
      File('${kok.path}/.gizli').writeAsBytesSync([1]);
      Directory('${kok.path}/klasör').createSync();
      expect(await klasor.dosyalar(null), [(kimlik: kimlik, ad: 'a.json')]);
      expect(await klasor.oku(kimlik), [1, 2, 3]);
      expect(await klasor.oku(kimlik, enCok: 2), [1, 2]);
      expect(await klasor.oku(kimlik, enCok: 99), [1, 2, 3]);
      await klasor.sil(kimlik);
      expect(kok.listSync().map((d) => d.path.split('/').last).toSet(), {
        '.gizli',
        'klasör',
      });
    });

    test('yarım kalan yazma ne yeni ne geçici dosya bırakır, eskisini '
        'bozmaz', () async {
      final kimlik = await klasor.yaz(null, 'a.json', [1, 2, 3]);
      // Aynı adda klasör varken dosya yerine geçemez.
      Directory('${kok.path}/b.json').createSync();
      await expectLater(
        klasor.yaz(null, 'b.json', [9]),
        hata(ulasilamiyor: false),
      );
      expect(kok.listSync(), hasLength(2));
      expect(await klasor.oku(kimlik), [1, 2, 3]);
    });

    test('olmayan dosya ve klasör hatadır', () async {
      await expectLater(klasor.oku('yok'), hata(ulasilamiyor: false));
      await expectLater(klasor.sil('yok'), hata(ulasilamiyor: false));
      kok.deleteSync();
      await expectLater(klasor.dosyalar(null), hata(ulasilamiyor: false));
    });

    test('dosya seçici telefondadır', () async {
      yanit = (_) => Uint8List.fromList([7]);
      expect(await klasor.dosyaSec(), [7]);
      yanit = (_) => throw PlatformException(code: 'dosya');
      await expectLater(klasor.dosyaSec(), hata(ulasilamiyor: false));
    });
  });
}
