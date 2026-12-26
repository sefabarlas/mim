import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

void main() {
  // Perşembe akşamı.
  final simdi = DateTime(2026, 12, 24, 20);
  Cozum c(String metin, {bool sesli = false, Set<String> yoksay = const {}}) =>
      coz(metin, simdi: simdi, sesli: sesli, yoksay: yoksay);
  String ozet(Cozum c) => [
    c.tarih?.iso ?? '-',
    c.saat?.metin ?? '-',
    c.tekrar?.kod ?? '-',
    c.ad,
  ].join(' ');
  void ayni(Map<String, String> ornekler, {bool sesli = false}) {
    for (final MapEntry(:key, :value) in ornekler.entries) {
      expect(ozet(c(key, sesli: sesli)), value, reason: key);
    }
  }

  test('yazıyla söylenen, rakamla yazılanla aynı sonucu verir', () {
    const ciftler = {
      'yarın sekizde ilaç': 'yarın 8’de ilaç',
      'yarın on beşte ilaç': 'yarın 15’te ilaç',
      'yarın yirmi ikide ilaç': 'yarın 22’de ilaç',
      'yarın yirmide ilaç': 'yarın 20’de ilaç',
      'yarın dokuz buçukta ilaç': 'yarın 9 buçukta ilaç',
      'yarın on iki buçukta ilaç': 'yarın 12 buçukta ilaç',
      'on beş ocak ilaç': '15 ocak ilaç',
      'yirmi dokuz ekim ilaç': '29 ekim ilaç',
      'üç gün sonra ilaç': '3 gün sonra ilaç',
      'on beş gün sonra ilaç': '15 gün sonra ilaç',
      'ayın beşinde ilaç': 'ayın 5’inde ilaç',
      'ayın yirmi beşinde ilaç': 'ayın 25’inde ilaç',
      'her ayın birinde ilaç': 'her ayın 1’inde ilaç',
      'her ayın on beşi ilaç': 'her ayın 15’i ilaç',
      'her ayın otuz birinde ilaç': 'her ayın 31’inde ilaç',
      'on beş günde bir ilaç': '15 günde bir ilaç',
      'her pazartesi dokuzda ilaç': 'her pazartesi 9’da ilaç',
      'her gün onda ilaç': 'her gün 10’da ilaç',
      'yarın akşam birde ilaç': 'yarın akşam 1’de ilaç',
      'saat onda ilaç': 'saat 10’da ilaç',
    };
    for (final MapEntry(:key, :value) in ciftler.entries) {
      expect(ozet(c(key)), ozet(c(value)), reason: key);
      expect(c(key).ad, 'ilaç', reason: key);
    }
  });

  test('sayı olmayan veya yarım anlaşılan söz adda kalır', () {
    for (final metin in [
      'yüz beş dakika sonra çay',
      'beş yüz lira yatır',
      'iki ekmek al',
      'onu ara',
      'ona sor',
      'birde kaldık',
      'anahtar onda kaldı',
      'üçte iki indirim',
      'ameliyattan üç gün sonra kontrol',
      'bir ocak al',
      'dokuz buçuk metre kumaş al',
      'sekizi al',
      'dokuza çeyrek var',
    ]) {
      expect(ozet(c(metin)), '- - - $metin');
    }
  });

  test('eski tekrar ifadeleri değişmez', () {
    ayni({
      'haftada bir çiçek sula': '2026-12-24 - hafta/1/4 çiçek sula',
      '3 günde bir çiçek sula': '2026-12-24 - gun/3 çiçek sula',
    });
  });

  test('çeyrek, kala ve geçe söylenen saatten hesaplanır', () {
    ayni({
      'yarın 9’a çeyrek kala çık': '2026-12-25 08:45 - çık',
      "yarın 9'a 10 kala çık": '2026-12-25 08:50 - çık',
      'yarın 8’i 20 geçe çık': '2026-12-25 08:20 - çık',
      'yarın sekizi çeyrek geçe çık': '2026-12-25 08:15 - çık',
      'yarın üçe çeyrek kala çık': '2026-12-25 14:45 - çık',
      'yarın yediye çeyrek kala çık': '2026-12-25 06:45 - çık',
      'yarın bire çeyrek kala çık': '2026-12-25 12:45 - çık',
      'yarın on ikiye beş kala çık': '2026-12-25 11:55 - çık',
      'yarın on biri yirmi beş geçe çık': '2026-12-25 11:25 - çık',
      'yarın ona on kala çık': '2026-12-25 09:50 - çık',
      'yarın akşam sekize çeyrek kala çık': '2026-12-25 19:45 - çık',
      'yarın gece on ikiye çeyrek kala çık': '2026-12-25 23:45 - çık',
      'yarın saat dokuza çeyrek kala çık': '2026-12-25 08:45 - çık',
      'her pazartesi dokuza çeyrek kala çık': '2026-12-28 08:45 hafta/1/1 çık',
      // Bugün 20.45 daha gelmedi.
      'dokuza çeyrek kala çık': '2026-12-24 20:45 - çık',
      // Bugün 19.50 geçti.
      'sekize on kala çık': '2026-12-25 07:50 - çık',
    });
  });

  test('saat ve dakika art arda söylenir', () {
    ayni({
      'saat 8 30 ilaç': '2026-12-24 20:30 - ilaç',
      'yarın sekiz otuzda ilaç': '2026-12-25 08:30 - ilaç',
      'yarın saat on dört kırk beşte ilaç': '2026-12-25 14:45 - ilaç',
      'yarın saat sekiz otuz ilaç': '2026-12-25 08:30 - ilaç',
      // Dakikası onun altında olan söylenmez.
      'yarın saat 8 3 yumurta al': '2026-12-25 08:00 - 3 yumurta al',
      'yarın saat 8 15 dakika yürü': '2026-12-25 08:00 - 15 dakika yürü',
    });
  });

  test('işarete dokununca söylenen sayı bütünüyle adda kalır', () {
    const metin = 'yarın kargo on beşte gelir';
    expect(c(metin).isaretler.map((i) => i.metin), ['yarın', 'on beşte']);
    expect(
      ozet(c(metin, yoksay: {'on beşte'})),
      '2026-12-25 - - kargo on beşte gelir',
    );
  });

  group('sesle gelen', () {
    test('noktalı ve eksiz saat, günün yanında ve yarıma kadar alınır', () {
      ayni(sesli: true, {
        'yarın 8.15 servis': '2026-12-25 08:15 - servis',
        'yarın akşam 8.15 servis': '2026-12-25 20:15 - servis',
        'yarın saat 8.30 servis': '2026-12-25 08:30 - servis',
        'yarın 8.20 geçe servis': '2026-12-25 08:20 - servis',
        'yarın 9:45 çıkış': '2026-12-25 09:45 - çıkış',
        'yarın 9.45’te çıkış': '2026-12-25 09:45 - çıkış',
        'elma 8.15 lira': '- - - elma 8.15 lira',
      });
    });

    test('yarımdan sonrası “kala” olabilir, saat alınmaz', () {
      ayni(sesli: true, {
        'yarın 9.45 çıkış': '2026-12-25 - - 9.45 çıkış',
        'yarın saat 9.45 çıkış': '2026-12-25 - - saat 9.45 çıkış',
        'yarın akşam 9.45 çıkış': '2026-12-25 - - akşam 9.45 çıkış',
      });
    });

    test('yarım duyulan “kala” başka bir saate kurulmaz', () {
      ayni(sesli: true, {
        'yarın 9’da çeyrek kala çıkış': '2026-12-25 - - 9’da çeyrek kala çıkış',
      });
    });

    test('rakamla gelen kesir saat değildir', () {
      ayni(sesli: true, {
        '5’te 1 indirim': '- - - 5’te 1 indirim',
        '1/5 indirim': '- - - 1/5 indirim',
        'yarın 5.00’te 1 arkadaşımla buluş':
            '2026-12-25 17:00 - 1 arkadaşımla buluş',
      });
    });

    test('yazılanda bu kurallar geçmez', () {
      ayni({
        'yarın 8.15 servis': '2026-12-25 - - 8.15 servis',
        'yarın saat 9.45 çıkış': '2026-12-25 09:45 - çıkış',
        '9’da 1 hap iç': '2026-12-24 21:00 - 1 hap iç',
      });
    });
  });
}
