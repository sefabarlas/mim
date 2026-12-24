import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';

import '../yardimci/sahne.dart';

void main() {
  late List<String> olan;
  setUp(() => olan = []);

  SiradakiIs blok({Future<void> Function()? onTamamla}) => SiradakiIs(
    ust: '15:00’te hatırlattı',
    ad: 'Ayşe’yi ara',
    alt: 'Ev, fatura',
    bekliyor: true,
    onTamamla: onTamamla ?? () async => olan.add('tamamla'),
    onBirSaat: () => olan.add('1 saat'),
    onYarin: () => olan.add('yarın'),
    onBas: () => olan.add('aç'),
  );

  testWidgets('düğmeler ve blok kendi işini yapar', (tester) async {
    await sahnele(tester, blok());

    await tester.tap(find.text('1 saat'));
    await tester.tap(find.text('Yarın'));
    await tester.tap(find.text('Ayşe’yi ara'));

    expect(olan, ['1 saat', 'yarın', 'aç']);
  });

  testWidgets('Tamamla, 640 ms süren hareket bitince haber verir', (
    tester,
  ) async {
    await sahnele(tester, blok());

    await tester.tap(find.text('Tamamla'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 630));
    expect(olan, isEmpty);

    await tester.pump(const Duration(milliseconds: 20));
    expect(olan, ['tamamla']);
  });

  testWidgets('hareket azaltma açıkken Tamamla beklemez', (tester) async {
    await sahnele(tester, blok(), hareketAz: true);

    await tester.tap(find.text('Tamamla'));
    await tester.pump();

    expect(olan, ['tamamla']);
  });

  testWidgets('hareket sürerken hiçbir düğme ikinci kez çalışmaz', (
    tester,
  ) async {
    await sahnele(tester, blok());

    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Tamamla'));
    await tester.tap(find.text('1 saat'));
    await tester.tap(find.text('Yarın'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(seconds: 1));

    expect(olan, ['tamamla']);
  });

  testWidgets('hareket bitmeden ekrandan çıkılsa da görev tamamlanır', (
    tester,
  ) async {
    await sahnele(tester, blok());

    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(olan, ['tamamla']);
  });

  testWidgets('tamamlama başarısız olursa düğme yeniden çalışır', (
    tester,
  ) async {
    var deneme = 0;
    await sahnele(
      tester,
      blok(
        onTamamla: () async {
          deneme++;
          if (deneme == 1) throw StateError('yazılamadı');
        },
      ),
    );

    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump();
    expect(tester.takeException(), isStateError);

    await tester.tap(find.text('Tamamla'));
    await tester.pump(const Duration(milliseconds: 650));
    expect(deneme, 2);
  });

  testWidgets('yazı 2 kat iken halka gizlenir, düğmeler iner, taşma olmaz', (
    tester,
  ) async {
    await sahnele(tester, blok());
    expect(find.byType(SiradakiHalka), findsOneWidget);
    expect(
      tester.getCenter(find.text('Tamamla')).dy,
      tester.getCenter(find.text('Yarın')).dy,
    );

    for (final genislik in [390.0, 320.0]) {
      await sahnele(tester, blok(), yazi: 2, genislik: genislik);

      expect(find.byType(SiradakiHalka), findsNothing);
      final tamamla = tester.getRect(find.text('Tamamla'));
      final birSaat = tester.getRect(find.text('1 saat'));
      final yarin = tester.getRect(find.text('Yarın'));
      expect(tamamla.bottom, lessThan(birSaat.top));
      expect(birSaat.center.dy, yarin.center.dy);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('her düğmenin dokunma alanı en az 48', (tester) async {
    await sahnele(tester, blok());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
