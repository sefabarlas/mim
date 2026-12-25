import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/yazma/domain/cozucu.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);

  void bekle(
    String yazilan,
    String ad,
    String? tarih,
    String? saat, {
    DateTime? an,
  }) => test('$yazilan → $ad, ${tarih ?? 'tarihsiz'} ${saat ?? 'saatsiz'}', () {
    final c = coz(yazilan, simdi: an ?? simdi);
    expect((c.ad, c.tarih?.iso, c.saat?.metin), (ad, tarih, saat));
  });

  group('plandaki örnekler', () {
    bekle('yarın 15’te Ayşe’yi ara', 'Ayşe’yi ara', '2026-12-25', '15:00');
    bekle('yarın 15te Ayşe’yi ara', 'Ayşe’yi ara', '2026-12-25', '15:00');
    bekle('haftaya cuma dişçi 10:30', 'dişçi', '2027-01-01', '10:30');
    bekle('yarın saat 9 spor', 'spor', '2026-12-25', '09:00');
    bekle('yarın 3’te kahve', 'kahve', '2026-12-25', '15:00');
    bekle('yarın sabah 5’te uçak', 'uçak', '2026-12-25', '05:00');
    bekle('8’de ilaç', 'ilaç', '2026-12-25', '08:00');
    bekle('2 saat sonra çamaşırı as', 'çamaşırı as', '2026-12-24', '22:00');
    bekle('yarın akşam annemi ara', 'annemi ara', '2026-12-25', '19:00');
    bekle('bu akşam ütü', 'ütü', '2026-12-24', null);
    bekle('3 yumurta al', '3 yumurta al', null, null);
    bekle('gece lambası al', 'gece lambası al', null, null);
  });

  group('yazılan saat geçtiyse sıradaki', () {
    DateTime saatte(int saat, [int dakika = 0]) =>
        DateTime(2026, 12, 24, saat, dakika);

    bekle('8’de ilaç', 'ilaç', '2026-12-24', '08:00', an: saatte(7));
    bekle('8’de ilaç', 'ilaç', '2026-12-24', '20:00', an: saatte(10));
    // Tam o anda yazıldıysa saat geçmiştir.
    bekle('8’de ilaç', 'ilaç', '2026-12-24', '20:00', an: saatte(8));
    bekle('10’da ara', 'ara', '2026-12-24', '22:00');
    bekle('3’te kahve', 'kahve', '2026-12-24', '15:00', an: saatte(1));
    bekle('3’te kahve', 'kahve', '2026-12-25', '15:00');
    bekle('12’de yemek', 'yemek', '2026-12-25', '12:00');
    bekle('15’te toplantı', 'toplantı', '2026-12-25', '15:00');
    // Başında sıfır olan saat olduğu gibidir.
    bekle('08:00 ilaç', 'ilaç', '2026-12-25', '08:00', an: saatte(10));
    bekle('03:30 uçak', 'uçak', '2026-12-25', '03:30');
    // Yıl sonu.
    bekle(
      '9’da ara',
      'ara',
      '2027-01-01',
      '09:00',
      an: DateTime(2026, 12, 31, 23),
    );
  });

  group('gün yazıldıysa gün değişmez', () {
    bekle('yarın 8’de ilaç', 'ilaç', '2026-12-25', '08:00');
    bekle('bugün 9’da dizi', 'dizi', '2026-12-24', '21:00');
    // "bu akşam" gibi: saat geçti, gün kalır.
    bekle('bugün 15’te ara', 'ara', '2026-12-24', null);
    bekle('bugün 8’de ilaç', 'ilaç', '2026-12-24', null);
  });

  group('yazım', () {
    bekle('10:30 dişçi yarın', 'dişçi', '2026-12-25', '10:30');
    bekle('15’te Ayşe’yi yarın ara', 'Ayşe’yi ara', '2026-12-25', '15:00');
    bekle('yarın, 15:45’te dişçi', 'dişçi', '2026-12-25', '15:45');
    bekle("yarın 15'te. dişçi", 'dişçi', '2026-12-25', '15:00');
    bekle('YARIN SAAT 15’TE TOPLANTI', 'TOPLANTI', '2026-12-25', '15:00');
    bekle('yarın saat 15:30 dişçi', 'dişçi', '2026-12-25', '15:30');
    bekle('yarın saat 15.30 dişçi', 'dişçi', '2026-12-25', '15:30');
    bekle('yarın 15.30’da dişçi', 'dişçi', '2026-12-25', '15:30');
    bekle('yarın 3:30 kahve', 'kahve', '2026-12-25', '15:30');
    bekle('yarın 9 buçukta spor', 'spor', '2026-12-25', '09:30');
    bekle('yarın saat 3 buçuk kahve', 'kahve', '2026-12-25', '15:30');
    bekle('5 ocak 10’da vergi', 'vergi', '2027-01-05', '10:00');
    bekle('ayın 15’inde 10’da aidat', 'aidat', '2027-01-15', '10:00');
  });

  group('saat sayılmaz', () {
    for (final metin in [
      '15 yumurta',
      '15.30 lira',
      '24’te 1 ihtimal',
      '10:75 oranı',
      '15’teki toplantı notu',
      '9’dan sonra ara',
      'film 2 saat 15 dakika',
      'ders saat 40 dakika',
      'ayın 15’te biri',
      'kol saati al',
      'akşam yemeği tarifi',
      'bu gecelik',
      '0 saat sonra çay',
      'yarım saat ders',
      '15 dakikada pişen kek',
      '15 dakika koş',
    ]) {
      bekle(metin, metin, null, null);
    }
  });

  group('gün bölümü', () {
    bekle('yarın sabah koşu', 'koşu', '2026-12-25', '09:00');
    bekle('cuma günü öğlen yemek', 'yemek', '2026-12-25', '12:30');
    bekle('yarın gece çöp', 'çöp', '2026-12-25', '22:00');
    bekle('bu gece çöp', 'çöp', '2026-12-24', '22:00');
    bekle(
      'bugün akşam ütü',
      'ütü',
      '2026-12-24',
      '19:00',
      an: DateTime(2026, 12, 24, 10),
    );
    // Araya sözcük veya virgül girince bölüm değildir.
    bekle(
      'yarın pasta, akşam yemeği',
      'pasta, akşam yemeği',
      '2026-12-25',
      null,
    );
    bekle('yarın, akşam yemeği', 'akşam yemeği', '2026-12-25', null);

    bekle('yarın akşam 8’de sinema', 'sinema', '2026-12-25', '20:00');
    bekle('yarın akşam saat 8 sinema', 'sinema', '2026-12-25', '20:00');
    bekle('akşam 9’da dizi', 'dizi', '2026-12-24', '21:00');
    bekle('akşam 7’de ütü', 'ütü', '2026-12-25', '19:00');
    bekle('sabah 6’da koşu', 'koşu', '2026-12-25', '06:00');
    bekle('yarın öğlen 1’de yemek', 'yemek', '2026-12-25', '13:00');
    bekle('yarın gece 11’de çöp', 'çöp', '2026-12-25', '23:00');
    bekle('yarın akşam 19:30 maç', 'maç', '2026-12-25', '19:30');
  });

  group('gece yarısından sonrası', () {
    bekle('gece 2’de maç', 'maç', '2026-12-25', '02:00');
    bekle('bu gece 2’de maç', 'maç', '2026-12-25', '02:00');
    bekle(
      'bu gece 2’de maç',
      'maç',
      '2026-12-24',
      '02:00',
      an: DateTime(2026, 12, 24, 1),
    );
    bekle('yarın gece 2’de uçak', 'uçak', '2026-12-25', '02:00');
    // Gece 12, yazılan günün sonudur.
    bekle('gece 12’de çöp', 'çöp', '2026-12-25', '00:00');
    bekle('bu gece 12’de çöp', 'çöp', '2026-12-25', '00:00');
    bekle('yarın gece 12’de çöp', 'çöp', '2026-12-26', '00:00');
  });

  group('kaç saat sonra', () {
    bekle('5 saat sonra ilaç', 'ilaç', '2026-12-25', '01:00');
    bekle(
      '1 saat sonra ara',
      'ara',
      '2026-12-24',
      '21:07',
      an: DateTime(2026, 12, 24, 20, 7, 42),
    );
    bekle(
      '15 dakika sonra fırını kapat',
      'fırını kapat',
      '2026-12-24',
      '20:15',
    );
    bekle('yarım saat sonra çay', 'çay', '2026-12-24', '20:30');
    bekle('bir buçuk saat sonra çay', 'çay', '2026-12-24', '21:30');
    bekle(
      '1 dakika sonra ara',
      'ara',
      '2026-12-24',
      '20:08',
      an: DateTime(2026, 12, 24, 20, 7, 42),
    );
    bekle(
      '15 dk sonra ilaç',
      'ilaç',
      '2026-12-25',
      '00:05',
      an: DateTime(2026, 12, 24, 23, 50),
    );
    // Gün zaten yazıldıysa ikinci zaman adda kalır.
    bekle('yarın 2 saat sonra', '2 saat sonra', '2026-12-25', null);
  });

  test('ilk saat alınır, ikincisi adda kalır', () {
    final c = coz('yarın 10:30 ile 11:30 arası dişçi', simdi: simdi);
    expect(c.saat, const GunSaati(10, 30));
    expect(c.ad, 'ile 11:30 arası dişçi');
  });

  test('gün bölümlerinin saati değiştirilebilir', () {
    final c = coz(
      'yarın akşam ütü',
      simdi: simdi,
      bolumler: const GunBolumleri(aksam: GunSaati(18, 15)),
    );
    expect(c.saat, const GunSaati(18, 15));
  });

  group('gece yarısından sonraya kurulan gece', () {
    void gece(String yazilan, String tarih, {DateTime? an}) =>
        test('$yazilan (${an ?? simdi})', () {
          final c = coz(
            yazilan,
            simdi: an ?? simdi,
            bolumler: const GunBolumleri(gece: GunSaati(0, 30)),
          );
          expect(
            (c.ad, c.tarih?.iso, c.saat),
            ('ilaç', tarih, const GunSaati(0, 30)),
          );
        });

    // O günün gecesi, takvimde ertesi gündür.
    gece('bu gece ilaç', '2026-12-25');
    gece('yarın gece ilaç', '2026-12-26');
    gece('bu gece ilaç', '2026-12-24', an: DateTime(2026, 12, 24, 0, 10));
    gece('her gece ilaç', '2026-12-25');
    gece('her cuma gece ilaç', '2026-12-26');
  });

  group('işaret', () {
    List<String> isaretler(String metin) => [
      for (final i in coz(metin, simdi: simdi).isaretler) i.metin,
    ];

    test('yan yana gün ve saat tek işarettir', () {
      expect(isaretler('yarın 15’te Ayşe’yi ara'), ['yarın 15’te']);
      expect(isaretler('yarın  akşam 8’de sinema'), ['yarın  akşam 8’de']);
      expect(isaretler('bu akşam ütü'), ['bu akşam']);
      expect(isaretler('2 saat sonra çay'), ['2 saat sonra']);
      expect(isaretler('bir saat on beş dakika sonra çay'), [
        'bir saat on beş dakika sonra',
      ]);
    });

    test('ayrı duran gün ve saat iki işarettir', () {
      expect(isaretler('haftaya cuma dişçi 10:30'), ['haftaya cuma', '10:30']);
      expect(isaretler('10:30 dişçi yarın'), ['10:30', 'yarın']);
    });
  });
}
