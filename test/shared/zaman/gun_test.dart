import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/zaman/gun.dart';

void main() {
  test('gün eklemek ay ve yıl sonunu, artık yılı geçer', () {
    expect(const Gun(2026, 12, 31).ekle(1).iso, '2027-01-01');
    expect(const Gun(2028, 2, 28).ekle(1).iso, '2028-02-29');
    expect(const Gun(2027, 2, 28).ekle(1).iso, '2027-03-01');
    expect(const Gun(2027, 1, 1).ekle(-1).iso, '2026-12-31');
    expect(const Gun(2026, 12, 24).ekle(0).iso, '2026-12-24');
  });

  test('yaz saatine geçilen günde de tam bir gün eklenir', () {
    // Avrupa'da 2026'nın saat değişimleri: 29 Mart ve 25 Ekim.
    expect(const Gun(2026, 3, 29).ekle(1).iso, '2026-03-30');
    expect(const Gun(2026, 10, 25).ekle(1).iso, '2026-10-26');
    expect(const Gun(2026, 1, 1).ekle(364).iso, '2026-12-31');
  });

  test('haftanın günü pazartesi 1, pazar 7', () {
    expect(const Gun(2026, 12, 24).haftaGunu, 4);
    expect(const Gun(2026, 12, 21).haftaGunu, DateTime.monday);
    expect(const Gun(2026, 12, 27).haftaGunu, DateTime.sunday);
  });

  test('andan yalnız gün alınır', () {
    expect(Gun.an(DateTime(2026, 12, 24, 23, 59)).iso, '2026-12-24');
    expect(Gun.an(DateTime(2026, 12, 25)).iso, '2026-12-25');
  });

  test('UTC an kabul edilmez, çünkü gün telefonun yerel günüdür', () {
    expect(() => Gun.an(DateTime.utc(2026, 12, 24)), throwsAssertionError);
  });

  test('iso yazılır ve geri okunur', () {
    expect(const Gun(2027, 1, 5).iso, '2027-01-05');
    expect(Gun.coz('2027-01-05'), const Gun(2027, 1, 5));
  });

  test('geçersiz tarih okunmaz', () {
    for (final metin in [
      '',
      '2026-2-3',
      '2026-02-30',
      '2026-13-01',
      '2026-12-24T10:00',
      '24.12.2026',
    ]) {
      expect(() => Gun.coz(metin), throwsFormatException, reason: metin);
    }
  });

  test('aynı gün eşittir, günler sıralanır', () {
    final a = Gun.coz('2026-12-24');
    expect(a, const Gun(2026, 12, 24));
    expect(a.hashCode, const Gun(2026, 12, 24).hashCode);
    expect(a, isNot(const Gun(2026, 12, 25)));

    final gunler = [
      const Gun(2027, 1, 1),
      const Gun(2026, 12, 24),
      const Gun(2026, 2, 28),
      const Gun(2026, 12, 3),
    ]..sort();
    expect(gunler.map((g) => g.iso), [
      '2026-02-28',
      '2026-12-03',
      '2026-12-24',
      '2027-01-01',
    ]);
  });

  test('iki gün arasındaki gün sayısı', () {
    expect(const Gun(2027, 1, 1).farki(const Gun(2026, 12, 24)), 8);
    expect(const Gun(2026, 12, 24).farki(const Gun(2027, 1, 1)), -8);
    expect(const Gun(2028, 3, 1).farki(const Gun(2028, 2, 28)), 2);
  });
}
