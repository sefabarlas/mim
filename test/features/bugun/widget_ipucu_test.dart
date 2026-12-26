import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;

  setUp(() async {
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
    await ritimKapat(vt);
    // Yedek uyarısı araya girmesin.
    await AyarDeposu(vt).yaz(Ayar.yedekUyarisiKapandi, acik: true);
  });
  tearDown(() => vt.close());

  Future<void> ekle(int sayi, {Gun? tarih = const Gun(2026, 12, 24)}) async {
    for (var i = 0; i < sayi; i++) {
      await depo.ekle(Cozum(ad: 'iş $i', tarih: tarih));
    }
  }

  Future<void> ac(WidgetTester tester, {double yazi = 1}) =>
      mimAc(tester, vt: vt, simdi: () => simdi, telefon: telefon, yazi: yazi);

  Future<void> yenidenAc(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await ac(tester);
  }

  /// Telefonun penceresinden veya ana ekrandan dönülür.
  Future<void> don(WidgetTester tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  }

  final ipucu = find.text('Mim’i ana ekrana koy', skipOffstage: false);
  final dugme = find.text('Widget ekle', skipOffstage: false);
  final androidYolu = find.text(
    'Ana ekranda boş yere uzun bas, Widget’lardan Mim’i ekle.',
    skipOffstage: false,
  );
  final iphoneYolu = find.text(
    'Ana ekranda boş yere uzun bas, Düzenle’den Mim widget’ını ekle.',
    skipOffstage: false,
  );

  Future<void> bas(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('dört görevde yok, beşincide listenin sonunda çıkar', (
    tester,
  ) async {
    await ekle(4);
    await ac(tester);
    expect(ipucu, findsNothing);
    await ekle(1);
    await tester.pumpAndSettle();
    expect(ipucu, findsOneWidget);
    expect(
      tester.getTopLeft(ipucu).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byType(GorevSatiri, skipOffstage: false).last)
            .dy,
      ),
    );
  });

  testWidgets('widget varken çıkmaz; sonradan kaldırılınca da gelmez', (
    tester,
  ) async {
    telefon.hizli.widget = true;
    await ekle(5);
    await ac(tester);
    expect(ipucu, findsNothing);
    telefon.hizli.widget = false;
    await yenidenAc(tester);
    expect(ipucu, findsNothing);
  });

  testWidgets('Bugün boşken çıkmaz', (tester) async {
    await ekle(5, tarih: null);
    await ac(tester);
    expect(ipucu, findsNothing);
  });

  testWidgets('hatırlatma veya yedek uyarısı varken bekler', (tester) async {
    telefon.ayarlar[Izin.pil] = false;
    await ekle(5);
    await ac(tester);
    expect(find.text('Hatırlatmalar geç gelebilir'), findsOneWidget);
    expect(ipucu, findsNothing);
    telefon.ayarlar[Izin.pil] = true;
    await don(tester);
    expect(ipucu, findsOneWidget);

    await AyarDeposu(vt).yaz(Ayar.yedekUyarisiKapandi, acik: false);
    await tester.pumpAndSettle();
    expect(find.text('Yedek alınmıyor'), findsOneWidget);
    expect(ipucu, findsNothing);
  });

  testWidgets('çarpıdan sonra bir daha gelmez', (tester) async {
    await ekle(5);
    await ac(tester);
    await bas(tester, find.byTooltip('İpucunu kapat', skipOffstage: false));
    expect(ipucu, findsNothing);
    await yenidenAc(tester);
    expect(ipucu, findsNothing);
  });

  testWidgets('Android’de telefonun penceresini açar, eklenince kalkar', (
    tester,
  ) async {
    await ekle(5);
    await ac(tester);
    expect(androidYolu, findsNothing);
    await bas(tester, dugme);
    expect(telefon.hizli.eklemeIstegi, 1);
    telefon.hizli.widget = true;
    await don(tester);
    expect(ipucu, findsNothing);
  });

  testWidgets('eklenmediyse veya pencere yoksa yolu söyler', (tester) async {
    for (final eklenir in [true, false]) {
      telefon.hizli.eklenir = eklenir;
      if (eklenir) await ekle(5);
      await yenidenAc(tester);
      await bas(tester, dugme);
      await don(tester);
      expect(androidYolu, findsOneWidget);
      expect(dugme, findsNothing);
    }
  });

  testWidgets('iPhone’da düğme yok, yol yazar', (tester) async {
    await ekle(5);
    await ac(tester);
    expect(ipucu, findsOneWidget);
    expect(iphoneYolu, findsOneWidget);
    expect(dugme, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await ekle(5);
    await ac(tester, yazi: 2);
    await tester.scrollUntilVisible(
      dugme,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  test('kapatıldığı yedeğe girmez', () {
    expect(
      AyarDeposu.yedeklenenler,
      isNot(contains(Ayar.widgetIpucuKapandi.name)),
    );
  });
}
