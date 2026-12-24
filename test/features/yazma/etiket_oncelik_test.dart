import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/oncelik.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);
  Cozum c(String metin, {Set<String> yoksay = const {}}) =>
      coz(metin, simdi: simdi, yoksay: yoksay);
  List<String> isaretler(Cozum c) => [for (final i in c.isaretler) i.metin];

  test('etiket ve öncelik adın dışına çıkar', () {
    final s = c('yarın rapor gönder #iş !yüksek');
    expect(s.ad, 'rapor gönder');
    expect(s.etiketler, ['iş']);
    expect(s.oncelik, Oncelik.yuksek);
    expect((s.tarih?.iso, s.saat), ('2026-12-25', null));
    expect(
      [for (final i in s.isaretler) (i.tur, i.metin)],
      [
        (IsaretTuru.zaman, 'yarın'),
        (IsaretTuru.etiket, '#iş'),
        (IsaretTuru.oncelik, '!yüksek'),
      ],
    );
  });

  group('öncelik', () {
    test('Türkçe harfsiz ve büyük harfli de yazılır', () {
      for (final (yazilan, beklenen) in const [
        ('!düşük', Oncelik.dusuk),
        ('!dusuk', Oncelik.dusuk),
        ('!orta', Oncelik.orta),
        ('!yüksek', Oncelik.yuksek),
        ('!yuksek', Oncelik.yuksek),
        ('!YÜKSEK', Oncelik.yuksek),
      ]) {
        final s = c('rapor $yazilan');
        expect((s.ad, s.oncelik), ('rapor', beklenen), reason: yazilan);
      }
    });

    test('ünlemsiz veya başka sözcük öncelik değildir', () {
      for (final metin in ['yüksek raf', 'dikkat!', '!acil rapor', '! orta']) {
        final s = c(metin);
        expect((s.ad, s.oncelik), (metin, Oncelik.yok));
      }
    });

    test('ilki alınır, ikincisi adda kalır', () {
      final s = c('rapor !orta !yüksek');
      expect((s.ad, s.oncelik), ('rapor !yüksek', Oncelik.orta));
    });
  });

  group('etiket', () {
    test('yazıldığı gibi ve sırayla alınır', () {
      final s = c('#Ev süt al #market-alışverişi, #2027plan');
      expect(s.ad, 'süt al');
      expect(s.etiketler, ['Ev', 'market-alışverişi', '2027plan']);
    });

    test('aynı etiket bir kez eklenir, ikisi de addan çıkar', () {
      final s = c('#iş rapor #İŞ');
      expect(s.ad, 'rapor');
      expect(s.etiketler, ['iş']);
      expect(isaretler(s), ['#iş', '#İŞ']);
    });

    test('etiket olmayan # adda kalır', () {
      for (final metin in ['C# kursu', 'konu #42', '# başlık', '##iş', 'a#b']) {
        final s = c(metin);
        expect(s.ad, metin);
        expect(s.etiketler, isEmpty, reason: metin);
      }
    });
  });

  test('büyük İ içeren cümlede işaret kaymaz', () {
    final s = c('İstanbul biletini yarın al');
    expect(isaretler(s), ['yarın']);
    expect(s.ad, 'İstanbul biletini al');
  });

  test('zaman anlaşıldıktan sonraki etiket de bulunur', () {
    final s = c('2 saat sonra çamaşırı as #ev !düşük');
    expect(s.ad, 'çamaşırı as');
    expect(s.saat?.metin, '22:00');
    expect(s.etiketler, ['ev']);
    expect(s.oncelik, Oncelik.dusuk);
  });

  group('işaret kapatılınca', () {
    test('bilgi kalkar, sözcük adda kalır', () {
      final s = c('yarın kargo', yoksay: {'yarın'});
      expect((s.ad, s.tarih), ('yarın kargo', null));
      expect(s.isaretler, isEmpty);
    });

    test('bitişik gün ve saat birlikte kalkar', () {
      final s = c('yarın 15’te ara', yoksay: {'yarın 15’te'});
      expect((s.ad, s.tarih, s.saat), ('yarın 15’te ara', null, null));
      expect(s.isaretler, isEmpty);
    });

    test('öteki işaretler yerinde kalır', () {
      final s = c('yarın rapor #iş !orta', yoksay: {'#iş'});
      expect(s.ad, 'rapor #iş');
      expect(s.etiketler, isEmpty);
      expect(isaretler(s), ['yarın', '!orta']);
    });

    test('metin değişince yeniden tanınır', () {
      final s = c('yarın 15’te kargo', yoksay: {'yarın'});
      expect(isaretler(s), ['yarın 15’te']);
    });
  });

  group('tekrar üçüncü dilimde gelecek, yarım anlaşılmaz', () {
    for (final metin in [
      'her pazartesi 9’da haftalık plan',
      'her gün 09:00 ilaç',
      'her ayın 1’inde kira',
      'her akşam 9’da ilaç',
      'her 2 günde bir çiçekleri sula 10’da',
      'her iki haftada bir cuma temizlik',
      'ilaç 10:30 her gün',
      'her yıl 5 ocak doğum günü',
    ]) {
      test(metin, () {
        final s = c('$metin #ev');
        expect((s.ad, s.tarih, s.saat), (metin, null, null));
        expect(s.etiketler, ['ev']);
      });
    }

    test('tekrar olmayan "her" zamanı engellemez', () {
      final s = c('her şeyi yarın topla');
      expect((s.ad, s.tarih?.iso), ('her şeyi topla', '2026-12-25'));
    });
  });
}
