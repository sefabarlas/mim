import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/haftalik/presentation/haftalik_ekrani.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../yardimci/sahte_telefon.dart';
import '../yardimci/uygulama.dart';

void main() {
  late DateTime an;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;

  setUp(() async {
    an = DateTime(2026, 12, 24, 14, 5);
    vt = bellekVeritabani();
    await ritimKapat(vt);
    depo = testDeposu(vt, () => an);
    telefon = SahteTelefon();
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad) async => (await depo.ekle(
    Cozum(ad: ad, tarih: const Gun(2026, 12, 24), saat: const GunSaati(15, 0)),
  )).kimlik;

  Future<void> ac(WidgetTester tester) =>
      mimAc(tester, vt: vt, simdi: () => an, telefon: telefon);

  BildirimYaniti dokunma(String gorev) =>
      (tur: BildirimTuru.gorev, gorev: gorev, eylem: null);

  testWidgets('açılınca kurar ve alarmları tazeler, görev değişince yeniler', (
    tester,
  ) async {
    await ekle('ara');
    await ac(tester);
    expect(telefon.liste, ['ara 15:00', 'ara 15:10', 'ara 16:00']);
    expect(telefon.islemler.last, 'tazele');

    await tester.tap(find.bySemanticsLabel('Tamamla').first);
    await tester.pumpAndSettle();
    expect(telefon.kurulu, isEmpty);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(telefon.kurulu, hasLength(3));
  });

  testWidgets('“Mim’i bir kez aç” bildirimi açılınca kalkar', (tester) async {
    telefon.ekranda.add(uygulamayiAcBildirimi);
    await ac(tester);
    expect(telefon.ekranda, isEmpty);

    telefon.ekranda.add(uygulamayiAcBildirimi);
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(telefon.ekranda, isEmpty);
  });

  testWidgets('öne gelince yeniden kurar', (tester) async {
    await ekle('ara');
    await ac(tester);
    // Telefonun saat dilimi veya izinleri bu arada değişmiş olabilir.
    telefon.kurulu.clear();
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(telefon.kurulu, hasLength(3));
  });

  testWidgets('bildirim düğmesinin yazdığı açık ekranda hemen görünür', (
    tester,
  ) async {
    final k = await ekle('ara');
    await ac(tester);
    expect(find.text('ara'), findsOneWidget);

    // Başka bağlantı yazdı: Drift bunu kendiliğinden bilmez.
    await vt.customStatement(
      "UPDATE gorev SET tamamlanma = '2026-12-24T12:00:00.000Z' "
      "WHERE kimlik = '$k'",
    );
    await tester.pumpAndSettle();
    expect(find.text('ara'), findsOneWidget);

    await tester.runAsync(() async {
      IsolateNameServer.lookupPortByName(degisiklikKapisi)!.send(null);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('ara'), findsNothing);
    expect(telefon.kurulu, isEmpty);
  });

  testWidgets('bildirime dokununca görev açılır, geri dönünce Bugün', (
    tester,
  ) async {
    final a = await ekle('ara');
    final b = await ekle('yaz');
    await ac(tester);
    telefon.dokun(dokunma(a));
    await tester.pumpAndSettle();
    expect(tester.widget<GorevEkrani>(find.byType(GorevEkrani)).kimlik, a);
    // Görev ekranındayken gelen ikinci bildirim üst üste binmez.
    telefon.dokun(dokunma(b));
    await tester.pumpAndSettle();
    expect(tester.widget<GorevEkrani>(find.byType(GorevEkrani)).kimlik, b);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('24 Aralık Perşembe'), findsOneWidget);
    expect(find.byType(GorevEkrani), findsNothing);
  });

  testWidgets('uygulamayı bildirim açtıysa görevle başlar', (tester) async {
    telefon.acan = dokunma(await ekle('ara'));
    await ac(tester);
    expect(find.byType(GorevEkrani), findsOneWidget);
  });

  testWidgets('silinmiş görevin bildirimi Bugün’ü açar', (tester) async {
    final k = await ekle('ara');
    await depo.sil(k);
    telefon.acan = dokunma(k);
    await ac(tester);
    expect(find.byType(GorevEkrani), findsNothing);
    expect(find.text('24 Aralık Perşembe'), findsOneWidget);
  });

  group('günlük bildirimler', () {
    BildirimYaniti gunluk(BildirimTuru tur) =>
        (tur: tur, gorev: null, eylem: null);
    final yazma = find.byType(HizliEkleme);
    final bugun = find.text('24 Aralık Perşembe');

    Future<void> dokun(WidgetTester tester, BildirimTuru tur) async {
      telefon.dokun(gunluk(tur));
      await tester.pumpAndSettle();
    }

    for (final (tur, ekran) in [
      (BildirimTuru.sabahOzeti, bugun),
      (BildirimTuru.aksamSorusu, yazma),
      (BildirimTuru.haftalikBakis, find.byType(HaftalikEkrani)),
    ]) {
      testWidgets('${tur.name} uygulama kapalıyken yerini açar', (
        tester,
      ) async {
        telefon.acan = gunluk(tur);
        await ac(tester);
        expect(ekran, findsOneWidget);
      });
    }

    testWidgets('açık ekranlar ve sayfalar dokunuşun üstünde kalmaz', (
      tester,
    ) async {
      final k = await ekle('ara');
      await ac(tester);
      telefon.dokun(dokunma(k));
      await tester.pumpAndSettle();
      await dokun(tester, BildirimTuru.sabahOzeti);
      expect(find.byType(GorevEkrani), findsNothing);
      expect(bugun, findsOneWidget);

      await tester.tap(find.byType(EkleDugmesi));
      await tester.pumpAndSettle();
      await dokun(tester, BildirimTuru.haftalikBakis);
      expect(yazma, findsNothing);
      expect(find.byType(HaftalikEkrani), findsOneWidget);

      await dokun(tester, BildirimTuru.aksamSorusu);
      expect(find.byType(HaftalikEkrani), findsNothing);
      expect(yazma, findsOneWidget);
    });

    testWidgets('akşam sorusu başka sekmedeyken de Bugün’de yazdırır', (
      tester,
    ) async {
      await ac(tester);
      await tester.tap(find.text('Listeler'));
      await tester.pumpAndSettle();
      await dokun(tester, BildirimTuru.aksamSorusu);
      expect(yazma, findsOneWidget);
      expect(bugun, findsOneWidget);
    });

    testWidgets('yazma alanı açıkken gelen soru taslağı bozmaz', (
      tester,
    ) async {
      await ac(tester);
      await tester.tap(find.byType(EkleDugmesi));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'yarım kalan');
      await dokun(tester, BildirimTuru.aksamSorusu);
      expect(yazma, findsOneWidget);
      expect(find.text('yarım kalan'), findsOneWidget);
    });

    testWidgets('uygulama öne gelmeden yazma alanı açılmaz', (tester) async {
      // Pencere odaksızken istenen klavyeyi telefon göstermiyor.
      await ac(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await dokun(tester, BildirimTuru.aksamSorusu);
      expect(yazma, findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(yazma, findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('ayar değişince yeniden kurulur', (tester) async {
      await ac(tester);
      expect(telefon.kurulu, isEmpty);
      await AyarDeposu(vt).yaz(Ayar.aksamSorusu, acik: true);
      await tester.pumpAndSettle();
      expect(telefon.kurulu.keys, [aksamBildirimi]);
    });

    testWidgets('Mim açılınca ekrandaki sabah özeti kalkar', (tester) async {
      telefon.ekranda.addAll([ozetBildirimleri[an.weekday - 1], 99]);
      await ac(tester);
      expect(telefon.ekranda, isNot(contains(ozetBildirimleri[3])));
    });
  });
}
