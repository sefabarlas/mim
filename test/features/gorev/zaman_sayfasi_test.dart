import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  late (Gun?, GunSaati?)? sonuc;
  late bool kapandi;

  Future<void> ac(
    WidgetTester tester, {
    Gun? tarih,
    GunSaati? saat,
    DateTime? simdi,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    final an = simdi ?? DateTime(2026, 12, 24, 20);
    sonuc = null;
    kapandi = false;
    final vt = bellekVeritabani();
    addTearDown(vt.close);
    await uygulamaKur(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              sonuc = await zamanSor(
                context,
                tarih: tarih,
                saat: saat,
                simdi: an,
              );
              kapandi = true;
            },
            child: const Text('aç'),
          ),
        ),
      ),
      vt: vt,
      simdi: () => an,
      platform: platform,
    );
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  Future<void> bas(WidgetTester tester, String metin) async {
    await tester.tap(find.text(metin));
    await tester.pumpAndSettle();
  }

  testWidgets('hızlı günler tarihleriyle görünür', (tester) async {
    await ac(tester);
    expect(find.text('Ne zaman?'), findsOneWidget);
    for (final gun in [
      '24 Ara Per',
      '25 Ara Cum',
      '26 Ara Cmt',
      '28 Ara Pzt',
    ]) {
      expect(find.text(gun), findsOneWidget);
    }
    // Tarih yokken kaldırılacak bir şey de yoktur.
    expect(find.text('Tarihi kaldır'), findsNothing);
  });

  testWidgets('hafta sonu cumartesidir; cumartesiyse gelecek hafta', (
    tester,
  ) async {
    await ac(tester, simdi: DateTime(2026, 12, 26, 9));
    await bas(tester, 'Hafta sonu');
    await bas(tester, 'Tamam');
    expect(sonuc, (const Gun(2027, 1, 2), null));
  });

  testWidgets('gün değişince saat korunur', (tester) async {
    await ac(tester, tarih: bugun, saat: const GunSaati(18, 30));
    await bas(tester, 'Yarın');
    await bas(tester, 'Tamam');
    expect(sonuc, (const Gun(2026, 12, 25), const GunSaati(18, 30)));
  });

  testWidgets('saat kaldırılır, tarih kalır', (tester) async {
    await ac(tester, tarih: bugun, saat: const GunSaati(18, 30));
    await tester.tap(find.bySemanticsLabel('Saati kaldır'));
    await tester.pumpAndSettle();
    await bas(tester, 'Tamam');
    expect(sonuc, (bugun, null));
  });

  testWidgets('tarihi kaldır ikisini de boşaltır', (tester) async {
    await ac(tester, tarih: bugun, saat: const GunSaati(18, 30));
    await bas(tester, 'Tarihi kaldır');
    expect(sonuc, (null, null));
  });

  testWidgets('dışına dokununca hiçbir şey seçilmez', (tester) async {
    await ac(tester, tarih: bugun);
    await bas(tester, 'Yarın');
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect((kapandi, sonuc), (true, null));
  });

  testWidgets('takvimden seçilen gün satırında görünür', (tester) async {
    await ac(tester);
    await bas(tester, 'Takvimden seç');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await bas(tester, '30');
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
    expect(find.text('30 Ara Çar'), findsOneWidget);
    await bas(tester, 'Tamam');
    expect(sonuc, (const Gun(2026, 12, 30), null));
  });

  testWidgets('tarih yokken saat seçilince sıradaki uygun gün alınır', (
    tester,
  ) async {
    await ac(tester, platform: TargetPlatform.iOS);
    await bas(tester, 'Saat seç');
    final secici = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(secici.use24hFormat, isTrue);
    secici.onDateTimeChanged(DateTime(2026, 12, 24, 9, 15));
    await tester.tap(find.text('Seç'));
    await tester.pumpAndSettle();
    expect(find.text('09:15'), findsOneWidget);
    await bas(tester, 'Tamam');
    // 09:15 bugün geçti.
    expect(sonuc, (const Gun(2026, 12, 25), const GunSaati(9, 15)));
  });

  testWidgets('Android’de saat Material seçicisiyle sorulur', (tester) async {
    await ac(tester, tarih: bugun);
    await bas(tester, 'Saat seç');
    expect(find.byType(TimePickerDialog), findsOneWidget);
  });
}
