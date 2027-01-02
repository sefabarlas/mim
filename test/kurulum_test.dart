import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Telefona kurulan paketin, koddan görünmeyen kuralları.
void main() {
  const res = 'android/app/src/main/res';
  const resimler = 'ios/Runner/Assets.xcassets';
  String oku(String yol) => File(yol).readAsStringSync();

  /// PNG'nin genişliği, yüksekliği ve renk türü (2: saydamlık yok).
  (int, int, int) png(String yol) {
    final b = ByteData.sublistView(File(yol).readAsBytesSync());
    return (b.getUint32(16), b.getUint32(20), b.getUint8(25));
  }

  /// `mim_theme.dart` içindeki rengin açık ve koyu değeri: "232A4D".
  List<String> renk(String ad) => [
    for (final e in RegExp(
      '^    $ad: Color\\(0xFF(\\w{6})\\)',
      multiLine: true,
    ).allMatches(oku('lib/shared/tema/mim_theme.dart')))
      e[1]!,
  ];

  test('Android ikonu uyarlanır: ön, arka ve tek renk', () {
    final ikon = oku('$res/mipmap-anydpi/ic_launcher.xml');
    for (final katman in ['background', 'foreground', 'monochrome']) {
      expect(ikon, contains('<$katman '));
    }
    // Flutter'ın hazır ikonu kalmasın.
    final hazir = Directory(res)
        .listSync(recursive: true)
        .where((d) => d.path.endsWith('ic_launcher.png'));
    expect(hazir, isEmpty);
  });

  test('iPhone ikonu 1024 × 1024 ve saydam değil', () {
    expect(png('$resimler/AppIcon.appiconset/ikon.png'), (1024, 1024, 2));
  });

  test('açılış ekranının renkleri temadan', () {
    for (final (klasor, i) in [('values', 0), ('values-night', 1)]) {
      final renkler = oku('$res/$klasor/colors.xml');
      expect(renkler, contains('"acilis">#${renk('zeminMarka')[i]}<'));
      expect(renkler, contains('"zemin">#${renk('zemin')[i]}<'));
    }
    final ios = oku('$resimler/AcilisZemini.colorset/Contents.json');
    for (final r in renk('zeminMarka')) {
      for (final k in [0, 2, 4]) {
        expect(ios, contains('0x${r.substring(k, k + 2)}'));
      }
    }
  });

  test('mikrofon izni vardır, nedeni söylenir', () {
    final izinler = [
      for (final e in RegExp(
        r'uses-permission android:name="android\.permission\.(\w+)"',
      ).allMatches(oku('android/app/src/main/AndroidManifest.xml')))
        e[1],
    ];
    expect(izinler, contains('RECORD_AUDIO'));

    final bilgi = oku('ios/Runner/Info.plist');
    for (final (anahtar, metin) in [
      (
        'NSMicrophoneUsageDescription',
        'Görevi söyleyerek eklemen için. Ses telefonundan çıkmaz.',
      ),
      (
        'NSSpeechRecognitionUsageDescription',
        'Söylediğini telefonunda yazıya çevirmek için.',
      ),
    ]) {
      expect(
        bilgi,
        matches(RegExp('<key>$anahtar</key>\\s*<string>$metin</string>')),
      );
    }
  });

  test('internetli tanımaya geçilmez', () {
    expect(
      oku('ios/Runner/SesKanali.swift'),
      contains('requiresOnDeviceRecognition = true'),
    );
    final android = oku(
      'android/app/src/main/kotlin/com/sefabarlas/mim/SesKanali.kt',
    );
    expect(android, contains('createOnDeviceSpeechRecognizer'));
    expect(android, isNot(contains('createSpeechRecognizer')));
  });

  test('görevler telefonun kendi yedeğine girer', () {
    final bildirim = oku('android/app/src/main/AndroidManifest.xml');
    expect(bildirim, contains('android:allowBackup="true"'));
  });

  test('kurulu bildirimlerin listesi ve widget özeti yedeğe girmez', () {
    final bildirim = oku('android/app/src/main/AndroidManifest.xml');
    for (final (ozellik, dosya) in [
      ('fullBackupContent', 'yedek_android11'),
      ('dataExtractionRules', 'yedek'),
    ]) {
      expect(bildirim, contains('android:$ozellik="@xml/$dosya"'));
      final kural = oku('$res/xml/$dosya.xml');
      // Yalnız dışarıda bırakılan yazılırsa kalan her şey yedeğe girer.
      expect(kural, isNot(contains('<include')));
      expect(kural, contains('<exclude domain="sharedpref" path="."/>'));
      // Her bölümde aynı iki satır; veritabanı ve kalan dosyalar yedeğe girer.
      expect(
        RegExp('<exclude [^>]*>').allMatches(kural).map((e) => e[0]).toSet(),
        {
          '<exclude domain="sharedpref" path="."/>',
          '<exclude domain="file" path="widget/"/>',
        },
      );
      expect(
        'path="widget/"'.allMatches(kural).length,
        'domain="sharedpref"'.allMatches(kural).length,
      );
    }
  });

  test('Android widget’ının renkleri temadan', () {
    for (final (klasor, i) in [('values', 0), ('values-night', 1)]) {
      final renkler = oku('$res/$klasor/colors.xml');
      for (final ad in [
        'zeminYukseltilmis',
        'zeminIkincil',
        'zeminSecili',
        'metin',
        'metinIkincil',
        'geciken',
        'marka',
        'markaUstu',
        'cizgi',
      ]) {
        expect(renkler, contains('"$ad">#${renk(ad)[i]}<'));
      }
    }
    // Düzenlere elle renk yazılmaz.
    for (final d in [
      ...Directory('$res/layout').listSync(),
      ...Directory('$res/drawable').listSync(),
      File('$res/values/widget.xml'),
    ].whereType<File>()) {
      if (!d.path.contains(RegExp('widget|arti|kisayol'))) continue;
      expect(d.readAsStringSync(), isNot(contains('"#')), reason: d.path);
    }
  });

  test('Android’de widget, kutucuk ve özeti izleyen uygulama kayıtlı', () {
    final bildirim = oku('android/app/src/main/AndroidManifest.xml');
    for (final parca in [
      'android:name=".MimUygulamasi"',
      '".MimWidget"',
      'action.APPWIDGET_UPDATE',
      'action.TIME_SET',
      '".GorevEkleKutucugu"',
      'permission.BIND_QUICK_SETTINGS_TILE',
    ]) {
      expect(bildirim, contains(parca));
    }
    expect(
      oku('$res/xml/widget.xml'),
      contains('widgetCategory="home_screen|keyguard"'),
    );
  });

  test('Android hatırlatmayı kurabilir ve yeniden kurabilir', () {
    final bildirim = oku('android/app/src/main/AndroidManifest.xml');
    for (final parca in [
      'permission.SCHEDULE_EXACT_ALARM',
      'permission.RECEIVE_BOOT_COMPLETED',
      'permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS',
      'permission.ACCESS_NOTIFICATION_POLICY',
      '.ScheduledNotificationReceiver"',
      '.ActionBroadcastReceiver"',
      '.YenidenKurAlicisi"',
      'action.BOOT_COMPLETED',
      'action.MY_PACKAGE_REPLACED',
      'action.TIMEZONE_CHANGED',
      'SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED',
    ]) {
      expect(bildirim, contains(parca));
    }
    // Yayın derlemesi, adı yalnız Dart'ta geçen ikonu atmaz.
    expect(oku('$res/raw/keep.xml'), contains('@drawable/bildirim_ikonu'));
    expect(File('$res/drawable/bildirim_ikonu.xml').existsSync(), isTrue);
  });

  test('iPhone “Zamana duyarlı” bildirim gönderebilir', () {
    expect(
      oku('ios/Runner/Runner.entitlements'),
      contains('com.apple.developer.usernotifications.time-sensitive'),
    );
    final proje = oku('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      'CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'.allMatches(proje),
      hasLength(3),
    );
  });

  group('iPhone’da haber veren bildirim', () {
    final bilgi = oku('ios/Runner/Info.plist');
    final proje = oku('ios/Runner.xcodeproj/project.pbxproj');

    test('Firebase girilmeden çalışmaz, çalışınca da izlemez', () {
      for (final ad in [
        'FirebaseAppDelegateProxyEnabled',
        'FirebaseMessagingAutoInitEnabled',
        'FirebaseDataCollectionDefaultEnabled',
      ]) {
        expect(bilgi, matches(RegExp('<key>$ad</key>\\s*<false/>')));
      }
      expect(proje, contains('productName = FirebaseMessaging;'));
      expect(proje, isNot(contains('Analytics')));
    });

    test('kapalı Mim’i uyandırır', () {
      expect(bilgi, contains('<string>remote-notification</string>'));
      expect(
        oku('ios/Runner/Runner.entitlements'),
        contains('<key>aps-environment</key>'),
      );
    });

    test('eklenti bildirimi açar; anahtarı App Group’tan alır', () {
      expect(
        oku('ios/MimBildirim/Info.plist'),
        contains('<string>com.apple.usernotifications.service</string>'),
      );
      expect(
        oku('ios/MimBildirim/MimBildirim.entitlements'),
        contains('<string>group.com.sefabarlas.mim</string>'),
      );
      expect(
        'PRODUCT_BUNDLE_IDENTIFIER = com.sefabarlas.mim.bildirim;'.allMatches(
          proje,
        ),
        hasLength(3),
      );
    });
  });

  group('iPhone widget’ı', () {
    final proje = oku('ios/Runner.xcodeproj/project.pbxproj');

    test('renkleri temadan', () {
      final klasorler = Directory('ios/MimWidget/Assets.xcassets')
          .listSync()
          .whereType<Directory>();
      expect(klasorler, isNotEmpty);
      final adlar = <String>{};
      for (final k in klasorler) {
        final ad = k.path.split('/').last.replaceAll('.colorset', '');
        adlar.add(ad);
        final kanallar = RegExp('"0x(..)"')
            .allMatches(oku('${k.path}/Contents.json'))
            .map((e) => e[1])
            .join();
        expect(kanallar, renk(ad).join(), reason: ad);
      }
      // Görünümlerde geçen her ad var; elle yazılmış renk yok.
      final kod = oku('ios/MimWidget/Gorunumler.swift');
      final gecen = RegExp(r'"(zemin\w+|metin\w*|geciken|marka\w*)"')
          .allMatches(kod)
          .map((e) => e[1]!)
          .toSet();
      expect(gecen, adlar);
      expect(kod, isNot(contains('Color(red')));
    });

    test('uygulamayla aynı App Group’ta', () {
      const grup = '<string>group.com.sefabarlas.mim</string>';
      expect(oku('ios/Runner/Runner.entitlements'), contains(grup));
      expect(oku('ios/MimWidget/MimWidget.entitlements'), contains(grup));
      expect(
        oku('ios/Ozet/Sources/Ozet/AppGrubu.swift'),
        contains('"group.com.sefabarlas.mim"'),
      );
      expect(
        'CODE_SIGN_ENTITLEMENTS = MimWidget/MimWidget.entitlements;'.allMatches(
          proje,
        ),
        hasLength(3),
      );
    });

    test('uygulamanın içinde ve onunla aynı sürümde', () {
      expect(
        'PRODUCT_BUNDLE_IDENTIFIER = com.sefabarlas.mim.widget;'.allMatches(
          proje,
        ),
        hasLength(3),
      );
      expect(proje, contains('MimWidget.appex in Embed Foundation Extensions'));
      // App Store, uzantının sürümü uygulamanınkinden farklıysa paketi almaz.
      for (final d in ['Runner', 'MimWidget']) {
        final bilgi = oku('ios/$d/Info.plist');
        expect(bilgi, contains(r'<string>$(FLUTTER_BUILD_NAME)</string>'));
        expect(bilgi, contains(r'<string>$(FLUTTER_BUILD_NUMBER)</string>'));
      }
    });

    test('Sesle ekle Siri’de ve simge menüsünde', () {
      final erisim = oku('ios/Runner/HizliErisim.swift');
      expect(erisim, contains('struct SesleEkle: AppIntent'));
      expect(erisim, contains(r'"\(.applicationName)’de sesle ekle"'));
      expect(erisim, contains('UIApplicationShortcutItem('));
      expect(
        oku('ios/Runner/SesKanali.swift'),
        contains('HizliErisim.kisayolKur(ses: '),
      );
    });

    test('simge kısayolu yazma alanını ister, adresi Flutter açmaz', () {
      final bilgi = oku('ios/Runner/Info.plist');
      expect(
        bilgi,
        matches(
          RegExp(
            r'UIApplicationShortcutItemTitle</key>\s*<string>Görev ekle<'
            r'[^§]*UIApplicationShortcutItemType</key>\s*<string>yaz<',
          ),
        ),
      );
      expect(
        bilgi,
        matches(RegExp(r'FlutterDeepLinkingEnabled</key>\s*<false/>')),
      );
    });
  });

  group('yedek', () {
    test('Android depolama izni istemez, klasörü telefonun seçicisi verir', () {
      final bildirim = oku('android/app/src/main/AndroidManifest.xml');
      for (final izin in [
        'EXTERNAL_STORAGE',
        'READ_MEDIA',
        'requestLegacyExternalStorage',
      ]) {
        expect(bildirim, isNot(contains(izin)));
      }
      final kod = oku(
        'android/app/src/main/kotlin/com/sefabarlas/mim/YedekKlasoru.kt',
      );
      expect(kod, contains('ACTION_OPEN_DOCUMENT_TREE'));
      expect(kod, contains('takePersistableUriPermission'));
    });

    test('iPhone’da Belgeler klasörü Dosyalar’da görünür', () {
      final bilgi = oku('ios/Runner/Info.plist');
      for (final anahtar in [
        'UIFileSharingEnabled',
        'LSSupportsOpeningDocumentsInPlace',
      ]) {
        expect(bilgi, matches(RegExp('$anahtar</key>\\s*<true/>')));
      }
    });

    test('Belgeler’e yalnız yedek yazılır, veritabanı orada değildir', () {
      final yazanlar = [
        for (final d in Directory('lib').listSync(recursive: true))
          if (d is File &&
              d.path.endsWith('.dart') &&
              d.readAsStringSync().contains('getApplicationDocumentsDirectory'))
            d.path,
      ];
      expect(yazanlar, ['lib/features/yedek/data/yedek_saglayicilari.dart']);
      expect(
        oku('lib/features/gorev/data/gorev_saglayicilari.dart'),
        contains('databaseDirectory: getApplicationSupportDirectory'),
      );
    });
  });

  group('hesap', () {
    final bildirim = oku('android/app/src/main/AndroidManifest.xml');

    test('Android internete çıkar ama düz http ile çıkmaz', () {
      expect(bildirim, contains('android.permission.INTERNET'));
      expect(bildirim, contains('android:usesCleartextTraffic="false"'));
    });

    test('Google paketinin parmak izi izinleri pakete girmez', () {
      for (final izin in ['USE_BIOMETRIC', 'USE_FINGERPRINT']) {
        expect(
          bildirim,
          matches(
            RegExp(
              'uses-permission\\s+android:name="android.permission.$izin"'
              r'\s+tools:node="remove"',
            ),
          ),
        );
      }
    });

    test('iPhone’da Apple ile giriş ve Mim’in iCloud kabı', () {
      final yetki = oku('ios/Runner/Runner.entitlements');
      for (final (anahtar, deger) in [
        ('com.apple.developer.applesignin', 'Default'),
        ('com.apple.developer.icloud-services', 'CloudKit'),
        (
          'com.apple.developer.icloud-container-identifiers',
          'iCloud.com.sefabarlas.mim',
        ),
      ]) {
        expect(
          yetki,
          matches(
            RegExp(
              '<key>$anahtar</key>\\s*<array>\\s*<string>$deger</string>'
              r'\s*</array>',
            ),
          ),
        );
      }
      expect(
        oku('ios/ExportOptions.plist'),
        matches(
          RegExp(
            r'iCloudContainerEnvironment</key>\s*<string>Production</string>',
          ),
        ),
      );
    });

    // Görevler iPhone'un kendi şifrelemesiyle değil, paketle gelen kitaplıkla
    // şifrelenir; "özel şifreleme yok" beyanı doğru olmaz. Yanıtı hesap sahibi
    // verir.
    test('şifreleme beyanı Apple’a hazır verilmez', () {
      expect(
        oku('ios/Runner/Info.plist'),
        isNot(contains('ITSAppUsesNonExemptEncryption')),
      );
    });

    test('Google girişi iPhone’a döner; adresi derleme verir', () {
      expect(
        oku('ios/Runner/Info.plist'),
        matches(
          RegExp(
            r'CFBundleURLSchemes</key>\s*<array>\s*'
            r'<string>\$\(MIM_GOOGLE_DONUS\)</string>\s*</array>',
          ),
        ),
      );
      for (final d in ['Debug', 'Release']) {
        final ayar = oku('ios/Flutter/$d.xcconfig');
        // Ayar dosyası yoksa adres boş kalmaz; varsa sonra gelen geçerlidir.
        expect(
          ayar.indexOf('#include? "Hesap.xcconfig"'),
          greaterThan(ayar.indexOf('MIM_GOOGLE_DONUS = ')),
        );
        expect(ayar, contains('MIM_GOOGLE_DONUS = com.sefabarlas.mim.'));
      }
    });

    test('davet bağlantısı Mim’i açar; adresi derleme verir', () {
      // Android: bağlantıyı tek kapı karşılar, Flutter kendi yoluna çevirmez.
      expect(bildirim, contains('android:name=".DavetKapisi"'));
      expect(bildirim, contains('android:autoVerify="true"'));
      expect(bildirim, contains(r'android:host="${davetSunucusu}"'));
      expect(bildirim, contains('android:pathPrefix="/davet/"'));
      expect(
        bildirim,
        matches(
          RegExp(
            r'android:scheme="com\.sefabarlas\.mim"\s+android:host="davet"',
          ),
        ),
      );
      expect(
        bildirim,
        matches(
          RegExp(r'"flutter_deeplinking_enabled"\s+android:value="false"'),
        ),
      );
      expect(
        oku('android/app/build.gradle.kts'),
        contains('?: "hesapsiz.invalid"'),
      );

      // iPhone.
      expect(
        oku('ios/Runner/Runner.entitlements'),
        matches(
          RegExp(
            r'com\.apple\.developer\.associated-domains</key>\s*<array>\s*'
            r'<string>applinks:\$\(MIM_DAVET_SUNUCUSU\)</string>\s*</array>',
          ),
        ),
      );
      expect(
        oku('ios/Runner/Info.plist'),
        matches(
          RegExp(
            r'CFBundleURLSchemes</key>\s*<array>\s*'
            r'<string>com\.sefabarlas\.mim</string>\s*</array>',
          ),
        ),
      );
      for (final d in ['Debug', 'Release']) {
        final ayar = oku('ios/Flutter/$d.xcconfig');
        expect(
          ayar.indexOf('#include? "Hesap.xcconfig"'),
          greaterThan(ayar.indexOf('MIM_DAVET_SUNUCUSU = hesapsiz.invalid')),
        );
      }
    });

    test('ayar dosyaları depoya girmez', () {
      final disarida = const LineSplitter().convert(oku('.gitignore'));
      expect(disarida, contains('/hesap.json'));
      expect(disarida, contains('/ios/Flutter/Hesap.xcconfig'));
    });

    test('yayın hesapsız çıkmaz', () {
      for (final d in ['apk', 'ios']) {
        final akis = oku('.github/workflows/$d.yml');
        expect(akis, contains('tool/hesap-ayari.sh --zorunlu'));
        expect(akis, contains(r'MIM_HESAP_AYARI: ${{ secrets.MIM_HESAP'));
        expect(akis, contains('--dart-define-from-file=hesap.json'));
      }
    });
  });
}
