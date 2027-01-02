import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';

import '../../yardimci/davet_denemesi.dart';

void main() {
  late HttpServer karsi;
  late FutureOr<void> Function(HttpRequest) yanitla;
  final istekler =
      <({String yol, String yontem, HttpHeaders bas, Object? g})>[];

  // Test ortamı ağı taklit eder; burada gerçek bağlantı denenir.
  setUpAll(() => HttpOverrides.global = null);

  setUp(() async {
    istekler.clear();
    karsi = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((r) async {
        final metin = await utf8.decodeStream(r);
        istekler.add((
          yol: '${r.uri}',
          yontem: r.method,
          bas: r.headers,
          g: metin.isEmpty ? null : jsonDecode(metin),
        ));
        await yanitla(r);
        await r.response.close();
      });
  });
  tearDown(() => karsi.close(force: true));

  void json(int durum, Object? govde, {Map<String, String> bas = const {}}) {
    yanitla = (r) {
      r.response.statusCode = durum;
      bas.forEach(r.response.headers.set);
      if (govde != null) r.response.write(jsonEncode(govde));
    };
  }

  HttpSunucu kur({String? jeton = 'gizli-jeton', Duration? sure}) => HttpSunucu(
    Uri.parse('http://localhost:${karsi.port}'),
    jeton: jeton,
    zamanAsimi: sure ?? const Duration(seconds: 5),
  );
  const alan = '0193f5a0-0000-7000-8000-000000000001';
  const nesil = '0193f5a0-0000-7000-8000-000000000002';
  final iz = Uint8List(32);
  final alanJson = {'id': alan, 'nesil': nesil, 'iz': null, 'son': 7};

  test('okur: yol, başlıklar ve değerler', () async {
    json(200, {
      'degerler': [
        {
          'kayit': _b(1),
          'etiket': _b(2),
          'zaman': 5,
          'veri': _b(3),
          'silindi': false,
          'canlandi': false,
          'sira': 8,
        },
        {'kayit': _b(1), 'zaman': 6, 'silindi': true, 'sira': 9},
        {'kayit': _b(1), 'zaman': 7, 'canlandi': true, 'sira': 10},
      ],
      'son': 10,
      'kalan': 4,
      'tam': 20,
    });
    final o = await kur().oku(alan, nesil: nesil, sonra: 7, tam: 20);
    expect((o.son, o.kalan, o.tam), (10, 4, 20));
    final [d, s, c] = o.degerler;
    expect(d.veri, Uint8List(16)..[0] = 3);
    expect((d.zaman, d.silindi, d.canlandi), (5, false, false));
    expect((s.silindi, s.etiket, s.veri), (true, null, null));
    expect((c.canlandi, c.zaman), (true, 7));
    final i = istekler.single;
    expect(i.yol, '/v1/alan/$alan/degisiklik?nesil=$nesil&sonra=7&tam=20');
    expect(i.bas.value('authorization'), 'Bearer gizli-jeton');
    expect(i.bas.value('x-mim-surum'), '2');
  });

  test('yazar: değer, silme ve canlandırma sözleşmedeki gibi', () async {
    json(200, {'onceki': 7, 'son': 9, 'gecersiz': <Object>[]});
    final k = Uint8List(16)..[0] = 1;
    final y = await kur().yaz(
      alan,
      nesil: nesil,
      iz: iz,
      sonra: 7,
      canlandir: [SunucuDegeri.canlandi(kayit: k, zaman: 4)],
      degerler: [
        SunucuDegeri(
          kayit: k,
          etiket: Uint8List(16)..[0] = 2,
          zaman: 5,
          veri: Uint8List(16)..[0] = 3,
        ),
        SunucuDegeri.silindi(kayit: k, zaman: 6),
      ],
    );
    expect((y.onceki, y.son, y.gecersiz.length), (7, 9, 0));
    expect(istekler.single.g, {
      'nesil': nesil,
      'iz': base64Url.encode(iz).replaceAll('=', ''),
      'sonra': 7,
      'canlandir': [
        {'kayit': _b(1), 'zaman': 4},
      ],
      'degerler': [
        {'kayit': _b(1), 'zaman': 5, 'etiket': _b(2), 'veri': _b(3)},
        {'kayit': _b(1), 'zaman': 6, 'silindi': true},
      ],
    });
  });

  test('giriş, hesap ve cihaz istekleri', () async {
    json(200, {'sayi': 'abc'});
    expect(await kur(jeton: null).girisBasla(), 'abc');
    expect(istekler.last.bas.value('authorization'), isNull);

    json(200, {'jeton': 'j', 'cihaz': 'c', 'yeni': true, 'alan': alanJson});
    final o = await kur(jeton: null)
        .gir(Saglayici.google, belge: 'b', sayi: 'abc', platform: 'android');
    expect((o.jeton, o.cihaz, o.yeni, o.alan.son), ('j', 'c', true, 7));
    expect(istekler.last.g, {
      'saglayici': 'google',
      'belge': 'b',
      'sayi': 'abc',
      'platform': 'android',
    });

    json(200, {
      'girisler': ['apple', 'google'],
      'cihazlar': [
        {'cihaz': 'c', 'platform': 'ios', 'sonEsitleme': 1000, 'bu': true},
        {'cihaz': 'd', 'platform': 'android', 'sonEsitleme': null, 'bu': false},
      ],
      'alan': alanJson,
    });
    final ben = await kur().ben();
    expect(ben.girisler, {Saglayici.apple, Saglayici.google});
    // Ortak listeyi tanımayan sunucu alanı hiç yazmaz.
    expect(ben.ortaklar, isEmpty);
    expect(
      (ben.cihazlar.first.bu, ben.cihazlar.first.sonEsitleme),
      (true, DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true)),
    );
    expect(ben.cihazlar.last.sonEsitleme, isNull);

    json(204, null);
    final s = kur();
    await s.girisEkle(Saglayici.google, belge: 'b', sayi: 's');
    await s.cihazSil('d');
    await s.hesapSil();
    expect(
      [for (final i in istekler.skip(3)) '${i.yontem} ${i.yol}'],
      ['POST /v1/ben/giris', 'DELETE /v1/ben/cihaz/d', 'DELETE /v1/ben'],
    );

    json(200, alanJson);
    expect((await s.sifirla(alan, nesil: nesil)).nesil, nesil);
    expect(istekler.last.g, {'nesil': nesil});
  });

  group('ortak alan', () {
    test('istekler sözleşmedeki gibi', () async {
      final anahtar = Sifreleme.yeniAnahtar();
      final (:gizli, :istek) = await ornekDavet(anahtar);
      final davet = {
        'no': istek.no,
        'kanitOzeti': _metin(istek.kanitOzeti),
        'sarili': _metin(istek.sarili),
        'onizleme': _metin(istek.onizleme),
      };
      final s = kur();
      json(200, {'alan': alanJson});
      expect((await s.alanAc(alan, iz: iz, davet: istek)).nesil, nesil);
      expect((await s.davetKatil(istek.no, kanit: gizli.kanit)).id, alan);
      json(200, {
        'sarili': davet['sarili'],
        'onizleme': davet['onizleme'],
        'bitis': 1000,
      });
      final b = await s.davetBak(istek.no, kanit: gizli.kanit);
      expect(b.sarili, istek.sarili);
      expect(b.onizleme, istek.onizleme);
      expect(b.bitis, DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true));
      json(204, null);
      await s.davetYenile(alan, istek);
      await s.davetIptal(alan);
      await s.alanSil(alan);

      final kanit = {'kanit': _metin(gizli.kanit)};
      expect(
        [
          for (final i in istekler) ['${i.yontem} ${i.yol}', i.g],
        ],
        [
          [
            'POST /v1/alan',
            {'alan': alan, 'iz': _metin(iz), 'davet': davet},
          ],
          ['POST /v1/davet/${istek.no}/katil', kanit],
          ['POST /v1/davet/${istek.no}/bak', kanit],
          ['POST /v1/alan/$alan/davet', davet],
          ['DELETE /v1/alan/$alan/davet', null],
          ['DELETE /v1/alan/$alan', null],
        ],
      );

      // Ne gizli ne ortak anahtar telefondan çıkar.
      for (final i in istekler) {
        final giden = '${i.yol}\n${i.bas}\n${jsonEncode(i.g)}';
        for (final sakli in [gizli.baytlar, anahtar]) {
          expect(giden, isNot(contains(_metin(sakli))));
          expect(giden, isNot(contains(base64.encode(sakli))));
          expect(giden, isNot(contains(_hex(sakli))));
        }
      }
    });

    test('hesaptaki ortak alan ve üye sayısı okunur', () async {
      json(200, {
        'girisler': <String>[],
        'cihazlar': <Object>[],
        'alan': alanJson,
        'ortaklar': [
          {'alan': alanJson, 'uye': 2},
        ],
      });
      final o = (await kur().ben()).ortaklar.single;
      expect((o.alan.id, o.uye), (alan, 2));
    });
  });

  for (final (durum, govde, tur) in <(int, Map<String, Object?>, Matcher)>[
    (400, {'kod': 'gecersiz_istek'}, isA<GecersizIstek>()),
    (415, {'kod': 'gecersiz_istek'}, isA<GecersizIstek>()),
    (401, {'kod': 'giris_gerekli'}, isA<GirisGerekli>()),
    (401, {'kod': 'belge_gecersiz'}, isA<BelgeGecersiz>()),
    (403, {'kod': 'kayit_kapali'}, isA<KayitKapali>()),
    (404, {'kod': 'yok'}, isA<Yok>()),
    (409, {'kod': 'giris_kullaniliyor'}, isA<GirisKullaniliyor>()),
    (
      409,
      {'kod': 'bastan', 'alan': alanJson},
      isA<Bastan>().having((h) => h.alan.nesil, 'nesil', nesil),
    ),
    (409, {'kod': 'geride', 'alan': alanJson}, isA<Geride>()),
    (
      409,
      {'kod': 'anahtar_farkli', 'alan': alanJson},
      isA<AnahtarFarkli>().having((h) => h.alan.id, 'id', alan),
    ),
    (
      409,
      {'kod': 'saat_ileri', 'simdi': 42},
      isA<SaatIleri>().having((h) => h.simdi, 'simdi', 42),
    ),
    (404, {'kod': 'davet_yok'}, isA<DavetYok>()),
    (409, {'kod': 'kendi_davetin'}, isA<KendiDavetin>()),
    (409, {'kod': 'zaten_birlikte'}, isA<ZatenBirlikte>()),
    (409, {'kod': 'katildi'}, isA<Katildi>()),
    (413, {'kod': 'cok_buyuk'}, isA<CokBuyuk>()),
    (413, {'kod': 'alan_dolu'}, isA<AlanDolu>()),
    (426, {'kod': 'guncelle'}, isA<Guncelle>()),
    (503, {'kod': 'ulasilamadi'}, _ulasilamadi),
    (500, {'kod': 'hata'}, _ulasilamadi),
    (418, {'kod': 'bilinmeyen'}, _ulasilamadi),
    (409, {'kod': 'bastan'}, _ulasilamadi),
    (200, {'baska': 1}, _ulasilamadi),
  ]) {
    test('$durum ${govde['kod'] ?? 'bozuk gövde'}', () async {
      json(durum, govde);
      await expectLater(kur().ben(), throwsA(tur));
    });
  }

  test('yavaşla süresini söyler; süre yoksa bir dakika', () async {
    json(429, {'kod': 'yavasla'}, bas: {'Retry-After': '17'});
    await expectLater(
      kur().ben(),
      throwsA(isA<Yavasla>().having((h) => h.sure, 'süre', _sn(17))),
    );
    json(429, {'kod': 'yavasla'});
    await expectLater(
      kur().ben(),
      throwsA(isA<Yavasla>().having((h) => h.sure, 'süre', _sn(60))),
    );
  });

  test('JSON olmayan yanıt ve yönlendirme ulaşılamadı sayılır', () async {
    yanitla = (r) => r.response.write('<html>');
    await expectLater(kur().ben(), throwsA(_ulasilamadi));
    yanitla = (r) => r.response.redirect(Uri.parse('/baska'));
    await expectLater(kur().ben(), throwsA(_ulasilamadi));
    expect(istekler, hasLength(2));
  });

  test('geç kalan istek düşer', () async {
    yanitla = (_) => Future<void>.delayed(const Duration(seconds: 2));
    await expectLater(
      kur(sure: const Duration(milliseconds: 100)).ben(),
      throwsA(_ulasilamadi),
    );
  });

  test('adres bulunamayınca internet yok sayılır', () async {
    // Ad 63 harfi aştığı için telefon ağa hiç sormaz; bazı ağlar olmayan
    // adrese de yanıt verir.
    await expectLater(
      HttpSunucu(Uri.parse('https://${'a' * 64}.invalid')).girisBasla(),
      throwsA(isA<Ulasilamadi>().having((h) => h.internetYok, 'yok', isTrue)),
    );
    // Adres var, kapı kapalı: sunucu yanıt vermiyor.
    final kapali = karsi.port;
    await karsi.close(force: true);
    await expectLater(
      HttpSunucu(Uri.parse('http://localhost:$kapali')).girisBasla(),
      throwsA(isA<Ulasilamadi>().having((h) => h.internetYok, 'yok', isFalse)),
    );
  });

  test('https olmayan adrese istek gitmez', () {
    for (final a in ['http://mim.example', 'ftp://localhost', 'mim.example']) {
      expect(() => HttpSunucu(Uri.parse(a)), throwsArgumentError);
    }
    HttpSunucu(Uri.parse('https://mim.example'));
  });

  test('hata adres, jeton ve gövde taşımaz', () async {
    json(409, {'kod': 'bastan', 'alan': alanJson});
    try {
      await kur().ben();
      fail('hata yok');
    } on SunucuHatasi catch (h) {
      expect('$h', 'Bastan');
    }
  });
}

final Matcher _ulasilamadi = isA<Ulasilamadi>().having(
  (h) => h.internetYok,
  'internet yok',
  isFalse,
);
Duration _sn(int s) => Duration(seconds: s);
String _b(int ilk) => _metin(Uint8List(16)..[0] = ilk);
String _metin(Uint8List b) => base64Url.encode(b).replaceAll('=', '');
String _hex(Uint8List b) =>
    [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
