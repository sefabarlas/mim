import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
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

  Future<String> bitir(String ad, DateTime an, {Tekrar? tekrar}) async {
    final asil = simdi;
    simdi = an;
    final g = await depo.ekle(Cozum(ad: ad, tarih: bugun, tekrar: tekrar));
    await depo.tamamla(g.kimlik);
    simdi = asil;
    return g.kimlik;
  }

  Future<void> bas(WidgetTester tester, Finder hedef) async {
    await tester.tap(hedef);
    await tester.pumpAndSettle();
  }

  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await bas(tester, find.text('Listeler'));
    await bas(tester, find.text('Tamamlananlar'));
  }

  List<GorevSatiri> satirlar(WidgetTester tester) =>
      tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)).toList();
  Finder halka(String ad) => find.descendant(
    of: find.widgetWithText(GorevSatiri, ad),
    matching: find.byType(GorevHalkasi),
  );
  Future<GorevKaydi> kayit(String kimlik) => (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(kimlik))).getSingle();

  testWidgets('gün gün, yenisi üstte; halkalar doludur', (tester) async {
    await bitir('su', DateTime(2026, 12, 21, 20, 10));
    await bitir('çöp', DateTime(2026, 12, 24, 8, 40));
    await bitir('not', DateTime(2026, 12, 24, 11, 5));
    await depo.sil(await bitir('silinen', DateTime(2026, 12, 24, 12)));
    await ac(tester);
    expect(
      [
        for (final b in tester.widgetList<BolumBasligi>(
          find.byType(BolumBasligi),
        ))
          (b.ad, b.sayi),
      ],
      [('Bugün', 2), ('21 Aralık Pazartesi', 1)],
    );
    expect(
      [for (final s in satirlar(tester)) (s.ad, s.zaman, s.durum)],
      const [
        ('not', '11:05', HalkaDurumu.tamam),
        ('çöp', '08:40', HalkaDurumu.tamam),
        ('su', '20:10', HalkaDurumu.tamam),
      ],
    );
  });

  testWidgets('henüz iş bitmediyse bunu söyler', (tester) async {
    await ac(tester);
    expect(find.text('Tamamlanan iş yok'), findsOneWidget);
  });

  testWidgets('halkaya basınca 600 ms sonra yeniden açılır; geri alınır', (
    tester,
  ) async {
    final k = await bitir('çöp', DateTime(2026, 12, 24, 8, 40));
    await ac(tester);
    await tester.tap(halka('çöp'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(satirlar(tester).single.durum, HalkaDurumu.bos);
    expect((await kayit(k)).tamamlanma, isNotNull);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Yeniden açıldı: çöp'), findsOneWidget);
    expect(satirlar(tester), isEmpty);
    expect((await kayit(k)).tamamlanma, isNull);

    await bas(tester, find.text('Geri al'));
    expect(satirlar(tester).single.zaman, '08:40');
  });

  testWidgets('bitmiş satır kaydırılmaz', (tester) async {
    await bitir('çöp', DateTime(2026, 12, 24, 8, 40));
    await ac(tester);
    for (final yon in [300.0, -300.0]) {
      await tester.fling(find.text('çöp'), Offset(yon, 0), 1500);
      await tester.pumpAndSettle();
    }
    expect(satirlar(tester), hasLength(1));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('bitmiş görevin ekranı: bittiği zaman ve yalnız Yeniden aç', (
    tester,
  ) async {
    final k = await bitir(
      'çöp',
      DateTime(2026, 12, 24, 8, 40),
      tekrar: const GunlukTekrar(),
    );
    await ac(tester);
    await bas(tester, find.text('çöp'));
    expect(find.text('Tamamlandı'), findsOneWidget);
    expect(find.text('Bugün 08:40'), findsOneWidget);
    for (final yok in ['Zaman', 'Tekrar', 'Tamamla', 'Yarına al']) {
      expect(find.text(yok), findsNothing);
    }

    await bas(tester, find.text('Yeniden aç'));
    expect(find.text('Yeniden açıldı: çöp'), findsOneWidget);
    // Ekran açık kalır, artık açık görevindir.
    expect(find.text('Zaman'), findsOneWidget);
    expect(find.text('Tamamla'), findsOneWidget);
    expect((await kayit(k)).tamamlanma, isNull);
    // Dokunulmamış yarınki sefer kalktı.
    expect(await vt.select(vt.gorevler).get(), hasLength(1));

    await bas(tester, find.text('Geri al'));
    expect(find.text('Yeniden aç'), findsOneWidget);
    expect(await vt.select(vt.gorevler).get(), hasLength(2));
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await bitir('Toplantı notlarını yolla', DateTime(2026, 12, 24, 8, 40));
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    await bas(tester, find.byType(GorevSatiri));
    expect(tester.takeException(), isNull);
  });
}
