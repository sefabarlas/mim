import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

void main() {
  testWidgets('yazıya Material’ın harf aralığı sızmaz', (tester) async {
    const stiller = {
      'govde': MimYazi.govde,
      'ikincil': MimYazi.ikincil,
      'etiket': MimYazi.etiket,
      'zaman': MimYazi.zaman,
      'bolum': MimYazi.bolum,
    };
    await tester.pumpWidget(
      MaterialApp(
        theme: MimTema.acik(),
        home: Scaffold(
          body: Column(
            children: [
              for (final MapEntry(:key, :value) in stiller.entries)
                Text(key, style: value),
              TextField(
                controller: TextEditingController(text: 'alan'),
                style: MimYazi.govde,
              ),
            ],
          ),
        ),
      ),
    );
    for (final ad in stiller.keys) {
      final yazi = tester.widget<RichText>(
        find.descendant(of: find.text(ad), matching: find.byType(RichText)),
      );
      expect(yazi.text.style!.letterSpacing, 0, reason: ad);
    }
    final alan = tester.widget<EditableText>(find.byType(EditableText));
    expect(alan.style.letterSpacing, 0);
  });
}
