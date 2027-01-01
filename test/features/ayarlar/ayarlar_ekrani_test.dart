import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/hazirlik.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  late Veritabani vt;
  late SahteTelefon telefon;

  setUp(() async {
    vt = bellekVeritabani();
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<Tercihler> tercihler() => AyarDeposu(vt).oku();

  Future<void> bas(WidgetTester tester, String metin, [int sira = 0]) async {
    await tester.tap(find.text(metin).at(sira));
    await tester.pumpAndSettle();
  }

  Future<void> ac(WidgetTester tester, [String? satir, double yazi = 1]) async {
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      yazi: yazi,
    );
    await bas(tester, 'Listeler');
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    if (satir != null) await bas(tester, satir);
  }

  /// Satırdaki değer: "Saat" için "08:30".
  String? deger(WidgetTester tester, String ad, [int sira = 0]) => tester
      .widget<AyarSatiri>(find.widgetWithText(AyarSatiri, ad).at(sira))
      .deger;

  /// Telefonun saat seçicisinde saati yazar.
  Future<void> saatYaz(WidgetTester tester, int saat, int dakika) async {
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final alanlar = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(alanlar.first, '$saat');
    await tester.enterText(alanlar.last, '$dakika');
    await tester.tap(
      find
          .descendant(
            of: find.byType(TimePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
  }

  group('Ayarlar', () {
    testWidgets('hesapsız derlemede Hesap satırı ve ekranı yoktur', (
      tester,
    ) async {
      await ac(tester);
      expect(find.text('Hesap'), findsNothing);
      ProviderScope.containerOf(tester.element(find.byType(AyarlarEkrani)))
          .read(yonlendirmeSaglayici)
          .go('/hesap');
      await tester.pumpAndSettle();
      expect(find.byType(AyarlarEkrani), findsOneWidget);
    });

    testWidgets('Listeler’den açılır; bütün bölümler ve değerleri', (
      tester,
    ) async {
      await ac(tester);
      expect(find.byType(AyarlarEkrani), findsOneWidget);
      expect(
        [
          for (final a in tester.widgetList<AyarSatiri>(
            find.byType(AyarSatiri),
          ))
            [a.ad, ?a.deger].join(': '),
        ],
        [
          'Hatırlatma kontrolü: Hazır',
          'Günlük bildirimler',
          'Gün bölümleri',
          'Tema: Telefon ayarı',
          'Yedek: Klasör seç',
          'Çöp kutusu',
          'Lisanslar: Sürüm $surum',
        ],
      );
      expect(find.text('Veri'), findsOneWidget);
    });

    testWidgets('kontrol satırı kapalı ayarları sayar ve kontrolü açar', (
      tester,
    ) async {
      telefon.ayarlar[Izin.pil] = false;
      telefon.ayarlar[Izin.alarm] = false;
      await ac(tester);
      expect(deger(tester, 'Hatırlatma kontrolü'), '2 ayar kapalı');
      await bas(tester, 'Hatırlatma kontrolü');
      expect(find.byType(HatirlatmaKontrolu), findsOneWidget);
    });

    testWidgets('adı gizle açılıp kapanır', (tester) async {
      await ac(tester);
      expect(
        find.text(
          '“Bir hatırlatman var” yazar. '
          'Kilit ekranı widget’ı da adı göstermez.',
        ),
        findsOneWidget,
      );
      await bas(tester, 'Bildirimlerde adı gizle');
      expect((await tercihler()).adiGizle, isTrue);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      await bas(tester, 'Bildirimlerde adı gizle');
      expect((await tercihler()).adiGizle, isFalse);
    });

    testWidgets('lisanslarda yazı tipi ve ikonlar vardır', (tester) async {
      lisanslariEkle();
      addTearDown(LicenseRegistry.reset);
      final paketler = await tester.runAsync(
        () async => {
          await for (final l in LicenseRegistry.licenses) ...l.packages,
        },
      );
      expect(paketler, containsAll(['Onest']));
      await ac(tester);
      await tester.tap(find.text('Lisanslar'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text('Sürüm $surum'), findsOneWidget);
    });
  });

  test('sürüm pubspec.yaml ile aynıdır', () {
    final yazilan = RegExp(
      r'^version: (.+)\+',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(surum, yazilan);
  });

  group('Günlük bildirimler', () {
    testWidgets('üçü de açıktır ve saatleri yazar', (tester) async {
      await ac(tester, 'Günlük bildirimler');
      expect(
        [
          for (final s in tester.widgetList<Switch>(find.byType(Switch)))
            s.value,
        ],
        [true, true, true],
      );
      expect(
        (deger(tester, 'Saat'), deger(tester, 'Saat', 1)),
        ('08:30', '21:00'),
      );
      expect(deger(tester, 'Gün ve saat'), 'Pazar 19:00');
      expect(
        find.text('Gösterecek iş yoksa sabah özeti ve haftalık bakış gelmez.'),
        findsOneWidget,
      );
    });

    testWidgets('kapatılanın saati sorulmaz, bildirimi kalkar', (tester) async {
      await ac(tester, 'Günlük bildirimler');
      expect(telefon.liste, ['Aklında kalan bir şey var mı? 21:00']);
      await bas(tester, 'Akşam sorusu');
      expect((await tercihler()).aksamSorusu.acik, isFalse);
      expect(find.text('Saat'), findsOneWidget);
      expect(telefon.kurulu, isEmpty);

      await bas(tester, 'Sabah özeti');
      await bas(tester, 'Haftalık bakış');
      final t = await tercihler();
      expect((t.sabahOzeti.acik, t.haftalikBakis.acik), (false, false));
      expect(find.byType(AyarSatiri), findsNothing);
    });

    testWidgets('seçilen saat hemen geçerlidir', (tester) async {
      await ac(tester, 'Günlük bildirimler');
      await bas(tester, 'Saat', 1);
      await saatYaz(tester, 20, 15);
      expect((await tercihler()).aksamSorusu.saat, const GunSaati(20, 15));
      expect(deger(tester, 'Saat', 1), '20:15');
      expect(telefon.liste, ['Aklında kalan bir şey var mı? 20:15']);
    });

    testWidgets('haftalık bakışın günü ve saati', (tester) async {
      await ac(tester, 'Günlük bildirimler');
      await bas(tester, 'Gün ve saat');
      await bas(tester, 'Cuma');
      // Vazgeçilirse değişmez.
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect((await tercihler()).haftalikGun, DateTime.sunday);

      await bas(tester, 'Gün ve saat');
      await bas(tester, 'Cuma');
      await tester.tap(find.text('19:00').last);
      await tester.pumpAndSettle();
      await saatYaz(tester, 18, 0);
      await bas(tester, 'Tamam');
      final t = await tercihler();
      expect(
        (t.haftalikGun, t.haftalikBakis.saat),
        (DateTime.friday, const GunSaati(18, 0)),
      );
      expect(deger(tester, 'Gün ve saat'), 'Cuma 18:00');
    });

    testWidgets('bildirim izni kapalıysa söyler', (tester) async {
      telefon.ayarlar[Izin.bildirim] = false;
      await ac(tester, 'Günlük bildirimler');
      expect(find.text('Bildirimler kapalı'), findsOneWidget);
      await bas(tester, 'Ayarı düzelt');
      expect(find.byType(HatirlatmaKontrolu), findsOneWidget);
    });
  });

  testWidgets('gün bölümünün saati değişir', (tester) async {
    await ac(tester, 'Gün bölümleri');
    expect(
      [
        for (final b in ['Sabah', 'Öğlen', 'Akşam', 'Gece']) deger(tester, b),
      ],
      ['09:00', '12:30', '19:00', '22:00'],
    );
    await bas(tester, 'Akşam');
    await saatYaz(tester, 18, 15);
    expect((await tercihler()).bolumler.aksam, const GunSaati(18, 15));
    expect(deger(tester, 'Akşam'), '18:15');
  });

  group('Tema', () {
    Brightness parlaklik(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

    SystemUiOverlayStyle cubuk(WidgetTester tester) => tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        )
        .value;

    testWidgets('seçilen tema hemen gelir, telefonunkini dinlemez', (
      tester,
    ) async {
      await ac(tester);
      expect(parlaklik(tester), Brightness.light);
      expect(cubuk(tester).statusBarIconBrightness, Brightness.dark);

      await bas(tester, 'Tema');
      await bas(tester, 'Koyu');
      expect(deger(tester, 'Tema'), 'Koyu');
      expect(parlaklik(tester), Brightness.dark);
      expect(cubuk(tester).statusBarIconBrightness, Brightness.light);
      expect(cubuk(tester).statusBarBrightness, Brightness.dark);
      expect((await tercihler()).tema, TemaSecimi.koyu);
    });

    testWidgets('ilk karede kayıtlı tema vardır', (tester) async {
      await AyarDeposu(vt).temaYaz(TemaSecimi.koyu);
      final kap = ProviderContainer(
        overrides: [
          veritabaniSaglayici.overrideWithValue(vt),
          ...telefonla(telefon),
        ],
      );
      addTearDown(kap.dispose);
      await tester.runAsync(() => tercihleriBekle(kap));
      await tester.pumpWidget(
        UncontrolledProviderScope(container: kap, child: const MimUygulamasi()),
      );
      expect(parlaklik(tester), Brightness.dark);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('büyük yazıda taşma yok', (tester) async {
    telefon.ayarlar[Izin.bildirim] = false;
    await ac(tester, 'Günlük bildirimler', 2);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await bas(tester, 'Gün bölümleri');
    expect(tester.takeException(), isNull);
  });
}
