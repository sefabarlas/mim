import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  Cozum c(String metin, {DateTime? an, Set<String> yoksay = const {}}) =>
      coz(metin, simdi: an ?? DateTime(2026, 12, 24, 20), yoksay: yoksay);
  List<(IsaretTuru, String)> isaretler(Cozum c) => [
    for (final i in c.isaretler) (i.tur, i.metin),
  ];
  (String, String?, String?, String?) ozet(Cozum c) =>
      (c.ad, c.tekrar?.kod, c.tarih?.iso, c.saat?.metin);

  group('işaretler', () {
    test('tekrar ve zaman yan yana olsa da ayrı tutulur', () {
      expect(isaretler(c('her pazartesi 9’da haftalık plan')), [
        (IsaretTuru.tekrar, 'her pazartesi'),
        (IsaretTuru.zaman, '9’da'),
      ]);
    });

    test('virgüllü günler tek işarettir', () {
      expect(isaretler(c('spor her pazartesi, çarşamba ve cuma, 18:30')), [
        (IsaretTuru.tekrar, 'her pazartesi, çarşamba ve cuma'),
        (IsaretTuru.zaman, '18:30'),
      ]);
    });

    test('tekrar kapatılınca saat kalır, sözcükler ada döner', () {
      expect(ozet(c('her pazartesi 9’da plan', yoksay: {'her pazartesi'})), (
        'her pazartesi plan',
        null,
        '2026-12-24',
        '21:00',
      ));
    });

    test('ikisi de kapatılınca hepsi adda kalır', () {
      expect(
        ozet(c('her pazartesi 9’da plan', yoksay: {'her pazartesi', '9’da'})),
        ('her pazartesi 9’da plan', null, null, null),
      );
    });

    test('yalnız saat kapatılınca tekrar kalır', () {
      expect(ozet(c('her pazartesi 9’da plan', yoksay: {'9’da'})), (
        '9’da plan',
        'hafta/1/1',
        '2026-12-28',
        null,
      ));
    });
  });

  group('saat yazıldığı ana bağlı değildir', () {
    for (final (saat, gun) in [(8, 24), (9, 25), (20, 25), (23, 25)]) {
      test('saat $saat’te yazılan “her gün 9’da”', () {
        expect(
          ozet(c('her gün 9’da ilaç', an: DateTime(2026, 12, 24, saat, 5))),
          ('ilaç', 'gun/1', '2026-12-$gun', '09:00'),
        );
      });
    }

    test('bugünün saati geçtiyse aralıklı tekrar yarın başlar', () {
      expect(c('3 günde bir 9’da ilaç').tarih?.iso, '2026-12-25');
    });

    test('“bugün” yazılsa da geçmiş saate kurulmaz', () {
      expect(ozet(c('her gün bugün 9’da ilaç')), (
        'ilaç',
        'gun/1',
        '2026-12-25',
        '09:00',
      ));
    });
  });

  test('belli günlü tekrar yazılan ikinci tarihi almaz', () {
    expect(ozet(c('her pazartesi yarın için plan')), (
      'yarın için plan',
      'hafta/1/1',
      '2026-12-28',
      null,
    ));
  });

  test('“2 saat sonra” tekrarla birlikte anlaşılmaz', () {
    expect(ozet(c('her gün 2 saat sonra ilaç')), (
      '2 saat sonra ilaç',
      'gun/1',
      '2026-12-24',
      null,
    ));
  });

  test('başka noktalama ifadeyi böler', () {
    expect(c('her pazartesi; salı ve cuma günü').tekrar?.kod, 'hafta/1/1');
  });
}
