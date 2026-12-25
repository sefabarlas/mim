import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/shared/bilesenler/eylem_cubugu.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/zaman/gun.dart';

import '../yardimci/sahne.dart';

void _hic() {}

/// iPhone'un en büyük erişilebilirlik boyutu yaklaşık 3,1 kattır.
const _boylar = [1.0, 1.35, 1.5, 2.0, 2.35, 2.76, 3.12];

void main() {
  /// Sözcüğü ortasından bölünen düğme yazıları.
  List<String> bolunenler(WidgetTester tester) => [
    for (final p in tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        matching: find.byType(RichText),
      ),
    ))
      if (p.getMinIntrinsicWidth(double.infinity) > p.size.width)
        p.text.toPlainText(),
  ];

  bool altAlta(WidgetTester tester, String ust, String alt) =>
      tester.getBottomLeft(find.text(ust)).dy <
      tester.getTopLeft(find.text(alt)).dy;

  const gelmedi = EylemCubugu(
    ad: 'Geldi',
    onBas: _hic,
    ikinciAd: 'Gelmedi',
    onIkinci: _hic,
  );
  const tamamla = EylemCubugu(
    ad: 'Tamamla',
    ikon: LucideIcons300.check,
    onBas: _hic,
    ikinciAd: 'Yarına al',
    onIkinci: _hic,
  );
  final zaman = ZamanSayfasi(
    tarih: const Gun(2026, 12, 24),
    saat: null,
    simdi: DateTime(2026, 12, 24, 15),
  );
  final blok = SiradakiIs(
    ust: '15:00’te hatırlattı',
    ad: 'Ayşe’yi ara',
    onTamamla: () async {},
    onBirSaat: _hic,
    onYarin: _hic,
    onBas: _hic,
  );

  for (final (ad, bilesen) in [
    ('Geldi ve Gelmedi', gelmedi),
    ('Yarına al ve Tamamla', tamamla),
    ('Tarihi kaldır ve Tamam', zaman),
    ('Sıradaki iş', blok),
  ]) {
    for (final genislik in [360.0, 390.0]) {
      testWidgets('$ad, $genislik: hiçbir boyda sözcük bölünmez', (
        tester,
      ) async {
        for (final yazi in _boylar) {
          await sahnele(tester, bilesen, yazi: yazi, genislik: genislik);
          expect(bolunenler(tester), isEmpty, reason: '$yazi kat');
          expect(tester.takeException(), isNull, reason: '$yazi kat');
        }
      });
    }
  }

  testWidgets('sığmayınca asıl düğme üstte, alt alta gelir', (tester) async {
    await sahnele(tester, gelmedi);
    expect(altAlta(tester, 'Geldi', 'Gelmedi'), isFalse);
    await sahnele(tester, gelmedi, yazi: 3.12);
    expect(altAlta(tester, 'Geldi', 'Gelmedi'), isTrue);

    await sahnele(tester, zaman);
    expect(altAlta(tester, 'Tamam', 'Tarihi kaldır'), isFalse);
    await sahnele(tester, zaman, yazi: 3.12);
    expect(altAlta(tester, 'Tamam', 'Tarihi kaldır'), isTrue);
  });
}
