import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';
import 'package:mim/features/hesap/data/icloud_dolabi.dart';

import '../../yardimci/sahte_hesap.dart';

void main() {
  final baglayici = TestWidgetsFlutterBinding.ensureInitialized();
  const dolap = IcloudDolabi();
  final kayitlar = <String, (int, Uint8List)>{};
  String? hata;

  setUp(() {
    kayitlar.clear();
    hata = null;
    baglayici.defaultBinaryMessenger.setMockMethodCallHandler(hesapKanali, (
      c,
    ) async {
      if (hata case final h?) throw PlatformException(code: h, message: 'x');
      final bilgi = c.arguments as Map<Object?, Object?>?;
      switch (c.method) {
        case 'icloudListele':
          return [
            for (final MapEntry(key: ad, value: (ms, _)) in kayitlar.entries)
              [ad, ms],
          ];
        case 'icloudOku':
          return kayitlar[bilgi!['ad']]?.$2;
        case 'icloudKoy':
          kayitlar[bilgi!['ad']! as String] = (
            1798448400000 + kayitlar.length,
            bilgi['icerik']! as Uint8List,
          );
        case 'icloudSil':
          kayitlar.remove(bilgi!['ad']);
      }
      return null;
    });
  });

  test('anahtar iCloud’a konur, bulunur, silinir', () async {
    const yer = AnahtarYeri(dolap);
    expect(await yer.bulVeyaKoy(ornekAnahtar), ornekAnahtar());
    expect(
      (await dolap.listele()).single.olusma,
      DateTime.fromMillisecondsSinceEpoch(1798448400000, isUtc: true),
    );
    await yer.sil((await Sifreleme.kur(ornekAnahtar())).iz);
    expect(kayitlar, isEmpty);
  });

  test('telefonun hataları ayrılır, metinleri taşınmaz', () async {
    for (final (kod, beklenen) in [
      ('kapali', isA<IcloudKapali>()),
      ('dolu', isA<YerDolu>()),
      ('ulasilamadi', isA<AnahtarYerineUlasilamadi>()),
      ('baska', isA<AnahtarYerineUlasilamadi>()),
    ]) {
      hata = kod;
      await expectLater(dolap.listele(), throwsA(beklenen));
      await expectLater(dolap.koy('a', [1]), throwsA(beklenen));
    }
  });
}
