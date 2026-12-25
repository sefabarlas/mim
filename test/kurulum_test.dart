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

  test('yayın paketi internet izni istemez', () {
    expect(
      oku('android/app/src/main/AndroidManifest.xml'),
      isNot(contains('android.permission.INTERNET')),
    );
  });
}
