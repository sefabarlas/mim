import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/uygulama.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../yardimci/hesap_telefonu.dart';
import '../yardimci/sahte_hesap.dart';
import '../yardimci/sahte_sunucu.dart';
import '../yardimci/sahte_telefon.dart';
import '../yardimci/uygulama.dart';

/// Ağa çıkılmak istenince sayar ve bağlantıyı vermez.
class _AgYok extends HttpOverrides {
  int istek = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    istek++;
    throw const SocketException('testte ağ yok');
  }
}

void main() {
  late DateTime an;
  late HesapTelefonu a;
  late HesapTelefonu b;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    an = DateTime(2026, 12, 28, 12);
    final sunucu = SahteSunucu(() => an);
    final drive = SahteDolap();
    a = HesapTelefonu(sunucu, (_) => drive, () => an, tohum: 1);
    b = HesapTelefonu(sunucu, (_) => drive, () => an, tohum: 2);
  });
  tearDown(() async {
    await a.kapat();
    await b.kapat();
  });

  ProviderContainer kapsayan(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MimUygulamasi)));

  Future<void> arkayaVeOne(WidgetTester tester) async {
    for (final h in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(h);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('girilmemişken hiçbir yerde ağa çıkılmaz', (tester) async {
    final eski = HttpOverrides.current;
    final ag = _AgYok();
    HttpOverrides.global = ag;
    addTearDown(() => HttpOverrides.global = eski);
    final vt = a.vt;
    await kontrolGorulsun(vt);
    final depo = testDeposu(vt, () => an);
    await mimAc(
      tester,
      vt: vt,
      simdi: () => an,
      ekler: [
        hesapAyariSaglayici.overrideWithValue((
          sunucu: Uri.parse('https://ornek.test'),
          google: (sunucu: 'web', iphone: null),
        )),
        kasaSaglayici.overrideWithValue(SahteKasa()),
        hesapKimligiSaglayici.overrideWithValue(SahteKimlik()),
      ],
    );
    final g = await depo.ekle(const Cozum(ad: 'süt'));
    await tester.pump(const Duration(seconds: 2));
    final l = await testListeDeposu(vt, () => an).listeAc('Ev', Renk.cam);
    final yollar = kapsayan(tester).read(yonlendirmeSaglayici);
    for (final yol in [
      '/yaklasan',
      '/gelen',
      '/listeler',
      '/gorev/${g.kimlik}',
      '/tamamlananlar',
      '/ara',
      '/ayarlar',
      '/ayarlar/bildirimler',
      '/ayarlar/gun',
      '/yedek',
      '/hesap',
      '/cop',
      '/haftalik',
      '/birlikte',
      '/liste/${l!.kimlik}',
      '/liste/${l.kimlik}/birlikte',
      '/davet',
      '/kontrol',
      '/',
    ]) {
      yollar.go(yol);
      await tester.pumpAndSettle();
    }
    await depo.sil(g.kimlik);
    await tester.pump(const Duration(seconds: 2));
    await arkayaVeOne(tester);
    an = an.add(const Duration(days: 1));
    await tester.pump(const Duration(minutes: 6));
    await tester.pumpAndSettle();
    expect(ag.istek, 0);
    expect(tester.takeException(), isNull);

    // Deneme gerçekten ağı izliyor.
    final hesap = kapsayan(tester).read(hesapSaglayici)!;
    final sonuc = await tester.runAsync(() => hesap.gir(Saglayici.google));
    expect((sonuc! as Girilemedi).neden, GirisSorunu.baglanamadi);
    expect(ag.istek, 1);
  });

  testWidgets('Ayarlar’dan girince hesaptaki görevler gelir, çıkınca silinir', (
    tester,
  ) async {
    Future<void> gercek(Future<void> Function() yap) => tester.runAsync(yap);
    await gercek(() async {
      await kontrolGorulsun(a.vt);
      await b.gorevler.ekle(
        const Cozum(ad: 'Ayşe’yi ara', tarih: Gun(2026, 12, 28)),
      );
      expect(await b.hesap.gir(Saglayici.google), isA<Girdi>());
      await b.hesap.esitle();
    });
    await mimAc(
      tester,
      vt: a.vt,
      simdi: () => an,
      ekler: [hesapSaglayici.overrideWithValue(a.hesap)],
    );
    Future<void> bekle(Finder yer) async {
      for (var i = 0; i < 200 && yer.evaluate().isEmpty; i++) {
        await gercek(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      expect(yer, findsOneWidget);
    }

    final yollar = kapsayan(tester).read(yonlendirmeSaglayici)..go('/hesap');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google ile giriş yap'));
    await bekle(find.text('Eşitlendi'));
    expect(find.text('Bu telefon'), findsOneWidget);
    yollar.go('/');
    await bekle(find.text('Ayşe’yi ara'));

    yollar.go('/hesap');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bu telefondan sil'));
    await bekle(find.text('Google ile giriş yap'));
    await gercek(() async {
      expect(await a.adlar(), isEmpty);
      expect(await b.adlar(), ['Ayşe’yi ara']);
    });
  });

  testWidgets('gelen iş hatırlatmayı ve widget’ı kurar, biten kaldırır', (
    tester,
  ) async {
    // Şifreleme gerçek zamanda çalışır.
    Future<void> gercek(Future<void> Function() yap) => tester.runAsync(yap);
    late String is_;
    await gercek(() async {
      await ritimKapat(a.vt);
      await kontrolGorulsun(a.vt);
      is_ = (await b.gorevler.ekle(
        const Cozum(
          ad: 'Ayşe’yi ara',
          tarih: Gun(2026, 12, 28),
          saat: GunSaati(15, 0),
        ),
      )).kimlik;
      for (final t in [b, a]) {
        expect(await t.hesap.gir(Saglayici.google), isA<Girdi>());
      }
      await b.hesap.esitle();
    });

    /// Uygulamanın kendi eşitlemesinin [kosul]u sağlamasını bekler.
    Future<void> bekle(bool Function() kosul) async {
      for (var i = 0; i < 200 && !kosul(); i++) {
        await gercek(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(kosul(), isTrue);
      await tester.pumpAndSettle();
    }

    final telefon = SahteTelefon();
    await mimAc(
      tester,
      vt: a.vt,
      simdi: () => an,
      telefon: telefon,
      ekler: [hesapSaglayici.overrideWithValue(a.hesap)],
    );
    await bekle(() => telefon.kurulu.length == 3);
    expect(telefon.liste.first, 'Ayşe’yi ara 15:00');
    expect(telefon.hizli.adlar, ['Ayşe’yi ara']);
    expect(find.text('Ayşe’yi ara'), findsWidgets);

    await gercek(() async {
      an = an.add(const Duration(minutes: 1));
      await b.gorevler.tamamla(is_);
      await b.hesap.esitle();
    });
    await tester.pump(const Duration(minutes: 1));
    await bekle(() => telefon.kurulu.isEmpty);
    expect(telefon.hizli.adlar, isEmpty);
  });

  testWidgets('karşıdan gelen ortak iş hatırlatır; ortaklık bitince yenisi '
      'kurulur, eskisi kalmaz', (tester) async {
    Future<void> gercek(Future<void> Function() yap) => tester.runAsync(yap);
    late String ev;
    late String is_;
    Future<void> saatliEkle(String ad, int saat) async {
      is_ = (await b.gorevler.ekle(
        Cozum(
          ad: ad,
          tarih: const Gun(2026, 12, 28),
          saat: GunSaati(saat, 0),
          liste: ev,
        ),
      )).kimlik;
    }

    await gercek(() async {
      await ritimKapat(a.vt);
      await kontrolGorulsun(a.vt);
      b.kimlik.googleHesabi = 'ayse@ornek.test';
      for (final t in [b, a]) {
        expect(await t.hesap.gir(Saglayici.google), isA<Girdi>());
      }
      ev = (await b.listeler.listeAc('Ev', Renk.cam))!.kimlik;
      await saatliEkle('süt al', 15);
      final davet = await b.birlikte.davetEt(ev, ad: 'Ayşe');
      await a.birlikte.katil(
        DavetBaglantisi.oku(davet, sunucu: HesapTelefonu.davetAdresi)!,
        ad: 'Sefa',
      );
    });

    Future<void> bekle(bool Function() kosul) async {
      for (var i = 0; i < 200 && !kosul(); i++) {
        await gercek(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
      expect(kosul(), isTrue);
      await tester.pumpAndSettle();
    }

    final telefon = SahteTelefon();
    await mimAc(
      tester,
      vt: a.vt,
      simdi: () => an,
      telefon: telefon,
      ekler: [hesapSaglayici.overrideWithValue(a.hesap)],
    );
    await bekle(() => telefon.kurulu.length == 3);
    expect(telefon.liste.first, 'süt al 15:00');
    expect(telefon.hizli.adlar, ['süt al']);

    Future<void> sonra(Future<void> Function() yap) async {
      await gercek(() async {
        an = an.add(const Duration(minutes: 1));
        await yap();
        await b.hesap.esitle();
      });
      await tester.pump(const Duration(minutes: 1));
    }

    await sonra(() => b.gorevler.tamamla(is_));
    await bekle(() => telefon.kurulu.isEmpty);
    expect(telefon.hizli.adlar, isEmpty);

    await sonra(() => saatliEkle('ekmek al', 16));
    await bekle(() => telefon.kurulu.length == 3);
    await sonra(b.birlikte.birak);
    late String yeni;
    await gercek(() async {
      yeni = (await a.gorevler.hepsi().first)
          .singleWhere((g) => g.ad == 'ekmek al')
          .kimlik;
    });
    await bekle(() => telefon.kurulu.length == 3);
    expect(telefon.liste.toSet().first, startsWith('ekmek al'));
    expect(yeni, isNot(is_));
  });
}
