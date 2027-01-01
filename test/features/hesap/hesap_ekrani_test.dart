import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_dugmesi.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/features/hesap/presentation/hesap_ekrani.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/bilesenler/ilerleme_cubugu.dart';

import '../../yardimci/sahte_ekran_hesabi.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  final iphone = TargetPlatformVariant.only(TargetPlatform.iOS);
  late Veritabani vt;
  late SahteEkranHesabi hesap;

  setUp(() async {
    vt = bellekVeritabani();
    hesap = SahteEkranHesabi();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> bas(WidgetTester tester, String metin) async {
    await tester.ensureVisible(find.text(metin).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(metin).last);
    await tester.pumpAndSettle();
  }

  /// Halka dönerken ekran durulmaz; geçişler bitene kadar ilerletir.
  Future<void> gecis(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> ayarlar(
    WidgetTester tester, {
    double yazi = 1,
    bool hareketAz = false,
  }) async {
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      yazi: yazi,
      hareketAz: hareketAz,
      ekler: [hesapSaglayici.overrideWithValue(hesap)],
    );
    await tester.tap(find.text('Listeler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
  }

  Future<void> ac(
    WidgetTester tester, {
    HesapBilgisi? bilgi,
    double yazi = 1,
    bool hareketAz = false,
  }) async {
    if (bilgi != null) hesap.goster(bilgi);
    await ayarlar(tester, yazi: yazi, hareketAz: hareketAz);
    await tester.scrollUntilVisible(
      find.text('Hesap'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await bas(tester, 'Hesap');
  }

  Finder satir(String ad) => find.widgetWithText(AyarSatiri, ad);
  void ayarlarda() {
    expect(find.byType(HesapEkrani), findsNothing);
    expect(find.byType(AyarlarEkrani), findsOneWidget);
  }

  group('Ayarlar’daki satır', () {
    testWidgets('Veri bölümünde, Yedek’in üstünde; hâli değiştikçe yenilenir', (
      tester,
    ) async {
      await ayarlar(tester);
      String? deger() => tester.widget<AyarSatiri>(satir('Hesap')).deger;
      expect(deger(), 'Giriş yap');
      expect(
        tester.getTopLeft(satir('Hesap')).dy,
        lessThan(tester.getTopLeft(satir('Yedek')).dy),
      );
      hesap.goster(
        ornekGirilmis(hal: const Bekliyor(3, internetYok: true), bekleyen: 3),
      );
      await tester.pumpAndSettle();
      expect(deger(), '3 bekliyor');
    });
  });

  group('Giriş', () {
    testWidgets('Android’de yalnız Google vardır', (tester) async {
      await ac(tester);
      expect(find.text('Görevlerin her telefonunda'), findsOneWidget);
      expect(find.text('Google ile giriş yap'), findsOneWidget);
      expect(find.text('Apple ile Giriş Yap'), findsNothing);
      expect(
        find.textContaining('Google, Mim’in kendi verisini Drive’ında'),
        findsOneWidget,
      );
      await bas(tester, 'Google ile giriş yap');
      expect(hesap.istenenler, ['gir google']);
    });

    testWidgets('iPhone’da önce Apple, sonra Google', (tester) async {
      await ac(tester);
      expect(
        tester.getTopLeft(find.text('Apple ile Giriş Yap')).dy,
        lessThan(tester.getTopLeft(find.text('Google ile giriş yap')).dy),
      );
      expect(
        find.textContaining('Bir gün Android’e geçebilirsen Google’ı seç.'),
        findsOneWidget,
      );
      await bas(tester, 'Apple ile Giriş Yap');
      expect(hesap.istenenler, ['gir apple']);
    }, variant: iphone);

    testWidgets('iki kez basınca tek giriş başlar; vazgeçince eski hâli', (
      tester,
    ) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester);
      await tester.tap(find.text('Google ile giriş yap'));
      await tester.tap(find.text('Google ile giriş yap'));
      await tester.pump();
      await tester.tap(find.byType(GirisDugmesi));
      await gecis(tester);
      expect(hesap.istenenler, ['gir google']);
      expect(find.text('Giriş yapılıyor'), findsOneWidget);

      pencere.complete(const Vazgecildi());
      await tester.pumpAndSettle();
      expect(find.text('Giriş yapılıyor'), findsNothing);
      expect(find.text('Eşitleme başlamadı'), findsNothing);
      await bas(tester, 'Google ile giriş yap');
      expect(hesap.istenenler, ['gir google', 'gir google']);
    });

    Finder dugme(Saglayici s) =>
        find.byWidgetPredicate((w) => w is GirisDugmesi && w.saglayici == s);
    Finder icinde(Saglayici s, Finder f) =>
        find.descendant(of: dugme(s), matching: f);
    double solukluk(WidgetTester tester, Saglayici s) =>
        tester.widget<Opacity>(icinde(s, find.byType(Opacity)).first).opacity;

    testWidgets(
      'sürerken halka basılan düğmede döner, öbürü solar, not kalır',
      (tester) async {
        final anlam = tester.ensureSemantics();
        final pencere = Completer<GirisSonucu>();
        hesap.giris = () => pencere.future;
        await ac(tester);
        final once = tester.getRect(dugme(Saglayici.apple));
        await tester.tap(find.text('Apple ile Giriş Yap'));
        await gecis(tester);
        expect(
          icinde(Saglayici.apple, find.text('Giriş yapılıyor')),
          findsOneWidget,
        );
        expect(
          icinde(Saglayici.apple, find.byType(DonenHalka)),
          findsOneWidget,
        );
        expect(find.text('Apple ile Giriş Yap'), findsNothing);
        expect(solukluk(tester, Saglayici.apple), 1);
        expect(find.text('Google ile giriş yap'), findsOneWidget);
        expect(solukluk(tester, Saglayici.google), 0.5);
        expect(find.textContaining('Bir gün Android’e'), findsOneWidget);
        expect(tester.getRect(dugme(Saglayici.apple)), once);
        expect(
          tester.getSemantics(find.text('Giriş yapılıyor')),
          isSemantics(
            label: 'Giriş yapılıyor',
            isLiveRegion: true,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );

        pencere.complete(const Vazgecildi());
        await tester.pumpAndSettle();
        expect(find.byType(DonenHalka), findsNothing);
        expect(find.text('Apple ile Giriş Yap'), findsOneWidget);
        expect(solukluk(tester, Saglayici.google), 1);
        anlam.dispose();
      },
      variant: iphone,
    );

    testWidgets('çıkıp dönünce halka yine basılan düğmededir', (tester) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester);
      await tester.tap(find.text('Apple ile Giriş Yap'));
      await tester.pump();
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesap').last);
      await gecis(tester);
      expect(
        icinde(Saglayici.apple, find.text('Giriş yapılıyor')),
        findsOneWidget,
      );
      expect(find.text('Google ile giriş yap'), findsOneWidget);
      pencere.complete(const Vazgecildi());
      await tester.pumpAndSettle();
    }, variant: iphone);

    testWidgets('büyük yazıda da giriş sürerken düğme boyu değişmez', (
      tester,
    ) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester, yazi: 2);
      await tester.ensureVisible(dugme(Saglayici.google));
      await tester.pumpAndSettle();
      final once = tester.getSize(dugme(Saglayici.google));
      await tester.tap(dugme(Saglayici.google));
      await gecis(tester);
      expect(find.text('Giriş yapılıyor'), findsOneWidget);
      expect(tester.getSize(dugme(Saglayici.google)), once);
      pencere.complete(const Vazgecildi());
      await tester.pumpAndSettle();
    });

    testWidgets('hareket azaltma açıksa halka dönmez', (tester) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester, hareketAz: true);
      await tester.tap(find.text('Google ile giriş yap'));
      // Dönseydi ekran hiç durulmaz, bu satır süre aşımına düşerdi.
      await tester.pumpAndSettle();
      expect(find.byType(DonenHalka), findsOneWidget);
      expect(find.text('Giriş yapılıyor'), findsOneWidget);
      pencere.complete(const Vazgecildi());
      await tester.pumpAndSettle();
    });

    testWidgets('olmayınca nedeni yazar, yeniden denenince kalkar', (
      tester,
    ) async {
      hesap.giris = () async => const Girilemedi(GirisSorunu.izinYok);
      await ac(tester);
      await bas(tester, 'Google ile giriş yap');
      expect(find.text('Eşitleme başlamadı'), findsOneWidget);
      expect(find.textContaining('Drive izni verilmedi.'), findsOneWidget);

      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await tester.tap(find.text('Google ile giriş yap'));
      await gecis(tester);
      expect(find.text('Eşitleme başlamadı'), findsNothing);
      pencere.complete(const Vazgecildi());
      await tester.pumpAndSettle();
    });

    testWidgets('beklenmeyen hatada ekran kilitli kalmaz', (tester) async {
      hesap.giris = () async => throw StateError('beklenmeyen');
      await ac(tester);
      await bas(tester, 'Google ile giriş yap');
      expect(tester.takeException(), isStateError);
      expect(
        find.text('Yapılamadı. Görevlerin olduğu gibi duruyor.'),
        findsOneWidget,
      );
      expect(find.text('Giriş yapılıyor'), findsNothing);
      await bas(tester, 'Google ile giriş yap');
      expect(tester.takeException(), isStateError);
      expect(hesap.istenenler, hasLength(2));
    });

    testWidgets('telefonda görev varsa önce sorar', (tester) async {
      hesap.giris = () async => const Birlesecek(23);
      await ac(tester);
      await bas(tester, 'Google ile giriş yap');
      expect(find.text('Görevlerin birleşecek'), findsOneWidget);
      expect(find.textContaining('Bu telefondaki 23 görev'), findsOneWidget);
      await bas(tester, 'Vazgeç');
      expect(hesap.istenenler, ['gir google', 'vazgec']);
      expect(find.byType(GirisEkrani), findsOneWidget);

      await bas(tester, 'Google ile giriş yap');
      hesap.giris = () async {
        hesap.goster(ornekGirilmis(hal: const Geliyor()));
        return const Girdi();
      };
      await bas(tester, 'Birleştir');
      expect(hesap.istenenler.last, 'tazele');
      expect(hesap.istenenler, contains('birlestir'));
      expect(find.text('Telefonların'), findsOneWidget);
      expect(find.byType(GirisEkrani), findsNothing);
    });

    testWidgets('sorarken geri dönülürse yarım giriş kalmaz', (tester) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester);
      await tester.tap(find.text('Google ile giriş yap'));
      await tester.pump();
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      pencere.complete(const Birlesecek(2));
      await tester.pumpAndSettle();
      expect(hesap.istenenler.last, 'vazgec');
      expect(find.text('Görevlerin birleşecek'), findsNothing);
    });

    testWidgets('soru açıkken geri tuşu vazgeçmektir', (tester) async {
      hesap.giris = () async => const Birlesecek(2);
      await ac(tester);
      await bas(tester, 'Google ile giriş yap');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Görevlerin birleşecek'), findsNothing);
      expect(hesap.istenenler, ['gir google', 'vazgec']);
      expect(find.byType(GirisEkrani), findsOneWidget);
    });

    testWidgets('sürerken çıkıp dönünce ikincisi başlamaz, nedeni söylenir', (
      tester,
    ) async {
      final pencere = Completer<GirisSonucu>();
      hesap.giris = () => pencere.future;
      await ac(tester);
      await tester.tap(find.text('Google ile giriş yap'));
      await tester.pump();
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesap').last);
      await gecis(tester);
      expect(find.text('Giriş yapılıyor'), findsOneWidget);
      await tester.tap(find.byType(GirisDugmesi));
      await tester.pump();
      expect(hesap.istenenler, ['gir google']);
      pencere.complete(const Girilemedi(GirisSorunu.kayitKapali));
      await tester.pumpAndSettle();
      expect(find.text('Giriş yapılıyor'), findsNothing);
      expect(find.text('Mim şu an yeni hesap açmıyor.'), findsOneWidget);
    });

    testWidgets('çıkarılmış telefon nedenini görür ve yeniden girebilir', (
      tester,
    ) async {
      await ac(tester, bilgi: ornekGirilmis(hal: const Cikarildi()));
      expect(find.text('Çıkış yapıldı'), findsOneWidget);
      expect(
        find.textContaining('Bu telefon hesaptan çıkarıldı.'),
        findsOneWidget,
      );
      expect(find.text('Telefonların'), findsNothing);
      await bas(tester, 'Google ile giriş yap');
      expect(hesap.istenenler, contains('gir google'));
    });
  });

  group('Hesap', () {
    testWidgets('durum, telefonlar ve girişler', (tester) async {
      await ac(tester, bilgi: ornekGirilmis());
      expect(hesap.istenenler, ['tazele']);
      expect(find.text('Eşitlendi'), findsOneWidget);
      expect(find.text('Bugün 14:20'), findsOneWidget);
      expect(find.text('Bu telefon'), findsOneWidget);
      expect(find.text('Son eşitleme dün 21:40'), findsOneWidget);
      expect(satir('Google'), findsOneWidget);
      expect(find.text('Bağlı'), findsOneWidget);
      expect(find.text('Google’ı da ekle'), findsNothing);
      expect(find.byType(IlerlemeCubugu), findsNothing);
      // Yalnız öbür telefona dokunulur.
      expect(tester.widget<AyarSatiri>(satir('iPhone')).onBas, isNotNull);
      for (final ad in ['Eşitlendi', 'Redmi Note 15', 'Google']) {
        expect(tester.widget<AyarSatiri>(satir(ad)).onBas, isNull);
      }
    });

    testWidgets('gönderirken ve gelirken çubuk ilerler', (tester) async {
      await ac(tester, bilgi: ornekGirilmis(hal: const Gidiyor(120, 340)));
      expect(find.text('340 görevden 120’si gönderildi'), findsOneWidget);
      double oran() =>
          tester.widget<IlerlemeCubugu>(find.byType(IlerlemeCubugu)).oran;
      expect(oran(), closeTo(120 / 340, 0.001));
      hesap.goster(ornekGirilmis(hal: const Geliyor(0.4)));
      await tester.pumpAndSettle();
      expect(oran(), 0.4);
      expect(find.text('Görevlerin geliyor'), findsOneWidget);
    });

    testWidgets('internet yokken açılması hata göstermez', (tester) async {
      hesap.is_ = () async => throw const Ulasilamadi(internetYok: true);
      await ac(
        tester,
        bilgi: ornekGirilmis(
          hal: const Bekliyor(3, internetYok: true),
          bekleyen: 3,
        ),
      );
      expect(find.text('3 değişiklik bekliyor'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('açık dururken internet dönünce telefonlar bir kez yenilenir', (
      tester,
    ) async {
      hesap.is_ = () async => throw const Ulasilamadi(internetYok: true);
      await ac(
        tester,
        bilgi: ornekGirilmis(
          hal: const Bekliyor(1, internetYok: true),
          bekleyen: 1,
        ),
      );
      expect(hesap.istenenler, ['tazele']);
      hesap
        ..is_ = (() async {})
        ..goster(ornekGirilmis());
      await tester.pumpAndSettle();
      expect(hesap.istenenler, ['tazele', 'tazele']);
      hesap.goster(ornekGirilmis(hal: Esitlendi(simdi)));
      await tester.pumpAndSettle();
      expect(hesap.istenenler, ['tazele', 'tazele']);
    });

    testWidgets('öbür telefon sorularak çıkarılır', (tester) async {
      await ac(tester, bilgi: ornekGirilmis());
      await bas(tester, 'iPhone');
      expect(find.text('iPhone hesaptan çıkarılsın mı?'), findsOneWidget);
      await bas(tester, 'Vazgeç');
      expect(hesap.istenenler, ['tazele']);
      await bas(tester, 'iPhone');
      await bas(tester, 'Telefonu çıkar');
      expect(hesap.istenenler.last, 'cikar c2');
    });

    testWidgets('Apple hesabına Google eklenir; olmazsa nedeni söylenir', (
      tester,
    ) async {
      hesap.giris = () async => const Girilemedi(GirisSorunu.kullaniliyor);
      await ac(tester, bilgi: ornekGirilmis(girisler: const {Saglayici.apple}));
      expect(satir('Apple'), findsOneWidget);
      await bas(tester, 'Google’ı da ekle');
      expect(hesap.istenenler.last, 'google ekle');
      expect(
        find.text('Bu Google hesabı başka bir Mim hesabında.'),
        findsOneWidget,
      );
      hesap.giris = () async => const Vazgecildi();
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      await bas(tester, 'Google’ı da ekle');
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('çıkış', () {
    testWidgets('her şey gönderildiyse görevlerin yerini sorar', (
      tester,
    ) async {
      await ac(tester, bilgi: ornekGirilmis());
      await bas(tester, 'Çıkış yap');
      expect(find.text('Çıkınca görevler ne olsun?'), findsOneWidget);
      expect(find.text('Yine de sil'), findsNothing);
      await bas(tester, 'Bu telefonda kalsın');
      expect(hesap.istenenler.last, 'cik');
      ayarlarda();
    });

    testWidgets('silerek çıkılır', (tester) async {
      await ac(tester, bilgi: ornekGirilmis());
      await bas(tester, 'Çıkış yap');
      await bas(tester, 'Bu telefondan sil');
      expect(hesap.istenenler.last, 'cik sil');
      ayarlarda();
    });

    testWidgets('gönderilmemiş varken kaybolacağını söyler', (tester) async {
      await ac(
        tester,
        // Hâl ne derse desin sayıya bakılır.
        bilgi: ornekGirilmis(hal: const Doldu(), bekleyen: 3),
      );
      await bas(tester, 'Çıkış yap');
      expect(find.text('3 değişiklik henüz gönderilmedi'), findsOneWidget);
      expect(find.text('Bu telefondan sil'), findsNothing);
      await bas(tester, 'Vazgeç');
      expect(hesap.istenenler, ['tazele']);
      await bas(tester, 'Çıkış yap');
      await bas(tester, 'Yine de sil');
      expect(hesap.istenenler.last, 'cik sil 3');
    });

    testWidgets('silinirken gönderilmemiş iş doğarsa yeniden sorar', (
      tester,
    ) async {
      await ac(tester, bilgi: ornekGirilmis());
      hesap.is_ = () async => throw const GonderilmemisVar(2);
      await bas(tester, 'Çıkış yap');
      await bas(tester, 'Bu telefondan sil');
      expect(find.text('2 değişiklik henüz gönderilmedi'), findsOneWidget);
      hesap.is_ = () async {};
      await bas(tester, 'Yine de sil');
      expect(hesap.istenenler.last, 'cik sil 2');
      ayarlarda();
    });

    testWidgets('silinirken ekrandan çıkılmışsa silinmediği söylenir', (
      tester,
    ) async {
      await ac(tester, bilgi: ornekGirilmis());
      final yanit = Completer<void>();
      hesap.is_ = () => yanit.future;
      await bas(tester, 'Çıkış yap');
      await bas(tester, 'Bu telefondan sil');
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      yanit.completeError(const GonderilmemisVar(1));
      await tester.pumpAndSettle();
      expect(
        find.text('Çıkış yapılmadı. 1 değişiklik henüz gönderilmedi.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('soru açıkken gönderilmemiş iş doğarsa silmeden uyarır', (
      tester,
    ) async {
      await ac(tester, bilgi: ornekGirilmis());
      await bas(tester, 'Çıkış yap');
      hesap.goster(ornekGirilmis(bekleyen: 1));
      await tester.pumpAndSettle();
      await bas(tester, 'Bu telefondan sil');
      expect(hesap.istenenler, ['tazele']);
      expect(find.text('1 değişiklik henüz gönderilmedi'), findsOneWidget);
      await bas(tester, 'Bu telefonda kalsın');
      expect(hesap.istenenler.last, 'cik');
    });
  });

  testWidgets('işin hatası ekrandan çıkılsa da söylenir', (tester) async {
    await ac(tester, bilgi: ornekGirilmis());
    final yanit = Completer<void>();
    hesap.is_ = () => yanit.future;
    await bas(tester, 'iPhone');
    await bas(tester, 'Telefonu çıkar');
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    ayarlarda();
    yanit.completeError(const Ulasilamadi());
    await tester.pumpAndSettle();
    expect(find.textContaining('sunucusuna ulaşılamadı'), findsOneWidget);
  });

  testWidgets('sorarken ekran solmaz, iş sürerken satır düğme kalır', (
    tester,
  ) async {
    bool acik(String ad) => tester
        .widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text(ad).first,
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        )
        .enabled;
    final yanit = Completer<void>();
    await ac(tester, bilgi: ornekGirilmis());
    hesap.is_ = () => yanit.future;
    await bas(tester, 'iPhone');
    expect(find.text('iPhone hesaptan çıkarılsın mı?'), findsOneWidget);
    expect(acik('Çıkış yap'), isTrue);
    await bas(tester, 'Telefonu çıkar');
    expect(acik('Çıkış yap'), isFalse);
    expect(tester.widget<AyarSatiri>(satir('iPhone')).onBas, isNotNull);
    yanit.complete();
    await tester.pumpAndSettle();
    expect(acik('Çıkış yap'), isTrue);
  });

  testWidgets('silinirken çıkıp dönünce ikinci kez silinmez', (tester) async {
    await ac(tester, bilgi: ornekGirilmis());
    final yanit = Completer<void>();
    hesap.is_ = () => yanit.future;
    await bas(tester, 'Hesabı sil');
    await bas(tester, 'Hesabı sil');
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await bas(tester, 'Hesap');
    await bas(tester, 'Hesabı sil');
    expect(find.text('Hesap silinsin mi?'), findsNothing);
    yanit.complete();
    await tester.pumpAndSettle();
    expect(hesap.istenenler.where((i) => i == 'hesap sil'), hasLength(1));
    expect(find.byType(GirisEkrani), findsOneWidget);
  });

  group('hesabı silmek', () {
    testWidgets('sorar, siler, Ayarlar’a döner', (tester) async {
      await ac(tester, bilgi: ornekGirilmis());
      await bas(tester, 'Hesabı sil');
      expect(find.text('Hesap silinsin mi?'), findsOneWidget);
      expect(find.text('Görevlerin telefonlarında kalır.'), findsOneWidget);
      await bas(tester, 'Hesabı sil');
      expect(hesap.istenenler.last, 'hesap sil');
      ayarlarda();
    });

    testWidgets('sunucuya ulaşılamazsa hesap durur', (tester) async {
      await ac(tester, bilgi: ornekGirilmis());
      hesap.is_ = () async => throw const Ulasilamadi();
      await bas(tester, 'Hesabı sil');
      await bas(tester, 'Hesabı sil');
      expect(
        find.text('Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.'),
        findsOneWidget,
      );
      expect(find.byType(HesapEkrani), findsOneWidget);
    });
  });

  group('anahtar bulunamayınca', () {
    final acilmadi = ornekGirilmis(hal: const Acilamadi(), bekleyen: 40);

    testWidgets('yeniden aranır; yine yoksa söyler', (tester) async {
      await ac(tester, bilgi: acilmadi);
      expect(find.text('Görevlerin açılamadı'), findsOneWidget);
      expect(find.text('Telefonların'), findsNothing);
      await bas(tester, 'Yeniden dene');
      expect(hesap.istenenler.last, 'anahtar ara');
      expect(
        find.text(
          'Anahtar yine bulunamadı. Eski telefonunda Mim’i açıp yeniden dene.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sıfırdan başlamak sorar', (tester) async {
      await ac(tester, bilgi: acilmadi);
      await bas(tester, 'Sıfırdan başla');
      expect(find.text('Hesaptaki görevler silinsin mi?'), findsOneWidget);
      await bas(tester, 'Vazgeç');
      expect(hesap.istenenler, ['tazele']);
      await bas(tester, 'Sıfırdan başla');
      await bas(tester, 'Sil ve sıfırdan başla');
      expect(hesap.istenenler.last, 'sifirla');
    });
  });

  testWidgets('bir iş sürerken ikincisi başlamaz', (tester) async {
    await ac(tester, bilgi: ornekGirilmis());
    final bitis = Completer<void>();
    hesap.is_ = () => bitis.future;
    await bas(tester, 'iPhone');
    await bas(tester, 'Telefonu çıkar');
    await bas(tester, 'Çıkış yap');
    expect(find.text('Çıkınca görevler ne olsun?'), findsNothing);
    bitis.complete();
    await tester.pumpAndSettle();
    await bas(tester, 'Çıkış yap');
    expect(find.text('Çıkınca görevler ne olsun?'), findsOneWidget);
  });

  for (final (ad, bilgi, dugme) in [
    ('birleşme', const Girilmemis(), 'Google ile giriş yap'),
    ('telefon', ornekGirilmis(), 'iPhone'),
    ('çıkış', ornekGirilmis(), 'Çıkış yap'),
    ('gönderilmemişle çıkış', ornekGirilmis(bekleyen: 3), 'Çıkış yap'),
    ('hesap silme', ornekGirilmis(), 'Hesabı sil'),
    ('sıfırlama', ornekGirilmis(hal: const Acilamadi()), 'Sıfırdan başla'),
  ]) {
    testWidgets(
      '$ad sorusu: 2 kat yazıda taşmaz, dokunulanlar 48’den küçük değil',
      (tester) async {
        final anlam = tester.ensureSemantics();
        hesap.giris = () async => const Birlesecek(23);
        await ac(tester, bilgi: bilgi, yazi: 2);
        await bas(tester, dugme);
        expect(find.text('Vazgeç'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await bas(tester, 'Vazgeç');
        anlam.dispose();
      },
    );
  }

  for (final (ad, bilgi) in [
    ('Giriş', const Girilmemis()),
    ('Çıkarılmış', ornekGirilmis(hal: const Cikarildi())),
    ('Hesap', ornekGirilmis(girisler: const {Saglayici.apple})),
    ('Açılamadı', ornekGirilmis(hal: const Acilamadi())),
  ]) {
    testWidgets(
      '$ad: 2 kat yazıda taşmaz, dokunulanlar 48’den küçük ve adsız değil',
      (tester) async {
        final anlam = tester.ensureSemantics();
        await ac(tester, bilgi: bilgi, yazi: 2);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        anlam.dispose();
      },
      variant: iphone,
    );
  }
}
