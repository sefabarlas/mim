import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';

Uint8List _coz(Object? metin) =>
    base64Url.decode(base64Url.normalize(metin! as String));

void main() {
  final ornekler = jsonDecode(
    File('test/features/esitleme/ornekler/sifreleme.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final alan = kimlikBaytlari(ornekler['alan']! as String);
  late Sifreleme s;
  setUp(() async => s = await Sifreleme.kur(_coz(ornekler['anahtar'])));

  DegerYeri yer({int zaman = 5, String kimlik = _k1, String ad = 'ad'}) => (
    alan: alan,
    kayit: s.kayit('gorev', kimlik),
    etiket: s.etiket('gorev', ad),
    zaman: zaman,
  );

  test('bağımsız kitaplığın çıktısıyla aynıdır', () async {
    expect(s.iz, _coz(ornekler['iz']));
    for (final o
        in (ornekler['ornekler']! as List).cast<Map<String, Object?>>()) {
      final tur = o['tur']! as String;
      final y = (
        alan: alan,
        kayit: s.kayit(tur, o['kimlik']! as String),
        etiket: s.etiket(tur, o['alan']! as String),
        zaman: o['zaman']! as int,
      );
      expect(y.kayit, _coz(o['kayit']));
      expect(y.etiket, _coz(o['etiket']));
      expect(
        await s.sifrele(y, o['deger'], iv: _coz(o['iv'])),
        _coz(o['veri']),
      );
      expect(await s.coz(y, _coz(o['veri'])), o['deger']);
      expect(s.kimlik(y.kayit), o['kimlik']);
      expect(s.tani(y.etiket), (tur, o['alan']));
    }
  });

  test('her alanın etiketi ayrıdır, tanınmayan etiket tanınmaz', () {
    final gorulen = <String>{};
    for (final tur in esitlenenTurler) {
      for (final a in esitlenenAlanlar[tur]!.values.toSet()) {
        expect(s.etiket(tur, a), hasLength(16));
        expect(gorulen.add(base64Url.encode(s.etiket(tur, a))), isTrue);
      }
    }
    expect(s.tani(Uint8List(16)), isNull);
  });

  test('aynı değer her seferinde başka baytlar verir', () async {
    final a = await s.sifrele(yer(), 'süt');
    final b = await s.sifrele(yer(), 'süt');
    expect(a, isNot(b));
    expect(a.length, 1 + 12 + 6 + 16);
    expect(await s.coz(yer(), b), 'süt');
  });

  test('yeri, zamanı veya tek baytı değişen değer açılmaz', () async {
    final veri = await s.sifrele(yer(), 'süt');
    final baskaAlan = (
      alan: kimlikBaytlari(_k2),
      kayit: yer().kayit,
      etiket: yer().etiket,
      zaman: 5,
    );
    for (final y in [
      baskaAlan,
      yer(kimlik: _k2),
      yer(ad: 'not'),
      yer(zaman: 6),
    ]) {
      await expectLater(s.coz(y, veri), throwsA(isA<AcilamadiHatasi>()));
    }
    for (var i = 0; i < veri.length; i++) {
      final bozuk = Uint8List.fromList(veri)..[i] ^= 1;
      await expectLater(
        s.coz(yer(), bozuk),
        throwsA(isA<AcilamadiHatasi>()),
        reason: '$i. bayt',
      );
    }
    for (final kisa in [0, 1, 13, 28]) {
      await expectLater(
        s.coz(yer(), Uint8List.sublistView(veri, 0, kisa)),
        throwsA(isA<AcilamadiHatasi>()),
      );
    }
    final baska = await Sifreleme.kur(Uint8List(32));
    await expectLater(baska.coz(yer(), veri), throwsA(isA<AcilamadiHatasi>()));
    expect(baska.iz, isNot(s.iz));
  });

  test('hata ne anahtarı ne metni taşır', () async {
    try {
      await s.coz(yer(zaman: 6), await s.sifrele(yer(), 'gizli iş'));
      fail('açıldı');
    } on AcilamadiHatasi catch (h) {
      expect('$h', 'AcilamadiHatasi');
    }
    expect('$s', isNot(contains('0, 1, 2')));
  });

  test('32 bayt olmayan anahtar kabul edilmez', () async {
    await expectLater(Sifreleme.kur(Uint8List(31)), throwsArgumentError);
    expect(Sifreleme.yeniAnahtar(), hasLength(32));
    expect(Sifreleme.yeniAnahtar(), isNot(Sifreleme.yeniAnahtar()));
  });
}

const _k1 = '0193f5a0-1111-7000-8000-00000000000a';
const _k2 = '0193f5a0-1111-7000-8000-00000000000c';
