import 'dart:ui';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../yardimci/sahte_telefon.dart';
import '../yardimci/sahte_yedek.dart';
import '../yardimci/uygulama.dart';

void main() {
  late DateTime an;
  late Veritabani vt;
  late SahteTelefon telefon;

  setUp(() async {
    an = DateTime(2026, 12, 24, 14, 5);
    vt = bellekVeritabani();
    await ritimKapat(vt);
    // iPhone gibi: klasör seçmeden yedek alınır.
    telefon = SahteTelefon(yedek: SahteYedekKlasoru(secilir: false));
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester) =>
      mimAc(tester, vt: vt, simdi: () => an, telefon: telefon);

  Future<void> oneGel(WidgetTester tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  }

  Future<void> silinmis(String ad, DateTime zaman) async {
    final depo = testDeposu(vt, () => zaman);
    final g = await depo.ekle(Cozum(ad: ad));
    await (vt.update(vt.gorevler)..where((t) => t.kimlik.equals(g.kimlik)))
        .write(GorevlerCompanion(kimlik: Value('silinen $ad')));
    await depo.sil('silinen $ad');
  }

  Future<List<String>> adlar() async => [
    for (final g in await vt.select(vt.gorevler).get()) g.ad,
  ];

  testWidgets('açılınca günün yedeğini alır ve süresi dolanı siler', (
    tester,
  ) async {
    await silinmis('dolmuş', DateTime(2026, 11, 20));
    await silinmis('yeni', DateTime(2026, 12, 20));
    await ac(tester);
    expect(telefon.yedek.adlar, ['mim-gunluk-2026-12-24-140500.json']);
    expect(await adlar(), ['yeni']);
  });

  testWidgets('ertesi gün öne gelince yeniden alır', (tester) async {
    await ac(tester);
    await oneGel(tester);
    expect(telefon.yedek.adlar, hasLength(1));
    an = DateTime(2026, 12, 25, 9);
    await oneGel(tester);
    expect(telefon.yedek.adlar, hasLength(2));
  });

  testWidgets('açık dururken gün dönünce de alır', (tester) async {
    an = DateTime(2026, 12, 24, 23, 59);
    await ac(tester);
    an = DateTime(2026, 12, 25);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(telefon.yedek.adlar, hasLength(2));
  });

  testWidgets('yedek alınamasa da süresi dolan silinir, uygulama açılır', (
    tester,
  ) async {
    await silinmis('dolmuş', DateTime(2026, 11, 20));
    telefon.yedek.kopuk = true;
    await ac(tester);
    expect(await adlar(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('yükleme hatırlatmaları ve widget’ı yeni veriyle kurar', (
    tester,
  ) async {
    final depo = testDeposu(vt, () => an);
    const gun = Gun(2026, 12, 24);
    await depo.ekle(
      const Cozum(ad: 'yedekteki', tarih: gun, saat: GunSaati(15, 0)),
    );
    await ac(tester);
    final eski = await yedekVerisiOku(vt);
    final k = eski['gorev']!.single['kimlik']! as String;
    await depo.sil(k);
    await depo.ekle(
      const Cozum(ad: 'şimdiki', tarih: gun, saat: GunSaati(16, 0)),
    );
    await tester.pumpAndSettle();
    expect(telefon.liste.first, 'şimdiki 16:00');

    final kap = ProviderScope.containerOf(
      tester.element(find.byType(MimUygulamasi)),
    );
    final yedekci = kap.read(yedekciSaglayici);
    telefon.islemler.clear();
    final kayit = (await yedekci.yedekler()).single;
    await yedekci.yukle(await yedekci.ac(kayit.kimlik));
    await tester.pumpAndSettle();
    expect(telefon.liste, [
      'yedekteki 15:00',
      'yedekteki 15:10',
      'yedekteki 16:00',
    ]);
    expect(telefon.hizli.adlar, ['yedekteki']);
    expect(telefon.islemler, contains('tazele'));
    expect(find.text('yedekteki'), findsOneWidget);
    expect(find.text('şimdiki'), findsNothing);
  });
}
