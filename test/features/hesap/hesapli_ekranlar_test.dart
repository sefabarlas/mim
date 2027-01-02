import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/bilesenler/duz_alan.dart';
import 'package:mim/shared/bilesenler/ilerleme_cubugu.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ornek_veri.dart';
import '../../yardimci/sahte_ekran_hesabi.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

/// Hesabın öbür ekranlarda değiştirdikleri.
void main() {
  final simdi = DateTime(2026, 12, 24, 15, 5);
  const hesapsiz = 'Hesap gerekmez, görevlerin bu telefonda durur.';
  late Veritabani vt;
  late SahteTelefon telefon;
  late SahteEkranHesabi hesap;

  setUp(() async {
    vt = bellekVeritabani();
    telefon = SahteTelefon();
    hesap = SahteEkranHesabi();
    await ritimKapat(vt);
  });
  tearDown(() => vt.close());

  Future<void> ac(WidgetTester tester, [HesapBilgisi? bilgi]) async {
    if (bilgi != null) hesap.goster(bilgi);
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      ekler: [hesapSaglayici.overrideWithValue(hesap)],
    );
  }

  Future<void> bas(WidgetTester tester, Finder yer) async {
    await tester.ensureVisible(yer);
    await tester.pumpAndSettle();
    await tester.tap(yer);
    await tester.pumpAndSettle();
  }

  testWidgets('adı gizleme ayarı iPhone eklentisine de bırakılır', (
    tester,
  ) async {
    await ac(tester, ornekGirilmis());
    final once = hesap.eklenti;
    await tester.runAsync(() => AyarDeposu(vt).yaz(Ayar.adiGizle, acik: true));
    await tester.pumpAndSettle();
    expect(hesap.eklenti, once + 1);
  });

  group('hiç görev yokken Bugün', () {
    testWidgets('girilmemişse nereden girileceğini söyler', (tester) async {
      await ac(tester);
      expect(
        find.text('$hesapsiz Hesabın varsa Ayarlar’dan gir.'),
        findsOneWidget,
      );
    });

    testWidgets('girilmişse hesap cümlesi yoktur', (tester) async {
      await ac(tester, ornekGirilmis());
      expect(find.text('Aklındakini buraya bırak'), findsOneWidget);
      expect(find.textContaining('Hesap gerekmez'), findsNothing);
    });

    testWidgets('görevler gelirken bekletir, yazmayı engellemez', (
      tester,
    ) async {
      await kontrolGorulsun(vt);
      await ac(tester, ornekGirilmis(hal: const Geliyor(0.4)));
      expect(find.text('Görevlerin geliyor'), findsOneWidget);
      expect(find.text('Beklerken yeni görev yazabilirsin.'), findsOneWidget);
      expect(find.text('Aklındakini buraya bırak'), findsNothing);
      expect(
        tester.widget<IlerlemeCubugu>(find.byType(IlerlemeCubugu)).oran,
        0.4,
      );

      await bas(tester, find.bySemanticsLabel('Görev ekle'));
      await tester.enterText(find.byType(TextField), 'bugün süt al');
      await tester.pump();
      await bas(tester, find.bySemanticsLabel('Kaydet'));
      await tester.tapAt(const Offset(200, 5));
      await tester.pumpAndSettle();
      expect(find.text('süt al'), findsOneWidget);
      expect(find.text('Görevlerin geliyor'), findsNothing);
    });

    testWidgets('gelen bir şey yoksa ilk açılışa döner', (tester) async {
      await ac(tester, ornekGirilmis(hal: const Geliyor()));
      expect(find.text('Görevlerin geliyor'), findsOneWidget);
      hesap.goster(ornekGirilmis());
      await tester.pumpAndSettle();
      expect(find.text('Aklındakini buraya bırak'), findsOneWidget);
    });
  });

  testWidgets('görevi olan telefonda Bugün değişmez', (tester) async {
    await testDeposu(
      vt,
      () => simdi,
    ).ekle(const Cozum(ad: 'raf', tarih: Gun(2026, 12, 24)));
    await ac(tester, ornekGirilmis(hal: const Geliyor()));
    expect(find.text('raf'), findsOneWidget);
    expect(find.text('Görevlerin geliyor'), findsNothing);
  });

  testWidgets('saatli iş gelir ve izin yoksa Bugün uyarır', (tester) async {
    telefon.ayarlar[Izin.bildirim] = false;
    await ac(tester, ornekGirilmis(hal: const Geliyor()));
    expect(find.text('Hatırlatmalar gelmiyor'), findsNothing);
    await testDeposu(vt, () => simdi).ekle(
      const Cozum(ad: 'ilaç', tarih: Gun(2026, 12, 25), saat: GunSaati(9, 0)),
    );
    hesap.goster(ornekGirilmis());
    await tester.pumpAndSettle();
    expect(find.text('Hatırlatmalar gelmiyor'), findsOneWidget);
    expect(find.text('Ayarı düzelt'), findsOneWidget);
  });

  group('yedek yüklemek', () {
    Future<void> sor(WidgetTester tester, HesapBilgisi bilgi) async {
      await kontrolGorulsun(vt);
      await ornekVeriYaz(vt);
      await ac(tester, bilgi);
      await tester.tap(find.text('Listeler'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      await bas(tester, find.text('Yedek'));
      await bas(tester, find.text('Şimdi yedekle'));
      await bas(tester, find.text('24 Aralık, 15:05').first);
    }

    testWidgets('girilmişken bütün telefonları değiştireceğini söyler', (
      tester,
    ) async {
      await sor(tester, ornekGirilmis());
      expect(
        find.textContaining(
          'Şu anki görevlerinin yerine bütün telefonlarında geçer.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('hesaptan çıkarılmışken yalnız bu telefonu değiştirir', (
      tester,
    ) async {
      await sor(tester, ornekGirilmis(hal: const Cikarildi()));
      expect(find.textContaining('bütün telefonlarında'), findsNothing);
      expect(
        find.textContaining('görevlerinin ve ayarlarının yerine geçer.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Ayarlar’a uğramadan açılan Yedek de hesabı bilir', (
    tester,
  ) async {
    await kontrolGorulsun(vt);
    await ornekVeriYaz(vt);
    await ac(tester, ornekGirilmis());
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
        .read(yonlendirmeSaglayici)
        .go('/yedek');
    await tester.pumpAndSettle();
    await bas(tester, find.text('Şimdi yedekle'));
    await bas(tester, find.text('24 Aralık, 15:05').first);
    expect(find.textContaining('bütün telefonlarında'), findsOneWidget);
  });

  group('not en çok 20.000 harf', () {
    final sinir = HarfSiniri(5);
    String yaz(String eski, String yeni) => sinir
        .formatEditUpdate(
          TextEditingValue(text: eski),
          TextEditingValue(
            text: yeni,
            selection: TextSelection.collapsed(offset: yeni.length),
          ),
        )
        .text;

    test('sınırda durur, fazlası yapıştırılmaz', () {
      expect(yaz('abcd', 'abcde'), 'abcde');
      expect(yaz('abcde', 'abcdef'), 'abcde');
      expect(yaz('ab', 'ab123456'), 'ab123');
      // Yarım emoji kalmaz.
      expect(yaz('abcd', 'abcd😀'), 'abcd');
    });

    test('daha uzun eski not kısaltılmaz ama uzatılamaz', () {
      expect(yaz('abcdefgh', 'abcdefg'), 'abcdefg');
      expect(yaz('abcdefgh', 'abXdefgh'), 'abXdefgh');
      expect(yaz('abcdefgh', 'abcdefghi'), 'abcdefgh');
    });

    TextEditingValue ekle(String eski, int bas, int son, String yeni) =>
        sinir.formatEditUpdate(
          TextEditingValue(
            text: eski,
            selection: TextSelection(baseOffset: bas, extentOffset: son),
          ),
          TextEditingValue(
            text: eski.replaceRange(bas, son, yeni),
            selection: TextSelection.collapsed(offset: bas + yeni.length),
          ),
        );

    test('araya yapıştırınca sığan girer, notun sonu silinmez', () {
      expect(ekle('abc', 0, 0, 'XYZW').text, 'XYabc');
      expect(ekle('abc', 0, 0, 'XYZW').selection.end, 2);
      expect(ekle('abc', 1, 1, 'aaaa').text, 'aaabc');
      expect(ekle('abcd', 0, 0, '😀').text, 'abcd');
      // Seçilenin yerine de sığan kadarı girer.
      expect(ekle('abcde', 1, 3, 'XYZW').text, 'aXYde');
      expect(ekle('abcdefgh', 1, 3, 'XYZW').text, 'aXYdefgh');
      // Benzer iki emoji ortadan bölünmez.
      expect(ekle('abc😀', 3, 5, '😁😁').text, 'abc😁');
    });

    testWidgets('uzun eski not olduğu gibi kaydedilir ve geri alınır', (
      tester,
    ) async {
      await kontrolGorulsun(vt);
      final g = await testDeposu(
        vt,
        () => simdi,
      ).ekle(const Cozum(ad: 'raf', tarih: Gun(2026, 12, 24)));
      final uzun = 'a' * 25000;
      Future<String?> not() async => (await (vt.select(
        vt.gorevler,
      )..where((t) => t.kimlik.equals(g.kimlik))).getSingle()).notMetni;
      await (vt.update(vt.gorevler)..where((t) => t.kimlik.equals(g.kimlik)))
          .write(GorevlerCompanion(notMetni: Value(uzun)));
      await ac(tester);
      await bas(tester, find.text('raf'));
      final alan = find.descendant(
        of: find.byWidgetPredicate((w) => w is DuzAlan && w.ad == 'Not'),
        matching: find.byType(TextField),
      );
      await tester.enterText(alan, 'a' * 15000);
      await tester.pump(const Duration(seconds: 2));
      expect(await not(), hasLength(15000));
      await tester.enterText(alan, uzun);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      expect(await not(), uzun);
    });

    testWidgets('görev ekranındaki alanda', (tester) async {
      await kontrolGorulsun(vt);
      final depo = testDeposu(vt, () => simdi);
      final g = await depo.ekle(
        const Cozum(ad: 'raf', tarih: Gun(2026, 12, 24)),
      );
      await ac(tester);
      await bas(tester, find.text('raf'));
      final alan = find.descendant(
        of: find.byWidgetPredicate((w) => w is DuzAlan && w.ad == 'Not'),
        matching: find.byType(TextField),
      );
      await tester.enterText(alan, 'a' * 20005);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      final kayit = await (vt.select(
        vt.gorevler,
      )..where((t) => t.kimlik.equals(g.kimlik))).getSingle();
      expect(kayit.notMetni, hasLength(20000));
    });
  });
}
