import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/bilgi_cipi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../../yardimci/uygulama.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);
  late Veritabani vt;

  setUp(() async {
    vt = bellekVeritabani();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  final alan = find.byType(TextField);
  Finder kaydet() => find.bySemanticsLabel('Kaydet');

  Future<void> ac(WidgetTester tester) async {
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  Future<void> kur(
    WidgetTester tester, {
    double yazi = 1,
    Size boyut = const Size(390, 844),
  }) async {
    await uygulamaKur(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => yazmaAlaniAc(context, ref),
            child: const Text('aç'),
          ),
        ),
      ),
      vt: vt,
      simdi: () => simdi,
      yazi: yazi,
      boyut: boyut,
    );
    await ac(tester);
  }

  Future<void> yaz(WidgetTester tester, String metin) async {
    await tester.enterText(alan, metin);
    await tester.pumpAndSettle();
  }

  String metin(WidgetTester tester) =>
      tester.widget<TextField>(alan).controller!.text;
  Future<List<GorevKaydi>> gorevler() => vt.select(vt.gorevler).get();
  bool acikMi(WidgetTester tester) =>
      tester.getSemantics(kaydet()).flagsCollection.isEnabled.toBoolOrNull()!;

  testWidgets('klavyeyle açılır ve ipucunu gösterir', (tester) async {
    await kur(tester);
    expect(find.text('Aklında ne var?'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('tarih çipi görünür; çarpı tarihi kaldırır, metin değişmez', (
    tester,
  ) async {
    await kur(tester);
    await yaz(tester, 'yarın 10:30’da dişçi');
    expect(find.text('Yarın 10:30'), findsOneWidget);
    expect(find.bySemanticsLabel('Zaman seç'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Zamanı kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('Yarın 10:30'), findsNothing);
    expect(find.bySemanticsLabel('Zaman seç'), findsOneWidget);
    expect(metin(tester), 'yarın 10:30’da dişçi');
  });

  testWidgets('klavyedeki tamam kaydeder, alanı boşaltır ve açık bırakır', (
    tester,
  ) async {
    await kur(tester);
    await yaz(tester, 'yarın 10:30’da dişçi #sağlık');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final g = (await gorevler()).single;
    expect(
      (g.ad, g.tarih, g.saat?.metin),
      ('dişçi', const Gun(2026, 12, 25), '10:30'),
    );
    expect(metin(tester), isEmpty);
    expect(find.text('Yarın 10:30'), findsNothing);
    expect(alan, findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('gün bölümü ayardaki saatle yazılır', (tester) async {
    await AyarDeposu(vt).saatYaz(SaatAyari.aksam, const GunSaati(18, 15));
    await kur(tester);
    await yaz(tester, 'yarın akşam ütü');
    expect(find.text('Yarın 18:15'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await gorevler()).single.saat, const GunSaati(18, 15));
  });

  testWidgets('ad yoksa kaydet kapalıdır', (tester) async {
    await kur(tester);
    expect(acikMi(tester), isFalse);
    await yaz(tester, 'yarın 15’te');
    expect(acikMi(tester), isFalse);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(await gorevler(), isEmpty);
    expect(metin(tester), 'yarın 15’te');

    await yaz(tester, 'yarın 15’te ara');
    expect(acikMi(tester), isTrue);
  });

  testWidgets('aşağı kaydırınca kapanır, açınca yazılan ve kapatılan işaret '
      'durur', (tester) async {
    await kur(tester);
    await yaz(tester, 'yarın kargo');
    await tester.tap(find.bySemanticsLabel('Zamanı kaldır'));
    await tester.pumpAndSettle();

    await tester.fling(alan, const Offset(0, 400), 1500);
    await tester.pumpAndSettle();
    expect(alan, findsNothing);

    await ac(tester);
    expect(metin(tester), 'yarın kargo');
    expect(find.text('Yarın'), findsNothing);
  });

  testWidgets('art arda iki dokunuş tek görev ekler', (tester) async {
    await kur(tester);
    await yaz(tester, 'kargo');
    await tester.tap(kaydet());
    await tester.tap(kaydet(), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await gorevler(), hasLength(1));
  });

  testWidgets('işarete dokununca bilgi kalkar, sözcük kalır', (tester) async {
    await kur(tester);
    await yaz(tester, 'yarın kargo');
    expect(find.text('Yarın'), findsOneWidget);

    final sol = tester.getTopLeft(find.byType(EditableText));
    // Önce işaretsiz sözcüğe: bir şey değişmez.
    await tester.tapAt(sol + const Offset(110, 18));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Yarın'), findsOneWidget);

    await tester.tapAt(sol + const Offset(30, 18));
    await tester.pumpAndSettle();
    expect(find.text('Yarın'), findsNothing);
    expect(metin(tester), 'yarın kargo');
  });

  testWidgets('etiket ve öncelik çip olur, simgeleri gider', (tester) async {
    await kur(tester);
    for (final ad in ['Zaman seç', 'Etiket ekle', 'Öncelik ver']) {
      expect(find.bySemanticsLabel(ad), findsOneWidget);
    }

    await yaz(tester, 'pazartesi sunumu hazırla #iş !yüksek');
    expect(find.text('Pzt, 28 Ara'), findsOneWidget);
    expect(find.text('iş'), findsOneWidget);
    expect(find.text('Yüksek'), findsOneWidget);
    for (final ad in ['Zaman seç', 'Etiket ekle', 'Öncelik ver']) {
      expect(find.bySemanticsLabel(ad), findsNothing);
    }

    await tester.tap(find.bySemanticsLabel('Etiketi kaldır: iş'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Önceliği kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('iş'), findsNothing);
    expect(find.text('Yüksek'), findsNothing);
    expect(metin(tester), 'pazartesi sunumu hazırla #iş !yüksek');
  });

  testWidgets('öncelik elle seçilir ve kart taslakla geri gelir', (
    tester,
  ) async {
    await kur(tester);
    await yaz(tester, 'rapor');
    await tester.tap(find.bySemanticsLabel('Öncelik ver'));
    await tester.pumpAndSettle();
    // İki sayfa üst üste açılmaz.
    expect(alan, findsNothing);

    await tester.tap(find.text('Orta'));
    await tester.pumpAndSettle();
    expect(metin(tester), 'rapor');
    expect(find.text('Orta'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(kaydet());
    await tester.pumpAndSettle();
    expect((await gorevler()).single.oncelik, Oncelik.orta);
    expect(find.text('Orta'), findsNothing);
  });

  testWidgets('kartın ve sayfanın dışı ekran okuyucuda Kapat’tır', (
    tester,
  ) async {
    await kur(tester);
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Öncelik ver'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
  });

  testWidgets('seçim sayfası boş kapanınca kart yine gelir', (tester) async {
    await kur(tester);
    await yaz(tester, 'rapor');
    await tester.tap(find.bySemanticsLabel('Öncelik ver'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(metin(tester), 'rapor');
    expect(find.bySemanticsLabel('Öncelik ver'), findsOneWidget);
  });

  testWidgets('zaman elle seçilir; çipe dokununca yeniden açılır', (
    tester,
  ) async {
    await kur(tester);
    await yaz(tester, 'rapor');
    await tester.tap(find.bySemanticsLabel('Zaman seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Haftaya'));
    await tester.pump();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('Pzt, 28 Ara'), findsOneWidget);

    await tester.tap(find.text('Pzt, 28 Ara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarihi kaldır'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Zaman seç'), findsOneWidget);
  });

  testWidgets('etiket var olandan seçilir veya yeni yazılır', (tester) async {
    await vt
        .into(vt.etiketler)
        .insert(EtiketlerCompanion.insert(kimlik: 'e1', ad: 'İş'));
    await kur(tester);
    await yaz(tester, 'rapor');
    await tester.tap(find.bySemanticsLabel('Etiket ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İş'));
    await tester.pump();
    await tester.enterText(alan, '#okul');
    await tester.pumpAndSettle();
    await tester.tap(find.text('“okul” ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('İş'), findsOneWidget);
    expect(find.text('okul'), findsOneWidget);

    await tester.tap(kaydet());
    await tester.pumpAndSettle();
    expect(
      [for (final e in await vt.select(vt.etiketler).get()) e.ad],
      ['İş', 'okul'],
    );
    expect(await vt.select(vt.gorevEtiketleri).get(), hasLength(2));
  });

  testWidgets('kaydedilemezse yazılan geri gelir ve söylenir', (tester) async {
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE INSERT ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await kur(tester);
    await yaz(tester, 'gizli iş');
    await tester.tap(kaydet());
    await tester.pumpAndSettle();

    expect(metin(tester), 'gizli iş');
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    final hata = '${tester.takeException()}';
    expect(hata, contains('KayitHatasi'));
    expect(hata, isNot(contains('gizli')));

    await vt.customStatement('DROP TRIGGER bozuk');
    await tester.tap(kaydet());
    await tester.pumpAndSettle();
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsNothing);
    expect(await gorevler(), hasLength(1));
  });

  testWidgets('yapıştırılan satırlar tek satıra iner', (tester) async {
    await kur(tester);
    await yaz(tester, 'süt\nekmek');
    expect(metin(tester), 'süt ekmek');
  });

  testWidgets('2 kat yazıda ve klavye açıkken taşmaz', (tester) async {
    await kur(tester, yazi: 2, boyut: const Size(360, 640));
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await yaz(
      tester,
      'pazartesi 10:30’da yıllık sunumun son hâlini hazırla ve ekiple paylaş '
      '#iş #sunum !yüksek',
    );
    expect(tester.takeException(), isNull);
    expect(tester.getBottomLeft(kaydet()).dy, lessThanOrEqualTo(640 - 280));
    expect(tester.getTopLeft(alan).dy, greaterThanOrEqualTo(0));
  });

  testWidgets('dokunma alanları en az 44 × 48', (tester) async {
    await kur(tester);
    await yaz(tester, 'yarın rapor');
    for (final ad in ['Etiket ekle', 'Öncelik ver', 'Zamanı kaldır']) {
      final b = tester.getSize(find.bySemanticsLabel(ad));
      expect(b.width, greaterThanOrEqualTo(44), reason: ad);
      expect(b.height, greaterThanOrEqualTo(48), reason: ad);
    }
  });

  testWidgets('zaman çipi ve üç simge tek satırdadır', (tester) async {
    await kur(tester);
    await yaz(tester, 'yarın 10:30’da dişçi');
    expect({
      for (final ad in ['Zamanı kaldır', 'Liste seç', 'Öncelik ver'])
        tester.getCenter(find.bySemanticsLabel(ad)).dy,
    }, hasLength(1));
  });

  group('tekrar', () {
    testWidgets('iki çip olur; işarete dokununca ikisi de gider', (
      tester,
    ) async {
      await kur(tester);
      expect(find.byIcon(LucideIcons300.repeat), findsNothing);
      await yaz(tester, 'her pazartesi 9’da haftalık plan');
      expect(find.text('Pzt, 28 Ara 09:00'), findsOneWidget);
      expect(find.text('Her pazartesi'), findsOneWidget);
      expect(find.byIcon(LucideIcons300.repeat), findsOneWidget);

      final sol = tester.getTopLeft(find.byType(EditableText));
      await tester.tapAt(sol + const Offset(30, 18));
      await tester.pumpAndSettle();
      expect(find.text('Pzt, 28 Ara 09:00'), findsNothing);
      expect(find.text('Her pazartesi'), findsNothing);
      expect(metin(tester), 'her pazartesi 9’da haftalık plan');
    });

    testWidgets('çarpısı yalnız tekrarı kaldırır', (tester) async {
      await kur(tester);
      await yaz(tester, 'her gün 21:00 ilaç');
      await tester.tap(find.bySemanticsLabel('Tekrarı kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Her gün'), findsNothing);
      expect(find.text('Bugün 21:00'), findsOneWidget);
    });

    testWidgets('çipe dokununca sayfası açılır, seçilen kaydedilir', (
      tester,
    ) async {
      await kur(tester);
      await yaz(tester, 'her pazartesi 9’da plan');
      await tester.tap(find.text('Her pazartesi'));
      await tester.pumpAndSettle();
      expect(find.text('Pazartesi'), findsOneWidget);
      expect(alan, findsNothing);
      await tester.tap(find.text('Her iş günü'));
      await tester.pump();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Her iş günü'), findsOneWidget);
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      final g = (await gorevler()).single;
      expect(
        (g.ad, g.tekrar, g.tarih, g.seriTarih),
        (
          'plan',
          HaftalikTekrar.isGunu,
          const Gun(2026, 12, 25),
          const Gun(2026, 12, 25),
        ),
      );
    });

    testWidgets('sayfadan Tekrar yok seçilince yalnız tekrar gider', (
      tester,
    ) async {
      await kur(tester);
      await yaz(tester, 'her gün 21:00 ilaç');
      await tester.tap(find.text('Her gün'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tekrar yok'));
      await tester.pump();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('Her gün'), findsNothing);
      expect(find.text('Bugün 21:00'), findsOneWidget);
    });
  });

  group('Liste', () {
    late ListeDeposu listeler;
    setUp(() async {
      listeler = testListeDeposu(vt, () => simdi);
      await listeler.listeAc('Ev', Renk.cam);
    });

    Future<void> sec(WidgetTester tester, String ad) async {
      await tester.tap(find.bySemanticsLabel('Liste seç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ad));
      await tester.pumpAndSettle();
    }

    testWidgets('seçilir, çipi olur, görev ona yazılır; sıradaki listesizdir', (
      tester,
    ) async {
      await kur(tester);
      await yaz(tester, 'ampul');
      await sec(tester, 'Ev');
      expect(metin(tester), 'ampul');
      expect(find.widgetWithText(BilgiCipi, 'Ev'), findsOneWidget);
      expect(find.bySemanticsLabel('Liste seç'), findsNothing);
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect((await gorevler()).single.liste, 'l1');
      expect(find.byType(BilgiCipi), findsNothing);
      expect(find.bySemanticsLabel('Liste seç'), findsOneWidget);
    });

    testWidgets('çarpı kaldırır; çipe dokununca yeniden seçilir', (
      tester,
    ) async {
      await listeler.listeAc('İş', Renk.gok);
      await kur(tester);
      await yaz(tester, 'ampul');
      await sec(tester, 'Ev');
      await tester.tap(
        find.descendant(
          of: find.byType(BilgiCipi),
          matching: find.byIcon(LucideIcons300.list),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('İş'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(BilgiCipi, 'İş'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Listeyi kaldır'));
      await tester.pumpAndSettle();
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect((await gorevler()).single.liste, isNull);
    });

    testWidgets('taslak dururken silinen listenin çipi kalkar', (tester) async {
      await kur(tester);
      await yaz(tester, 'ampul');
      await sec(tester, 'Ev');
      await listeler.listeSil('l1');
      await tester.pumpAndSettle();
      expect(find.byType(BilgiCipi), findsNothing);
      await tester.tap(kaydet());
      await tester.pumpAndSettle();
      expect((await gorevler()).single.liste, isNull);
    });

    testWidgets('verilenler önde, simgeler arkada; sıra zaman, liste, etiket, '
        'öncelik', (tester) async {
      await kur(tester);
      List<double> yerler(List<String> adlar) => [
        for (final ad in adlar) tester.getCenter(find.bySemanticsLabel(ad)).dx,
      ];
      expect(
        yerler(['Zaman seç', 'Liste seç', 'Etiket ekle', 'Öncelik ver']),
        orderedEquals([
          ...yerler(['Zaman seç', 'Liste seç', 'Etiket ekle', 'Öncelik ver'])
            ..sort(),
        ]),
      );
      await yaz(tester, 'rapor !yüksek');
      expect(
        tester.getCenter(find.text('Yüksek')).dx,
        lessThan(yerler(['Zaman seç']).single),
      );
    });
  });
}
