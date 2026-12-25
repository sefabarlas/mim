import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/turkce.dart';

void main() {
  test('Türkçe kurallarıyla küçültür', () {
    expect(kucult('YARIN'), 'yarın');
    expect(kucult('İSTANBUL'), 'istanbul');
    expect(kucult('ÇĞÖŞÜ'), 'çğöşü');
    expect(kucult('Isı, İğne'), 'ısı, iğne');
  });

  test('uzunluk hiç değişmez, yoksa işaretler kayar', () {
    for (final s in ['İİİ yarın', 'ẞ ŉ ǰ', '👩‍👧 Yarın 🎂', 'ΑΣ', '']) {
      expect(kucult(s).length, s.length, reason: s);
    }
    expect(kucult('👩‍👧'), '👩‍👧');
  });

  test('işaretsiz hâli', () {
    expect(isaretsiz('ÇĞIİÖŞÜ çğıiöşü'), 'cgiiosu cgiiosu');
    expect(isaretsiz('Kâğıt 2’de'), 'kâgit 2’de');
  });

  test('Türk alfabesine göre sıralar, büyük küçük harfe bakmaz', () {
    expect(
      ['zam', 'şeker', 'Iğdır', 'sağlık', 'ev', 'çarşı', 'iş', 'Can', 'ev 2']
        ..sort(turkceSirala),
      ['Can', 'çarşı', 'ev', 'ev 2', 'Iğdır', 'iş', 'sağlık', 'şeker', 'zam'],
    );
  });
}
