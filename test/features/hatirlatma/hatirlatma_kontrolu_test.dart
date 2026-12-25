import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final an = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late SahteTelefon telefon;

  setUp(() async {
    vt = bellekVeritabani();
    await ritimKapat(vt);
  });
  tearDown(() => vt.close());

  Map<Izin, bool> kapali(Iterable<Izin> izinler) => {
    for (final i in izinler) i: false,
  };
  const android = [Izin.bildirim, Izin.alarm, Izin.pil];

  Future<void> ac(
    WidgetTester tester, {
    double yazi = 1,
    bool geldi = false,
  }) async {
    await uygulamaKur(
      tester,
      HatirlatmaKontrolu(denemeGeldi: geldi),
      vt: vt,
      simdi: () => an,
      telefon: telefon,
      yazi: yazi,
    );
    await tester.pumpAndSettle();
  }

  /// Ayarlardan dönüldü.
  Future<void> don(WidgetTester tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  }

  group('adımlar telefona göre', () {
    testWidgets('Xiaomi’de dört', (tester) async {
      telefon = SahteTelefon(ayarlar: kapali(Izin.values));
      await ac(tester);
      expect(
        find.text(
          'Hatırlatma tam zamanında gelsin diye telefonda dört ayar '
          'gerekiyor.',
        ),
        findsOneWidget,
      );
      expect(find.text('Otomatik başlatma'), findsOneWidget);
      expect(find.textContaining('“Kısıtlama yok” seç.'), findsOneWidget);
      expect(find.text('İzin ver'), findsOneWidget);
      expect(find.text('Aç'), findsNWidgets(3));
    });

    testWidgets('öteki Android’de üç', (tester) async {
      telefon = SahteTelefon(ayarlar: kapali(android));
      await ac(tester);
      expect(find.textContaining('üç ayar'), findsOneWidget);
      expect(find.text('Otomatik başlatma'), findsNothing);
      // O seçenek yalnız Xiaomi'de var.
      expect(find.textContaining('Kısıtlama yok'), findsNothing);
    });

    testWidgets('iPhone’da bir, Odak anahtarıyla', (tester) async {
      telefon = SahteTelefon(ayarlar: kapali([Izin.bildirim]));
      await ac(tester);
      expect(find.text('iPhone’da tek izin yeterli.'), findsOneWidget);
      expect(find.text('Odak açıkken de göster'), findsOneWidget);
      expect(find.text('Aç'), findsNothing);
    });
  });

  testWidgets('ayardan dönünce adım açılır, sonuncusuyla deneme kurulur', (
    tester,
  ) async {
    telefon = SahteTelefon(ayarlar: kapali(Izin.values));
    await ac(tester);
    await tester.tap(find.text('İzin ver'));
    await tester.pumpAndSettle();
    expect(telefon.acilan, [Izin.bildirim]);

    telefon.ayarlar[Izin.bildirim] = true;
    await don(tester);
    expect(find.text('Açık'), findsOneWidget);
    expect(find.text('İzin ver'), findsNothing);
    expect(telefon.kurulu, isEmpty);

    for (final i in Izin.values) {
      telefon.ayarlar[i] = true;
    }
    await don(tester);
    expect(find.text('1 dakika sonra bir deneme gelecek'), findsOneWidget);
    expect(
      find.text('Ekranı kilitle ve bekle. Gelmesi gereken saat 15:06.'),
      findsOneWidget,
    );
    final b = telefon.kurulu[denemeBildirimi]!;
    expect((b.an, b.kesin), (an.add(const Duration(minutes: 1)), true));
  });

  testWidgets('Geldi: hepsi hazır', (tester) async {
    telefon = SahteTelefon();
    await ac(tester);
    await tester.tap(find.text('Geldi'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hepsi hazır. Deneme hatırlatması zamanında geldi.'),
      findsOneWidget,
    );
    expect(find.text('Açık'), findsNWidgets(4));
    expect(find.text('Bitti'), findsOneWidget);
    expect(telefon.kurulu, isEmpty);
  });

  testWidgets('Gelmedi: iki ayar ve yeniden deneme', (tester) async {
    telefon = SahteTelefon();
    await ac(tester);
    await tester.tap(find.text('Gelmedi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('bu iki ayardan biri'), findsOneWidget);
    expect(find.text('Aç'), findsNWidgets(2));
    await tester.tap(find.text('Aç').last);
    await tester.pumpAndSettle();
    expect(telefon.acilan, [Izin.otomatikBaslatma]);

    // Ayarlar açık olsa da deneme kendiliğinden değil, düğmeyle kurulur.
    await don(tester);
    expect(telefon.kurulu, isEmpty);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(telefon.kurulu.keys, [denemeBildirimi]);
    expect(find.text('Geldi'), findsOneWidget);
  });

  testWidgets('Gelmedi, Xiaomi olmayan telefonlarda tek ayar gösterir', (
    tester,
  ) async {
    for (final gerekli in [
      android,
      [Izin.bildirim],
    ]) {
      telefon = SahteTelefon(ayarlar: {for (final i in gerekli) i: true});
      await ac(tester);
      await tester.tap(find.text('Gelmedi'));
      await tester.pumpAndSettle();
      expect(
        find.text('Deneme gelmediyse çoğu zaman bu ayar kapalıdır.'),
        findsOneWidget,
      );
      expect(find.text('Aç'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Rahatsız Etmeyin anahtarı izin verilince açılır', (
    tester,
  ) async {
    telefon = SahteTelefon()..odakIzni = false;
    await ac(tester, geldi: true);
    final satir = find.text('Rahatsız Etmeyin’de de göster');
    await tester.tap(satir);
    await tester.pumpAndSettle();
    expect(telefon.odakta, isNull);
    expect(await AyarDeposu(vt).acik(Ayar.odaktaGoster), isFalse);

    telefon.odakIzni = true;
    await tester.tap(satir);
    await tester.pumpAndSettle();
    expect(telefon.odakta, isTrue);
    expect(await AyarDeposu(vt).acik(Ayar.odaktaGoster), isTrue);

    await tester.tap(satir);
    await tester.pumpAndSettle();
    expect(telefon.odakta, isFalse);
  });

  testWidgets('2 kat yazıda bütün evreler sığar', (tester) async {
    telefon = SahteTelefon(ayarlar: kapali(Izin.values));
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    for (final i in Izin.values) {
      telefon.ayarlar[i] = true;
    }
    await don(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Gelmedi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Yeniden dene'), 100);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Geldi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('kendiliğinden açılması', () {
    late GorevDeposu depo;
    setUp(() {
      telefon = SahteTelefon(ayarlar: kapali(Izin.values));
      depo = testDeposu(vt, () => an);
    });

    Future<void> mim(WidgetTester tester) =>
        mimAc(tester, vt: vt, simdi: () => an, telefon: telefon);

    Future<void> yaz(WidgetTester tester, String metin) async {
      if (find.byType(EditableText).evaluate().isEmpty) {
        await tester.tap(find.byType(EkleDugmesi));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(EditableText), metin);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    final kontrol = find.byType(HatirlatmaKontrolu);

    testWidgets('ilk saatli görevde bir kez; görev zaten kayıtlıdır', (
      tester,
    ) async {
      await mim(tester);
      await yaz(tester, 'ekmek al');
      expect(kontrol, findsNothing);

      await yaz(tester, 'Ayşe’yi ara 18:00');
      expect(kontrol, findsOneWidget);
      expect(await depo.hatirlatilacaklar(), hasLength(1));

      await tester.tap(find.text('Sonra bakarım'));
      await tester.pumpAndSettle();
      expect(kontrol, findsNothing);
      expect(find.text('Aklında ne var?'), findsNothing);

      await yaz(tester, 'yemek 19:00');
      expect(kontrol, findsNothing);
    });

    testWidgets('deneme bildirimine dokunmak Geldi sayılır', (tester) async {
      telefon = SahteTelefon();
      await mim(tester);
      telefon.dokun((tur: BildirimTuru.deneme, gorev: null, eylem: null));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hepsi hazır.'), findsOneWidget);
      await tester.tap(find.text('Bitti'));
      await tester.pumpAndSettle();
      expect(kontrol, findsNothing);
    });

    testWidgets('görev ekranında ilk saat verilince de açılır', (tester) async {
      await depo.ekle(const Cozum(ad: 'ara', tarih: Gun(2026, 12, 24)));
      await mim(tester);
      await tester.tap(find.text('ara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zaman'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saat seç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tamam').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tamam').last);
      await tester.pumpAndSettle();
      expect(kontrol, findsOneWidget);
      expect(
        (await depo.hatirlatilacaklar()).single.an,
        const Gun(2026, 12, 24).saatte(const GunSaati(16, 0)),
      );
    });
  });
}
