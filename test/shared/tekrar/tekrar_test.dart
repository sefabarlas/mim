import 'package:flutter_test/flutter_test.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';

void main() {
  // 24 Aralık 2026 Perşembe.
  const bugun = Gun(2026, 12, 24);

  Gun gun(String iso) => Gun.coz(iso);

  /// [bas] seferinden başlayıp her seferi gününde bitirince gelen günler.
  List<String> dizi(Tekrar t, Gun bas, int kac) {
    final sonuc = <String>[];
    var g = bas;
    for (var i = 0; i < kac; i++) {
      g = t.sonraki(g, sonra: g);
      sonuc.add(g.iso);
    }
    return sonuc;
  }

  /// Sefer [sefer]'dir, [sonra] günü bitmiştir.
  String gec(Tekrar t, String sefer, String sonra) =>
      t.sonraki(gun(sefer), sonra: gun(sonra)).iso;

  group('gün', () {
    test('her gün, ay ve yıl sonunda da', () {
      expect(dizi(const GunlukTekrar(), gun('2026-12-30'), 3), [
        '2026-12-31',
        '2027-01-01',
        '2027-01-02',
      ]);
      expect(dizi(const GunlukTekrar(), gun('2028-02-28'), 2), [
        '2028-02-29',
        '2028-03-01',
      ]);
    });

    test('3 günde bir, düzenini korur', () {
      const t = GunlukTekrar(3);
      expect(dizi(t, bugun, 3), ['2026-12-27', '2026-12-30', '2027-01-02']);
      // Geç bitince günler kaymaz: 24, 27, 30.
      expect(gec(t, '2026-12-24', '2026-12-25'), '2026-12-27');
      expect(gec(t, '2026-12-24', '2026-12-27'), '2026-12-30');
      expect(gec(t, '2026-12-24', '2026-12-28'), '2026-12-30');
    });

    test('erken bitirilen sefer yeniden gelmez', () {
      const t = GunlukTekrar(3);
      expect(gec(t, '2026-12-27', '2026-12-24'), '2026-12-30');
    });

    test('ilk gün, verilen gündür', () {
      expect(const GunlukTekrar(3).ilk(bugun), bugun);
    });
  });

  group('hafta', () {
    test('iş günü cumadan pazartesiye geçer', () {
      const t = HaftalikTekrar.isGunu;
      expect(dizi(t, bugun, 3), ['2026-12-25', '2026-12-28', '2026-12-29']);
      expect(t.ilk(gun('2026-12-26')).iso, '2026-12-28');
      expect(t.ilk(bugun), bugun);
    });

    test('her pazartesi', () {
      final t = HaftalikTekrar(const [1]);
      expect(t.ilk(bugun).iso, '2026-12-28');
      expect(t.ilk(gun('2026-12-28')).iso, '2026-12-28');
      expect(dizi(t, gun('2026-12-28'), 2), ['2027-01-04', '2027-01-11']);
      // İki hafta yapılmadı.
      expect(gec(t, '2026-12-28', '2027-01-13'), '2027-01-18');
    });

    test('pazartesi ve perşembe', () {
      final t = HaftalikTekrar(const [4, 1, 4]);
      expect(dizi(t, bugun, 3), ['2026-12-28', '2026-12-31', '2027-01-04']);
    });

    test('2 haftada bir cuma, aradaki cumayı atlar', () {
      final t = HaftalikTekrar(const [5], 2);
      expect(dizi(t, gun('2026-12-25'), 2), ['2027-01-08', '2027-01-22']);
      expect(gec(t, '2026-12-25', '2027-01-01'), '2027-01-08');
      expect(gec(t, '2026-12-25', '2027-01-08'), '2027-01-22');
    });

    test('2 haftada bir pazartesi ve cuma: aynı haftanın ikisi de', () {
      final t = HaftalikTekrar(const [1, 5], 2);
      expect(dizi(t, gun('2026-12-21'), 3), [
        '2026-12-25',
        '2027-01-04',
        '2027-01-08',
      ]);
    });

    test('düzen dışı ilk sefer sonraki günleri bozmaz', () {
      // Kullanıcı ilk seferi çarşambaya aldı.
      expect(
        gec(HaftalikTekrar(const [1]), '2026-12-30', '2026-12-30'),
        '2027-01-04',
      );
    });
  });

  group('ay', () {
    test('ayın 31’i kısa ayda son güne iner, uzun ayda 31’ine döner', () {
      expect(dizi(const AylikTekrar(31), gun('2026-12-31'), 5), [
        '2027-01-31',
        '2027-02-28',
        '2027-03-31',
        '2027-04-30',
        '2027-05-31',
      ]);
    });

    test('artık yılda şubatın 29’u', () {
      expect(dizi(const AylikTekrar(30), gun('2028-01-30'), 2), [
        '2028-02-29',
        '2028-03-30',
      ]);
    });

    test('ayın son günü', () {
      const t = AylikTekrar.sonGun();
      expect(t.ilk(bugun).iso, '2026-12-31');
      expect(dizi(t, gun('2027-01-31'), 2), ['2027-02-28', '2027-03-31']);
    });

    test('her ayın 1’i', () {
      const t = AylikTekrar(1);
      expect(t.ilk(bugun).iso, '2027-01-01');
      expect(t.ilk(gun('2027-01-01')).iso, '2027-01-01');
      expect(gec(t, '2027-01-01', '2027-03-15'), '2027-04-01');
    });

    test('3 ayda bir, yıl sonunu aşar ve düzenini korur', () {
      const t = AylikTekrar(15, 3);
      expect(dizi(t, gun('2026-11-15'), 3), [
        '2027-02-15',
        '2027-05-15',
        '2027-08-15',
      ]);
      expect(gec(t, '2026-11-15', '2027-03-20'), '2027-05-15');
    });

    test('ilk gün, o ay geçtiyse sonraki aydadır', () {
      expect(const AylikTekrar(31).ilk(gun('2027-02-10')).iso, '2027-02-28');
      expect(const AylikTekrar(10).ilk(bugun).iso, '2027-01-10');
    });
  });

  group('yıl', () {
    test('5 ocak', () {
      const t = YillikTekrar(1, 5);
      expect(t.ilk(bugun).iso, '2027-01-05');
      expect(dizi(t, gun('2027-01-05'), 2), ['2028-01-05', '2029-01-05']);
      expect(gec(t, '2027-01-05', '2029-03-01'), '2030-01-05');
    });

    test('29 şubat artık olmayan yılda 28’indedir', () {
      const t = YillikTekrar(2, 29);
      expect(t.ilk(bugun).iso, '2027-02-28');
      expect(dizi(t, gun('2027-02-28'), 2), ['2028-02-29', '2029-02-28']);
    });

    test('2 yılda bir', () {
      expect(dizi(const YillikTekrar(1, 5, 2), gun('2027-01-05'), 2), [
        '2029-01-05',
        '2031-01-05',
      ]);
    });
  });

  test('bitince: seferin gününe değil bittiği güne eklenir', () {
    const g3 = BitinceTekrar(TekrarBirimi.gun, 3);
    expect(gec(g3, '2026-12-20', '2026-12-24'), '2026-12-27');
    expect(gec(g3, '2026-12-28', '2026-12-24'), '2026-12-27');
    expect(
      gec(
        const BitinceTekrar(TekrarBirimi.hafta, 2),
        '2026-12-24',
        '2026-12-24',
      ),
      '2027-01-07',
    );
    expect(
      gec(const BitinceTekrar(TekrarBirimi.ay), '2026-12-24', '2027-01-31'),
      '2027-02-28',
    );
    expect(
      gec(const BitinceTekrar(TekrarBirimi.yil), '2026-12-24', '2028-02-29'),
      '2029-02-28',
    );
    expect(g3.ilk(bugun), bugun);
  });

  test('sonraki, aylar sonra da hem seferden hem bitişten sonradır', () {
    final kurallar = [
      const GunlukTekrar(),
      const GunlukTekrar(7),
      HaftalikTekrar.isGunu,
      HaftalikTekrar(const [2, 7], 3),
      const AylikTekrar(31),
      const AylikTekrar.sonGun(2),
      const YillikTekrar(2, 29),
    ];
    for (final t in kurallar) {
      final sefer = t.ilk(bugun);
      for (var i = 0; i < 800; i++) {
        final sonra = bugun.ekle(i);
        final g = t.sonraki(sefer, sonra: sonra);
        expect(g.compareTo(sefer), greaterThan(0), reason: '${t.kod} $i');
        expect(g.compareTo(sonra), greaterThan(0), reason: '${t.kod} $i');
        // Adım adım gidince de aynı günlere basılır.
        var adim = sefer;
        while (adim.compareTo(g) < 0) {
          adim = t.sonraki(adim, sonra: adim);
        }
        expect(adim, g, reason: '${t.kod} $i');
      }
    }
  });

  test('kod gidip gelir', () {
    for (final (t, kod) in <(Tekrar, String)>[
      (const GunlukTekrar(3), 'gun/3'),
      (HaftalikTekrar.isGunu, 'hafta/1/1,2,3,4,5'),
      (HaftalikTekrar(const [5], 2), 'hafta/2/5'),
      (const AylikTekrar(31), 'ay/1/31'),
      (const AylikTekrar.sonGun(), 'ay/1/son'),
      (const YillikTekrar(12, 24), 'yil/1/12-24'),
      (const BitinceTekrar(TekrarBirimi.gun, 3), 'bitince/3/gun'),
    ]) {
      expect(t.kod, kod);
      expect(Tekrar.coz(kod), t);
      expect(Tekrar.coz(kod).hashCode, t.hashCode);
    }
  });

  test('bozuk kod kabul edilmez', () {
    for (final kod in [
      '',
      'gun',
      'gun/0',
      'gun/-1',
      'gun/1/2',
      'gun/x',
      'hafta/1/',
      'hafta/1/8',
      'ay/1/32',
      'ay/1/0',
      'yil/1/2-30',
      'yil/1/13-1',
      'bitince/1/saat',
      'saat/1',
    ]) {
      expect(() => Tekrar.coz(kod), throwsFormatException, reason: kod);
    }
  });

  test('aynı kural eşittir', () {
    expect(HaftalikTekrar(const [5, 1]), HaftalikTekrar(const [1, 5, 5]));
    expect(HaftalikTekrar(const [5]), isNot(HaftalikTekrar(const [5], 2)));
    expect(const AylikTekrar.sonGun(), isNot(const AylikTekrar(31)));
  });
}
