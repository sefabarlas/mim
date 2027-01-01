import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';

Uint8List _coz(Object? metin) =>
    base64Url.decode(base64Url.normalize(metin! as String));

void main() {
  final o = jsonDecode(
    File('test/features/esitleme/ornekler/davet.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final no = o['no']! as String;
  final anahtar = _coz(o['anahtar']);
  const onizleme = (ad: 'Ayşe', liste: 'Ev ☕', renk: 'cam', sayi: 12);
  late DavetGizlisi g;
  setUp(() async => g = await DavetGizlisi.kur(_coz(o['gizli'])));
  final acilmaz = throwsA(isA<AcilamadiHatasi>());

  group('gizli', () {
    test('bağımsız kitaplığın çıktısıyla aynıdır', () async {
      expect(g.kanit, _coz(o['kanit']));
      expect(g.kanitOzeti, _coz(o['kanitOzeti']));
      final [iv1, iv2] = (o['ivler']! as List).map(_coz).toList();
      final s = await g.sar(no, anahtar, onizleme, ivler: (iv1, iv2));
      expect(s.sarili, _coz(o['sariliAnahtar']));
      expect(s.onizleme, _coz(o['sariliOnizleme']));
      final a = await g.coz(no, sarili: s.sarili, onizleme: s.onizleme);
      expect(a.anahtar, anahtar);
      expect(a.onizleme, onizleme);
    });

    test('her davetin gizlisi ve her sarma başkadır', () async {
      final a = await DavetGizlisi.yeni();
      final b = await DavetGizlisi.yeni();
      expect(a.baytlar, hasLength(32));
      expect(a.baytlar, isNot(b.baytlar));
      expect(a.kanit, isNot(b.kanit));
      final bir = await a.sar(no, anahtar, onizleme);
      final iki = await a.sar(no, anahtar, onizleme);
      expect(bir.sarili, isNot(iki.sarili));
      expect(bir.onizleme, isNot(iki.onizleme));
      expect(bir.sarili.sublist(1, 13), isNot(bir.onizleme.sublist(1, 13)));
      await expectLater(
        b.coz(no, sarili: bir.sarili, onizleme: bir.onizleme),
        acilmaz,
      );
    });

    test('bir baytı değişen, yer değiştiren veya başka davetin değeri '
        'açılmaz', () async {
      final s = await g.sar(no, anahtar, onizleme);
      for (var i = 0; i < s.sarili.length; i++) {
        final bozuk = Uint8List.fromList(s.sarili)..[i] ^= 1;
        await expectLater(
          g.coz(no, sarili: bozuk, onizleme: s.onizleme),
          acilmaz,
          reason: 'anahtar, $i. bayt',
        );
      }
      for (var i = 0; i < s.onizleme.length; i++) {
        final bozuk = Uint8List.fromList(s.onizleme)..[i] ^= 1;
        await expectLater(
          g.coz(no, sarili: s.sarili, onizleme: bozuk),
          acilmaz,
          reason: 'önizleme, $i. bayt',
        );
      }
      await expectLater(
        g.coz(no, sarili: s.onizleme, onizleme: s.sarili),
        acilmaz,
      );
      await expectLater(
        g.coz(
          '0193f5a0-3333-4000-8000-00000000000e',
          sarili: s.sarili,
          onizleme: s.onizleme,
        ),
        acilmaz,
      );
      await expectLater(
        g.coz(no, sarili: Uint8List(0), onizleme: s.onizleme),
        acilmaz,
      );
    });

    test('çok uzun adlar sunucunun sınırına sığacak kadar kısalır', () async {
      for (final uzun in ['🫖' * 5000, '\u0001' * 5000]) {
        final s = await g.sar(no, anahtar, (
          ad: uzun,
          liste: uzun,
          renk: 'cam',
          sayi: 1,
        ));
        expect(s.onizleme.length, lessThanOrEqualTo(4096));
        final a = await g.coz(no, sarili: s.sarili, onizleme: s.onizleme);
        expect(uzun, startsWith(a.onizleme.ad));
        expect(a.onizleme.liste, isNotEmpty);
      }
    });

    test('32 bayt olmayan gizli ve anahtar kabul edilmez', () async {
      await expectLater(DavetGizlisi.kur(Uint8List(31)), throwsArgumentError);
      await expectLater(
        g.sar(no, Uint8List(31), onizleme),
        throwsArgumentError,
      );
    });
  });

  group('bağlantı', () {
    final sunucu = Uri.parse('https://mim.ornek.test');
    final gizli = o['gizli']! as String;
    DavetBaglantisi? oku(String adres) =>
        DavetBaglantisi.oku(Uri.parse(adres), sunucu: sunucu);

    test('yazılan okunur, gizli yalnız # sonrasındadır', () {
      final b = DavetBaglantisi(no: no, gizli: _coz(gizli));
      final adres = b.yaz(sunucu);
      expect('$adres', 'https://mim.ornek.test/davet/$no#$gizli');
      expect('${adres.removeFragment()}', isNot(contains(gizli)));
      final geri = oku('$adres')!;
      expect(geri.no, no);
      expect(geri.gizli, _coz(gizli));
    });

    test('sayfadaki düğmenin adresi de okunur', () {
      final b = oku('com.sefabarlas.mim://davet/$no/$gizli')!;
      expect(b.no, no);
      expect(b.gizli, _coz(gizli));
    });

    test('numaranın harf büyüklüğü ve sona eklenen sorgu önemsizdir', () {
      final ust = no.toUpperCase();
      expect(oku('https://mim.ornek.test/davet/$ust?x=1#$gizli')!.no, no);
    });

    test('yerel denemede kapı da tutmalıdır', () {
      final yerel = Uri.parse('http://localhost:5481');
      final adres = DavetBaglantisi(no: no, gizli: _coz(gizli)).yaz(yerel);
      expect(DavetBaglantisi.oku(adres, sunucu: yerel), isNotNull);
      expect(
        DavetBaglantisi.oku(adres.replace(port: 5482), sunucu: yerel),
        isNull,
      );
    });

    for (final (ad, adres) in [
      ('başka sunucu', 'https://baska.test/davet/$no#$gizli'),
      ('alt alan adı', 'https://x.mim.ornek.test/davet/$no#$gizli'),
      ('http', 'http://mim.ornek.test/davet/$no#$gizli'),
      ('başka kapı', 'https://mim.ornek.test:444/davet/$no#$gizli'),
      ('kullanıcı adı', 'https://a@mim.ornek.test/davet/$no#$gizli'),
      ('başka şema', 'mim://davet/$no/$gizli'),
      ('başka yol', 'https://mim.ornek.test/hesap/$no#$gizli'),
      ('uzun yol', 'https://mim.ornek.test/davet/$no/x#$gizli'),
      ('şemada başka iş', 'com.sefabarlas.mim://yaz/$no/$gizli'),
      ('gizlisiz', 'https://mim.ornek.test/davet/$no'),
      ('gizli sorguda', 'https://mim.ornek.test/davet/$no?$gizli'),
      ('yalnız davet', 'com.sefabarlas.mim://davet'),
      ('eksik gizli', 'https://mim.ornek.test/davet/$no#${_kisa(gizli)}'),
      ('uzun gizli', 'https://mim.ornek.test/davet/$no#${gizli}A'),
      ('bozuk gizli', 'https://mim.ornek.test/davet/$no#${_kisa(gizli)}!'),
      ('bozuk numara', 'https://mim.ornek.test/davet/abc#$gizli'),
    ]) {
      test('okunmaz: $ad', () => expect(oku(adres), isNull));
    }
  });

  test('hiçbir nesnenin metni gizliyi veya anahtarı taşımaz', () async {
    final b = DavetBaglantisi(no: no, gizli: g.baytlar);
    for (final metin in ['$g', '$b']) {
      expect(metin, isNot(contains(o['gizli']! as String)));
      expect(metin, isNot(contains('100, 101')));
    }
    try {
      await g.coz(no, sarili: Uint8List(60), onizleme: Uint8List(60));
      fail('açıldı');
    } on AcilamadiHatasi catch (h) {
      expect('$h', 'AcilamadiHatasi');
    }
  });
}

String _kisa(String metin) => metin.substring(0, metin.length - 1);
