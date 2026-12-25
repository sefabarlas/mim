import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/presentation/tekrar_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  late ({Tekrar? tekrar})? sonuc;
  late bool kapandi;

  /// 24 Aralık 2026 Perşembe günündeki görevin tekrarı sorulur.
  Future<void> ac(
    WidgetTester tester, {
    Tekrar? secili,
    Gun gun = const Gun(2026, 12, 24),
    double yazi = 1,
  }) async {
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
              sonuc = await tekrarSor(context, secili: secili, gun: gun);
              kapandi = true;
            },
            child: const Text('aç'),
          ),
        ),
      ),
      vt: vt,
      simdi: () => DateTime(2026, 12, 24, 15, 5),
      yazi: yazi,
    );
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
  }

  Future<void> bas(WidgetTester tester, String metin) async {
    await tester.ensureVisible(find.text(metin));
    await tester.tap(find.text(metin));
    await tester.pumpAndSettle();
  }

  Future<void> dugme(WidgetTester tester, String ad) async {
    await tester.tap(find.bySemanticsLabel(ad));
    await tester.pumpAndSettle();
  }

  String? secili(WidgetTester tester) => tester
      .widgetList<SecimSatiri>(find.byType(SecimSatiri))
      .where((s) => s.secili)
      .map((s) => s.ad)
      .singleOrNull;

  group('Tekrar', () {
    testWidgets('seçenekler görevin gününe göre açıklanır', (tester) async {
      await ac(tester);
      for (final metin in [
        'Tekrar yok',
        'Her gün',
        'Her iş günü',
        'Pazartesi–cuma',
        'Her hafta',
        'Perşembe',
        'Her ay',
        'Ayın 24’ü',
        'Ayın son günü',
        'Özel',
      ]) {
        expect(find.text(metin), findsOneWidget, reason: metin);
      }
      expect(secili(tester), 'Tekrar yok');
    });

    for (final (metin, kod) in [
      ('Her gün', 'gun/1'),
      ('Her iş günü', 'hafta/1/1,2,3,4,5'),
      ('Her hafta', 'hafta/1/4'),
      ('Her ay', 'ay/1/24'),
      ('Ayın son günü', 'ay/1/son'),
    ]) {
      testWidgets('$metin, Tamam deyince geçerlidir', (tester) async {
        await ac(tester);
        await bas(tester, metin);
        expect(kapandi, isFalse);
        await bas(tester, 'Tamam');
        expect(sonuc!.tekrar, Tekrar.coz(kod));
      });
    }

    testWidgets('tekrar kaldırılır', (tester) async {
      await ac(tester, secili: const GunlukTekrar());
      expect(secili(tester), 'Her gün');
      await bas(tester, 'Tekrar yok');
      await bas(tester, 'Tamam');
      expect(sonuc, isNotNull);
      expect(sonuc!.tekrar, isNull);
    });

    testWidgets('vazgeçince bir şey değişmez', (tester) async {
      await ac(tester);
      await bas(tester, 'Her gün');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect((kapandi, sonuc), (true, null));
    });

    testWidgets('listede olmayan tekrar Özel’de adıyla durur', (tester) async {
      await ac(tester, secili: HaftalikTekrar(const [1, 4]));
      expect(secili(tester), 'Özel');
      expect(find.text('Her pazartesi ve perşembe'), findsOneWidget);
      await bas(tester, 'Tamam');
      expect(sonuc!.tekrar, HaftalikTekrar(const [1, 4]));
    });

    testWidgets('kısa ayda da ayın 31’i kalır', (tester) async {
      await ac(
        tester,
        secili: const AylikTekrar(31),
        gun: const Gun(2027, 2, 28),
      );
      expect(secili(tester), 'Her ay');
      expect(find.text('Ayın 31’i'), findsOneWidget);
    });
  });

  group('Özel tekrar', () {
    Future<void> ozelAc(WidgetTester tester, {Tekrar? secili}) async {
      await ac(tester, secili: secili);
      await bas(tester, 'Özel');
      expect(find.text('Özel tekrar'), findsOneWidget);
      expect(find.text('Tekrar yok'), findsNothing);
    }

    testWidgets('takvime göre 3 günde bir', (tester) async {
      await ozelAc(tester);
      expect(find.text('2'), findsOneWidget);
      await dugme(tester, 'Artır');
      expect(find.text('24, 27, 30 Ara'), findsOneWidget);
      expect(find.text('Bitince 3 gün sonra'), findsOneWidget);
      await bas(tester, 'Tamam');
      expect(sonuc!.tekrar, const GunlukTekrar(3));
    });

    testWidgets('bitirdiğim güne göre 2 ay', (tester) async {
      await ozelAc(tester);
      await bas(tester, 'Ay');
      await bas(tester, 'Bitirdiğim güne göre');
      expect(find.text('Bitince 2 ay sonra'), findsOneWidget);
      await bas(tester, 'Tamam');
      expect(sonuc!.tekrar, const BitinceTekrar(TekrarBirimi.ay, 2));
    });

    testWidgets('1’den aşağı inmez', (tester) async {
      await ozelAc(tester);
      await dugme(tester, 'Azalt');
      expect(find.text('1'), findsOneWidget);
      await dugme(tester, 'Azalt');
      expect(find.text('1'), findsOneWidget);
      await bas(tester, 'Hafta');
      await bas(tester, 'Tamam');
      expect(sonuc!.tekrar, HaftalikTekrar(const [4]));
    });

    testWidgets('yıl görevin gününden gelir', (tester) async {
      await ozelAc(tester);
      await bas(tester, 'Yıl');
      expect(find.text('24 Ara 2026, 2028, 2030'), findsOneWidget);
      await bas(tester, 'Tamam');
      expect(sonuc!.tekrar, const YillikTekrar(12, 24, 2));
    });

    for (final kod in [
      'hafta/2/1,3,5',
      'ay/3/son',
      'ay/2/31',
      'yil/1/2-29',
      'bitince/3/gun',
      'gun/12',
    ]) {
      testWidgets('$kod açılıp Tamam denince bozulmaz', (tester) async {
        await ozelAc(tester, secili: Tekrar.coz(kod));
        await bas(tester, 'Tamam');
        expect(sonuc!.tekrar!.kod, kod);
      });
    }

    testWidgets('geri tuşu Tekrar’a döner', (tester) async {
      await ac(tester);
      await bas(tester, 'Her ay');
      await bas(tester, 'Özel');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(kapandi, isFalse);
      expect(secili(tester), 'Her ay');
    });

    testWidgets('ekran okuyucu sayıyı ve seçimi okur', (tester) async {
      await ozelAc(tester);
      expect(
        tester.getSemantics(find.text('Gün')),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Yıl')),
        isSemantics(isButton: true, isSelected: false),
      );
      expect(
        tester.getSemantics(find.text('2')),
        isSemantics(isLiveRegion: true),
      );
    });

    testWidgets('2 kat yazıda taşmaz, dokunma alanları en az 48', (
      tester,
    ) async {
      await ac(tester, secili: HaftalikTekrar(const [1, 3, 5], 2), yazi: 2);
      expect(tester.takeException(), isNull);
      await bas(tester, 'Özel');
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(find.text('Tamam').hitTestable(), findsOneWidget);
    });
  });
}
