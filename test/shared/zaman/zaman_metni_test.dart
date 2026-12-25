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

  test('istenirse bugün de yazar', () {
    String metin(Gun tarih, GunSaati? saat) =>
        satirZamani(tarih, saat, bugun: bugun, bugunuYaz: true);

    expect(metin(bugun, const GunSaati(18, 30)), 'Bugün 18:30');
    expect(metin(bugun, null), 'Bugün');
    expect(metin(const Gun(2026, 12, 23), const GunSaati(18, 30)), 'Dün');
    expect(metin(const Gun(2026, 12, 25), null), 'Yarın');
  });

  test('300 günden uzak günün yılı yazar', () {
    const uzak = Gun(2028, 1, 1);
    expect(satirZamani(uzak, null, bugun: bugun), '1 Oca 2028');
    expect(
      satirZamani(const Gun(2025, 12, 1), null, bugun: bugun),
      '1 Ara 2025',
    );
    expect(uzunGun(uzak, bugun: bugun), '1 Ocak 2028 Cumartesi');
    expect(uzunGun(const Gun(2027, 1, 1), bugun: bugun), '1 Ocak Cuma');
    expect(cipZamani(uzak, null, bugun: bugun), 'Cmt, 1 Oca 2028');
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
          satirZamani(Gun(2027, ay, 9), null, bugun: Gun(2027, ay, 1)),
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

  test('kısa gün, ay ve gün adını kısaltır', () {
    expect(
      [for (var g = 21; g <= 27; g++) kisaGun(Gun(2026, 12, g))],
      [
        '21 Ara Pzt',
        '22 Ara Sal',
        '23 Ara Çar',
        '24 Ara Per',
        '25 Ara Cum',
        '26 Ara Cmt',
        '27 Ara Paz',
      ],
    );
  });

  test('çip, bugünü ve yarını adıyla, sonrasını günüyle yazar', () {
    String cip(Gun g, [GunSaati? s]) => cipZamani(g, s, bugun: bugun);

    expect(cip(bugun), 'Bugün');
    expect(cip(const Gun(2026, 12, 23), const GunSaati(22, 0)), 'Dün 22:00');
    expect(cip(bugun, const GunSaati(18, 30)), 'Bugün 18:30');
    expect(cip(const Gun(2026, 12, 25), const GunSaati(10, 30)), 'Yarın 10:30');
    expect(cip(const Gun(2026, 12, 28)), 'Pzt, 28 Ara');
    expect(
      cip(const Gun(2026, 12, 28), const GunSaati(9, 0)),
      'Pzt, 28 Ara 09:00',
    );
    expect(cip(const Gun(2027, 1, 1)), 'Cum, 1 Oca');
  });

  test('saat, okunuşuna uyan yönelme ekini alır', () {
    expect(
      [
        for (final (s, d) in const [
          (16, 5), (16, 0), (15, 0), (9, 30), (0, 0), (20, 0), (14, 20), //
          (8, 6), (8, 9), (13, 40), (13, 50), (10, 0), (11, 11), (7, 3),
        ])
          saateDogru(GunSaati(s, d)),
      ],
      [
        '16:05’e', '16:00’ya', '15:00’e', '09:30’a', '00:00’a', '20:00’ye', //
        '14:20’ye', '08:06’ya', '08:09’a', '13:40’a', '13:50’ye', '10:00’a',
        '11:11’e', '07:03’e',
      ],
    );
  });

  test('hatırlattığı saat okunuşa göre ek alır', () {
    const sayilar = {
      'de': [1, 2, 7, 8, 20, 50],
      'te': [3, 4, 5],
      'da': [0, 6, 9, 10, 30],
      'ta': [40],
    };
    String ek(int n) => sayilar.entries
        .firstWhere((e) => e.value.contains(n % 10 == 0 ? n : n % 10))
        .key;
    for (var saat = 0; saat < 24; saat++) {
      for (var dakika = 0; dakika < 60; dakika++) {
        final s = GunSaati(saat, dakika);
        expect(saatinde(s), '${s.metin}’${ek(dakika == 0 ? saat : dakika)}');
      }
    }
    expect(saatinde(const GunSaati(15, 0)), '15:00’te');
    expect(saatinde(const GunSaati(15, 10)), '15:10’da');
  });

  test('yedeğin günü: ayrılma hâli ve uzak yıl', () {
    const bugun = Gun(2026, 12, 24);
    expect(gundenItibaren(bugun, bugun: bugun), 'bugünden');
    expect(gundenItibaren(const Gun(2026, 12, 23), bugun: bugun), 'dünden');
    expect(
      gundenItibaren(const Gun(2026, 12, 22), bugun: bugun),
      '22 Aralık’tan',
    );
    expect(ayliGun(const Gun(2026, 12, 22), bugun: bugun), '22 Aralık');
    expect(ayliGun(const Gun(2025, 12, 22), bugun: bugun), '22 Aralık 2025');
  });

  test('eski günün işi hangi günden kaldığını söyler', () {
    expect(gundenBeri(const Gun(2026, 12, 23), bugun: bugun), 'Dünden kaldı');
    expect(
      [
        for (var ay = 1; ay <= 12; ay++)
          gundenBeri(Gun(2026, ay, 5), bugun: bugun),
      ],
      [
        '5 Ocak’tan kaldı',
        '5 Şubat’tan kaldı',
        '5 Mart’tan kaldı',
        '5 Nisan’dan kaldı',
        '5 Mayıs’tan kaldı',
        '5 Haziran’dan kaldı',
        '5 Temmuz’dan kaldı',
        '5 Ağustos’tan kaldı',
        '5 Eylül’den kaldı',
        '5 Ekim’den kaldı',
        '5 Kasım’dan kaldı',
        '5 Aralık’tan kaldı',
      ],
    );
  });
}
