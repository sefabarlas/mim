import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

void main() {
  const bugun = Gun(2026, 12, 24);

  group('satır zamanı, bugün 24 Aralık 2026 iken', () {
    for (final (tarih, saat, beklenen) in const [
      (Gun(2026, 12, 23), null, 'Dün'),
      (Gun(2026, 12, 24), GunSaati(15, 0), '15:00'),
      (Gun(2026, 12, 24), null, 'Saatsiz'),
      (Gun(2026, 12, 25), GunSaati(10, 30), 'Yarın 10:30'),
      (Gun(2026, 12, 25), null, 'Yarın'),
      (Gun(2027, 1, 1), null, '1 Oca'),
      (Gun(2027, 1, 1), GunSaati(10, 30), '1 Oca 10:30'),
      // Geçmiş günde saatin önemi kalmaz.
      (Gun(2026, 12, 23), GunSaati(22, 0), 'Dün'),
      (Gun(2026, 12, 21), GunSaati(20, 10), '21 Ara'),
    ]) {
      test('${tarih.iso} ${saat?.metin ?? 'saatsiz'} → $beklenen', () {
        expect(satirZamani(tarih, saat, bugun: bugun), beklenen);
      });
    }
  });

  test('gün başlığı altında yalnız saat yazar', () {
    String metin(Gun tarih, GunSaati? saat) =>
        satirZamani(tarih, saat, bugun: bugun, gunBasligiVar: true);

    expect(metin(const Gun(2026, 12, 25), const GunSaati(10, 30)), '10:30');
    expect(metin(const Gun(2026, 12, 28), null), 'Saatsiz');
    expect(metin(const Gun(2026, 12, 23), const GunSaati(18, 20)), '18:20');
  });

  test('uzun gün, gün, ay ve haftanın gününü yazar', () {
    expect(uzunGun(bugun), '24 Aralık Perşembe');
    expect(uzunGun(const Gun(2027, 1, 1)), '1 Ocak Cuma');
  });

  test('bütün ay ve gün adları doğrudur', () {
    expect(
      [for (var ay = 1; ay <= 12; ay++) uzunGun(Gun(2026, ay, 1))],
      [
        '1 Ocak Perşembe',
        '1 Şubat Pazar',
        '1 Mart Pazar',
        '1 Nisan Çarşamba',
        '1 Mayıs Cuma',
        '1 Haziran Pazartesi',
        '1 Temmuz Çarşamba',
        '1 Ağustos Cumartesi',
        '1 Eylül Salı',
        '1 Ekim Perşembe',
        '1 Kasım Pazar',
        '1 Aralık Salı',
      ],
    );
    expect(
      [
        for (var ay = 1; ay <= 12; ay++)
          satirZamani(Gun(2027, ay, 9), null, bugun: bugun),
      ],
      [
        '9 Oca',
        '9 Şub',
        '9 Mar',
        '9 Nis',
        '9 May',
        '9 Haz',
        '9 Tem',
        '9 Ağu',
        '9 Eyl',
        '9 Eki',
        '9 Kas',
        '9 Ara',
      ],
    );
  });
}
