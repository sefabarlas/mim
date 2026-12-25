import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';

import '../yardimci/sahne.dart';

void main() {
  GorevSatiri satir({
    String? zaman = '18:30',
    void Function()? onHalka,
    void Function()? onBas,
    void Function()? onYarina,
  }) => GorevSatiri(
    ad: 'Market alışverişi',
    zaman: zaman,
    altGorev: '2/5',
    oncelik: Oncelik.yuksek,
    liste: 'Ev',
    etiketler: const [(ad: 'alışveriş', renk: Renk.cam)],
    onHalka: onHalka ?? () {},
    onBas: onBas ?? () {},
    onYarina: onYarina,
  );

  testWidgets('zaman solda, ad ortada, halka sağda durur', (tester) async {
    await sahnele(tester, satir());

    final zaman = tester.getRect(find.text('18:30'));
    final ad = tester.getRect(find.text('Market alışverişi'));
    final halka = tester.getRect(find.byType(GorevHalkasi));
    expect(zaman.left, 20);
    expect(ad.left, 86);
    expect(halka.center.dx, 358);
    expect(find.text('Yüksek'), findsOneWidget);
    expect(find.text('alışveriş'), findsOneWidget);
  });

  testWidgets('zaman verilmezse sütun açılmaz, boşsa yeri korunur', (
    tester,
  ) async {
    await sahnele(tester, satir(zaman: null));
    expect(tester.getRect(find.text('Market alışverişi')).left, 20);

    await sahnele(tester, satir(zaman: ''));
    expect(tester.getRect(find.text('Market alışverişi')).left, 86);
  });

  testWidgets('yazı 2 kat iken zaman adın üstüne çıkar ve hiçbir şey taşmaz', (
    tester,
  ) async {
    for (final genislik in [390.0, 320.0]) {
      await sahnele(tester, satir(), yazi: 2, genislik: genislik);

      final zaman = tester.getRect(find.text('18:30'));
      final ad = tester.getRect(find.text('Market alışverişi'));
      expect(zaman.bottom, lessThanOrEqualTo(ad.top));
      expect(ad.left, zaman.left);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('ara yazı boyutunda zaman sözcüğü bölünmez', (tester) async {
    await sahnele(tester, satir(zaman: 'Saatsiz'));
    final tekSatir = tester.getSize(find.text('Saatsiz')).height;

    await sahnele(tester, satir(zaman: 'Saatsiz'), yazi: 1.4);

    expect(
      tester.getSize(find.text('Saatsiz')).height,
      closeTo(tekSatir * 1.4, 1),
    );
  });

  testWidgets('satır ve halka ayrı ayrı dokunulur', (tester) async {
    final olan = <String>[];
    await sahnele(
      tester,
      satir(onHalka: () => olan.add('halka'), onBas: () => olan.add('satır')),
    );

    await tester.tap(find.text('Market alışverişi'));
    await tester.tap(find.byType(GorevHalkasi));

    expect(olan, ['satır', 'halka']);
  });

  testWidgets('ekran okuyucu zaman, ad, ayrıntı okur ve yarına alabilir', (
    tester,
  ) async {
    var yarina = 0;
    await sahnele(tester, satir(onYarina: () => yarina++));

    final dugum = tester.getSemantics(find.text('Market alışverişi'));
    expect(
      dugum.label,
      '18:30\nMarket alışverişi\nAlt görev 2/5\nYüksek\nEv\nalışveriş',
    );

    const eylem = CustomSemanticsAction(label: 'Yarına al');
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        nodeId: dugum.id,
        viewId: tester.view.viewId,
        arguments: CustomSemanticsAction.getIdentifier(eylem),
      ),
    );
    expect(yarina, 1);
  });
}
