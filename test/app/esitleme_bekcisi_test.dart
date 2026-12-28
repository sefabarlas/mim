import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/esitleme_bekcisi.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/telefon_hatasi.dart';

import '../yardimci/sahte_bekci_hesabi.dart';
import '../yardimci/uygulama.dart';

void main() {
  late DateTime an;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteBekciHesabi hesap;

  setUp(() {
    an = DateTime(2026, 12, 28, 12);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => an);
    hesap = SahteBekciHesabi();
  });
  tearDown(() => vt.close());

  Future<void> gec(WidgetTester tester, [int saniye = 0]) async {
    an = an.add(Duration(seconds: saniye));
    await tester.pump(Duration(seconds: saniye));
    // Süren iş, zaman ilerlemeden biter.
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<void> yaz(WidgetTester tester, String ad) async {
    hesap.gonderilecek = true;
    await depo.ekle(Cozum(ad: ad));
    await gec(tester);
  }

  void gonderildi() => hesap.gonderilecek = false;

  Future<void> arkaya(WidgetTester tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await gec(tester);
  }

  Future<void> one(WidgetTester tester) async {
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await gec(tester);
  }

  /// Bekçiyi açar; test bitince bekleyen sayaç bırakmadığı da denetlenir.
  void dene(
    String ad,
    Future<void> Function(WidgetTester tester) govde, {
    Hesap? Function()? hesapla,
  }) => testWidgets(ad, (tester) async {
    final kap = ProviderContainer(
      overrides: [
        saatSaglayici.overrideWithValue(() => an),
        veritabaniSaglayici.overrideWithValue(vt),
        hesapSaglayici.overrideWithValue(hesapla == null ? hesap : hesapla()),
      ],
    )..listen(esitlemeBekcisiSaglayici, (_, _) {});
    await gec(tester);
    try {
      await govde(tester);
    } finally {
      kap.dispose();
      if (tester.binding.lifecycleState == AppLifecycleState.paused) {
        await one(tester);
      }
    }
    await tester.pump();
  });

  dene('açılınca hemen, açık durdukça dakikada bir', (tester) async {
    expect(hesap.esitlemeler, 1);
    await gec(tester, 59);
    expect(hesap.esitlemeler, 1);
    await gec(tester, 1);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 60);
    expect(hesap.esitlemeler, 3);
  });

  dene('yazınca iki saniye sonra bir kez', (tester) async {
    hesap.esitlerken = () async => gonderildi();
    await yaz(tester, 'a');
    await gec(tester, 1);
    await yaz(tester, 'b');
    await gec(tester, 1);
    expect(hesap.esitlemeler, 1);
    await gec(tester, 1);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 10);
    expect(hesap.esitlemeler, 2);
  });

  dene('gönderilecek bir şey yoksa yazma eşitletmez', (tester) async {
    await yaz(tester, 'a');
    gonderildi();
    await gec(tester, 5);
    expect(hesap.esitlemeler, 1);
  });

  dene('eşitlerken yazılan da iki saniye sonra gider', (tester) async {
    final kapi = Completer<void>();
    hesap.esitlerken = () => kapi.future;
    await yaz(tester, 'a');
    await gec(tester, 2);
    expect(hesap.esitlemeler, 2);
    await yaz(tester, 'b');
    await gec(tester, 5);
    expect(hesap.esitlemeler, 2);
    hesap.esitlerken = () async => gonderildi();
    kapi.complete();
    await gec(tester);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 2);
    expect(hesap.esitlemeler, 3);
    await gec(tester, 10);
    expect(hesap.esitlemeler, 3);
  });

  dene('hiç gidemeyen değer eşitlemeyi döndürmez', (tester) async {
    // Sunucunun almadığı kadar uzun not hep bekler.
    await yaz(tester, 'uzun');
    await gec(tester, 2);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 50);
    expect(hesap.esitlemeler, 2);
  });

  dene('çıkarken beklemeden; arkadayken durur, dönünce hemen', (tester) async {
    await yaz(tester, 'a');
    expect(hesap.esitlemeler, 1);
    hesap.esitlerken = () async => gonderildi();
    await arkaya(tester);
    expect(hesap.esitlemeler, 2);
    await yaz(tester, 'arkada');
    await gec(tester, 600);
    expect(hesap.esitlemeler, 2);
    await one(tester);
    expect(hesap.esitlemeler, 3);
    await gec(tester, 60);
    expect(hesap.esitlemeler, 4);
  });

  dene('eşitlerken yazıp çıkınca o da gider', (tester) async {
    final kapi = Completer<void>();
    hesap.esitlerken = () => kapi.future;
    await gec(tester, 60);
    expect(hesap.esitlemeler, 2);
    await yaz(tester, 'a');
    await arkaya(tester);
    hesap.esitlerken = () async => gonderildi();
    kapi.complete();
    await gec(tester);
    expect(hesap.esitlemeler, 3);
  });

  dene('gönderilecek yoksa çıkarken eşitlemez', (tester) async {
    await arkaya(tester);
    expect(hesap.esitlemeler, 1);
  });

  dene('bildirim perdesi inip kalkınca eşitlemez', (tester) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await gec(tester);
    expect(hesap.esitlemeler, 1);
  });

  dene('olmayınca 5, 15, 60 ve 300 saniye sonra dener', (tester) async {
    hesap.son = const Olmadi();
    await gec(tester, 60);
    var sayi = 2;
    expect(hesap.esitlemeler, sayi);
    for (final s in [5, 15, 60, 300, 300]) {
      await gec(tester, s - 1);
      expect(hesap.esitlemeler, sayi, reason: '$s');
      await gec(tester, 1);
      expect(hesap.esitlemeler, ++sayi, reason: '$s');
    }
    hesap.son = const Bitti();
    await gec(tester, 300);
    expect(hesap.esitlemeler, ++sayi);
    hesap.son = const Olmadi();
    await gec(tester, 60);
    expect(hesap.esitlemeler, ++sayi);
    await gec(tester, 5);
    expect(hesap.esitlemeler, ++sayi);
  });

  dene('yazmak ve öne gelmek beklemeyi baştan başlatır', (tester) async {
    hesap.son = const Olmadi();
    await gec(tester, 60);
    await gec(tester, 5);
    await gec(tester, 15);
    expect(hesap.esitlemeler, 4);
    await yaz(tester, 'a');
    await gec(tester, 2);
    expect(hesap.esitlemeler, 5);
    await gec(tester, 5);
    expect(hesap.esitlemeler, 6);
    await gec(tester, 15);
    expect(hesap.esitlemeler, 7);
    gonderildi();
    await arkaya(tester);
    await one(tester);
    expect(hesap.esitlemeler, 8);
    await gec(tester, 5);
    expect(hesap.esitlemeler, 9);
  });

  dene('sunucu yavaşla derse o kadar bekler', (tester) async {
    hesap.son = const Olmadi(bekle: Duration(seconds: 90));
    await gec(tester, 60);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 89);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 1);
    expect(hesap.esitlemeler, 3);
  });

  dene('girince hemen; eşitlerken girilirse bitince', (tester) async {
    hesap.oturumAc();
    await gec(tester);
    expect(hesap.esitlemeler, 2);
    final kapi = Completer<void>();
    hesap
      ..esitlerken = (() => kapi.future)
      ..oturumAc();
    await gec(tester);
    hesap.oturumAc();
    await gec(tester);
    expect(hesap.esitlemeler, 3);
    kapi.complete();
    await gec(tester);
    expect(hesap.esitlemeler, 4);
  });

  dene('girmek beklemeyi baştan başlatır', (tester) async {
    hesap.son = const Olmadi();
    for (final s in [60, 5, 15]) {
      await gec(tester, s);
    }
    hesap.oturumAc();
    await gec(tester);
    expect(hesap.esitlemeler, 5);
    await gec(tester, 5);
    expect(hesap.esitlemeler, 6);
  });

  dene('kişiyi bekleyen hesap beş dakikada bir denenir', (tester) async {
    hesap.son = const Durdu();
    await gec(tester, 60);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 299);
    expect(hesap.esitlemeler, 2);
    await gec(tester, 1);
    expect(hesap.esitlemeler, 3);
    // Yazınca ve öne gelince beklenmez.
    await yaz(tester, 'a');
    await gec(tester, 2);
    expect(hesap.esitlemeler, 4);
    gonderildi();
    await arkaya(tester);
    await one(tester);
    expect(hesap.esitlemeler, 5);
  });

  dene('olmayan deneme sürerken yazılan beş dakika beklemez', (tester) async {
    hesap.son = const Olmadi();
    for (final s in [60, 5, 15, 60]) {
      await gec(tester, s);
    }
    final kapi = Completer<void>();
    hesap.esitlerken = () => kapi.future;
    await gec(tester, 300);
    expect(hesap.esitlemeler, 6);
    await yaz(tester, 'a');
    hesap.esitlerken = null;
    kapi.complete();
    await gec(tester);
    await gec(tester, 2);
    expect(hesap.esitlemeler, 7);
    await gec(tester, 5);
    expect(hesap.esitlemeler, 8);
  });

  testWidgets('arkadayken açılan Mim öne gelene kadar bir kez eşitler', (
    tester,
  ) async {
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    final kap = ProviderContainer(
      overrides: [
        saatSaglayici.overrideWithValue(() => an),
        veritabaniSaglayici.overrideWithValue(vt),
        hesapSaglayici.overrideWithValue(hesap),
      ],
    )..listen(esitlemeBekcisiSaglayici, (_, _) {});
    await gec(tester, 600);
    final arkada = hesap.esitlemeler;
    await one(tester);
    final onde = hesap.esitlemeler;
    kap.dispose();
    expect((arkada, onde), (1, 2));
  });

  dene('günde bir kez anahtara bakar', (tester) async {
    expect(hesap.bakislar, 1);
    await gec(tester, 120);
    await arkaya(tester);
    await one(tester);
    expect(hesap.bakislar, 1);
    an = DateTime(2026, 12, 29, 0, 1);
    await gec(tester, 60);
    expect(hesap.bakislar, 2);
  });

  dene('uzunca arkada kalıp açılınca anahtara yeniden bakar', (tester) async {
    // Öbür telefon “Mim’i bir kez aç” der; Mim bellekte duruyor olabilir.
    await arkaya(tester);
    an = an.add(const Duration(minutes: 9));
    await one(tester);
    expect(hesap.bakislar, 1);
    await arkaya(tester);
    an = an.add(const Duration(minutes: 1));
    await one(tester);
    expect(hesap.bakislar, 2);
  });

  dene('anahtar konamazsa sonraki açılışta yeniden bakar', (tester) async {
    hesap.anahtarYerinde = false;
    an = DateTime(2026, 12, 29, 0, 1);
    await gec(tester, 60);
    await gec(tester, 60);
    expect(hesap.bakislar, 2);
    await arkaya(tester);
    await one(tester);
    expect(hesap.bakislar, 3);
    // Konduysa ertesi güne kadar bakılmaz.
    hesap.anahtarYerinde = true;
    await arkaya(tester);
    await one(tester);
    expect(hesap.bakislar, 3);
    expect(tester.takeException(), isNull);
  });

  dene('internet yokken anahtara bakmaz, gelince bakar', (tester) async {
    an = DateTime(2026, 12, 29, 0, 1);
    hesap.son = const Olmadi();
    await gec(tester, 60);
    expect(hesap.bakislar, 1);
    hesap.son = const Bitti();
    await gec(tester, 5);
    expect(hesap.bakislar, 2);
  });

  dene('beklenmeyen hata bildirilir, eşitleme sürer', (tester) async {
    hesap.esitlerken = () => throw StateError('görev adı');
    await gec(tester, 60);
    final hata = tester.takeException();
    expect(hata, isA<TelefonHatasi>());
    expect('$hata', isNot(contains('görev adı')));
    hesap.esitlerken = null;
    await gec(tester, 5);
    expect(hesap.esitlemeler, 3);
  });

  dene('hesapsız derlemede hiçbir şey yapmaz', (tester) async {
    await yaz(tester, 'a');
    await arkaya(tester);
    await one(tester);
    await gec(tester, 60);
    expect(hesap.esitlemeler, 0);
  }, hesapla: () => null);
}
