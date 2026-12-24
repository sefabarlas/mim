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

  test('yayın paketi internet izni istemez', () {
    expect(
      oku('android/app/src/main/AndroidManifest.xml'),
      isNot(contains('android.permission.INTERNET')),
    );
  });
}
