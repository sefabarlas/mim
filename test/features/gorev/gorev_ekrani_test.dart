import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/oncelik_isareti.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ortak_veri.dart';
import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);
  // 24 Aralık 2026 Perşembe, 15:05.
  final simdi = DateTime(2026, 12, 24, 15, 5);

  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() async {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<GorevKaydi> kayit() =>
      (vt.select(vt.gorevler)..where((g) => g.kimlik.equals('k1'))).getSingle();

  final baslik = find.text('24 Aralık Perşembe');
  Finder ad() => find.bySemanticsLabel('Görevin adı');
  Finder not() => find.bySemanticsLabel(RegExp('^Not'));
  String yazili(WidgetTester tester, int sira) => tester
      .widgetList<TextField>(find.byType(TextField))
      .elementAt(sira)
      .controller!
      .text;

  /// Bugünün tek işini ekler ve bloktan açar.
  Future<void> ac(
    WidgetTester tester, {
    Gun? tarih = bugun,
    GunSaati? saat = const GunSaati(18, 30),
    double yazi = 1,
  }) async {
    await depo.ekle(Cozum(ad: 'market', tarih: tarih, saat: saat));
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await tester.tap(find.text('market'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
  }

  Future<void> geri(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
  }

  testWidgets('bloktan açılır; ad, zaman ve düğmeler görünür', (tester) async {
    await ac(tester);
    expect(yazili(tester, 0), 'market');
    expect(find.text('Bugün 18:30'), findsOneWidget);
    expect(find.text('Not ekle'), findsOneWidget);
    await geri(tester);
    expect(baslik, findsOneWidget);
  });

  testWidgets('Gelen kutusu’ndan açılınca oraya döner', (tester) async {
    await depo.ekle(const Cozum(ad: 'raf'));
    await mimAc(tester, vt: vt, simdi: () => simdi);
    await tester.tap(find.text('Gelen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('raf'));
    await tester.pumpAndSettle();
    // Zaman, Tekrar, Liste, Öncelik ve Etiketler.
    expect(find.text('Yok'), findsNWidgets(5));
    await geri(tester);
    expect(find.text('Gelen kutusu'), findsOneWidget);
  });

  testWidgets('ad değişince kaydet düğmesi olmadan kaydedilir', (tester) async {
    await ac(tester);
    await tester.enterText(ad(), 'market alışverişi');
    await tester.pump(const Duration(milliseconds: 600));
    expect((await kayit()).ad, 'market alışverişi');
    await geri(tester);
    expect(
      tester.widget<SiradakiIs>(find.byType(SiradakiIs)).ad,
      'market alışverişi',
    );
  });

  testWidgets('yazar yazmaz geri dönülse de kaydedilir', (tester) async {
    await ac(tester);
    await tester.enterText(ad(), 'pazar');
    await geri(tester);
    expect((await kayit()).ad, 'pazar');
  });

  testWidgets('uygulama arka plana gidince beklemeden kaydedilir', (
    tester,
  ) async {
    await ac(tester);
    await tester.enterText(ad(), 'pazar');
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect((await kayit()).ad, 'pazar');
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('ad boş bırakılırsa eski ad korunur ve geri yazılır', (
    tester,
  ) async {
    await ac(tester);
    await tester.enterText(ad(), '  ');
    await tester.pump(const Duration(milliseconds: 600));
    expect((await kayit()).ad, 'market');
    // Başka alana geçince boş kalmaz.
    await tester.tap(not());
    await tester.pumpAndSettle();
    expect(yazili(tester, 0), 'market');
  });

  testWidgets('yapıştırılan satırlar adda tek satıra iner', (tester) async {
    await ac(tester);
    await tester.enterText(ad(), 'süt\nekmek');
    expect(yazili(tester, 0), 'süt ekmek');
  });

  testWidgets('not yazılır, satırları korunur, silinince kalkar', (
    tester,
  ) async {
    await ac(tester);
    await tester.enterText(not(), 'Bez çantaları al.\nListe dolapta.');
    await tester.pump(const Duration(milliseconds: 600));
    expect((await kayit()).notMetni, 'Bez çantaları al.\nListe dolapta.');
    await geri(tester);

    await tester.tap(find.text('market'));
    await tester.pumpAndSettle();
    expect(yazili(tester, 1), 'Bez çantaları al.\nListe dolapta.');
    await tester.enterText(not(), '');
    await tester.pump(const Duration(milliseconds: 600));
    expect((await kayit()).notMetni, isNull);
  });

  testWidgets('zaman: Yarın saati korur, Tarihi kaldır ikisini de siler', (
    tester,
  ) async {
    await ac(tester);
    await tester.tap(find.text('Zaman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yarın'));
    await tester.pump();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    var g = await kayit();
    expect((g.tarih, g.saat), (yarin, const GunSaati(18, 30)));
    expect(find.text('Yarın 18:30'), findsOneWidget);

    await tester.tap(find.text('Zaman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tarihi kaldır'));
    await tester.pumpAndSettle();
    g = await kayit();
    expect((g.tarih, g.saat), (null, null));
    expect(find.text('Yok'), findsNWidgets(5));
  });

  testWidgets('sil: önceki ekrana döner, geri al getirir', (tester) async {
    await ac(tester);
    await tester.tap(find.byTooltip('Görevi sil'));
    await tester.pumpAndSettle();
    expect(baslik, findsOneWidget);
    expect(find.text('Silindi: market'), findsOneWidget);
    expect((await kayit()).silinme, isNotNull);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect((await kayit()).silinme, isNull);
    expect(find.byType(SiradakiIs), findsOneWidget);
  });

  for (final (yer, dugme) in [
    ('düğme', find.text('Tamamla')),
    ('halka', find.byType(GorevHalkasi)),
  ]) {
    testWidgets('tamamla ($yer): art arda iki dokunuşta bir kez', (
      tester,
    ) async {
      await ac(tester);
      await tester.tap(dugme);
      await tester.tap(dugme, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(baslik, findsOneWidget);
      expect(find.text('Tamamlandı: market'), findsOneWidget);
      expect((await kayit()).tamamlanma, isNotNull);
    });
  }

  testWidgets('Yarına al listeye döner; görev yarınsa kapalıdır', (
    tester,
  ) async {
    await ac(tester);
    await tester.tap(find.text('Yarına al'));
    await tester.pumpAndSettle();
    expect(find.text('Yarına alındı: market'), findsOneWidget);
    expect((await kayit()).tarih, yarin);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('market'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zaman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yarın'));
    await tester.pump();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Yarına al'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('ad değişip hemen tamamlanınca yeni ad kaydedilir ve söylenir', (
    tester,
  ) async {
    await ac(tester);
    await tester.enterText(ad(), 'pazar');
    await tester.tap(find.text('Tamamla'));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlandı: pazar'), findsOneWidget);
    expect((await kayit()).ad, 'pazar');
  });

  testWidgets('kaydedilemezse ekran kapanmaz, yazılan kalır ve söylenir', (
    tester,
  ) async {
    await ac(tester);
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE UPDATE ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await tester.enterText(ad(), 'gizli iş');
    await tester.tap(find.text('Tamamla'));
    await tester.pumpAndSettle();
    expect(yazili(tester, 0), 'gizli iş');
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    final hata = '${tester.takeException()}';
    expect(hata, contains('KayitHatasi'));
    expect(hata, isNot(contains('gizli')));

    await vt.customStatement('DROP TRIGGER bozuk');
    await tester.tap(find.text('Tamamla'));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlandı: gizli iş'), findsOneWidget);
  });

  testWidgets('geri dönerken kaydedilemezse listede söylenir', (tester) async {
    await ac(tester);
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE UPDATE ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await tester.enterText(ad(), 'pazar');
    await geri(tester);
    expect(baslik, findsOneWidget);
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    // Klavye kapanınca ve ekran kapanınca, iki kez denenir.
    expect('${tester.takeException()}', contains('(2)'));
  });

  testWidgets('2 kat yazıda taşmaz, dokunma alanları en az 48', (tester) async {
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    for (final alan in [
      find.byTooltip('Geri'),
      find.byTooltip('Görevi sil'),
      find.byType(GorevHalkasi),
      find.widgetWithText(TextButton, 'Yarına al'),
    ]) {
      expect(tester.getSize(alan).shortestSide, greaterThanOrEqualTo(48));
    }
    expect(tester.getSize(not()).height, greaterThanOrEqualTo(48));
  });

  group('Tekrar', () {
    Future<void> sec(WidgetTester tester, String ad) async {
      await tester.tap(find.text('Tekrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ad));
      await tester.pump();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
    }

    testWidgets('seçilir, satırda yazar, kaldırılır', (tester) async {
      await ac(tester);
      expect(find.text('Yok'), findsNWidgets(4));
      await sec(tester, 'Her hafta');
      expect(find.text('Her perşembe'), findsOneWidget);
      expect((await kayit()).tekrar, HaftalikTekrar(const [4]));
      await sec(tester, 'Tekrar yok');
      expect(find.text('Yok'), findsNWidgets(4));
      expect((await kayit()).tekrar, isNull);
    });

    testWidgets('gün uymuyorsa zaman ilk uyan güne geçer', (tester) async {
      await ac(tester);
      await sec(tester, 'Ayın son günü');
      expect(find.text('Per, 31 Ara 18:30'), findsOneWidget);
    });

    testWidgets('ertelenen seferde açıklama serinin günündendir', (
      tester,
    ) async {
      await ac(tester);
      await sec(tester, 'Her hafta');
      await depo.yarinaAl('k1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tekrar'));
      await tester.pumpAndSettle();
      expect(find.text('Perşembe'), findsOneWidget);
    });

    testWidgets('tarihi kaldırınca tekrar da kalkar', (tester) async {
      await ac(tester);
      await sec(tester, 'Her gün');
      await tester.tap(find.text('Zaman'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tarihi kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Yok'), findsNWidgets(5));
      expect((await kayit()).tekrar, isNull);
    });

    testWidgets('kaydedilemezse söylenir', (tester) async {
      await ac(tester);
      await vt.customStatement(
        'CREATE TRIGGER bozuk BEFORE UPDATE ON gorev '
        "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
      );
      await sec(tester, 'Her gün');
      expect(tester.takeException(), isA<KayitHatasi>());
      expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    });

    testWidgets('uzun tekrar adı 320 genişlikte de sığar', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await ac(tester);
      await depo.tekrarla('k1', HaftalikTekrar(const [1, 3, 5, 6]));
      await tester.pumpAndSettle();
      expect(
        find.text('Her pazartesi, çarşamba, cuma ve cumartesi'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Liste, öncelik ve etiketler', () {
    late ListeDeposu listeler;
    setUp(() => listeler = testListeDeposu(vt, () => simdi));

    Future<void> bas(WidgetTester tester, Finder hedef) async {
      await tester.tap(hedef);
      await tester.pumpAndSettle();
    }

    testWidgets('liste seçilir, satırda yazar, kaldırılır', (tester) async {
      await listeler.listeAc('Ev', Renk.cam);
      await listeler.listeAc('İş', Renk.gok);
      await ac(tester);
      await bas(tester, find.text('Liste'));
      expect(
        [
          for (final s in tester.widgetList<SecimSatiri>(
            find.byType(SecimSatiri),
          ))
            (s.ad, s.secili),
        ],
        const [
          ('Listesiz', true),
          ('Ev', false),
          ('İş', false),
          ('Yeni liste', false),
        ],
      );
      await bas(tester, find.text('Ev'));
      expect(find.byType(SecimSatiri), findsNothing);
      expect(find.text('Ev'), findsOneWidget);
      expect((await kayit()).liste, 'l1');

      await bas(tester, find.text('Liste'));
      await bas(tester, find.text('Listesiz'));
      expect((await kayit()).liste, isNull);
    });

    testWidgets('ortak listeden çıkarılan iş ekranda kalır, yazılan kaydolur', (
      tester,
    ) async {
      await birlikteKur(vt);
      await listeler.listeAc('Ev', Renk.cam);
      await listeler.ortakYap('l1');
      await ac(tester);
      await bas(tester, find.text('Liste'));
      await bas(tester, find.text('Ev'));
      expect((await kayit()).ortak, isTrue);

      await bas(tester, find.text('Liste'));
      await bas(tester, find.text('Listesiz'));
      await tester.enterText(not(), 'iki ekmek');
      await tester.pump(const Duration(seconds: 1));
      await geri(tester);
      final g = await vt.select(vt.gorevler).getSingle();
      expect((g.ortak, g.liste, g.notMetni), (false, null, 'iki ekmek'));
      expect(g.kimlik, isNot('k1'));
      expect(baslik, findsOneWidget);
      expect(find.text('market'), findsOneWidget);
    });

    testWidgets('yeni liste açılınca göreve verilir; vazgeçince seçim döner', (
      tester,
    ) async {
      await ac(tester);
      await bas(tester, find.text('Liste'));
      await bas(tester, find.text('Yeni liste'));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Listesiz'), findsOneWidget);

      await bas(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField).last, 'Tatil');
      await tester.pump();
      await bas(tester, find.text('Kaydet'));
      expect(find.byType(SecimSatiri), findsNothing);
      expect(find.text('Tatil'), findsOneWidget);
      final liste = await vt.select(vt.listeler).getSingle();
      expect((await kayit()).liste, liste.kimlik);
    });

    testWidgets('öncelik dokununca kaydedilir', (tester) async {
      await ac(tester);
      await bas(tester, find.text('Öncelik'));
      await bas(tester, find.text('Yüksek'));
      expect(find.text('Yüksek'), findsOneWidget);
      expect(find.byType(OncelikCubuklari), findsOneWidget);
      expect((await kayit()).oncelik, Oncelik.yuksek);
    });

    testWidgets('etiketler kendi renkleriyle seçilir, satırda yazar', (
      tester,
    ) async {
      await depo.ekle(const Cozum(ad: 'x', etiketler: ['fatura', 'iş']));
      final fatura = (await vt.select(vt.etiketler).get()).firstWhere(
        (e) => e.ad == 'fatura',
      );
      await listeler.etiketDegistir(
        fatura.kimlik,
        ad: 'fatura',
        renk: Renk.bal,
      );
      await depo.ekle(const Cozum(ad: 'market', tarih: bugun));
      await mimAc(tester, vt: vt, simdi: () => simdi);
      await bas(tester, find.text('market'));
      await bas(tester, find.text('Etiketler'));
      expect(
        tester
            .widget<RenkNoktasi>(
              find.descendant(
                of: find.widgetWithText(SecimSatiri, 'fatura'),
                matching: find.byType(RenkNoktasi),
              ),
            )
            .renk,
        Renk.bal,
      );
      await bas(tester, find.text('fatura'));
      await bas(tester, find.text('iş'));
      await bas(tester, find.text('Tamam'));
      expect(
        [
          for (final e in tester.widgetList<EtiketYazisi>(
            find.byType(EtiketYazisi),
          ))
            (e.ad, e.renk),
        ],
        [('fatura', Renk.bal), ('iş', Renk.gri)],
      );
    });

    testWidgets('etiket ararken Türkçe işaretsiz yazılan da bulur', (
      tester,
    ) async {
      await depo.ekle(const Cozum(ad: 'x', etiketler: ['çöp', 'iş']));
      await depo.ekle(const Cozum(ad: 'market', tarih: bugun));
      await mimAc(tester, vt: vt, simdi: () => simdi);
      await bas(tester, find.text('market'));
      await bas(tester, find.text('Etiketler'));
      await tester.enterText(find.byType(TextField).last, 'cop');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SecimSatiri, 'çöp'), findsOneWidget);
      expect(find.widgetWithText(SecimSatiri, 'iş'), findsNothing);
      // "cop" ayrı bir etiket olarak yine yazılabilir.
      expect(find.text('“cop” ekle'), findsOneWidget);
    });

    testWidgets('kaydedilemezse söylenir', (tester) async {
      await ac(tester);
      await vt.customStatement(
        'CREATE TRIGGER bozuk BEFORE UPDATE ON gorev '
        "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
      );
      await bas(tester, find.text('Öncelik'));
      await bas(tester, find.text('Yüksek'));
      expect(tester.takeException(), isA<KayitHatasi>());
      expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    });
  });
}
