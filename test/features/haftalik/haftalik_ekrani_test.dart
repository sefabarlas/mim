import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mim/features/bugun/presentation/bugun_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/haftalik/presentation/haftalik_ekrani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/uygulama.dart';

void main() {
  // Pazar, 19:05.
  final simdi = DateTime(2026, 12, 27, 19, 5);
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() async {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    unawaited(
      GoRouter.of(tester.element(find.byType(BugunEkrani))).push('/haftalik'),
    );
    await tester.pumpAndSettle();
  }

  /// Satırın düğmesi; satırlar yukarıdan aşağıya sayılır.
  Future<void> bas(WidgetTester tester, String dugme, int satir) async {
    await tester.tap(find.text(dugme).at(satir));
    await tester.pumpAndSettle();
  }

  List<String> adlar(WidgetTester tester) => [
    for (final s in tester.widgetList<HaftalikSatiri>(
      find.byType(HaftalikSatiri),
    ))
      [s.gorev.ad, ?s.gorev.liste?.ad].join(' | '),
  ];
  Future<GorevKaydi> kayit(String ad) =>
      (vt.select(vt.gorevler)..where((g) => g.ad.equals(ad))).getSingle();

  /// İki listesiz, listelerin sırasıyla iki listeli iş ve tarihli bir iş.
  Future<void> doldur() async {
    final listeler = testListeDeposu(vt, () => simdi);
    final is_ = (await listeler.listeAc('İş', Renk.gok))!;
    final ev = (await listeler.listeAc('Ev', Renk.cam))!;
    for (final (ad, liste) in [
      ('kombi', ev),
      ('pasaport', null),
      ('rapor', is_),
      ('raf', null),
    ]) {
      final g = await depo.ekle(Cozum(ad: ad));
      if (liste != null) await depo.listeyeTasi(g.kimlik, liste.kimlik);
    }
    await depo.ekle(const Cozum(ad: 'tarihli', tarih: Gun(2026, 12, 30)));
    final biten = await depo.ekle(const Cozum(ad: 'biten'));
    await depo.tamamla(biten.kimlik);
  }

  testWidgets('bütün tarihsiz işler: önce listesizler, sonra liste liste', (
    tester,
  ) async {
    await doldur();
    await ac(tester);
    expect(adlar(tester), ['raf', 'pasaport', 'rapor | İş', 'kombi | Ev']);
    expect(
      find.text(
        '4 işin tarihi yok. Haftaya yapacaklarına gün ver, gerisi kalsın.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Tarih ver tarihi yazar ve satır gider', (tester) async {
    await doldur();
    await ac(tester);
    await bas(tester, 'Tarih ver', 1);
    await bas(tester, 'Yarın', 0);
    await bas(tester, 'Tamam', 0);
    expect((await kayit('pasaport')).tarih, const Gun(2026, 12, 28));
    expect(adlar(tester), ['raf', 'rapor | İş', 'kombi | Ev']);
    expect(find.textContaining('3 işin tarihi yok'), findsOneWidget);

    // Vazgeçilirse bir şey değişmez.
    await bas(tester, 'Tarih ver', 0);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(adlar(tester), hasLength(3));
  });

  testWidgets('Kalsın satırı kaldırır, işi değiştirmez', (tester) async {
    await doldur();
    final once = await kayit('raf');
    await ac(tester);
    await bas(tester, 'Kalsın', 0);
    expect(adlar(tester), ['pasaport', 'rapor | İş', 'kombi | Ev']);
    expect(await kayit('raf'), once);
  });

  testWidgets('Sil geri alınır', (tester) async {
    await doldur();
    await ac(tester);
    await bas(tester, 'Sil', 0);
    expect(find.text('Silindi: raf'), findsOneWidget);
    expect((await kayit('raf')).silinme, isNotNull);
    expect(adlar(tester), hasLength(3));
    await bas(tester, 'Geri al', 0);
    expect(adlar(tester).first, 'raf');
    expect((await kayit('raf')).silinme, isNull);
  });

  testWidgets(
    'hepsine bakılınca kaçının kaldığını söyler, Bitti Bugün’e döner',
    (tester) async {
      await depo.ekle(const Cozum(ad: 'raf'));
      await depo.ekle(const Cozum(ad: 'pasaport'));
      await ac(tester);
      await bas(tester, 'Kalsın', 0);
      await bas(tester, 'Kalsın', 0);
      expect(find.text('Hepsine baktın'), findsOneWidget);
      expect(
        find.text('2 iş tarihsiz kaldı. Haftaya yine bakarsın.'),
        findsOneWidget,
      );
      await bas(tester, 'Bitti', 0);
      expect(find.byType(HaftalikEkrani), findsNothing);
      expect(find.text('27 Aralık Pazar'), findsOneWidget);
    },
  );

  testWidgets('tarihsiz iş yoksa bunu söyler', (tester) async {
    await ac(tester);
    expect(find.text('Tarihsiz iş yok'), findsOneWidget);
    expect(find.text('Bitti'), findsOneWidget);
  });

  testWidgets('büyük yazıda taşma yok', (tester) async {
    await doldur();
    await depo.ekle(
      const Cozum(ad: 'Annemlerin salonundaki ampulü değiştirmeyi unutma'),
    );
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Tarih ver'), findsWidgets);
  });
}
