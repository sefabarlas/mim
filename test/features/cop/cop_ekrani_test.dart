import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/cop/presentation/cop_ekrani.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/uygulama.dart';

void main() {
  final an = DateTime(2026, 12, 24, 15, 5);
  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late SahteTelefon telefon;

  setUp(() async {
    simdi = an;
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    telefon = SahteTelefon();
    await kontrolGorulsun(vt);
    await ritimKapat(vt);
  });
  tearDown(() => vt.close());

  Future<String> silinmis(String ad, int gunOnce) async {
    final g = await depo.ekle(
      Cozum(
        ad: ad,
        tarih: const Gun(2026, 12, 24),
        saat: const GunSaati(18, 0),
      ),
    );
    simdi = an.subtract(Duration(days: gunOnce));
    await depo.sil(g.kimlik);
    simdi = an;
    return g.kimlik;
  }

  Future<void> bas(WidgetTester tester, Finder nereye) async {
    await tester.tap(nereye);
    await tester.pumpAndSettle();
  }

  Future<void> ac(WidgetTester tester, {double yazi = 1}) async {
    await mimAc(
      tester,
      vt: vt,
      simdi: () => simdi,
      telefon: telefon,
      yazi: yazi,
    );
    await bas(tester, find.text('Listeler'));
    await tester.ensureVisible(find.text('Çöp kutusu'));
    await bas(tester, find.text('Çöp kutusu'));
    expect(find.byType(CopEkrani), findsOneWidget);
  }

  Future<List<String>> adlar() async => [
    for (final g in await vt.select(vt.gorevler).get()) g.ad,
  ];

  testWidgets('silinenleri kalan günleriyle gösterir', (tester) async {
    await silinmis('Spor salonunu ara', 18);
    await silinmis('Eski modemi iade et', 2);
    await ac(tester);
    expect(
      find.text(
        'Silinen görev 30 gün burada kalır, sonra kalıcı olarak '
        'silinir.',
      ),
      findsOneWidget,
    );
    expect(find.text('28 gün kaldı'), findsOneWidget);
    expect(find.text('12 gün kaldı'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Eski modemi iade et')).dy,
      lessThan(tester.getTopLeft(find.text('Spor salonunu ara')).dy),
    );
  });

  testWidgets('geri getirilen görev yerine ve hatırlatmasına döner; geri al '
      'çöpe geri koyar', (tester) async {
    await silinmis('Modemi iade et', 2);
    await ac(tester);
    expect(telefon.kurulu, isEmpty);

    await bas(tester, find.byTooltip('Geri getir: Modemi iade et'));
    expect(find.text('Geri getirildi: Modemi iade et'), findsOneWidget);
    expect(find.text('Çöp kutusu boş'), findsOneWidget);
    expect(telefon.liste.first, 'Modemi iade et 18:00');

    await bas(tester, find.text('Geri al'));
    expect(find.text('28 gün kaldı'), findsOneWidget);
    expect(telefon.kurulu, isEmpty);
  });

  testWidgets('boşaltma önce sorar; vazgeçince ve dışına dokununca silmez', (
    tester,
  ) async {
    await silinmis('a', 1);
    await silinmis('b', 2);
    await ac(tester);
    await bas(tester, find.text('Çöpü boşalt'));
    expect(find.text('2 görev kalıcı olarak silinsin mi?'), findsOneWidget);
    expect(
      find.text('Bu işlem geri alınamaz. Eski yedeklerde yine de bulunurlar.'),
      findsOneWidget,
    );
    await bas(tester, find.text('Vazgeç'));
    expect(await adlar(), ['a', 'b']);

    await bas(tester, find.text('Çöpü boşalt'));
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(await adlar(), ['a', 'b']);
  });

  testWidgets('kalıcı olarak silince çöp boşalır, duran görevler kalır', (
    tester,
  ) async {
    await depo.ekle(const Cozum(ad: 'duran'));
    await silinmis('a', 1);
    await ac(tester);
    await bas(tester, find.text('Çöpü boşalt'));
    expect(find.text('1 görev kalıcı olarak silinsin mi?'), findsOneWidget);
    await bas(tester, find.text('Kalıcı olarak sil'));
    expect(await adlar(), ['duran']);
    expect(find.text('Çöp kutusu boş'), findsOneWidget);
    expect(find.text('Çöpü boşalt'), findsNothing);
  });

  testWidgets('boşken ne işe yaradığını söyler', (tester) async {
    await ac(tester);
    expect(find.text('Çöp kutusu boş'), findsOneWidget);
    expect(find.text('Sildiğin görevler 30 gün burada kalır.'), findsOneWidget);
  });

  testWidgets('sayısı Listeler’de ve Ayarlar’da yazar', (tester) async {
    await silinmis('a', 1);
    await silinmis('b', 2);
    await mimAc(tester, vt: vt, simdi: () => simdi, telefon: telefon);
    await bas(tester, find.text('Listeler'));
    expect(find.bySemanticsLabel('Çöp kutusu\n2 görev'), findsOneWidget);
    await bas(tester, find.byTooltip('Ayarlar'));
    await tester.ensureVisible(find.text('Çöp kutusu'));
    expect(find.bySemanticsLabel('Çöp kutusu\n2'), findsOneWidget);
    await bas(tester, find.text('Çöp kutusu'));
    expect(find.byType(CopEkrani), findsOneWidget);
  });

  testWidgets('2 kat yazıda taşmaz', (tester) async {
    await silinmis('Çok uzun adlı, birkaç satıra inen bir görev adı', 1);
    await ac(tester, yazi: 2);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Çöpü boşalt'));
    await bas(tester, find.text('Çöpü boşalt'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('silinemezse söyler, görevler durur', (tester) async {
    await silinmis('a', 1);
    await ac(tester);
    await vt.customStatement(
      'CREATE TRIGGER dur BEFORE DELETE ON gorev '
      "BEGIN SELECT RAISE(ABORT, 'dur'); END",
    );
    await bas(tester, find.text('Çöpü boşalt'));
    await bas(tester, find.text('Kalıcı olarak sil'));
    expect(tester.takeException(), isNotNull);
    expect(find.text('Kaydedilemedi. Yeniden dene.'), findsOneWidget);
    expect(find.text('a'), findsOneWidget);
  });
}
