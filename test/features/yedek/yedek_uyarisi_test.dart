import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/presentation/yedek_ekrani.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/sahte_yedek.dart';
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
  });
  tearDown(() => vt.close());

  Future<void> ekle(int sayi) async {
    for (var i = 0; i < sayi; i++) {
      await depo.ekle(Cozum(ad: 'iş $i'));
    }
  }

  Future<void> ac(WidgetTester tester, {double yazi = 1}) =>
      mimAc(tester, vt: vt, simdi: () => simdi, telefon: telefon, yazi: yazi);

  /// Uygulama kapanıp yeniden açılır.
  Future<void> yenidenAc(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await ac(tester);
  }

  final uyari = find.text('Yedek alınmıyor');

  testWidgets('üç açık görev birikince çıkar, Yedek’i açar', (tester) async {
    await ekle(3);
    await ac(tester);
    expect(uyari, findsOneWidget);
    expect(find.text('Yedeklerin duracağı klasör seçilmedi.'), findsOneWidget);
    await tester.tap(find.text('Klasör seç'));
    await tester.pumpAndSettle();
    expect(find.byType(YedekEkrani), findsOneWidget);
  });

  testWidgets('ikisinde çıkmaz; biten ve silinen sayılmaz', (tester) async {
    await ekle(4);
    await depo.tamamla('k1');
    await depo.sil('k2');
    await ac(tester);
    expect(uyari, findsNothing);
    await depo.ekle(const Cozum(ad: 'bir iş daha'));
    await tester.pumpAndSettle();
    expect(uyari, findsOneWidget);
  });

  testWidgets('kapatılınca bir daha gelmez', (tester) async {
    await ekle(3);
    await ac(tester);
    await tester.tap(find.byTooltip('Uyarıyı kapat'));
    await tester.pumpAndSettle();
    expect(uyari, findsNothing);
    expect(find.byType(YedekEkrani), findsNothing);
    await yenidenAc(tester);
    expect(uyari, findsNothing);
  });

  testWidgets('Yedek’e bakıp klasör seçilmediyse kalır', (tester) async {
    telefon.yedek.secilecek = null;
    await ekle(3);
    await ac(tester);
    await tester.tap(find.text('Klasör seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(uyari, findsOneWidget);
  });

  testWidgets('klasör seçilince bir daha gelmez', (tester) async {
    await ekle(3);
    await ac(tester);
    await tester.tap(find.text('Klasör seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Klasör'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(uyari, findsNothing);
    // Klasör sonradan silinse de bunu Yedek ekranı söyler.
    telefon.yedek.kopuk = true;
    await yenidenAc(tester);
    expect(uyari, findsNothing);
  });

  testWidgets('hatırlatma uyarısı önceliklidir, ikisi birlikte gelmez', (
    tester,
  ) async {
    telefon.ayarlar[Izin.pil] = false;
    await ekle(3);
    await ac(tester);
    expect(find.byType(UyariSeridi), findsOneWidget);
    expect(find.text('Hatırlatmalar geç gelebilir'), findsOneWidget);

    telefon.ayarlar[Izin.pil] = true;
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(find.byType(UyariSeridi), findsOneWidget);
    expect(uyari, findsOneWidget);
  });

  testWidgets('izinler okunurken görünüp kaybolmaz', (tester) async {
    final yavas = _YavasTelefon()..ayarlar[Izin.pil] = false;
    telefon = yavas;
    await ekle(3);
    await ac(tester);
    expect(find.byType(UyariSeridi), findsNothing);
    yavas.hazir.complete();
    await tester.pumpAndSettle();
    expect(find.text('Hatırlatmalar geç gelebilir'), findsOneWidget);
    expect(uyari, findsNothing);
  });

  testWidgets('iPhone’da çıkmaz', (tester) async {
    telefon = SahteTelefon(yedek: SahteYedekKlasoru(secilir: false));
    await ekle(3);
    await ac(tester);
    expect(find.byType(UyariSeridi), findsNothing);
  });

  testWidgets('günlük yedek kapalıysa çıkmaz', (tester) async {
    await AyarDeposu(vt).yaz(Ayar.gunlukYedek, acik: false);
    await ekle(3);
    await ac(tester);
    expect(uyari, findsNothing);
  });

  testWidgets('2 kat yazıda taşmaz, kapatma düğmesi en az 48', (tester) async {
    await ekle(3);
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    final dugme = tester.getSize(
      find.widgetWithIcon(IconButton, LucideIcons300.x),
    );
    expect(dugme.shortestSide, greaterThanOrEqualTo(48));
  });

  test('kapatıldığı bilgisi yedeğe girmez', () {
    expect(Ayar.yedekUyarisiKapandi.yedeklenir, isFalse);
    expect(
      AyarDeposu.yedeklenenler,
      isNot(contains(Ayar.yedekUyarisiKapandi.name)),
    );
  });
}

/// İzinleri [hazir] olunca okur.
class _YavasTelefon extends SahteTelefon {
  final hazir = Completer<void>();

  @override
  Future<Izinler> oku() async {
    await hazir.future;
    return await super.oku();
  }
}
