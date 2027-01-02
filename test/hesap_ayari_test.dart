import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `tool/hesap-ayari.sh`: derlemeye sunucu adresini ve Google istemcilerini
/// veren dosyaları üretir.
void main() {
  const bildirimsiz = {
    'MIM_SUNUCU': 'https://mim.ornek.test',
    'MIM_GOOGLE_SUNUCU': '1-sunucu.apps.googleusercontent.com',
    'MIM_GOOGLE_IPHONE': '1-iphone.apps.googleusercontent.com',
  };
  final tamam = {
    ...bildirimsiz,
    'MIM_FIREBASE_PROJE': 'mim-ornek',
    'MIM_FIREBASE_GONDEREN': '123456',
    'MIM_FIREBASE_ANDROID_UYGULAMA': '1:123456:android:0a1b',
    'MIM_FIREBASE_ANDROID_ANAHTAR': 'ornek-android-${'a' * 25}',
    'MIM_FIREBASE_IPHONE_UYGULAMA': '1:123456:ios:0a1b',
    'MIM_FIREBASE_IPHONE_ANAHTAR': 'ornek-iphone-${'b' * 26}',
  };
  late Directory kok;
  late File dartAyari;
  late File iphoneAyari;

  setUp(() {
    kok = Directory.systemTemp.createTempSync('mim_ayar');
    Directory('${kok.path}/ios/Flutter').createSync(recursive: true);
    dartAyari = File('${kok.path}/hesap.json');
    iphoneAyari = File('${kok.path}/ios/Flutter/Hesap.xcconfig');
  });
  tearDown(() => kok.deleteSync(recursive: true));

  ProcessResult calistir({
    Object? dosya,
    String? ortam,
    bool zorunlu = false,
    bool github = false,
  }) {
    final yer = File('${kok.path}/uygulama.json');
    if (dosya != null) yer.writeAsStringSync(jsonEncode(dosya));
    return Process.runSync(
      'bash',
      ['tool/hesap-ayari.sh', if (zorunlu) '--zorunlu'],
      environment: {
        'MIM_KOK': kok.path,
        'MIM_HESAP_DOSYASI': yer.path,
        'MIM_HESAP_AYARI': ?ortam,
        'GITHUB_ACTIONS': github ? 'true' : '',
      },
    );
  }

  test('dosyadan iki platformun ayarını üretir', () {
    // Dosyadaki başka şeyler uygulamaya girmez.
    final r = calistir(dosya: {...tamam, 'PAROLA': 'gizli'});
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(jsonDecode(dartAyari.readAsStringSync()), tamam);
    expect(
      iphoneAyari.readAsStringSync(),
      'MIM_GOOGLE_DONUS = com.googleusercontent.apps.1-iphone\n'
      'MIM_DAVET_SUNUCUSU = mim.ornek.test\n'
      'MIM_FIREBASE_PROJE = mim-ornek\n'
      'MIM_FIREBASE_GONDEREN = 123456\n'
      'MIM_FIREBASE_UYGULAMA = 1:123456:ios:0a1b\n'
      'MIM_FIREBASE_ANAHTAR = ${tamam['MIM_FIREBASE_IPHONE_ANAHTAR']}\n',
    );
    // Değerler ekrana yazılmaz.
    for (final d in tamam.values) {
      expect('${r.stdout}${r.stderr}', isNot(contains(d)));
    }
  });

  test('dosya yoksa hesapsız; önceki ayar kalmaz', () {
    calistir(dosya: tamam);
    File('${kok.path}/uygulama.json').deleteSync();
    final r = calistir();
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(r.stdout, contains('hesapsız'));
    expect(jsonDecode(dartAyari.readAsStringSync()), isEmpty);
    expect(iphoneAyari.readAsStringSync(), isEmpty);
  });

  test('yayında ayar yoksa düşer', () {
    expect(calistir(zorunlu: true).exitCode, isNot(0));
    expect(calistir(zorunlu: true, ortam: '').exitCode, isNot(0));
    expect(dartAyari.existsSync(), isFalse);
  });

  test('Firebase yoksa bildirimsiz derlenir, yayında düşer', () {
    final r = calistir(dosya: bildirimsiz);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(r.stdout, contains('bildirimsiz'));
    expect(jsonDecode(dartAyari.readAsStringSync()), bildirimsiz);
    expect(iphoneAyari.readAsStringSync(), isNot(contains('FIREBASE')));
    final y = calistir(dosya: bildirimsiz, zorunlu: true);
    expect(y.exitCode, isNot(0));
    expect(y.stderr, contains('Firebase'));
    expect(dartAyari.existsSync(), isFalse);
  });

  test('eksik veya güvensiz ayar hiçbir zaman sessizce geçmez', () {
    for (final (ad, bozuk) in [
      ('adres yok', {...tamam}..remove('MIM_SUNUCU')),
      ('istemci boş', {...tamam, 'MIM_GOOGLE_IPHONE': ''}),
      ('düz http', {...tamam, 'MIM_SUNUCU': 'http://mim.ornek.test'}),
      ('yol', {...tamam, 'MIM_SUNUCU': 'https://mim.ornek.test/x?y'}),
      ('istemci değil', {...tamam, 'MIM_GOOGLE_SUNUCU': 'abc'}),
      (
        'satır sonu',
        {...tamam, 'MIM_GOOGLE_IPHONE': 'a\n.apps.googleusercontent.com'},
      ),
      ('Firebase yarım', {...tamam}..remove('MIM_FIREBASE_PROJE')),
      (
        'Android yerine iPhone',
        {...tamam, 'MIM_FIREBASE_ANDROID_UYGULAMA': '1:123456:ios:0a1b'},
      ),
      ('tırnak', {...tamam, 'MIM_FIREBASE_IPHONE_ANAHTAR': '${'a' * 38}"'}),
    ]) {
      final r = calistir(dosya: bozuk);
      expect(r.exitCode, isNot(0), reason: ad);
      expect(dartAyari.existsSync(), isFalse, reason: ad);
    }
  });

  test('GitHub’da gizli değerden gelir ve günlükte maskelenir', () {
    final r = calistir(ortam: jsonEncode(tamam), zorunlu: true, github: true);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(jsonDecode(dartAyari.readAsStringSync()), tamam);
    final satirlar = const LineSplitter().convert('${r.stdout}');
    for (final MapEntry(:key, :value) in tamam.entries) {
      expect(satirlar, contains('::add-mask::$value'));
      // xcodebuild günlüğe derleme ayarlarını bu biçimde yazar.
      final kod = base64Encode(utf8.encode('$key=$value'));
      expect(satirlar, contains('::add-mask::$kod'));
    }
    expect(
      satirlar,
      contains('::add-mask::com.googleusercontent.apps.1-iphone'),
    );
    expect(satirlar, contains('::add-mask::mim.ornek.test'));
  });
}
