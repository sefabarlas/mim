import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  // 24 Aralık 2026 Perşembe, 15:05.
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;
  late ListeDeposu listeler;

  setUp(() {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    listeler = testListeDeposu(vt, () => simdi);
  });
  tearDown(() => vt.close());

  Future<String> liste(String ad, [Renk renk = Renk.cam]) async =>
      (await listeler.listeAc(ad, renk))!.kimlik;
  Future<String> ekle(
    String ad, {
    String? liste,
    Gun? tarih,
    GunSaati? saat,
    List<String> etiketler = const [],
  }) async => (await depo.ekle(
    Cozum(ad: ad, liste: liste, tarih: tarih, saat: saat, etiketler: etiketler),
  )).kimlik;

  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(tester, vt: vt, simdi: () => simdi, yazi: yazi);
    await tester.tap(find.text('Listeler'));
    await tester.pumpAndSettle();
  }

  Future<void> bas(WidgetTester tester, Finder hedef) async {
    await tester.tap(hedef);
    await tester.pumpAndSettle();
  }

  List<(String, int?)> basliklar(WidgetTester tester) => [
    for (final b in tester.widgetList<BolumBasligi>(find.byType(BolumBasligi)))
      (b.ad, b.sayi),
  ];
  List<GorevSatiri> satirlar(WidgetTester tester) =>
      tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)).toList();
  List<String> adlar(WidgetTester tester) => [
    for (final s in satirlar(tester)) s.ad,
  ];
  Renk secilenRenk(WidgetTester tester) =>
      tester.widget<RenkSecimi>(find.byType(RenkSecimi)).secili;
  bool kaydedilir(WidgetTester tester) =>
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'))
          .onPressed !=
      null;

  group('Listeler', () {
    testWidgets('açık görev sayılarıyla; çöp boşken sayısı yazmaz', (
      tester,
    ) async {
      final ev = await liste('Ev');
      await liste('İş', Renk.gok);
      await ekle('a', liste: ev);
      await depo.tamamla(await ekle('b', liste: ev));
      await ekle('c', etiketler: ['telefon', 'fatura']);
      await ac(tester);

      expect(find.bySemanticsLabel('Ev\n1 görev'), findsOneWidget);
      expect(find.bySemanticsLabel('İş\n0 görev'), findsOneWidget);
      expect(basliklar(tester), [('Etiketler', null)]);
      expect(
        [
          for (final e in tester.widgetList<EtiketYazisi>(
            find.byType(EtiketYazisi),
          ))
            e.ad,
        ],
        ['fatura', 'telefon'],
      );
      expect(find.bySemanticsLabel('Çöp kutusu'), findsOneWidget);
    });

    testWidgets('hiç liste ve etiket yokken yalnız Yeni liste', (tester) async {
      await ac(tester);
      expect(find.text('Yeni liste'), findsOneWidget);
      expect(basliklar(tester), isEmpty);
    });

    group('sıralama', () {
      List<String> ekrandaki(WidgetTester tester) {
        double y(String ad) => tester.getTopLeft(find.text(ad)).dy;
        return ['Ev', 'İş', 'Kişisel', 'Yeni liste']
          ..sort((a, b) => y(a).compareTo(y(b)));
      }

      Future<List<String>> kayitli() async {
        final hepsi = await vt.select(vt.listeler).get();
        return [
          for (final l in hepsi..sort((a, b) => a.sira.compareTo(b.sira))) l.ad,
        ];
      }

      Future<void> surukle(WidgetTester tester, String ad, double dy) async {
        final parmak = await tester.startGesture(
          tester.getCenter(find.text(ad)),
        );
        await tester.pump(const Duration(milliseconds: 600));
        for (var i = 0; i < 10; i++) {
          await parmak.moveBy(Offset(0, dy / 10));
          await tester.pump(const Duration(milliseconds: 20));
        }
        await parmak.up();
        await tester.pumpAndSettle();
      }

      setUp(() async {
        for (final ad in ['Ev', 'İş', 'Kişisel']) {
          await liste(ad);
        }
      });

      testWidgets('uzun basıp sürükleyince taşınır, liste açılmaz', (
        tester,
      ) async {
        await ac(tester);
        await surukle(tester, 'Kişisel', -120);
        expect(await kayitli(), ['Kişisel', 'Ev', 'İş']);
        expect(ekrandaki(tester), ['Kişisel', 'Ev', 'İş', 'Yeni liste']);
      });

      testWidgets('Yeni liste’nin altına geçmez', (tester) async {
        await ac(tester);
        await surukle(tester, 'Ev', 300);
        expect(await kayitli(), ['İş', 'Kişisel', 'Ev']);
        expect(ekrandaki(tester), ['İş', 'Kişisel', 'Ev', 'Yeni liste']);
      });

      testWidgets('ekran okuyucuyla sürüklemeden taşınır', (tester) async {
        await ac(tester);
        final dugum = tester.getSemantics(
          find.bySemanticsLabel('Kişisel\n0 görev'),
        );
        final eylemler = {
          for (final k in dugum.getSemanticsData().customSemanticsActionIds!)
            CustomSemanticsAction.getAction(k)!.label!: k,
        };
        expect(eylemler.keys, ['Başa taşı', 'Yukarı taşı']);
        tester.binding.performSemanticsAction(
          SemanticsActionEvent(
            type: SemanticsAction.customAction,
            nodeId: dugum.id,
            viewId: tester.view.viewId,
            arguments: eylemler['Yukarı taşı'],
          ),
        );
        await tester.pumpAndSettle();
        expect(await kayitli(), ['Ev', 'Kişisel', 'İş']);
      });

      testWidgets('kaydedilemezse eski yerine döner ve söylenir', (
        tester,
      ) async {
        await ac(tester);
        await vt.customStatement(
          'CREATE TRIGGER bozuk BEFORE UPDATE ON liste '
          "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
        );
        await surukle(tester, 'Kişisel', -120);
        expect(tester.takeException(), isNotNull);
        expect(ekrandaki(tester), ['Ev', 'İş', 'Kişisel', 'Yeni liste']);
        expect(find.textContaining('Kaydedilemedi'), findsOneWidget);
      });
    });

    testWidgets('2 kat yazıda taşmaz', (tester) async {
      await liste('Uzun adlı bir liste, iki satıra iner');
      await ekle(
        'a',
        etiketler: ['çok uzun bir etiket adı da olabilir burada'],
      );
      await ac(tester, yazi: 2);
      expect(tester.takeException(), isNull);
      await bas(tester, find.text('Yeni liste'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Yeni liste', () {
    testWidgets('ilk boş renk seçili gelir, adsız kaydedilmez', (tester) async {
      await liste('Ev', Renk.deniz);
      await ac(tester);
      await bas(tester, find.text('Yeni liste'));
      expect(secilenRenk(tester), Renk.gok);
      expect(kaydedilir(tester), isFalse);
      expect(find.text('Sil'), findsNothing);

      await tester.enterText(find.byType(TextField), ' Tatil ');
      await tester.pump();
      await bas(tester, find.bySemanticsLabel('Kiraz'));
      expect(secilenRenk(tester), Renk.kiraz);
      await bas(tester, find.text('Kaydet'));
      expect(find.byType(DuzenleSayfasi), findsNothing);
      expect(find.text('Tatil'), findsOneWidget);
      final son = (await vt.select(vt.listeler).get()).last;
      expect((son.ad, son.renk), ('Tatil', 'kiraz'));
    });

    testWidgets('var olan ad söylenir, yazınca uyarı kalkar', (tester) async {
      await liste('İş');
      await ac(tester);
      await bas(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'iş');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Bu adda bir liste var.'), findsOneWidget);
      expect(await vt.select(vt.listeler).get(), hasLength(1));
      await tester.enterText(find.byType(TextField), 'işler');
      await tester.pumpAndSettle();
      expect(find.text('Bu adda bir liste var.'), findsNothing);
    });

    testWidgets('kaydedilemezse söyler, sayfa açık kalır', (tester) async {
      await vt.customStatement(
        'CREATE TRIGGER bozuk BEFORE INSERT ON liste '
        "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
      );
      await ac(tester);
      await bas(tester, find.text('Yeni liste'));
      await tester.enterText(find.byType(TextField), 'Ev');
      await tester.pump();
      await bas(tester, find.text('Kaydet'));
      expect(tester.takeException(), isNotNull);
      expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
      expect(kaydedilir(tester), isTrue);
    });
  });

  group('Liste', () {
    testWidgets('bölümleriyle; liste adı satırda yinelenmez', (tester) async {
      final ev = await liste('Ev');
      await ekle('fatura', liste: ev, tarih: const Gun(2026, 12, 23));
      await ekle(
        'market',
        liste: ev,
        tarih: bugun,
        saat: const GunSaati(18, 30),
        etiketler: ['alışveriş'],
      );
      await ekle('ampul', liste: ev);
      await ekle('başka yerde');
      await ac(tester);
      await bas(tester, find.text('Ev'));

      expect(basliklar(tester), [
        ('Geciken', 1),
        ('Tarihli', 1),
        ('Tarihsiz', 1),
      ]);
      expect(
        [for (final s in satirlar(tester)) (s.ad, s.zaman, s.liste)],
        [
          ('fatura', 'Dün', null),
          ('market', 'Bugün 18:30', null),
          ('ampul', null, null),
        ],
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Yeni liste'), findsOneWidget);
    });

    testWidgets('sola kaydırılan iş aynı listede yarına geçer', (tester) async {
      await ekle('ampul', liste: await liste('Ev'));
      await ac(tester);
      await bas(tester, find.text('Ev'));
      await tester.fling(find.text('ampul'), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(basliklar(tester), [('Tarihli', 1)]);
      expect(satirlar(tester).single.zaman, 'Yarın');
      await bas(tester, find.text('Geri al'));
      expect(basliklar(tester), [('Tarihsiz', 1)]);
    });

    testWidgets('son görev bitince liste boş görünür, geri alınabilir', (
      tester,
    ) async {
      await ekle('ampul', liste: await liste('Ev'));
      await ac(tester);
      await bas(tester, find.text('Ev'));
      await tester.fling(find.text('ampul'), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Bu listede görev yok'), findsOneWidget);
      await bas(tester, find.text('Geri al'));
      expect(adlar(tester), ['ampul']);
    });

    testWidgets('buradan art arda yazılan görevler bu listeye gider', (
      tester,
    ) async {
      await kontrolGorulsun(vt);
      final tatil = await liste('Tatil');
      await ac(tester);
      await bas(tester, find.text('Tatil'));
      await bas(tester, find.text('Görev ekle'));
      for (final ad in ['bilet al', 'otel bul']) {
        await tester.enterText(find.byType(TextField), ad);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(adlar(tester), ['otel bul', 'bilet al']);
      expect(
        [for (final g in await vt.select(vt.gorevler).get()) g.liste],
        [tatil, tatil],
      );

      // Dolu listede düğme yüzer; alan boş kapanınca liste taslakta kalmaz.
      await bas(tester, find.bySemanticsLabel('Görev ekle'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await bas(tester, find.bySemanticsLabel('Görev ekle'));
      await tester.enterText(find.byType(TextField), 'listesiz');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect((await vt.select(vt.gorevler).get()).last.liste, isNull);
    });

    testWidgets('adı ve rengi değişir', (tester) async {
      await liste('Ev');
      await liste('İş');
      await ac(tester);
      await bas(tester, find.text('Ev'));
      await bas(tester, find.byTooltip('Listeyi düzenle'));
      expect(find.text('Listeyi düzenle'), findsOneWidget);
      expect(secilenRenk(tester), Renk.cam);

      await tester.enterText(find.byType(TextField), 'İş');
      await tester.pump();
      await bas(tester, find.text('Kaydet'));
      expect(find.text('Bu adda bir liste var.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Yuva');
      await tester.pump();
      await bas(tester, find.bySemanticsLabel('Mor'));
      await bas(tester, find.text('Kaydet'));
      expect(find.text('Yuva'), findsOneWidget);
      final ilk = (await vt.select(vt.listeler).get()).first;
      expect((ilk.ad, ilk.renk), ('Yuva', 'mor'));
    });

    testWidgets('silinince Listeler’e dönülür, geri alınınca görevleriyle '
        'gelir', (tester) async {
      final ev = await liste('Ev');
      await ekle('ampul', liste: ev);
      await ac(tester);
      await bas(tester, find.text('Ev'));
      await bas(tester, find.byTooltip('Listeyi düzenle'));
      await bas(tester, find.text('Sil'));
      expect(find.text('Yeni liste'), findsOneWidget);
      expect(find.text('Silindi: Ev'), findsOneWidget);
      expect(find.text('Ev'), findsNothing);
      expect((await vt.select(vt.gorevler).getSingle()).liste, isNull);
      await bas(tester, find.text('Geri al'));
      expect(find.text('Ev'), findsOneWidget);
      expect((await vt.select(vt.gorevler).getSingle()).liste, ev);
    });
  });

  group('Etiket', () {
    testWidgets('görevleri bölümleriyle; etiketin kendisi yinelenmez', (
      tester,
    ) async {
      final ev = await liste('Ev');
      await ekle(
        'internet',
        liste: ev,
        tarih: const Gun(2026, 12, 29),
        etiketler: ['fatura', 'aylık'],
      );
      await ekle('başka', etiketler: ['aylık']);
      await ac(tester);
      await bas(tester, find.text('fatura'));
      expect(basliklar(tester), [('Tarihli', 1)]);
      final s = satirlar(tester).single;
      expect((s.ad, s.zaman, s.liste), ('internet', '29 Ara', 'Ev'));
      expect([for (final e in s.etiketler) e.ad], ['aylık']);
      expect(find.bySemanticsLabel('Görev ekle'), findsNothing);
    });

    testWidgets('düzenlenir; silinince görev kalır, geri alınca etiket döner', (
      tester,
    ) async {
      await ekle('internet', etiketler: ['fatura']);
      await ac(tester);
      await bas(tester, find.text('fatura'));
      await bas(tester, find.byTooltip('Etiketi düzenle'));
      await tester.enterText(find.byType(TextField), 'ödeme');
      await tester.pump();
      await bas(tester, find.bySemanticsLabel('Bal'));
      await bas(tester, find.text('Kaydet'));
      expect(find.text('ödeme'), findsOneWidget);

      await bas(tester, find.byTooltip('Etiketi düzenle'));
      await bas(tester, find.text('Sil'));
      expect(find.text('Silindi: ödeme'), findsOneWidget);
      expect(find.byType(EtiketYazisi), findsNothing);
      expect(await vt.select(vt.gorevler).get(), hasLength(1));
      await bas(tester, find.text('Geri al'));
      expect(
        tester.widget<EtiketYazisi>(find.byType(EtiketYazisi)).renk,
        Renk.bal,
      );
    });

    testWidgets('görevi kalmayan etiket bunu söyler', (tester) async {
      await depo.tamamla(await ekle('internet', etiketler: ['fatura']));
      await ac(tester);
      await bas(tester, find.text('fatura'));
      expect(find.text('Bu etikette görev yok'), findsOneWidget);
    });
  });
}
