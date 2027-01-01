import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';
import 'package:mim/features/hesap/data/kasa.dart';

import '../../yardimci/sahte_hesap.dart';

void main() {
  final baglayici = TestWidgetsFlutterBinding.ensureInitialized();
  const kasa = TelefonKasasi();
  Uint8List? duran;
  PlatformException? hata;

  setUp(() {
    duran = null;
    hata = null;
    baglayici.defaultBinaryMessenger.setMockMethodCallHandler(hesapKanali, (
      c,
    ) async {
      if (hata case final h?) throw h;
      switch (c.method) {
        case 'kasaOku':
          return duran;
        case 'kasaYaz':
          duran = c.arguments as Uint8List;
        case 'kasaSil':
          duran = null;
      }
      return null;
    });
  });

  KasaIcerigi icerik({Uint8List? anahtar, String? hesap}) => KasaIcerigi(
    cihaz: 'c1',
    jeton: 'gizli-jeton',
    anahtar: anahtar,
    googleHesabi: hesap,
    icloud: hesap == null,
  );

  test('yazılan aynen okunur, silinince boştur', () async {
    expect(await kasa.oku(), isNull);
    for (final yazilan in [
      icerik(anahtar: ornekAnahtar(), hesap: 'kisi@ornek.test'),
      // Hesapta veri var, anahtarı daha bulunamadı.
      icerik(),
    ]) {
      await kasa.yaz(yazilan);
      final k = (await kasa.oku())!;
      expect(
        (k.cihaz, k.jeton, k.googleHesabi, k.icloud),
        ('c1', 'gizli-jeton', yazilan.googleHesabi, yazilan.icloud),
      );
      expect(k.anahtar, yazilan.anahtar);
    }
    await kasa.sil();
    expect(await kasa.oku(), isNull);
  });

  test('bozuk kasa boş sayılır', () async {
    for (final bozuk in [
      <int>[],
      [0xff],
      utf8.encode('{}'),
      utf8.encode('{"cihaz":"c1"}'),
      utf8.encode('{"cihaz":"c1","jeton":5}'),
      utf8.encode('{"cihaz":"c1","jeton":"j","anahtar":"AAAA"}'),
      utf8.encode('[]'),
    ]) {
      duran = Uint8List.fromList(bozuk);
      expect(await kasa.oku(), isNull, reason: '$bozuk');
    }
  });

  test('okunamayan kasa boş sayılmaz', () async {
    hata = PlatformException(code: 'kasa', message: 'gizli ayrıntı');
    final atar = throwsA(
      isA<KasaHatasi>().having((h) => '$h', 'metin', 'KasaHatasi'),
    );
    await expectLater(kasa.oku(), atar);
    await expectLater(kasa.yaz(icerik()), atar);
    await expectLater(kasa.sil(), atar);
  });

  test('içerik metne dökülmez', () {
    expect('${icerik(hesap: 'kisi@ornek.test')}', "Instance of 'KasaIcerigi'");
  });
}
