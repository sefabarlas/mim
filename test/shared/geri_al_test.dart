import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';

import '../yardimci/sahne.dart';

void main() {
  late int geriAlindi;
  setUp(() => geriAlindi = 0);

  Future<void> goster(
    WidgetTester tester, {
    bool ekranOkuyucu = false,
    double yazi = 1,
  }) async {
    await sahnele(
      tester,
      Scaffold(
        extendBody: true,
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => geriAlGoster(
              context,
              'Tamamlandı: Ayşe’yi ara',
              () async => geriAlindi++,
            ),
            child: const Text('göster'),
          ),
        ),
        bottomNavigationBar: SekmeCubugu(
          secili: 0,
          onSec: (_) {},
          onEkle: () {},
        ),
      ),
      ekranOkuyucu: ekranOkuyucu,
      yazi: yazi,
    );
    await tester.tap(find.text('göster'));
    await tester.pumpAndSettle();
  }

  final metin = find.text('Tamamlandı: Ayşe’yi ara');

  testWidgets('5 saniye sonra kendiliğinden kapanır', (tester) async {
    await goster(tester);
    expect(metin, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 4500));
    expect(metin, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(metin, findsNothing);
    expect(geriAlindi, 0);
  });

  testWidgets('ekran okuyucu açıkken 10 saniye durur', (tester) async {
    await goster(tester, ekranOkuyucu: true);

    await tester.pump(const Duration(seconds: 9));
    expect(metin, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(metin, findsNothing);
  });

  testWidgets('Geri al bir kez çalışır ve çubuğu kapatır', (tester) async {
    await goster(tester);

    await tester.tap(find.text('Geri al'));
    await tester.tap(find.text('Geri al'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(geriAlindi, 1);
    expect(metin, findsNothing);
  });

  testWidgets('sekme çubuğunun 12 üstünde, aynı genişliktedir', (tester) async {
    await goster(tester);

    final cubuk = tester.getRect(find.byType(GeriAlCubugu));
    expect(cubuk.left, 12);
    expect(cubuk.right, 378);
    expect(cubuk.bottom, 844 - 24 - 72 - 12);
  });

  testWidgets('yeni eylem öncekinin yerine geçer', (tester) async {
    await goster(tester);
    await tester.tap(find.text('göster'));
    await tester.pumpAndSettle();
    expect(metin, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 5100));
    await tester.pumpAndSettle();
    expect(metin, findsNothing);
  });

  testWidgets('yazı 2 kat iken taşmaz', (tester) async {
    await goster(tester, yazi: 2);
    expect(tester.takeException(), isNull);
  });
}
