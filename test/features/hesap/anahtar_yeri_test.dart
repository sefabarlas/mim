import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';

import '../../yardimci/sahte_hesap.dart';

void main() {
  late SahteDolap dolap;
  late AnahtarYeri yer;
  setUp(() => yer = AnahtarYeri(dolap = SahteDolap()));

  Future<Uint8List> iz(Uint8List anahtar) async =>
      (await Sifreleme.kur(anahtar)).iz;

  test('konan anahtar iziyle bulunur', () async {
    await yer.koy(ornekAnahtar(1));
    await yer.koy(ornekAnahtar(2));
    expect(await yer.bul(await iz(ornekAnahtar(1))), ornekAnahtar(1));
    expect(await yer.bul(await iz(ornekAnahtar(2))), ornekAnahtar(2));
    expect(await yer.bul(await iz(ornekAnahtar(3))), isNull);
  });

  test('duran anahtar ikinci kez konmaz', () async {
    await yer.koy(ornekAnahtar());
    await yer.koy(ornekAnahtar());
    expect(dolap.dosyalar, hasLength(1));
  });

  test(
    'bozuk veya başka anahtar taşıyan dosya atlanır, üstüne konur',
    () async {
      await yer.koy(ornekAnahtar());
      final (dosya, saglam) = dolap.dosyalar.single;
      for (final bozuk in [
        <int>[],
        [0xff, 0xfe],
        utf8.encode('{}'),
        utf8.encode('[1]'),
        utf8.encode('{"bicim":1,"anahtar":"AAAA"}'),
        utf8.encode('{"bicim":1,"anahtar":7}'),
        utf8.encode('{"bicim":1,"anahtar":"%%"}'),
        // Yeni sürümün biçimi.
        utf8.encode(utf8.decode(saglam).replaceFirst('1', '2')),
      ]) {
        dolap.dosyalar.clear();
        dolap.ekle(dosya.ad, bozuk);
        expect(await yer.bul(await iz(ornekAnahtar())), isNull);
        expect(await yer.bul(null), isNull);
      }
      // Adı uyan ama içi başka anahtar olan dosya.
      dolap.dosyalar.clear();
      await yer.koy(ornekAnahtar(5));
      final (_, baska) = dolap.dosyalar.single;
      dolap.dosyalar.clear();
      dolap.ekle(dosya.ad, baska);
      expect(await yer.bul(await iz(ornekAnahtar())), isNull);

      await yer.koy(ornekAnahtar());
      expect(await yer.bul(await iz(ornekAnahtar())), ornekAnahtar());
    },
  );

  test('hesap boşken anahtarların en eskisi geçerlidir', () async {
    await yer.koy(ornekAnahtar(1));
    final (d1, i1) = dolap.dosyalar.single;
    dolap.ekle('baska-bir-dosya', [1], olusma: DateTime.utc(2020));
    await yer.koy(ornekAnahtar(2));
    expect(await yer.bul(null), ornekAnahtar(1));
    // Eşit anda kimliği küçük olan.
    dolap.dosyalar.clear();
    await yer.koy(ornekAnahtar(3));
    final (d3, i3) = dolap.dosyalar.single;
    dolap.dosyalar
      ..clear()
      ..add(((kimlik: 'b', ad: d1.ad, olusma: DateTime.utc(2026)), i1))
      ..add(((kimlik: 'a', ad: d3.ad, olusma: DateTime.utc(2026)), i3));
    expect(await yer.bul(null), ornekAnahtar(3));
  });

  test('ilk giriş: anahtar varsa o, yoksa yenisi', () async {
    var n = 0;
    Uint8List uret() => ornekAnahtar(++n);
    expect(await yer.bulVeyaKoy(uret), ornekAnahtar(1));
    expect(await yer.bulVeyaKoy(uret), ornekAnahtar(1));
    expect(n, 1);
  });

  test('aynı anda giren iki telefon tek anahtarda anlaşır', () async {
    // Öbür telefon, bu telefon baktıktan sonra ama yazmadan önce girer.
    late Uint8List obur;
    dolap.yazmadanOnce = () async =>
        obur = await AnahtarYeri(dolap).bulVeyaKoy(() => ornekAnahtar(2));
    final bu = await yer.bulVeyaKoy(() => ornekAnahtar(1));
    expect((bu, obur).$1, ornekAnahtar(2));
    expect(obur, bu);
  });

  test('yazılan geri okunamazsa anahtar kullanılmaz', () async {
    dolap.yazilaniYut = true;
    await expectLater(
      yer.koy(ornekAnahtar()),
      throwsA(isA<AnahtarYerineUlasilamadi>()),
    );
    await expectLater(
      yer.bulVeyaKoy(ornekAnahtar),
      throwsA(isA<AnahtarYerineUlasilamadi>()),
    );
  });

  test('yalnız verilen izin anahtarı silinir', () async {
    // Aynı iCloud'da başka birinin anahtarı da durabilir.
    await yer.koy(ornekAnahtar(1));
    await yer.koy(ornekAnahtar(2));
    dolap.ekle('baska-bir-dosya', [1]);
    final iz = (await Sifreleme.kur(ornekAnahtar(1))).iz;
    await yer.sil(iz);
    expect(await yer.bul(iz), isNull);
    expect(dolap.dosyalar, hasLength(2));
    await yer.sil(iz);
    expect(dolap.dosyalar, hasLength(2));
  });

  test('yerin hatası olduğu gibi çıkar, anahtar yok sanılmaz', () async {
    for (final hata in const [
      IzinYok(),
      IcloudKapali(),
      YerDolu(),
      AnahtarYerineUlasilamadi(),
    ]) {
      dolap.hata = hata;
      await expectLater(yer.bul(null), throwsA(same(hata)));
      await expectLater(yer.bulVeyaKoy(ornekAnahtar), throwsA(same(hata)));
    }
  });
}
