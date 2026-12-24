import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/isaretli_denetleyici.dart';

void main() {
  const isaret = Color(0xFF112233);

  Future<List<(String, Color?, bool)>> parcalar(
    WidgetTester tester,
    IsaretliDenetleyici d,
  ) async {
    late TextSpan s;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          s = d.buildTextSpan(context: context, withComposing: true);
          return const SizedBox();
        },
      ),
    );
    return [
      for (final p in s.children!.cast<TextSpan>())
        (
          p.text!,
          p.style?.color,
          p.style?.decoration == TextDecoration.underline,
        ),
    ];
  }

  IsaretliDenetleyici kur() {
    final d = IsaretliDenetleyici(text: 'yarın kargo')
      ..isaretRengi = isaret
      ..isaretler = [(bas: 0, son: 5, tur: IsaretTuru.zaman, metin: 'yarın')];
    addTearDown(d.dispose);
    return d;
  }

  testWidgets('işaretli sözcük ayrı renktedir', (tester) async {
    expect(await parcalar(tester, kur()), [
      ('yarın', isaret, false),
      (' kargo', null, false),
    ]);
  });

  testWidgets('klavyenin yazmakta olduğu sözcüğün altı çizili kalır', (
    tester,
  ) async {
    final d = kur();
    d.value = d.value.copyWith(composing: const TextRange(start: 3, end: 8));
    expect(await parcalar(tester, d), [
      ('yar', isaret, false),
      ('ın', isaret, true),
      (' ka', null, true),
      ('rgo', null, false),
    ]);
  });

  testWidgets('metne uymayan eski işaret çizilmez', (tester) async {
    final d = kur()..text = 'kargo';
    expect(await parcalar(tester, d), [('kargo', null, false)]);
  });
}
