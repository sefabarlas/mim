import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';

import '../yardimci/sahne.dart';

void main() {
  testWidgets('boş durum kısa ekranda taşmaz, uzun ekranda ortadadır', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await sahnele(
      tester,
      const Scaffold(
        body: AltEkran(
          cubuk: SizedBox(height: 56),
          bos: BosDurum(
            baslik: 'Biten iş yok',
            metin:
                'Tamamladığın görevler burada birikir, istersen geri alırsın.',
          ),
        ),
      ),
    );
    final orta = tester.getCenter(find.byType(BosDurum)).dy;
    expect(orta, closeTo(844 / 2, 60));
    for (final boyut in [const Size(844, 300), const Size(360, 300)]) {
      tester.view.physicalSize = boyut;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$boyut');
    }
  });
}
