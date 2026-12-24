import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bütün testler Onest ile ölçer. Depoya yalnız CI goldenleri girer
/// (`goldens/ci/`): metin blok olarak çizilir, yazı tipinden ve işletim
/// sisteminden bağımsızdır. Gerçek yazı tipiyle bakmak için:
/// `MIM_PLATFORM_GOLDENS=1 fvm flutter test --update-goldens test/goldens`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await (FontLoader(
    MimYazi.aile,
  )..addFont(rootBundle.load('fonts/Onest-Variable.ttf'))).load();
  if (goldenFileComparator case final LocalFileComparator yerel) {
    goldenFileComparator = _KenarTolere(
      yerel.basedir.resolve('flutter_test_config.dart'),
    );
  }

  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: MimTema.acik(),
      platformGoldensConfig: PlatformGoldensConfig(
        enabled: Platform.environment['MIM_PLATFORM_GOLDENS'] == '1',
      ),
    ),
    run: () async => await testMain(),
  );
}

/// macOS ve Linux eğri kenarları birkaç ton farklı çizer, metin bloğunun
/// kenarı da 1 piksel kayabilir. Sınırlar Omvila'nın CI ölçümlerinden gelir;
/// renk veya yerleşim değişikliği çok daha fazla pikseli etkiler.
class _KenarTolere extends LocalFileComparator {
  new(super.testFile);

  static const _enCokTon = 24;
  static const _enCokFarkli = 0.01;
  static const _enCokBelirgin = 0.002;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final olan = await _piksel(imageBytes);
    final beklenen = await _piksel(
      Uint8List.fromList(await getGoldenBytes(golden)),
    );
    if (olan.en == beklenen.en &&
        olan.boy == beklenen.boy &&
        _yakin(olan.veri, beklenen.veri)) {
      return true;
    }
    return await super.compare(imageBytes, golden);
  }

  static bool _yakin(Uint8List a, Uint8List b) {
    var farkli = 0;
    var belirgin = 0;
    for (var i = 0; i < a.length; i += 4) {
      var ton = 0;
      for (var k = 0; k < 4; k++) {
        final fark = (a[i + k] - b[i + k]).abs();
        if (fark > ton) ton = fark;
      }
      if (ton > 0) farkli++;
      if (ton > _enCokTon) belirgin++;
    }
    final piksel = a.length ~/ 4;
    return farkli <= piksel * _enCokFarkli &&
        belirgin <= piksel * _enCokBelirgin;
  }

  static Future<({int en, int boy, Uint8List veri})> _piksel(
    Uint8List png,
  ) async {
    final cozucu = await ui.instantiateImageCodec(png);
    final resim = (await cozucu.getNextFrame()).image;
    final veri = await resim.toByteData();
    final sonuc = (
      en: resim.width,
      boy: resim.height,
      veri: veri!.buffer.asUint8List(),
    );
    resim.dispose();
    cozucu.dispose();
    return sonuc;
  }
}
