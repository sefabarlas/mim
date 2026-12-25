import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const yarin = Gun(2026, 12, 25);
  const cumartesi = Gun(2026, 12, 26);

  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() {
    // 24 Aralık 2026 Perşembe, 15:05.
    simdi = DateTime(2026, 12, 24, 15, 5);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<void> ekle(String ad, Gun? tarih, {GunSaati? saat, Tekrar? tekrar}) =>
      depo.ekle(Cozum(ad: ad, tarih: tarih, saat: saat, tekrar: tekrar));
  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await tester.tap(find.text('Yaklaşan'));
    await tester.pumpAndSettle();
  }

  List<(String, int?)> basliklar(WidgetTester tester) => [
    for (final b in tester.widgetList<BolumBasligi>(find.byType(BolumBasligi)))
      (b.ad, b.sayi),
  ];
  List<String> adlar(WidgetTester tester) => [
    for (final s in tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)))
      s.ad,
  ];

  testWidgets('yarından başlayarak gün gün görünür', (tester) async {
    await ekle('bugünkü', const Gun(2026, 12, 24));
    await ekle('tarihsiz', null);
    await ekle('kahvaltı', cumartesi, saat: const GunSaati(10, 0));
    await ekle('kargo', yarin);
    await ekle('dişçi', yarin, saat: const GunSaati(10, 30));
    await ac(tester);
    expect(basliklar(tester), [
      ('Yarın, 25 Aralık Cuma', 2),
      ('26 Aralık Cumartesi', 1),
    ]);
    expect(adlar(tester), ['dişçi', 'kargo', 'kahvaltı']);
  });

  testWidgets('iş yokken önün açık der', (tester) async {
    await ekle('bugünkü', const Gun(2026, 12, 24));
    await ac(tester);
    expect(find.text('Önün açık'), findsOneWidget);
    expect(
      find.text(
        'Yarından sonrası için iş yok. Tarih yazdığın görevler gün gün burada '
        'görünür.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('gece yarısı geçince yarının işleri kalkar', (tester) async {
    simdi = DateTime(2026, 12, 24, 23, 59);
    await ekle('dişçi', yarin);
    await ekle('kahvaltı', cumartesi);
    await ac(tester);
    simdi = DateTime(2026, 12, 25, 0, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('Yarın, 26 Aralık Cumartesi', 1)]);
    expect(adlar(tester), ['kahvaltı']);
  });

  testWidgets('sağa kaydırınca sayı hemen düşer, geri alınca döner', (
    tester,
  ) async {
    await ekle('dişçi', yarin);
    await ekle('kargo', yarin);
    await ac(tester);
    await tester.fling(find.text('dişçi'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('Yarın, 25 Aralık Cuma', 1)]);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(adlar(tester), ['dişçi', 'kargo']);
  });

  testWidgets('günün son işi bitince başlığı da gider; son iş bitince de geri '
      'alınır', (tester) async {
    await ekle('kahvaltı', cumartesi);
    await ac(tester);
    await tester.fling(find.text('kahvaltı'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byType(BolumBasligi), findsNothing);
    expect(find.text('Önün açık'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(adlar(tester), ['kahvaltı']);
  });

  testWidgets('sola kaydırılan iş yarına geçer ve orada görünür', (
    tester,
  ) async {
    await ekle('kahvaltı', cumartesi);
    await ac(tester);
    await tester.fling(find.text('kahvaltı'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('Yarın, 25 Aralık Cuma', 1)]);
    expect(adlar(tester), ['kahvaltı']);
  });

  testWidgets('zaten yarın olan iş sola kaydırılmaz', (tester) async {
    await ekle('dişçi', yarin);
    await ac(tester);
    await tester.fling(find.text('dişçi'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(adlar(tester), ['dişçi']);
    expect(
      tester.widget<GorevSatiri>(find.byType(GorevSatiri)).onYarina,
      isNull,
    );
  });

  testWidgets('tekrarlayan iş bitince sıradaki seferi görünür', (tester) async {
    await ekle('ilaç', yarin, tekrar: const GunlukTekrar());
    await ac(tester);
    await tester.fling(find.text('ilaç'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(basliklar(tester), [('26 Aralık Cumartesi', 1)]);
    expect(adlar(tester), ['ilaç']);
  });

  testWidgets('gün başlığı kayarken üstte kalır', (tester) async {
    for (var i = 0; i < 20; i++) {
      await ekle('iş $i', yarin);
    }
    await ac(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final baslik = find.text('Yarın, 25 Aralık Cuma').hitTestable();
    expect(baslik, findsOneWidget);
    expect(tester.getTopLeft(baslik).dy, lessThan(40));
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await ekle('Dişçiden randevu al', yarin, saat: const GunSaati(10, 30));
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
  });
}
