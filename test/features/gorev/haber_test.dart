import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';

const ben = 'a0000000-0000-4000-8000-000000000001';
const karsi = 'a0000000-0000-4000-8000-000000000002';

const benVerildi = Yapacak(ben, YapacakHali.verildi);
const benAlindi = Yapacak(ben, YapacakHali.alindi);
const benKendi = Yapacak(ben, YapacakHali.kendi);
const karsiVerildi = Yapacak(karsi, YapacakHali.verildi);
const karsiAlindi = Yapacak(karsi, YapacakHali.alindi);

IsHali is_({Yapacak? kim, String? zaman, IsDurumu durum = IsDurumu.acik}) =>
    (yapacak: kim, zaman: zaman, durum: durum);

void main() {
  test('yapacak kodundan aynen okunur', () {
    for (final h in YapacakHali.values) {
      final y = Yapacak(ben, h);
      expect(Yapacak.coz(y.kod), y);
    }
    expect(benAlindi.kod, '$ben/alindi');
  });

  test('bozuk kod okunmaz', () {
    for (final k in ['', ben, '$ben/', '$ben/gordu', 'ayse/alindi', '/kendi']) {
      expect(() => Yapacak.coz(k), throwsFormatException, reason: k);
      expect(Yapacak.gecerli(k), isFalse, reason: k);
    }
    expect(Yapacak.gecerli(benKendi.kod), isTrue);
  });

  group('haber', () {
    for (final (ad, once, simdi, beklenen)
        in <(String, IsHali?, IsHali, Bildirilecek?)>[
          (
            'yeni iş karşıya verilirse',
            null,
            is_(kim: karsiVerildi),
            const Gorunen(HaberTuru.verildi),
          ),
          (
            'belli olmayan iş karşıya verilirse',
            is_(),
            is_(kim: karsiVerildi),
            const Gorunen(HaberTuru.verildi),
          ),
          (
            'bendeki iş karşıya geri verilirse',
            is_(kim: benVerildi),
            is_(kim: karsiVerildi),
            const Gorunen(HaberTuru.verildi),
          ),
          (
            'verilirken saati de değişirse yalnız verildi',
            is_(zaman: 'x'),
            is_(kim: karsiVerildi, zaman: 'y'),
            const Gorunen(HaberTuru.verildi),
          ),
          (
            'karşıdaki biten iş yeniden açılırsa',
            is_(kim: karsiAlindi, durum: IsDurumu.bitti),
            is_(kim: karsiAlindi),
            const Gorunen(HaberTuru.verildi),
          ),
          (
            'karşıdaki işin saati değişirse',
            is_(kim: karsiAlindi, zaman: 'x'),
            is_(kim: karsiAlindi, zaman: 'y'),
            const Gorunen(HaberTuru.saat),
          ),
          (
            'karşıdaki işin zamanı kalkarsa',
            is_(kim: karsiVerildi, zaman: 'x'),
            is_(kim: karsiVerildi),
            const Gorunen(HaberTuru.saat),
          ),
          (
            'bana verilen iş alınırsa',
            is_(kim: benVerildi),
            is_(kim: benAlindi),
            const Gorunen(HaberTuru.alindi),
          ),
          (
            'aldım deyip saatini de değiştirirsem',
            is_(kim: benVerildi, zaman: 'x'),
            is_(kim: benAlindi, zaman: 'y'),
            const Gorunen(HaberTuru.alindi),
          ),
          (
            'aldım demeden bitirirsem',
            is_(kim: benVerildi),
            is_(kim: benVerildi, durum: IsDurumu.bitti),
            const Gorunen(HaberTuru.bitti),
          ),
          (
            'alıp bitirirsem tek haber',
            is_(kim: benVerildi),
            is_(kim: benAlindi, durum: IsDurumu.bitti),
            const Gorunen(HaberTuru.bitti),
          ),
          (
            'bana verilen işi bırakırsam',
            is_(kim: benAlindi),
            is_(),
            const Gorunen(HaberTuru.birakti),
          ),
          (
            'kendi aldığımı bitirirsem',
            is_(kim: benKendi),
            is_(kim: benKendi, durum: IsDurumu.bitti),
            const Sessiz(),
          ),
          (
            'belli olmayan işi bitirirsem',
            is_(),
            is_(durum: IsDurumu.bitti),
            const Sessiz(),
          ),
          (
            'karşıdaki işi ben bitirirsem',
            is_(kim: karsiVerildi),
            is_(kim: karsiVerildi, durum: IsDurumu.bitti),
            const Sessiz(),
          ),
          (
            'bana verilen işi silersem',
            is_(kim: benVerildi),
            is_(kim: benVerildi, durum: IsDurumu.silindi),
            const Sessiz(),
          ),
          (
            'belli olmayan işi üstlenirsem',
            is_(),
            is_(kim: benKendi),
            const Sessiz(),
          ),
          (
            'karşıdakinden geri alırsam',
            is_(kim: karsiAlindi),
            is_(kim: benKendi),
            const Sessiz(),
          ),
          (
            'kendi aldığımı bırakırsam',
            is_(kim: benKendi),
            is_(),
            const Sessiz(),
          ),
          (
            'belli olmayan işin saati değişirse',
            is_(zaman: 'x'),
            is_(zaman: 'y'),
            const Sessiz(),
          ),
          (
            'yeni belli olmayan saatli iş',
            null,
            is_(zaman: 'x'),
            const Sessiz(),
          ),
          ('yeni belli olmayan saatsiz iş', null, is_(), null),
          ('yeni ve kendime aldığım iş', null, is_(kim: benKendi), null),
          ('hiç gitmeden biten iş', null, is_(durum: IsDurumu.bitti), null),
          (
            'bendeki işin saati değişirse',
            is_(kim: benAlindi),
            is_(kim: benAlindi, zaman: 'y'),
            null,
          ),
          (
            'bitmiş iş silinirse',
            is_(durum: IsDurumu.bitti),
            is_(durum: IsDurumu.silindi),
            null,
          ),
          (
            'hiçbir şey değişmediyse',
            is_(kim: karsiVerildi, zaman: 'x'),
            is_(kim: karsiVerildi, zaman: 'x'),
            null,
          ),
          ('verip geri alırsam', is_(), is_(), null),
        ]) {
      test(ad, () {
        expect(haberCikar(once, simdi, ben: ben, karsi: karsi), beklenen);
      });
    }
  });
}
