import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const dun = Gun(2026, 12, 23);
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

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

  Future<void> ekle(
    String ad, {
    Gun? tarih = bugun,
    GunSaati? saat,
    Oncelik oncelik = Oncelik.yok,
    List<String> etiketler = const [],
    Tekrar? tekrar,
  }) => depo.ekle(
    Cozum(
      ad: ad,
      tarih: tarih,
      saat: saat,
      oncelik: oncelik,
      etiketler: etiketler,
      tekrar: tekrar,
    ),
  );

  Future<void> ac(
    WidgetTester tester, {
    double yazi = 1,
    bool hareketAz = false,
    bool ekranOkuyucu = false,
  }) => mimAc(
    tester,
    vt: vt,
    simdi: () => simdi,
    yazi: yazi,
    hareketAz: hareketAz,
    ekranOkuyucu: ekranOkuyucu,
  );

  SiradakiIs blok(WidgetTester tester) =>
      tester.widget<SiradakiIs>(find.byType(SiradakiIs));
  List<GorevSatiri> satirlar(WidgetTester tester) =>
      tester.widgetList<GorevSatiri>(find.byType(GorevSatiri)).toList();
  List<String> adlar(WidgetTester tester) => [
    for (final s in satirlar(tester)) s.ad,
  ];
  Finder halka(String ad) => find.descendant(
    of: find.widgetWithText(GorevSatiri, ad),
    matching: find.byType(GorevHalkasi),
  );
  Future<GorevKaydi> kayit(String ad) =>
      (vt.select(vt.gorevler)..where((g) => g.ad.equals(ad))).getSingle();

  testWidgets('tekrar, blokta ve satırda etiketten önce yazar', (tester) async {
    await ekle('ilaç', etiketler: ['sağlık'], tekrar: const GunlukTekrar());
    await ekle('spor', tekrar: HaftalikTekrar(const [4]), etiketler: ['ev']);
    await ac(tester);
    expect(blok(tester).alt, 'Her gün, sağlık');
    expect(satirlar(tester).single.tekrar, 'Her perşembe');
    expect(
      tester.getTopLeft(find.text('Her perşembe')).dx,
      lessThan(tester.getTopLeft(find.text('ev')).dx),
    );
  });

  testWidgets('tekrarlayan iş bitince yarına geçer, geri alınca döner', (
    tester,
  ) async {
    await ekle('ilaç', tekrar: const GunlukTekrar());
    await ac(tester);
    await tester.tap(find.text('Tamamla'));
    await tester.pumpAndSettle();
    expect(find.byType(SiradakiIs), findsNothing);
    expect(find.text('Bugün 1 iş bitti. Yarın 1 iş var.'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(blok(tester).ad, 'ilaç');
    expect(await vt.select(vt.gorevler).get(), hasLength(1));
  });

  testWidgets('gece yarısı yeni güne geçer, dünkü iş dünden kalır', (
    tester,
  ) async {
    simdi = DateTime(2026, 12, 24, 23, 59);
    await ekle('fatura');
    await ac(tester);
    expect(find.text('24 Aralık Perşembe'), findsOneWidget);
    expect(blok(tester).ust, 'Bugün, saatsiz');

    simdi = DateTime(2026, 12, 25, 0, 1);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('25 Aralık Cuma'), findsOneWidget);
    expect(blok(tester).ust, 'Dünden kaldı');
  });

  testWidgets('uygulama öne gelince saat hemen yenilenir', (tester) async {
    await ac(tester);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    simdi = DateTime(2026, 12, 26, 9);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    expect(find.text('26 Aralık Cumartesi'), findsOneWidget);
  });

  group('bloğun üst yazısı', () {
    for (final (ad, tarih, saat, beklenen) in const [
      ('üç gün önce', Gun(2026, 12, 21), null, '21 Aralık’tan kaldı'),
      ('bir saati geçmiş', bugun, GunSaati(14, 5), 'Geciken, 14:05'),
      ('saati yeni gelmiş', bugun, GunSaati(15, 0), 'Şimdi, 15:00'),
      ('ileride', bugun, GunSaati(18, 30), 'Sıradaki, 18:30'),
    ]) {
      testWidgets(ad, (tester) async {
        await ekle('iş', tarih: tarih, saat: saat, etiketler: ['Ev', 'fatura']);
        await ac(tester);
        expect(blok(tester).ust, beklenen);
        expect(blok(tester).alt, 'Ev, fatura');
      });
    }
  });

  testWidgets('listede zamanlar ve yalnız ilk saatsizde Saatsiz yazar', (
    tester,
  ) async {
    await ekle('eski', tarih: const Gun(2026, 12, 20));
    await ekle('dünkü', tarih: dun, saat: const GunSaati(9, 0));
    await ekle('geç', saat: const GunSaati(13, 0));
    await ekle('akşam', saat: const GunSaati(20, 0));
    await ekle('kitap', etiketler: ['okul']);
    await ekle('rapor', oncelik: Oncelik.yuksek);
    await ekle('gelecek', tarih: yarin);
    await ac(tester);

    expect(blok(tester).ad, 'eski');
    expect(
      [for (final s in satirlar(tester)) (s.ad, s.zaman, s.geciken)],
      [
        ('dünkü', 'Dün', true),
        ('geç', '13:00', true),
        ('akşam', '20:00', false),
        ('rapor', 'Saatsiz', false),
        ('kitap', '', false),
      ],
    );
    expect(satirlar(tester)[3].oncelik, Oncelik.yuksek);
    expect(satirlar(tester)[4].etiketler.single.ad, 'okul');
  });

  testWidgets('Tamamla: hareket biter, sıradaki gelir, geri al döndürür', (
    tester,
  ) async {
    await ekle('birinci', saat: const GunSaati(16, 0));
    await ekle('ikinci', saat: const GunSaati(17, 0));
    await ac(tester);

    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(blok(tester).ad, 'birinci');

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
    expect(blok(tester).ad, 'ikinci');
    expect(satirlar(tester), isEmpty);
    expect(find.text('Tamamlandı: birinci'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(blok(tester).ad, 'birinci');
    expect(adlar(tester), ['ikinci']);
    expect(find.text('Tamamlandı: birinci'), findsNothing);
  });

  testWidgets('hareket azaltma açıkken iş hemen değişir', (tester) async {
    await ekle('birinci', saat: const GunSaati(16, 0));
    await ekle('ikinci', saat: const GunSaati(17, 0));
    await ac(tester, hareketAz: true);
    await tester.tap(find.text('Tamamla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();
    expect(blok(tester).ad, 'ikinci');
  });

  testWidgets('bloktaki 1 saat ve Yarın', (tester) async {
    await ekle('birinci', tarih: dun);
    await ekle('ikinci', saat: const GunSaati(15, 30));
    await ac(tester);

    await tester.tap(find.text('1 saat'));
    await tester.pumpAndSettle();
    expect(find.text('16:05’e alındı: birinci'), findsOneWidget);
    expect(blok(tester).ad, 'ikinci');
    expect(adlar(tester), ['birinci']);

    await tester.tap(find.text('Yarın'));
    await tester.pumpAndSettle();
    expect(find.text('Yarına alındı: ikinci'), findsOneWidget);
    // Yeni eylem öncekinin yerine geçer.
    expect(find.text('16:05’e alındı: birinci'), findsNothing);
    expect(blok(tester).ad, 'birinci');

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(blok(tester).ad, 'ikinci');
  });

  testWidgets('Yarın’a art arda iki dokunuş yalnız bir işi erteler', (
    tester,
  ) async {
    await ekle('birinci', tarih: dun);
    await ekle('ikinci', saat: const GunSaati(15, 30));
    await ac(tester);
    await tester.tap(find.text('Yarın'));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.tap(find.text('Yarın').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect((await kayit('ikinci')).tarih, bugun);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Yarın'));
    await tester.pumpAndSettle();
    expect((await kayit('ikinci')).tarih, yarin);
  });

  testWidgets('1 saat gece yarısını aşarsa yarın yazar', (tester) async {
    simdi = DateTime(2026, 12, 24, 23, 30);
    await ekle('geç iş');
    await ac(tester);
    await tester.tap(find.text('1 saat'));
    await tester.pumpAndSettle();
    expect(find.text('Yarın 00:30’a alındı: geç iş'), findsOneWidget);
  });

  testWidgets('halkaya dokununca görev 600 ms kalır, geri al 5 saniye '
      'durur', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester);

    await tester.tap(halka('market'));
    await tester.pump(const Duration(milliseconds: 590));
    expect(satirlar(tester).single.durum, HalkaDurumu.tamam);
    expect((await kayit('market')).tamamlanma, isNull);

    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(satirlar(tester), isEmpty);
    expect((await kayit('market')).tamamlanma, isNotNull);
    expect(find.text('Tamamlandı: market'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Tamamlandı: market'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlandı: market'), findsNothing);
  });

  testWidgets('ekran okuyucu açıkken geri al 10 saniye durur', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester, ekranOkuyucu: true);
    await tester.tap(halka('market'));
    await tester.pump(const Duration(milliseconds: 610));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('Tamamlandı: market'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlandı: market'), findsNothing);
  });

  testWidgets('600 ms içinde yeniden dokununca vazgeçilir', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester);
    await tester.tap(halka('market'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(halka('market'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 1));
    expect(satirlar(tester).single.durum, HalkaDurumu.bos);
    expect((await kayit('market')).tamamlanma, isNull);
  });

  testWidgets('600 ms dolmadan başka sekmeye geçilse de tamamlanır', (
    tester,
  ) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester);
    await tester.tap(halka('market'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Gelen'));
    await tester.pump(const Duration(seconds: 1));
    expect((await kayit('market')).tamamlanma, isNotNull);
  });

  testWidgets('600 ms dolmadan ekran kapansa da tamamlanır', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester);
    await tester.tap(halka('market'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect((await kayit('market')).tamamlanma, isNotNull);
  });

  testWidgets('sağa kaydırma tamamlar, geri al döndürür', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market');
    await ac(tester);
    await tester.fling(find.text('market'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect((await kayit('market')).tamamlanma, isNotNull);
    expect(satirlar(tester), isEmpty);
    expect(find.text('Tamamlandı: market'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(adlar(tester), ['market']);
  });

  testWidgets('sola kaydırma yarına alır', (tester) async {
    await ekle('blok', tarih: dun);
    await ekle('market', saat: const GunSaati(18, 0));
    await ac(tester);
    await tester.fling(find.text('market'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    final g = await kayit('market');
    expect((g.tarih, g.saat), (yarin, const GunSaati(18, 0)));
    expect(find.text('Yarına alındı: market'), findsOneWidget);
    expect(satirlar(tester), isEmpty);
  });

  testWidgets('kaydedilemeyen eylemde görev yerinde kalır ve söylenir', (
    tester,
  ) async {
    await ekle('blok', tarih: dun);
    await ekle('gizli iş');
    await vt.customStatement(
      'CREATE TRIGGER bozuk BEFORE UPDATE ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'deneme'); END",
    );
    await ac(tester);
    await tester.fling(find.text('gizli iş'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(adlar(tester), ['gizli iş']);
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    final hata = '${tester.takeException()}';
    expect(hata, contains('KayitHatasi'));
    expect(hata, isNot(contains('gizli')));
  });

  testWidgets('ilk açılış: davet eder ve düğmesi yazma alanını açar', (
    tester,
  ) async {
    await ac(tester);
    expect(find.text('Aklındakini buraya bırak'), findsOneWidget);
    expect(find.byType(SiradakiIs), findsNothing);
    await tester.tap(find.text('İlk görevi yaz'));
    await tester.pumpAndSettle();
    expect(find.text('Aklında ne var?'), findsOneWidget);
  });

  testWidgets('günün işleri bitince Bugünlük bu kadar', (tester) async {
    await ekle('son iş');
    await ekle('yarınki', tarih: yarin);
    await ac(tester);
    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Bugünlük bu kadar'), findsOneWidget);
    expect(find.text('Bugün 1 iş bitti. Yarın 1 iş var.'), findsOneWidget);
  });

  testWidgets('Yarına bak Yaklaşan’ı açar, geri tuşu Bugün’e döner', (
    tester,
  ) async {
    await ekle('yarınki', tarih: yarin);
    await ac(tester);
    await tester.tap(find.text('Yarına bak'));
    await tester.pumpAndSettle();
    expect(find.text('Yarın, 25 Aralık Cuma'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Yarına bak'), findsOneWidget);
  });

  testWidgets('yarın iş yoksa Yarına bak da yoktur', (tester) async {
    await ekle('öbür günkü', tarih: const Gun(2026, 12, 26));
    await ac(tester);
    expect(find.text('Bugün için iş yok'), findsOneWidget);
    expect(find.text('Yarına bak'), findsNothing);
  });

  testWidgets('satır ve blok alt görev sayısını ve listeyi yazar', (
    tester,
  ) async {
    final listeler = testListeDeposu(vt, () => simdi);
    final altlar = testAltDeposu(vt, () => simdi);
    final ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
    for (final (ad, no) in const [('blok', 'k1'), ('satır', 'k3')]) {
      await ekle(ad, etiketler: ['iş']);
      await altlar.ekle(no, 'a');
      final b = await altlar.ekle(no, 'b');
      await altlar.isaretle(b!, tamam: true);
      await depo.listeyeTasi(no, ev);
    }
    final etiket = await vt.select(vt.etiketler).getSingle();
    await listeler.etiketDegistir(etiket.kimlik, ad: 'iş', renk: Renk.mor);
    await ac(tester);
    expect(blok(tester).alt, '1/2, Ev, iş');
    final s = satirlar(tester).single;
    expect((s.altGorev, s.liste), ('1/2', 'Ev'));
    expect(s.etiketler, [(ad: 'iş', renk: Renk.mor)]);
  });

  testWidgets('bugüne iş yoksa ve bir şey bitmediyse bitti denmez', (
    tester,
  ) async {
    await ekle('fikir', tarih: null);
    await ac(tester);
    expect(find.text('Bugünlük bu kadar'), findsNothing);
    expect(find.text('Bugün için iş yok'), findsOneWidget);
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await ekle('Elektrik faturasını öde', tarih: dun, etiketler: ['fatura']);
    await ekle(
      'Market alışverişi',
      saat: const GunSaati(18, 30),
      etiketler: ['alışveriş'],
    );
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Market alışverişi'), findsOneWidget);
  });

  testWidgets('kayan listenin sonu geri al çubuğunun üstünde kalır', (
    tester,
  ) async {
    for (var i = 0; i < 20; i++) {
      await ekle('iş $i');
    }
    await ac(tester);
    await tester.drag(find.text('iş 3'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.fling(find.text('iş 19'), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.widgetWithText(GorevSatiri, 'iş 18')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('Tamamlandı: iş 19')).dy),
    );
  });
}
