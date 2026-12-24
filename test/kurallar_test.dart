import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// AGENTS.md içindeki, kaynağa bakarak denetlenebilen kurallar.
void main() {
  const tema = 'lib/shared/tema/mim_theme.dart';

  List<String> gecenler(RegExp desen, {required String haric}) => [
    for (final d in Directory('lib').listSync(recursive: true))
      if (d is File && d.path.endsWith('.dart') && d.path != haric)
        for (final (i, satir) in d.readAsLinesSync().indexed)
          if (!satir.trimLeft().startsWith('//') && desen.hasMatch(satir))
            '${d.path}:${i + 1}: ${satir.trim()}',
  ];

  test('tema, Mobil Sistem’in ürettiği dosyayla aynıdır', () {
    expect(
      File(tema).readAsStringSync(),
      File('design/sistem/mobil/flutter/mim_theme.dart.txt').readAsStringSync(),
    );
  });

  test('renk yalnız temadan gelir', () {
    expect(gecenler(RegExp(r'\bColor\(0x|\bColors\.'), haric: tema), isEmpty);
  });

  test('şu anki zaman yalnız saatSaglayici içinde okunur', () {
    expect(
      gecenler(RegExp(r'DateTime\.now'), haric: 'lib/app/saglayicilar.dart'),
      isEmpty,
    );
  });
}
