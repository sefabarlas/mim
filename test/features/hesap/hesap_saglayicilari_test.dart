import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';

void main() {
  HesapAyari? ayar({
    String sunucu = 'https://ornek.test',
    String google = 'web',
    String iphone = '',
    bool ios = false,
  }) => hesapAyariOku(
    sunucu: sunucu,
    googleSunucu: google,
    googleIphone: iphone,
    ios: ios,
  );

  test('ayar verilmeyen derlemede hesap yoktur', () {
    final kap = ProviderContainer.test();
    expect(kap.read(hesapAyariSaglayici), isNull);
    expect(kap.read(hesapSaglayici), isNull);
    expect(kap.read(birlikteSaglayici), isNull);
  });

  test('eksik veya güvensiz ayar yok sayılır', () {
    expect(ayar(sunucu: ''), isNull);
    expect(ayar(sunucu: 'http://ornek.test'), isNull);
    expect(ayar(sunucu: 'ornek.test'), isNull);
    expect(ayar(google: ''), isNull);
    expect(ayar(ios: true), isNull);
  });

  test('tam ayar okunur', () {
    expect(ayar(), (
      sunucu: Uri.parse('https://ornek.test'),
      google: (sunucu: 'web', iphone: null),
    ));
    expect(ayar(ios: true, iphone: 'i')!.google, (sunucu: 'web', iphone: 'i'));
    expect(ayar(sunucu: 'http://localhost:5000'), isNotNull);
  });
}
