import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  test('saat iki haneli yazılır', () {
    expect(const GunSaati(15, 0).metin, '15:00');
    expect(const GunSaati(9, 5).metin, '09:05');
    expect(const GunSaati(0, 0).metin, '00:00');
  });

  test('aynı saat eşittir', () {
    // Sabit olmayan iki ayrı nesne.
    final saatler = [for (var i = 0; i < 2; i++) GunSaati(10 + i * 0, 30)];
    expect(saatler[0], saatler[1]);
    expect(saatler[0].hashCode, saatler[1].hashCode);
    expect(saatler[0], isNot(const GunSaati(10, 31)));
    expect(saatler[0], isNot(const GunSaati(11, 30)));
  });

  test('günde olmayan saat kurulamaz', () {
    expect(() => GunSaati(24, 0), throwsAssertionError);
    expect(() => GunSaati(12, 60), throwsAssertionError);
    expect(() => GunSaati(-1, 0), throwsAssertionError);
  });
}
