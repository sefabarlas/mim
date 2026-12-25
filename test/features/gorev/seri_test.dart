import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  const dokuz = GunSaati(9, 0);
  Seri seri(
    String tarih, {
    Tekrar tekrar = const GunlukTekrar(),
    GunSaati? s,
  }) => Seri(kimlik: 's', tekrar: tekrar, tarih: Gun.coz(tarih), saat: s);

  group('bitince sıradaki sefer', () {
    String sonra(Seri s, DateTime bitis) => s.sonraki(bitis).iso;

    test('bugünden sonraki ilk gündür', () {
      final s = seri('2026-12-21', s: dokuz);
      expect(sonra(s, DateTime(2026, 12, 21, 9, 5)), '2026-12-22');
      // Üç gün yapılmadı; bugünün saati gelmemiş olsa da yarına geçer.
      expect(sonra(s, DateTime(2026, 12, 24, 8)), '2026-12-25');
    });

    test('gece yarısından sonra biten iş önceki güne sayılır', () {
      const gec = GunSaati(23, 50);
      expect(
        sonra(seri('2026-12-24', s: gec), DateTime(2026, 12, 25, 0, 10)),
        '2026-12-25',
      );
      expect(
        sonra(seri('2026-12-24', s: gec), DateTime(2026, 12, 25, 4)),
        '2026-12-26',
      );
      expect(
        sonra(seri('2026-12-24'), DateTime(2026, 12, 25, 0, 10)),
        '2026-12-25',
      );
    });

    test('gece işi aynı gün yeniden gelmez, geçmişe kurulmaz', () {
      const yarim = GunSaati(0, 30);
      expect(
        sonra(seri('2026-12-25', s: yarim), DateTime(2026, 12, 25, 0, 35)),
        '2026-12-26',
      );
      expect(
        sonra(
          seri('2026-12-24', s: const GunSaati(1, 0)),
          DateTime(2026, 12, 25, 2),
        ),
        '2026-12-26',
      );
      const bitince = BitinceTekrar(TekrarBirimi.gun);
      expect(
        sonra(
          seri('2026-12-24', tekrar: bitince, s: const GunSaati(1, 0)),
          DateTime(2026, 12, 25, 2),
        ),
        '2026-12-26',
      );
    });
  });

  group('görevden sonraki zamanlar', () {
    List<DateTime> uc(Seri s, DateTime sonra, DateTime enErken) =>
        s.sonrakiler(sonra: sonra, enErken: enErken).take(3).toList();

    test('görevin kendisinden sonra, düzende', () {
      expect(
        uc(
          seri('2026-12-24', s: dokuz),
          DateTime(2026, 12, 24, 9),
          DateTime(2026, 12, 24),
        ),
        [
          DateTime(2026, 12, 25, 9),
          DateTime(2026, 12, 26, 9),
          DateTime(2026, 12, 27, 9),
        ],
      );
    });

    test('çok gecikmişte istenen günden başlar', () {
      expect(
        uc(
          seri('2026-01-01', tekrar: const GunlukTekrar(3), s: dokuz),
          DateTime(2026, 1, 1, 9),
          DateTime(2026, 12, 24),
        ).first,
        DateTime(2026, 12, 24, 9),
      );
    });

    test('ertelenen seferin gününde bir kez, sonra düzende', () {
      final s = seri('2026-12-24', s: dokuz);
      // Yarına alındı.
      expect(
        uc(s, DateTime(2026, 12, 25, 9), DateTime(2026, 12, 24)).first,
        DateTime(2026, 12, 26, 9),
      );
      // Üç gün sonraya, başka saate alındı; aradakiler susar.
      expect(
        uc(s, DateTime(2026, 12, 27, 8, 30), DateTime(2026, 12, 24)).first,
        DateTime(2026, 12, 28, 9),
      );
    });

    test('1 saat ertelenince gece yarısını aşsa da akşamki kalır', () {
      expect(
        uc(
          seri('2026-12-24', s: const GunSaati(23, 30)),
          DateTime(2026, 12, 25, 0, 35),
          DateTime(2026, 12, 24),
        ).first,
        DateTime(2026, 12, 25, 23, 30),
      );
    });

    test('bitince türünde ve saatsiz seride yoktur', () {
      final an = DateTime(2026, 12, 24, 9);
      expect(
        uc(
          seri(
            '2026-12-24',
            tekrar: const BitinceTekrar(TekrarBirimi.gun, 3),
            s: dokuz,
          ),
          an,
          an,
        ),
        isEmpty,
      );
      expect(uc(seri('2026-12-24'), an, an), isEmpty);
    });
  });

  test('“Yarın” hangi saate alır', () {
    Gorev g(int saat) => Gorev(
      kimlik: 'g',
      ad: 'ilaç',
      tarih: const Gun(2026, 12, 24),
      saat: GunSaati(saat, 5),
      seri: seri('2026-12-24', s: dokuz),
    );
    // Bu sefer 10:05'e ertelenmişti.
    expect(g(10).yarinSaati(DateTime(2026, 12, 24, 10, 6)), g(10).saat);
    // Ertesi günün 09:00 hatırlatması geldi; artık serinin saatindeyiz.
    expect(g(10).yarinSaati(DateTime(2026, 12, 25, 9, 1)), dokuz);
    expect(
      const Gorev(kimlik: 'g', ad: 'a').yarinSaati(DateTime(2026, 12, 24)),
      isNull,
    );
  });
}
