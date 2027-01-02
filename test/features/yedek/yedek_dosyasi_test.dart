import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';

void main() {
  final an = DateTime(2026, 12, 24, 3, 10, 5);
  const veri = <String, List<Map<String, Object?>>>{
    'liste': [
      {'kimlik': 'l1', 'ad': 'Ev'},
    ],
    'gorev': [
      {'kimlik': 'a', 'ad': 'Ayşe’yi “ara”\n🌙'},
      {'kimlik': 'b', 'ad': 'bitmiş', 'tamamlanma': 'x'},
      {'kimlik': 'c', 'ad': 'silinmiş', 'silinme': 'x'},
      {'kimlik': 'd', 'ad': 'açık'},
    ],
    'etiket': [
      {'kimlik': 'e1'},
      {'kimlik': 'e2'},
    ],
  };
  String yaz([YedekVerisi v = veri]) =>
      yedekYaz(v, tur: YedekTuru.gunluk, an: an, surum: '0.7.0');

  Matcher atar(YedekSorunu sorun) =>
      throwsA(isA<YedekHatasi>().having((h) => h.sorun, 'sorun', sorun));

  group('ad', () {
    test('türü ve telefonun saatini söyler', () {
      expect(
        [for (final t in YedekTuru.values) yedekAdi(t, an)],
        [
          'mim-gunluk-2026-12-24-031005.json',
          'mim-elle-2026-12-24-031005.json',
          'mim-yukleme-oncesi-2026-12-24-031005.json',
        ],
      );
      for (final t in YedekTuru.values) {
        expect(yedekAdiMi(yedekAdi(t, an)), isTrue);
        expect(gunlukYedekAdiMi(yedekAdi(t, an)), t == YedekTuru.gunluk);
      }
    });

    test('benzeyen ad günlük yedek sayılmaz', () {
      for (final ad in [
        'mim-gunluk-2026-12-24-031005 (1).json',
        'mim-gunluk-2026-12-24-031005.json.bak',
        'mim-gunluk-2026-12-24.json',
        'mim-gunluk-notlarim.json',
        'eski mim-gunluk-2026-12-24-031005.json',
        'MIM-GUNLUK-2026-12-24-031005.JSON',
        'mim-gunluk-2026-12-24-031005.json\n',
        'fatura.pdf',
        '',
      ]) {
        expect(gunlukYedekAdiMi(ad), isFalse, reason: ad);
      }
    });

    test('yeniden adlandırılmış yedek listede kalır, başka dosya girmez', () {
      expect(yedekAdiMi('mim-gunluk-2026-12-24-031005 (1).json'), isTrue);
      expect(yedekAdiMi('fotoğraf.json'), isFalse);
      expect(yedekAdiMi('mim-gunluk-2026-12-24-031005.txt'), isFalse);
    });
  });

  group('özet', () {
    test('ilk satırdadır; yalnız açık görevleri sayar', () {
      final metin = yaz();
      final satir = metin.split('\n').first;
      expect(utf8.encode(satir).length, lessThan(yedekOzetBoyu));
      expect(jsonDecode('${satir.substring(0, satir.length - 1)}}'), {
        'uygulama': 'com.sefabarlas.mim',
        'bicim': 2,
        'surum': '0.7.0',
        'tur': 'gunluk',
        'an': an.toUtc().toIso8601String(),
        'sayi': {'gorev': 2, 'liste': 1, 'etiket': 2},
      });
    });

    test('dosyanın yalnız başından okunur', () {
      final bas = utf8.encode(yaz()).take(yedekOzetBoyu).toList();
      final o = yedekOzetiCoz(bas)!;
      expect((o.tur, o.an, o.surum), (YedekTuru.gunluk, an.toUtc(), '0.7.0'));
      expect((o.gorev, o.liste, o.etiket), (2, 1, 2));
    });

    test('Mim yedeği olmayan dosyada yoktur', () {
      for (final d in [
        <int>[],
        [0xFF, 0xD8, 0x00, 0x0A],
        utf8.encode('{}'),
        utf8.encode('{"uygulama":"baska",\n"veri":{}}'),
        utf8.encode(yaz()).take(40).toList(),
      ]) {
        expect(yedekOzetiCoz(d), isNull);
      }
    });
  });

  group('dosya', () {
    test('yazılan aynen okunur', () {
      final (:ozet, veri: okunan) = yedekCoz(utf8.encode(yaz()));
      expect(ozet.gorev, 2);
      expect(okunan, veri);
    });

    test('başka programın yeniden biçimlediği dosya da okunur', () {
      final duzgun = const JsonEncoder.withIndent('  ')
          .convert(jsonDecode(yaz()));
      expect(yedekCoz([0xEF, 0xBB, 0xBF, ...utf8.encode(duzgun)]).veri, veri);
    });

    test('başka dosya Mim yedeği değildir', () {
      for (final d in [
        <int>[],
        [0xFF, 0xD8, 0xFF, 0xE0, 0x00],
        utf8.encode('Alışveriş listesi'),
        utf8.encode('[]'),
        utf8.encode('{"gorevler":[]}'),
        utf8.encode(yaz().replaceAll('com.sefabarlas.mim', 'com.baska')),
      ]) {
        expect(() => yedekCoz(d), atar(YedekSorunu.yabanci));
      }
    });

    test('yarım kalan dosya bozuktur, nereden kesilirse kesilsin', () {
      final tam = utf8.encode(yaz());
      final ozetBoyu = tam.indexOf(0x0A) + 1;
      for (var n = ozetBoyu; n < tam.length; n++) {
        expect(
          () => yedekCoz(tam.sublist(0, n)),
          atar(YedekSorunu.bozuk),
          reason: '$n. baytta kesik',
        );
      }
    });

    test('daha yeni biçim, içi ne olursa olsun, yeni sürüm ister', () {
      final yeni = yaz()
          .replaceFirst('"bicim":$yedekBicimi', '"bicim":${yedekBicimi + 1}')
          .replaceFirst('"tur":"gunluk"', '"tur":"bulut"');
      expect(() => yedekCoz(utf8.encode(yeni)), atar(YedekSorunu.yeni));
    });

    test('özeti verisini tutmayan veya yapısı bozulan dosya bozuktur', () {
      final json = jsonDecode(yaz()) as Map<String, dynamic>;
      Map<String, dynamic> degisik(String ad, Object? deger) => {
        ...json,
        ad: deger,
      };
      for (final d in [
        degisik('sayi', {'gorev': 3, 'liste': 1, 'etiket': 2}),
        degisik('sayi', {'gorev': 2, 'liste': 0, 'etiket': 2}),
        degisik('sayi', {'gorev': 2, 'liste': 1, 'etiket': 9}),
        degisik('sayi', null),
        degisik('an', 'dün'),
        degisik('tur', 'bilinmeyen'),
        degisik('bicim', 0),
        degisik('bicim', '1'),
        degisik('veri', null),
        degisik('veri', <Object>[]),
        degisik('veri', {'gorev': 'metin'}),
        degisik('veri', {
          ...veri,
          'gorev': [1, 2],
        }),
      ]) {
        expect(
          () => yedekCoz(utf8.encode(jsonEncode(d))),
          atar(YedekSorunu.bozuk),
          reason: jsonEncode(d),
        );
      }
    });

    test('nedenini söyler', () {
      expect(
        [for (final s in YedekSorunu.values) s.metin],
        [
          'Bu dosya bir Mim yedeği değil.',
          'Yedek dosyası eksik veya bozuk. Başka bir yedek dene.',
          // Satır böyle kısa kalmaz.
          // ignore: lines_longer_than_80_chars
          'Bu yedek Mim’in daha yeni bir sürümüyle alınmış. Önce Mim’i güncelle.',
        ],
      );
    });

    test('hata, dosyanın içindeki metni taşımaz', () {
      final kesik = utf8.encode(yaz()).sublist(0, 400);
      try {
        yedekCoz(kesik);
        fail('okundu');
      } on YedekHatasi catch (h) {
        expect('$h', 'YedekHatasi(bozuk)');
      }
    });
  });
}
