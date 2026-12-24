import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';

import '../yardimci/sahne.dart';

void main() {
  testWidgets('bölüm başlığı adı ve varsa sayıyı gösterir', (tester) async {
    await sahnele(tester, const BolumBasligi(ad: 'Geciken', sayi: 3));
    expect(find.text('Geciken'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Geciken')),
      isSemantics(isHeader: true),
    );

    await sahnele(tester, const BolumBasligi(ad: 'Yarın'));
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('boş durum başlık, metin ve eylemi gösterir', (tester) async {
    await sahnele(
      tester,
      const BosDurum(
        baslik: 'Aklındakini buraya bırak',
        metin: 'Zamanını da yazarsan vakti gelince üç kez hatırlatır.',
        mim: true,
        eylem: Text('İlk görevi yaz'),
      ),
    );

    expect(find.text('Aklındakini buraya bırak'), findsOneWidget);
    expect(
      find.text('Zamanını da yazarsan vakti gelince üç kez hatırlatır.'),
      findsOneWidget,
    );
    expect(find.text('İlk görevi yaz'), findsOneWidget);
  });
}
