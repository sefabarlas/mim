import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/zaman/gun.dart';

void main() {
  test('tekrarın adı', () {
    for (final (t, metin) in <(Tekrar, String)>[
      (const GunlukTekrar(), 'Her gün'),
      (const GunlukTekrar(3), 'Her 3 gün'),
      (HaftalikTekrar.isGunu, 'Her iş günü'),
      (HaftalikTekrar.haftaSonu, 'Her hafta sonu'),
      (HaftalikTekrar(const [1]), 'Her pazartesi'),
      (HaftalikTekrar(const [1, 4]), 'Her pazartesi ve perşembe'),
      (HaftalikTekrar(const [1, 3, 5]), 'Her pazartesi, çarşamba ve cuma'),
      (HaftalikTekrar(const [5], 2), 'Her 2 hafta'),
      (HaftalikTekrar(const [1, 5], 2), 'Her 2 hafta, pazartesi ve cuma'),
      (const AylikTekrar(1), 'Her ay'),
      (const AylikTekrar(15, 3), 'Her 3 ay'),
      (const AylikTekrar.sonGun(), 'Ayın son günü'),
      (const AylikTekrar.sonGun(3), 'Her 3 ay, son gün'),
      (const YillikTekrar(1, 5), 'Her yıl'),
      (const YillikTekrar(1, 5, 2), 'Her 2 yıl'),
      (const BitinceTekrar(TekrarBirimi.gun, 3), 'Bitince 3 gün sonra'),
      (const BitinceTekrar(TekrarBirimi.yil), 'Bitince 1 yıl sonra'),
    ]) {
      expect(tekrarMetni(t), metin);
    }
  });

  test('ayın günü, okunuşa göre', () {
    expect(
      [
        for (final g in [1, 2, 3, 6, 9, 10, 20, 24, 30, 31]) ayinGunu(g),
      ],
      [
        'Ayın 1’i',
        'Ayın 2’si',
        'Ayın 3’ü',
        'Ayın 6’sı',
        'Ayın 9’u',
        'Ayın 10’u',
        'Ayın 20’si',
        'Ayın 24’ü',
        'Ayın 30’u',
        'Ayın 31’i',
      ],
    );
  });

  group('sıradaki günler', () {
    String gunler(List<String> isolar) =>
        gunDizisi([for (final i in isolar) Gun.coz(i)]);

    test('aynı ayın günleri birleşir', () {
      expect(
        gunler(['2026-12-24', '2026-12-27', '2026-12-30']),
        '24, 27, 30 Ara',
      );
    });

    test('ay değişince', () {
      expect(
        gunler(['2026-12-24', '2026-12-31', '2027-01-07']),
        '24, 31 Ara, 7 Oca',
      );
    });

    test('yıllar', () {
      expect(
        gunler(['2026-12-24', '2027-12-24', '2028-12-24']),
        '24 Ara 2026, 2027, 2028',
      );
      expect(
        gunler(['2027-02-28', '2028-02-29', '2029-02-28']),
        '28 Şub 2027, 29 Şub 2028, 28 Şub 2029',
      );
    });
  });
}
