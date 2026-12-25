import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';

void main() {
  test('örnek cümlelerin hepsi doğru çözülür', () {
    final satirlar = File('test/features/yazma/ornekler.csv')
        .readAsLinesSync()
        .skip(1)
        .map(_alanlar)
        .toList();
    expect(satirlar.length, greaterThanOrEqualTo(200));

    final hatalar = <String>[];
    for (final [yazilan, an, ...beklenen] in satirlar) {
      final c = coz(yazilan, simdi: DateTime.parse(an));
      final cikan = [
        c.ad,
        c.tarih?.iso ?? '',
        c.saat?.metin ?? '',
        c.etiketler.join(' '),
        c.oncelik.name,
        c.tekrar?.kod ?? '',
      ];
      if (cikan.join('|') != beklenen.join('|')) {
        hatalar.add('$yazilan ($an)\n  beklenen $beklenen\n  çıkan    $cikan');
      }
      for (final i in c.isaretler) {
        if (yazilan.substring(i.bas, i.son) != i.metin) {
          hatalar.add('$yazilan: işaret kaymış, ${i.metin}');
        }
      }
    }
    expect(hatalar, isEmpty, reason: hatalar.join('\n'));
  });
}

/// Virgül içeren alan çift tırnak içindedir.
List<String> _alanlar(String satir) => [
  for (final es in RegExp(
    '(?:^|,)(?:"((?:[^"]|"")*)"|([^,]*))',
  ).allMatches(satir))
    es[1]?.replaceAll('""', '"') ?? es[2]!,
];
