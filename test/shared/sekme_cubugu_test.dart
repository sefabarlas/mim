import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/bilesenler/sekme_cubugu.dart';

import '../yardimci/sahne.dart';

void main() {
  testWidgets('sekmeye ve + düğmesine basınca haber verir', (tester) async {
    final olan = <Object>[];
    await sahnele(
      tester,
      SekmeCubugu(secili: 0, onSec: olan.add, onEkle: () => olan.add('ekle')),
    );

    await tester.tap(find.text('Gelen'));
    await tester.tap(find.text('Bugün'));
    await tester.tap(find.byType(EkleDugmesi));

    expect(olan, [1, 0, 'ekle']);
  });

  testWidgets('rozet yalnız gelen görev varken görünür ve okunur', (
    tester,
  ) async {
    await sahnele(
      tester,
      SekmeCubugu(secili: 0, onSec: (_) {}, onEkle: () {}, gelenSayisi: 4),
    );
    expect(find.text('4'), findsOneWidget);
    expect(find.bySemanticsLabel('Gelen, 4 görev'), findsOneWidget);

    await sahnele(tester, SekmeCubugu(secili: 0, onSec: (_) {}, onEkle: () {}));
    expect(find.text('0'), findsNothing);
    expect(find.bySemanticsLabel('Gelen'), findsOneWidget);
  });

  testWidgets('seçili sekme ekran okuyucuya bildirilir', (tester) async {
    await sahnele(tester, SekmeCubugu(secili: 1, onSec: (_) {}, onEkle: () {}));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Gelen')),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Bugün')),
      isSemantics(isSelected: false),
    );
    expect(find.bySemanticsLabel('Görev ekle'), findsOneWidget);
  });

  testWidgets('henüz olmayan sekmeler gizlenebilir', (tester) async {
    await sahnele(
      tester,
      SekmeCubugu(
        secili: 0,
        onSec: (_) {},
        onEkle: () {},
        sekmeler: const [Sekme.bugun, Sekme.gelen],
      ),
    );

    expect(find.text('Gelen'), findsOneWidget);
    expect(find.text('Yaklaşan'), findsNothing);
    expect(find.text('Listeler'), findsNothing);
  });

  testWidgets('dar ekranda ve 2 kat yazıda taşmaz', (tester) async {
    await sahnele(
      tester,
      SekmeCubugu(secili: 0, onSec: (_) {}, onEkle: () {}, gelenSayisi: 128),
      yazi: 2,
      genislik: 320,
    );

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
