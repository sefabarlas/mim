import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';

import '../yardimci/sahne.dart';

void main() {
  testWidgets('halkanın dokunma alanı en az 48 × 48', (tester) async {
    var basildi = 0;
    await sahnele(
      tester,
      GorevHalkasi(durum: HalkaDurumu.bos, onBas: () => basildi++),
    );

    final alan = tester.getRect(find.byType(GorevHalkasi));
    expect(alan.width, greaterThanOrEqualTo(48));
    expect(alan.height, greaterThanOrEqualTo(48));

    // Köşeye yakın dokunuş da sayılır, yalnız görünen halka değil.
    await tester.tapAt(alan.topLeft + const Offset(4, 4));
    expect(basildi, 1);
  });

  testWidgets('ekran okuyucu halkanın durumunu okur', (tester) async {
    for (final (durum, etiket, tamam) in [
      (HalkaDurumu.bos, 'Tamamla', false),
      (HalkaDurumu.bekliyor, 'Hatırlatma yanıt bekliyor, tamamla', false),
      (HalkaDurumu.tamam, 'Tamamlandı, geri al', true),
    ]) {
      await sahnele(tester, GorevHalkasi(durum: durum, onBas: () {}));

      expect(
        tester.getSemantics(find.byType(GorevHalkasi)),
        isSemantics(
          label: etiket,
          hasCheckedState: true,
          isChecked: tamam,
          hasTapAction: true,
        ),
      );
    }
  });

  for (final durum in HalkaDurumu.values) {
    testWidgets('ekran okuyucu halkayı kullanılabilir okur: ${durum.name}', (
      tester,
    ) async {
      await sahnele(tester, GorevHalkasi(durum: durum, onBas: () {}));
      final anlam = tester
          .getSemantics(find.bySemanticsLabel(durum.etiket))
          .flagsCollection;
      expect(anlam.isEnabled.toBoolOrNull(), isTrue);
    });
  }
}
