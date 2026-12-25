import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 14, 50);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> ekle(String ad, {GunSaati? saat = const GunSaati(15, 0)}) =>
      depo.ekle(Cozum(ad: ad, tarih: bugun, saat: saat));

  /// 14:50'de açılıp hatırlatmaları kurar, sonra saati ilerletir.
  Future<void> ac(
    WidgetTester tester, {
    DateTime? sonra,
    double yazi = 1,
  }) async {
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      yazi: yazi,
    );
    if (sonra == null) return;
    simdi = sonra;
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
  }

  final besGece = DateTime(2026, 12, 24, 15, 5);
  SiradakiIs blok(WidgetTester tester) =>
      tester.widget<SiradakiIs>(find.byType(SiradakiIs));
  HalkaDurumu halka(WidgetTester tester, String ad) => tester
      .widget<GorevHalkasi>(
        find.descendant(
          of: find.widgetWithText(GorevSatiri, ad),
          matching: find.byType(GorevHalkasi),
        ),
      )
      .durum;

  group('Bugün', () {
    testWidgets('hatırlatan görev bloğa çıkar', (tester) async {
      await ekle('eczane');
      await ac(tester, sonra: besGece);
      expect(blok(tester).ust, '15:00’te hatırlattı');
      expect(blok(tester).bekliyor, isTrue);
    });

    testWidgets('ikincisinden sonra onun saati yazar', (tester) async {
      await ekle('eczane');
      await ac(tester, sonra: DateTime(2026, 12, 24, 15, 12));
      expect(blok(tester).ust, '15:10’da hatırlattı');
    });

    testWidgets('bloğa sığmayan bekleyenin halkası safrandır', (tester) async {
      await ekle('eczane');
      await ekle('fırın');
      await ekle('kargo', saat: const GunSaati(18, 0));
      await ac(tester, sonra: besGece);
      final diger = blok(tester).ad == 'eczane' ? 'fırın' : 'eczane';
      expect(halka(tester, diger), HalkaDurumu.bekliyor);
      expect(halka(tester, 'kargo'), HalkaDurumu.bos);
    });
  });

  group('ayar uyarısı', () {
    testWidgets('bütün ayarlar açıkken yoktur', (tester) async {
      await ekle('eczane');
      await ac(tester);
      expect(find.byType(UyariSeridi), findsNothing);
    });

    for (final (izin, baslik) in const [
      (Izin.bildirim, 'Hatırlatmalar gelmiyor'),
      (Izin.alarm, 'Hatırlatmalar geç gelebilir'),
      (Izin.pil, 'Hatırlatmalar geç gelebilir'),
      (Izin.otomatikBaslatma, 'Hatırlatmalar gelmeyebilir'),
    ]) {
      testWidgets('${izin.name} kapalıysa görünür, kontrolü açar', (
        tester,
      ) async {
        telefon.ayarlar[izin] = false;
        await ekle('eczane');
        await ac(tester);
        expect(find.text(baslik), findsOneWidget);
        await tester.tap(find.text('Ayarı düzelt'));
        await tester.pumpAndSettle();
        expect(find.byType(HatirlatmaKontrolu), findsOneWidget);
      });
    }

    testWidgets('ayar açılıp dönülünce kalkar', (tester) async {
      telefon.ayarlar[Izin.pil] = false;
      await ekle('eczane');
      await ac(tester);
      expect(find.byType(UyariSeridi), findsOneWidget);
      telefon.ayarlar[Izin.pil] = true;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
      expect(find.byType(UyariSeridi), findsNothing);
    });

    testWidgets('kontrolü görmemiş ve saatli görevi olmayan uyarılmaz', (
      tester,
    ) async {
      await vt.delete(vt.ayarlar).go();
      telefon.ayarlar[Izin.pil] = false;
      await ekle('ekmek', saat: null);
      await ac(tester);
      expect(find.byType(UyariSeridi), findsNothing);
    });

    testWidgets('eski sürümden saatli görevi olan uyarılır', (tester) async {
      await vt.delete(vt.ayarlar).go();
      telefon.ayarlar[Izin.pil] = false;
      await ekle('eczane');
      await ac(tester);
      expect(find.byType(UyariSeridi), findsOneWidget);
      expect(find.byType(HatirlatmaKontrolu), findsNothing);
    });
  });

  group('hatırlatmayı anlatan cümleler', () {
    testWidgets('ilk açılış', (tester) async {
      await ac(tester);
      expect(
        find.text('Zamanını da yazarsan vakti gelince üç kez hatırlatır.'),
        findsOneWidget,
      );
    });

    testWidgets('Ne zaman? yalnız saat varken söyler', (tester) async {
      const cumle =
          'Zamanında, 10 dakika ve 1 saat sonra hatırlatır. '
          'Tamamlarsan durur.';
      await ekle('eczane');
      await ac(tester);
      await tester.tap(find.text('eczane'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zaman'));
      await tester.pumpAndSettle();
      expect(find.text(cumle), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Saati kaldır'));
      await tester.pumpAndSettle();
      expect(find.text(cumle), findsNothing);
    });

    testWidgets('Öncelik hatırlatmayı değiştirmez', (tester) async {
      await ac(tester);
      await tester.tap(find.byType(EkleDugmesi));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Öncelik ver'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Saatsiz görevlerin sırasını belirler. Hatırlatma sayısını '
          'değiştirmez.',
        ),
        findsOneWidget,
      );
    });
  });

  group('görev ekranı', () {
    Future<void> gorevAc(WidgetTester tester, {DateTime? sonra}) async {
      await ekle('eczane');
      await ac(tester, sonra: sonra ?? besGece);
      await tester.tap(find.text('eczane'));
      await tester.pumpAndSettle();
    }

    Future<DateTime?> an() async =>
        (await depo.hatirlatilacaklar()).singleOrNull?.an;

    testWidgets('bekleyen görevde erteleme önde durur', (tester) async {
      await gorevAc(tester);
      expect(find.text('15:00’te hatırlattı'), findsOneWidget);
      expect(
        find.text('Bir şey seçmezsen 15:10’da yeniden hatırlatır.'),
        findsOneWidget,
      );
      expect(find.text('1 saat sonra'), findsOneWidget);
      expect(find.text('16:05'), findsOneWidget);
      expect(find.text('Başka zaman'), findsOneWidget);
      expect(find.text('Yarına al'), findsNothing);
      expect(find.text('Tamamla'), findsOneWidget);
      // Tekrar, erteleme satırlarının altındadır.
      expect(
        tester.getTopLeft(find.text('Tekrar')).dy,
        greaterThan(tester.getBottomLeft(find.text('Başka zaman')).dy),
      );
    });

    testWidgets('1 saat sonra', (tester) async {
      await gorevAc(tester);
      await tester.tap(find.text('1 saat sonra'));
      await tester.pumpAndSettle();
      expect(await an(), DateTime(2026, 12, 24, 16, 5));
    });

    testWidgets('Yarın saati korur', (tester) async {
      await gorevAc(tester);
      await tester.tap(find.text('Yarın'));
      await tester.pumpAndSettle();
      expect(await an(), DateTime(2026, 12, 25, 15));
    });

    testWidgets('bir saat sonra olağan ekrana döner', (tester) async {
      await gorevAc(tester, sonra: DateTime(2026, 12, 24, 16, 1));
      expect(find.byType(UyariSeridi), findsNothing);
      expect(find.text('Yarına al'), findsOneWidget);
    });

    testWidgets('son bildirimden açılınca yeni zaman önerir', (tester) async {
      await ekle('eczane');
      await ac(tester, sonra: DateTime(2026, 12, 24, 16, 1));
      telefon.dokun((tur: BildirimTuru.gorev, gorev: 'k1', eylem: null));
      await tester.pumpAndSettle();
      expect(
        find.text('Bu son hatırlatmaydı. Yeni bir zaman seçebilirsin.'),
        findsOneWidget,
      );
      expect(find.text('1 saat sonra'), findsOneWidget);
    });

    group('tekrarlayan görevde', () {
      Future<void> gunluk(WidgetTester tester, DateTime sonra) async {
        await depo.ekle(
          const Cozum(
            ad: 'ilaç',
            tarih: bugun,
            saat: GunSaati(15, 0),
            tekrar: GunlukTekrar(),
          ),
        );
        await ac(tester, sonra: sonra);
        telefon.dokun((tur: BildirimTuru.gorev, gorev: 'k1', eylem: null));
        await tester.pumpAndSettle();
      }

      testWidgets('son hatırlatma bu seferindir', (tester) async {
        await gunluk(tester, DateTime(2026, 12, 24, 16, 1));
        expect(
          find.text(
            'Bu seferin son hatırlatmasıydı. Yeni bir zaman seçebilirsin.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('ertesi gün onun saati yazar', (tester) async {
        await gunluk(tester, DateTime(2026, 12, 25, 15, 1));
        expect(find.text('15:00’te hatırlattı'), findsOneWidget);
        expect(
          find.text('Bir şey seçmezsen 15:10’da yeniden hatırlatır.'),
          findsOneWidget,
        );
      });

      testWidgets('Başka zaman yalnız bu seferi kaydırır', (tester) async {
        await gunluk(tester, besGece);
        await tester.tap(find.text('Başka zaman'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hafta sonu'));
        await tester.pump();
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();
        final g = await vt.select(vt.gorevler).getSingle();
        expect((g.tarih, g.saat), (bugun.ekle(2), const GunSaati(15, 0)));
        expect((g.seriTarih, g.seriSaat), (bugun, const GunSaati(15, 0)));
      });
    });

    testWidgets('2 kat yazıda sığar', (tester) async {
      await ekle('eczane');
      telefon.ayarlar[Izin.pil] = false;
      await ac(tester, sonra: besGece, yazi: 2);
      expect(tester.takeException(), isNull);
      telefon.dokun((tur: BildirimTuru.gorev, gorev: 'k1', eylem: null));
      await tester.pumpAndSettle();
      expect(find.text('Tamamla').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
