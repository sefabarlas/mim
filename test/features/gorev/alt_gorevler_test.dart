import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;
  late AltGorevDeposu altlar;

  setUp(() async {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    altlar = testAltDeposu(vt, () => simdi);
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> bas(WidgetTester tester, Finder hedef) async {
    await tester.tap(hedef);
    await tester.pumpAndSettle();
  }

  Future<void> ac(
    WidgetTester tester, {
    List<String> adlar = const ['süt', 'yumurta', 'ekmek'],
    Tekrar? tekrar,
    double yazi = 1,
  }) async {
    final g = await depo.ekle(
      Cozum(ad: 'market', tarih: bugun, tekrar: tekrar),
    );
    for (final ad in adlar) {
      await altlar.ekle(g.kimlik, ad);
    }
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await bas(tester, find.text('market'));
  }

  /// Görevin alt görevleri, sırasıyla; bitenin önünde "x".
  Future<List<String>> kayitli([String gorev = 'k1']) async {
    final k = await (vt.select(
      vt.altGorevler,
    )..where((a) => a.gorev.equals(gorev))).get();
    k.sort((a, b) => a.sira.compareTo(b.sira));
    return [for (final a in k) '${a.tamamlanma == null ? '' : 'x '}${a.ad}'];
  }

  Finder satir(String ad) =>
      find.ancestor(of: find.text(ad), matching: find.byType(Row)).first;
  Finder halka(String ad) =>
      find.descendant(of: satir(ad), matching: find.byType(GorevHalkasi));
  final alan = find.byWidgetPredicate(
    (w) => w is TextField && (w.focusNode?.hasFocus ?? false),
  );
  Future<void> enter(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('alt görev yokken yalnız ekleme satırı durur', (tester) async {
    await ac(tester, adlar: const []);
    expect(find.text('Alt görevler'), findsNothing);
    expect(find.text('Alt görev ekle'), findsOneWidget);
  });

  testWidgets('halka işaretler, satır yerinde kalır; sayı değişir', (
    tester,
  ) async {
    await ac(tester);
    expect(find.text('0/3'), findsOneWidget);
    final once = tester.getTopLeft(find.text('süt'));
    await bas(tester, halka('süt'));
    expect(find.text('1/3'), findsOneWidget);
    expect(tester.getTopLeft(find.text('süt')), once);
    expect(await kayitli(), ['x süt', 'yumurta', 'ekmek']);
    await bas(tester, halka('süt'));
    expect(await kayitli(), ['süt', 'yumurta', 'ekmek']);
  });

  testWidgets('hepsi bitince görev açık kalır', (tester) async {
    await ac(tester, adlar: const ['süt']);
    await bas(tester, halka('süt'));
    expect(find.text('Tamamla'), findsOneWidget);
    expect((await vt.select(vt.gorevler).getSingle()).tamamlanma, isNull);
  });

  testWidgets('Enter ekler ve bir sonrakini açar; boşken kapatır', (
    tester,
  ) async {
    await ac(tester, adlar: const []);
    await bas(tester, find.text('Alt görev ekle'));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(alan, 'süt');
    await enter(tester);
    expect(tester.widget<TextField>(alan).controller!.text, isEmpty);
    await tester.enterText(alan, ' yumurta ');
    await enter(tester);
    expect(await kayitli(), ['süt', 'yumurta']);
    expect(find.text('0/2'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);

    await enter(tester);
    expect(find.text('Alt görev ekle'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('klavye açıkken yazılan yer hep görünür', (tester) async {
    await ac(tester);
    await tester.ensureVisible(find.text('Alt görev ekle'));
    await bas(tester, find.text('Alt görev ekle'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();
    void gorunur() {
      final yer = tester.getRect(alan);
      expect(yer.bottom, lessThanOrEqualTo(844 - 336));
      expect(yer.top, greaterThan(100));
    }

    gorunur();
    for (final ad in ['peynir', 'zeytin', 'deterjan', 'sabun', 'biber']) {
      await tester.enterText(alan, ad);
      await enter(tester);
      gorunur();
    }
  });

  testWidgets('yazılıp Enter’a basılmadan geri dönülse de eklenir', (
    tester,
  ) async {
    await ac(tester, adlar: const []);
    await bas(tester, find.text('Alt görev ekle'));
    await tester.enterText(alan, 'süt');
    await bas(tester, find.byTooltip('Geri'));
    expect(await kayitli(), ['süt']);
  });

  testWidgets('yazılırken Tamamla denirse önce eklenir, sonra tamamlanır', (
    tester,
  ) async {
    await ac(tester, adlar: const [], tekrar: const GunlukTekrar());
    await bas(tester, find.text('Alt görev ekle'));
    await tester.enterText(alan, 'süt');
    await bas(tester, find.text('Tamamla'));
    expect(await kayitli(), ['x süt']);
    final yeni = (await vt.select(vt.gorevler).get()).last;
    // Kabul ölçütü: yeni sefere işaretsiz geçer.
    expect(await kayitli(yeni.kimlik), ['süt']);
  });

  testWidgets('ada dokununca düzenlenir', (tester) async {
    await ac(tester);
    await bas(tester, find.text('yumurta'));
    await tester.enterText(alan, 'on yumurta');
    await enter(tester);
    expect(alan, findsNothing);
    expect(await kayitli(), ['süt', 'on yumurta', 'ekmek']);
  });

  testWidgets('düzenlerken başkasına dokununca ilki kaydedilir', (
    tester,
  ) async {
    await ac(tester);
    await bas(tester, find.text('süt'));
    await tester.enterText(alan, 'yoğurt');
    await bas(tester, find.text('ekmek'));
    expect(await kayitli(), ['yoğurt', 'yumurta', 'ekmek']);
    expect(tester.widget<TextField>(alan).controller!.text, 'ekmek');
  });

  testWidgets('çarpı siler, Geri al yerine koyar', (tester) async {
    await ac(tester);
    expect(find.byTooltip('Alt görevi sil'), findsNothing);
    await bas(tester, find.text('yumurta'));
    await bas(tester, find.byTooltip('Alt görevi sil'));
    expect(await kayitli(), ['süt', 'ekmek']);
    expect(find.text('Silindi: yumurta'), findsOneWidget);
    await bas(tester, find.text('Geri al'));
    expect(await kayitli(), ['süt', 'yumurta', 'ekmek']);
  });

  testWidgets('adı boşaltmak silmektir', (tester) async {
    await ac(tester);
    await bas(tester, find.text('yumurta'));
    await tester.enterText(alan, ' ');
    await enter(tester);
    expect(await kayitli(), ['süt', 'ekmek']);
    expect(find.text('Silindi: yumurta'), findsOneWidget);
  });

  testWidgets('uzun basıp sürükleyince taşınır', (tester) async {
    await ac(tester);
    final parmak = await tester.startGesture(
      tester.getCenter(find.text('süt')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 10; i++) {
      await parmak.moveBy(const Offset(0, 11));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await parmak.up();
    // Bırakılınca eski yerine dönüp zıplamaz.
    await tester.pumpAndSettle();
    expect(await kayitli(), ['yumurta', 'ekmek', 'süt']);
    expect(
      tester.getTopLeft(find.text('süt')).dy,
      greaterThan(tester.getTopLeft(find.text('ekmek')).dy),
    );
  });

  testWidgets('kaydedilemezse yazılan geri gelir ve söylenir', (tester) async {
    await ac(tester, adlar: const []);
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE INSERT ON alt_gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await bas(tester, find.text('Alt görev ekle'));
    await tester.enterText(alan, 'gizli');
    await enter(tester);
    expect('${tester.takeException()}', isNot(contains('gizli')));
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    expect(tester.widget<TextField>(alan).controller!.text, 'gizli');
    await vt.customStatement('DROP TRIGGER bozuk');
    await enter(tester);
    expect(await kayitli(), ['gizli']);
  });

  testWidgets('bitmiş görevde yalnız okunur', (tester) async {
    await ac(tester);
    await bas(tester, find.text('Tamamla'));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await bas(tester, find.text('Listeler'));
    await bas(tester, find.text('Tamamlananlar'));
    await bas(tester, find.text('market'));
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Alt görev ekle'), findsNothing);
    await bas(tester, find.text('süt'));
    expect(alan, findsNothing);
    await tester.tap(halka('süt'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await kayitli(), ['x süt', 'x yumurta', 'x ekmek']);
  });

  testWidgets('2 kat yazıda taşmaz, dokunma alanları en az 48', (tester) async {
    await ac(
      tester,
      adlar: const ['bulaşık deterjanı, limon kokulu olanı'],
      yazi: 2,
    );
    await tester.scrollUntilVisible(
      find.text('Alt görev ekle'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(halka('bulaşık deterjanı, limon kokulu olanı')),
      const Size(48, 48),
    );
    await bas(tester, find.text('bulaşık deterjanı, limon kokulu olanı'));
    expect(
      tester.getSize(find.byTooltip('Alt görevi sil')).shortestSide,
      greaterThanOrEqualTo(48),
    );
    expect(tester.takeException(), isNull);
  });
}
