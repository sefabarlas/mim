import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../../yardimci/sahte_birlikte.dart';
import '../../yardimci/sahte_ekran_hesabi.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

const _bugun = Gun(2026, 12, 24);

/// Karşı tarafa giden yazının tamamı.
const davetYazisi =
    'Mim’de bir listeyi birlikte kullanalım. Bağlantı 24 saat geçerli:\n'
    'https://mim.ornek.test/davet/no#gizli';

/// Ekran okuyucunun gördüğüyle birlikte dener; düşse de kapatır.
void okunarak(String ad, Future<void> Function(WidgetTester) dene) =>
    testWidgets(ad, (tester) async {
      final okunan = tester.ensureSemantics();
      try {
        await dene(tester);
      } finally {
        okunan.dispose();
      }
    });

void main() {
  late DateTime simdi;
  late Veritabani vt;
  late SahteEkranHesabi hesap;
  late SahteBirlikte birlikte;
  late SahteTelefon telefon;

  /// "Ev" l1, "İş" l2; l1'de iki açık, bir biten iş.
  Future<void> doldur({bool ortak = false}) async {
    final listeler = testListeDeposu(vt, () => simdi);
    final gorevler = testDeposu(vt, () => simdi);
    await listeler.listeAc('Ev', Renk.cam);
    await listeler.listeAc('İş', Renk.gok);
    for (final ad in ['süt al', 'kirayı yatır', 'bitmiş iş']) {
      await gorevler.ekle(Cozum(ad: ad, liste: 'l1', tarih: _bugun));
    }
    await gorevler.tamamla('k3');
    if (!ortak) return;
    await vt
        .into(vt.ortakliklar)
        .insert(const OrtakliklarCompanion(kisisel: Value('ben')));
    await vt
        .update(vt.listeler)
        .replace(
          (await (vt.select(
            vt.listeler,
          )..where((l) => l.kimlik.equals('l1'))).getSingle()).copyWith(
            ortak: true,
          ),
        );
    await (vt.update(vt.gorevler)..where((g) => g.liste.equals('l1'))).write(
      const GorevlerCompanion(ortak: Value(true)),
    );
  }

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 15, 5);
    vt = bellekVeritabani();
    hesap = SahteEkranHesabi(ornekGirilmis());
    birlikte = SahteBirlikte();
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
  });
  tearDown(() => vt.close());

  Future<void> ac(
    WidgetTester tester, {
    double yazi = 1,
    bool hesapli = true,
  }) => mimAc(
    tester,
    vt: vt,
    simdi: () => simdi,
    telefon: telefon,
    yazi: yazi,
    ekler: [
      if (hesapli) ...[
        hesapSaglayici.overrideWithValue(hesap),
        birlikteSaglayici.overrideWithValue(birlikte),
      ],
    ],
  );

  Future<void> bas(WidgetTester tester, String metin) async {
    await tester.ensureVisible(find.text(metin).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(metin).last);
    await tester.pumpAndSettle();
  }

  Future<void> listeAc(
    WidgetTester tester,
    String ad, {
    double yazi = 1,
    bool hesapli = true,
  }) async {
    await ac(tester, yazi: yazi, hesapli: hesapli);
    await bas(tester, 'Listeler');
    await bas(tester, ad);
  }

  final simge = find.byTooltip('Birlikte kullanım');
  Future<void> simgeyeBas(WidgetTester tester) async {
    await tester.tap(simge);
    await tester.pumpAndSettle();
  }

  FilledButton dolu(WidgetTester tester, String ad) =>
      tester.widget(find.widgetWithText(FilledButton, ad));

  const ayse = Birlikte('Ayşe', yeni: false, davetEden: true, adim: 'Sefa');

  group('iki kişi simgesi', () {
    testWidgets('hesapsız derlemede hiçbir yerde yoktur', (tester) async {
      await doldur();
      await listeAc(tester, 'Ev', hesapli: false);
      expect(simge, findsNothing);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      expect(find.text('Birlikte'), findsNothing);
    });

    testWidgets('girilmemişken önce giriş açar, girince kaldığı yerden sürer', (
      tester,
    ) async {
      await doldur();
      hesap.goster(const Girilmemis());
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      expect(find.text('Birlikte kullanmak için gir'), findsOneWidget);
      expect(birlikte.istenenler, isEmpty);

      await bas(tester, 'Google ile giriş yap');
      hesap.goster(ornekGirilmis());
      await tester.pumpAndSettle();
      expect(find.text('“Ev” listesini birlikte kullan'), findsOneWidget);
    });

    testWidgets('kişisel listede sayısıyla paylaşmayı sorar', (tester) async {
      await doldur();
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      expect(find.textContaining('bu listedeki 2 görevi görür'), findsOne);
    });

    testWidgets('davet beklerken her listeden bekleyen daveti açar', (
      tester,
    ) async {
      await doldur(ortak: true);
      birlikte.goster(DavetBekliyor(DateTime(2026, 12, 25, 14, 20)));
      await listeAc(tester, 'İş');
      await simgeyeBas(tester);
      expect(find.text('Davet bekliyor'), findsOneWidget);
      expect(find.textContaining('“Ev” listesine katılır'), findsOneWidget);
      expect(find.text('Yarın 14:20'), findsOneWidget);
    });

    testWidgets('ortak listede kişiyi açar', (tester) async {
      await doldur(ortak: true);
      birlikte.goster(ayse);
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      expect(find.text('Ayşe ile birlikte'), findsOneWidget);
      expect(find.text('Ortak listeler'), findsOneWidget);
      expect(find.text('2 görev'), findsOneWidget);
      expect(find.text('Sefa'), findsOneWidget);
    });

    testWidgets('birlikteyken ikinci liste için sorar ve paylaşır', (
      tester,
    ) async {
      await doldur(ortak: true);
      birlikte.goster(ayse);
      await listeAc(tester, 'İş');
      await simgeyeBas(tester);
      expect(find.text('“İş” listesi de ortak olsun mu?'), findsOneWidget);
      expect(
        find.textContaining('Bu listedeki görevler Ayşe ile ortak olur.'),
        findsOneWidget,
      );
      await bas(tester, 'Paylaş');
      expect(birlikte.istenenler, ['paylaş l2']);
      expect(find.text('Paylaş'), findsNothing);
    });
  });

  group('davet', () {
    testWidgets(
      'ad boşken gönderilmez, hazır olunca paylaşma penceresi açılır',
      (tester) async {
        await doldur();
        birlikte.sonra = DavetBekliyor(DateTime(2026, 12, 25, 15, 5));
        await listeAc(tester, 'Ev');
        await simgeyeBas(tester);
        const dugme = 'Davet bağlantısı gönder';
        expect(dolu(tester, dugme).onPressed, isNull);
        await tester.enterText(find.byType(TextField), '   ');
        await tester.pump();
        expect(dolu(tester, dugme).onPressed, isNull);
        await tester.enterText(find.byType(TextField), ' ${'a' * 50}');
        await tester.pump();
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          hasLength(40),
        );
        await tester.enterText(find.byType(TextField), ' Sefa ');
        await tester.pump();

        final bekle = Completer<void>();
        birlikte.is_ = () => bekle.future;
        await tester.tap(find.text(dugme));
        await tester.pump();
        expect(find.byType(DonenHalka), findsOneWidget);
        await tester.tap(find.byType(FilledButton), warnIfMissed: false);
        bekle.complete();
        await tester.pumpAndSettle();
        expect(birlikte.istenenler, ['davet et l1 Sefa']);
        expect(telefon.paylasim.metinler, [davetYazisi]);
        expect(find.text('Davet bekliyor'), findsOneWidget);
      },
    );

    testWidgets('bilinen ad yeniden yazılmaz; olmayınca nedeni yazar', (
      tester,
    ) async {
      await doldur();
      birlikte
        ..goster(const Yalniz(adim: 'Sefa'))
        ..is_ = () async => throw const Ulasilamadi(internetYok: true);
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      await bas(tester, 'Davet bağlantısı gönder');
      expect(find.text('Davet hazırlanamadı'), findsOneWidget);
      expect(
        find.text('İnternet yok. Bağlanınca yeniden dene.'),
        findsOneWidget,
      );
      expect(telefon.paylasim.metinler, isEmpty);
      birlikte.is_ = () async => throw const Ulasilamadi();
      await bas(tester, 'Davet bağlantısı gönder');
      expect(
        find.text('Mim’in sunucusuna ulaşılamadı. Biraz sonra yeniden dene.'),
        findsOneWidget,
      );
      expect(birlikte.istenenler, hasLength(2));
    });

    testWidgets('pencere açılamazsa söyler, hata bağlantıyı taşımaz', (
      tester,
    ) async {
      await doldur();
      telefon.paylasim.bozuk = true;
      birlikte.goster(DavetBekliyor(DateTime(2026, 12, 25, 14, 20)));
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      await bas(tester, 'Yeniden gönder');
      expect(find.textContaining('Paylaşma penceresi açılmadı'), findsOne);
      expect('${tester.takeException()}', isNot(contains('gizli')));
    });

    testWidgets('aynı bağlantı yeniden gider; süresi dolunca yenisi', (
      tester,
    ) async {
      await doldur();
      birlikte.goster(DavetBekliyor(DateTime(2026, 12, 24, 15, 6)));
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      await bas(tester, 'Yeniden gönder');
      expect(birlikte.istenenler, ['yeniden gönder']);

      simdi = DateTime(2026, 12, 24, 15, 7);
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(find.text('Davetin süresi doldu'), findsOneWidget);
      expect(find.text('Son geçerlilik'), findsNothing);
      await bas(tester, 'Yeni bağlantı gönder');
      expect(birlikte.istenenler.last, 'yenile');
      expect(telefon.paylasim.metinler, hasLength(2));
    });

    testWidgets('iptal listeye döndürür; olmazsa açık kalır', (tester) async {
      await doldur();
      birlikte
        ..goster(DavetBekliyor(DateTime(2026, 12, 25, 14, 20)))
        ..is_ = () async => throw const Ulasilamadi(internetYok: true);
      await listeAc(tester, 'Ev');
      await simgeyeBas(tester);
      await bas(tester, 'Daveti iptal et');
      expect(find.text('Davet iptal edilemedi'), findsOneWidget);
      birlikte
        ..is_ = (() async {})
        ..sonra = const Yalniz();
      await bas(tester, 'Daveti iptal et');
      expect(find.text('Davet iptal edildi'), findsOneWidget);
      expect(simge, findsOneWidget);
    });
  });

  group('kişi', () {
    Future<void> kisi(WidgetTester tester, [BirlikteBilgisi? b]) async {
      await doldur(ortak: true);
      birlikte.goster(b ?? ayse);
      await ac(tester);
      await bas(tester, 'Listeler');
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      await bas(tester, 'Birlikte');
    }

    testWidgets('liste ortaklıktan çıkar; internet yoksa neden yazar', (
      tester,
    ) async {
      await kisi(tester);
      await bas(tester, 'Ev');
      expect(find.text('“Ev” ortak olmaktan çıksın mı?'), findsOneWidget);
      expect(
        find.textContaining('Liste ve içindeki 2 görev iki telefonda da'),
        findsOneWidget,
      );
      await bas(tester, 'Vazgeç');
      expect(birlikte.istenenler, isEmpty);
      await bas(tester, 'Ev');
      await bas(tester, 'Ortaklıktan çıkar');
      expect(birlikte.istenenler, ['çıkar l1']);
      expect(find.text('Ortaklıktan çıkar'), findsNothing);
    });

    testWidgets('ad değişir', (tester) async {
      await kisi(tester);
      await bas(tester, 'Adın');
      await tester.enterText(find.byType(TextField), 'Sefa B');
      await tester.pump();
      await bas(tester, 'Kaydet');
      expect(birlikte.istenenler, ['ad Sefa B']);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('bırakma sorulur, olmazsa sayfa açık kalır', (tester) async {
      await kisi(tester);
      birlikte.is_ = () async => throw const Ulasilamadi(internetYok: true);
      await bas(tester, 'Birlikte kullanmayı bırak');
      expect(
        find.textContaining('1 ortak liste iki telefonda da kişisel'),
        findsOneWidget,
      );
      await bas(tester, 'Bırak');
      expect(find.text('Bırakılamadı'), findsOneWidget);
      birlikte
        ..is_ = (() async {})
        ..sonra = const Yalniz(adim: 'Sefa');
      await bas(tester, 'Bırak');
      expect(birlikte.istenenler, ['bırak', 'bırak']);
      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.text('Birlikte'), findsNothing);
    });

    testWidgets('açılamıyorsa yalnız bırakılır', (tester) async {
      await kisi(tester, const Acilamiyor());
      expect(find.text('Ortak listeler açılamadı'), findsOneWidget);
      expect(find.text('Adın'), findsNothing);
      expect(find.text('Birlikte kullanmayı bırak'), findsOneWidget);
    });
  });

  group('ortak işaret', () {
    Finder isaret() => find.bySemanticsLabel(RegExp('Ayşe ile birlikte'));

    okunarak('Bugün’de, aramada, görevde ve yazarken', (tester) async {
      await doldur(ortak: true);
      birlikte.goster(ayse);
      await ac(tester);
      expect(isaret(), findsNWidgets(2));
      await bas(tester, 'kirayı yatır');
      expect(isaret(), findsOneWidget);
      await bas(tester, 'Liste');
      expect(
        find.text('Ortak listeye taşıdığın görev iki telefonda da görünür.'),
        findsOneWidget,
      );
      expect(find.text('Ayşe ile birlikte'), findsOneWidget);
      await bas(tester, 'Listesiz');
      expect(isaret(), findsNothing);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await bas(tester, 'Listeler');
      expect(find.text('Ayşe ile birlikte'), findsOneWidget);
      await tester.tap(find.byTooltip('Ara'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'süt');
      await tester.pumpAndSettle();
      expect(isaret(), findsOneWidget);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await bas(tester, 'Ev');
      await tester.tap(find.byType(EkleDugmesi));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.bySemanticsLabel(RegExp('Ayşe ile birlikte')),
        ),
        findsOneWidget,
      );
    });

    okunarak('katılan yokken çıkmaz', (tester) async {
      await doldur(ortak: true);
      birlikte.goster(DavetBekliyor(DateTime(2026, 12, 25, 14, 20)));
      await ac(tester);
      expect(find.bySemanticsLabel(RegExp('birlikte')), findsNothing);
      await bas(tester, 'Listeler');
      expect(find.text('Davet bekliyor'), findsOneWidget);
    });

    testWidgets('bir günden uzun ulaşılamayınca söyler, eşitlenince kalkar', (
      tester,
    ) async {
      await doldur(ortak: true);
      birlikte.goster(ayse);
      Girilmis kopuk(DateTime? an) => Girilmis(
        hal: ornekGirilmis().hal,
        bekleyen: 0,
        girisler: const {Saglayici.google},
        telefonlar: const [],
        kopuk: an,
      );
      hesap.goster(kopuk(DateTime(2026, 12, 23, 16)));
      await listeAc(tester, 'Ev');
      expect(find.text('Ayşe ile birlikte'), findsOneWidget);
      hesap.goster(kopuk(DateTime(2026, 12, 23, 15)));
      await tester.pumpAndSettle();
      expect(find.text('Değişiklikler gitmiyor'), findsOneWidget);
      hesap.goster(kopuk(null));
      await tester.pumpAndSettle();
      expect(find.text('Ayşe ile birlikte'), findsOneWidget);
    });
  });

  group('ortak listeyi silme', () {
    Future<void> sayfa(WidgetTester tester, [BirlikteBilgisi? b]) async {
      await doldur(ortak: true);
      birlikte.goster(b ?? ayse);
      await listeAc(tester, 'Ev');
      await tester.tap(find.byTooltip('Listeyi düzenle'));
      await tester.pumpAndSettle();
      await bas(tester, 'Sil');
    }

    testWidgets('sorar; iki kez basınca tek istek gider', (tester) async {
      await sayfa(tester);
      expect(find.text('“Ev” iki telefondan da silinsin mi?'), findsOneWidget);
      expect(find.textContaining('İçindeki 2 görev silinmez'), findsOneWidget);
      final bekle = Completer<void>();
      birlikte.is_ = () => bekle.future;
      await tester.tap(find.text('Listeyi sil'));
      await tester.tap(find.text('Listeyi sil'));
      await tester.pump();
      await tester.tap(
        find.text('Yalnız ortaklıktan çıkar'),
        warnIfMissed: false,
      );
      bekle.complete();
      await tester.pumpAndSettle();
      expect(birlikte.istenenler, ['sil l1']);
      // Liste ekranı da kapanır.
      expect(simge, findsNothing);
    });

    testWidgets('yalnız ortaklıktan çıkarınca liste açık kalır', (
      tester,
    ) async {
      await sayfa(tester);
      await bas(tester, 'Yalnız ortaklıktan çıkar');
      expect(birlikte.istenenler, ['çıkar l1']);
      expect(simge, findsOneWidget);
      await tester.tap(find.byTooltip('Listeyi düzenle'));
      await tester.pumpAndSettle();
      await bas(tester, 'Sil');
      await bas(tester, 'Vazgeç');
      expect(birlikte.istenenler, hasLength(1));
    });

    testWidgets('hesaptan çıkılmışken de iki telefondan sorar', (tester) async {
      hesap.goster(const Girilmemis());
      await sayfa(tester, const Yalniz());
      expect(find.text('“Ev” iki telefondan da silinsin mi?'), findsOneWidget);
      await bas(tester, 'Yalnız ortaklıktan çıkar');
      expect(birlikte.istenenler, ['çıkar l1']);
    });

    testWidgets('katılan yokken iki telefondan söz etmez', (tester) async {
      await sayfa(tester, DavetBekliyor(DateTime(2026, 12, 25, 14, 20)));
      expect(find.text('“Ev” silinsin mi?'), findsOneWidget);
      expect(find.text('Yalnız ortaklıktan çıkar'), findsNothing);
      expect(find.textContaining('davet açık kalır'), findsOneWidget);
    });
  });

  group('haber', () {
    testWidgets('katılanı davet edene Bugün’de söyler, kapanır', (
      tester,
    ) async {
      await doldur(ortak: true);
      birlikte
        ..goster(const Birlikte('Ayşe', yeni: true, davetEden: true))
        ..sonra = ayse;
      await ac(tester);
      expect(find.text('Ayşe katıldı'), findsOneWidget);
      expect(
        find.textContaining('“Ev” listesini birlikte kullanıyorsunuz.'),
        findsOneWidget,
      );
      await bas(tester, 'Ayrıntıları gör');
      expect(find.text('Ortak listeler'), findsOneWidget);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Haberi kapat'));
      await tester.pumpAndSettle();
      expect(birlikte.istenenler, ['haberi kapat']);
      expect(find.text('Ayşe katıldı'), findsNothing);
    });

    testWidgets('bırakanı Bugün boşken de söyler', (tester) async {
      birlikte.goster(const Yalniz(ayrilan: 'Ayşe'));
      await ac(tester);
      expect(find.text('Ayşe birlikte kullanmayı bıraktı'), findsOneWidget);
      birlikte.goster(const Yalniz(ayrilan: ''));
      await tester.pumpAndSettle();
      expect(find.text('Birlikte kullanım bitti'), findsOneWidget);
    });

    testWidgets('katılanı listesinde karşılar, Bugün’de söylemez', (
      tester,
    ) async {
      await doldur(ortak: true);
      birlikte.goster(const Birlikte('Sefa', yeni: true));
      await listeAc(tester, 'Ev');
      expect(find.text('Sefa ile birliktesin'), findsOneWidget);
      await tester.tap(find.byTooltip('İpucunu kapat'));
      await tester.pumpAndSettle();
      expect(birlikte.istenenler, ['haberi kapat']);
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await bas(tester, 'Bugün');
      expect(find.text('Sefa katıldı'), findsNothing);
    });
  });

  testWidgets('hesabı silerken birlikte kullanımın biteceği yazar', (
    tester,
  ) async {
    birlikte.goster(ayse);
    await ac(tester);
    await bas(tester, 'Listeler');
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await bas(tester, 'Hesap');
    await bas(tester, 'Hesabı sil');
    expect(find.textContaining('Birlikte kullanım da biter'), findsOneWidget);
  });

  okunarak('2 kat yazı ve 40 harflik adla hiçbir ekran taşmaz', (tester) async {
    await doldur(ortak: true);
    final uzun = 'Abdurrahmangazi ${'u' * 24}';
    birlikte.goster(Birlikte(uzun, yeni: true, davetEden: true, adim: uzun));
    Future<void> denetle() async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await ac(tester, yazi: 2);
    await denetle();
    await bas(tester, 'Listeler');
    await denetle();
    await bas(tester, 'Ev');
    await denetle();
    await simgeyeBas(tester);
    await denetle();
    await tester.scrollUntilVisible(
      find.text('Birlikte kullanmayı bırak'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await bas(tester, 'Birlikte kullanmayı bırak');
    await denetle();
    await bas(tester, 'Vazgeç');
    birlikte.goster(DavetBekliyor(DateTime(2026, 12, 25, 14, 20)));
    await denetle();
    birlikte.goster(Yalniz(adim: uzun));
    await denetle();
    expect(find.text('“Ev” listesini birlikte kullan'), findsOneWidget);
  });
}
