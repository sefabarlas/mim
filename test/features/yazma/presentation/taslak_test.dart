import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

  var bolumler = const GunBolumleri();
  late ProviderContainer kap;
  late TaslakDenetimi d;
  Cozum c() => kap.read(taslakSaglayici).cozumle(simdi, bolumler);

  setUp(() {
    bolumler = const GunBolumleri();
    kap = ProviderContainer.test(
      overrides: [saatSaglayici.overrideWithValue(() => simdi)],
    );
    d = kap.read(taslakSaglayici.notifier);
  });

  test('yazılan metin çözülür', () {
    d.metinYaz('yarın 15’te rapor #iş !yüksek');
    expect(
      (c().ad, c().tarih, c().saat),
      ('rapor', yarin, const GunSaati(15, 0)),
    );
    expect(c().etiketler, ['iş']);
    expect(c().oncelik, Oncelik.yuksek);
  });

  test('gün bölümü ayardaki saati alır', () {
    d.metinYaz('yarın akşam ütü');
    expect(c().saat, const GunSaati(19, 0));
    bolumler = const GunBolumleri(aksam: GunSaati(18, 15));
    expect(c().saat, const GunSaati(18, 15));
  });

  test('zaman kaldırılınca ayrı duran gün ve saat birlikte gider', () {
    d
      ..metinYaz('yarın cuma dişçi 10:30')
      ..zamaniKaldir();
    expect(
      (c().ad, c().tarih, c().saat),
      ('yarın cuma dişçi 10:30', null, null),
    );
  });

  test('kapatılan işaret yazmaya devam edince kapalı kalır', () {
    d
      ..metinYaz('yarın kargo')
      ..isaretleriKapat(c().isaretler)
      ..metinYaz('yarın kargoyu al');
    expect((c().ad, c().tarih), ('yarın kargoyu al', null));
  });

  test('kapatılan sözcük silinip yeniden yazılınca tanınır', () {
    d
      ..metinYaz('yarın kargo')
      ..zamaniKaldir()
      ..metinYaz('kargo')
      ..metinYaz('kargo yarın');
    expect(c().tarih, yarin);
  });

  test('elle seçilen zaman yazılanın yerine geçer, kaldırınca ikisi de '
      'gider', () {
    d
      ..metinYaz('yarın kargo')
      ..zamanSec(bugun, const GunSaati(22, 0));
    expect(
      (c().ad, c().tarih, c().saat),
      ('kargo', bugun, const GunSaati(22, 0)),
    );
    d.zamaniKaldir();
    expect((c().ad, c().tarih, c().saat), ('yarın kargo', null, null));
  });

  test('tarihsiz seçim zamanı kaldırır', () {
    d
      ..metinYaz('yarın kargo')
      ..zamanSec(null, null);
    expect(c().tarih, isNull);
  });

  test('elle seçilen etiketler yazılanlarla birleşir, yinelenmez', () {
    d
      ..metinYaz('rapor #iş')
      ..etiketleriSec(['İş', 'acil']);
    expect(c().etiketler, ['iş', 'acil']);
    expect(c().ad, 'rapor');
  });

  test('seçimde çıkarılan yazılmış etiketin işareti kapanır', () {
    d
      ..metinYaz('rapor #iş #ev')
      ..etiketleriSec(['ev']);
    expect(c().etiketler, ['ev']);
    expect(c().ad, 'rapor #iş');
  });

  test('sayfadan geçen yazılmış etiket metinden silinince gider', () {
    d
      ..metinYaz('rapor #iş')
      ..etiketleriSec(['iş', 'acil'])
      ..metinYaz('rapor');
    expect(c().etiketler, ['acil']);
  });

  test('kaydedilemeyen taslak hatayı taşır, yeniden denenince unutur', () {
    d
      ..metinYaz('kargo')
      ..geriKoy(d.bosalt());
    expect(kap.read(taslakSaglayici).kaydedilemedi, isTrue);
    d.bosalt();
    expect(kap.read(taslakSaglayici).kaydedilemedi, isFalse);
  });

  test('etiket kaldırılınca elle seçilen de yazılan da gider', () {
    d
      ..metinYaz('rapor #iş #İŞ')
      ..etiketleriSec(['iş', 'acil'])
      ..etiketKaldir('iş')
      ..etiketKaldir('acil');
    expect(c().etiketler, isEmpty);
  });

  test('elle seçilen öncelik yazılanın yerine geçer, yok kaldırır', () {
    d
      ..metinYaz('rapor !orta')
      ..oncelikSec(Oncelik.yuksek);
    expect((c().ad, c().oncelik), ('rapor', Oncelik.yuksek));
    d.oncelikSec(Oncelik.yok);
    expect((c().ad, c().oncelik), ('rapor !orta', Oncelik.yok));
  });

  test('boşaltılan taslak geri konabilir, arada yazılan kaybolmaz', () {
    d
      ..metinYaz('kargo')
      ..oncelikSec(Oncelik.orta);
    final eski = d.bosalt();
    expect(kap.read(taslakSaglayici).metin, isEmpty);
    expect(c().oncelik, Oncelik.yok);

    d
      ..metinYaz('süt')
      ..geriKoy(eski);
    expect((c().ad, c().oncelik), ('kargo süt', Oncelik.orta));
  });

  group('tekrar', () {
    (String, String?, String?, String?) ozet() =>
        (c().ad, c().tekrar?.kod, c().tarih?.iso, c().saat?.metin);

    test('kaldırılınca zaman kalır, sözcükler ada döner', () {
      d
        ..metinYaz('her pazartesi 21:00 plan')
        ..tekrariKaldir();
      expect(ozet(), ('her pazartesi plan', null, '2026-12-24', '21:00'));
    });

    test('zaman kaldırılınca tekrar da kalkar', () {
      d
        ..metinYaz('her pazartesi 9’da plan')
        ..zamaniKaldir();
      expect(ozet(), ('her pazartesi 9’da plan', null, null, null));
    });

    test('elle seçilen yazılanın yerine geçer, bugünden başlar', () {
      d
        ..metinYaz('her pazartesi 9’da plan')
        ..tekrarSec(const GunlukTekrar());
      expect(ozet(), ('plan', 'gun/1', '2026-12-25', '09:00'));
      // Saat hâlâ metinden izlenir.
      d.metinYaz('her pazartesi 10’da plan');
      expect(ozet(), ('plan', 'gun/1', '2026-12-25', '10:00'));
    });

    test('elle seçilen, yazılan tarihe uymuyorsa ilk uyan güne geçer', () {
      d
        ..metinYaz('yarın 10:30 fatura')
        ..tekrarSec(const AylikTekrar.sonGun());
      expect(ozet(), ('fatura', 'ay/1/son', '2026-12-31', '10:30'));
    });

    test('elle seçilen zamana uyar', () {
      d
        ..metinYaz('fatura')
        ..zamanSec(yarin, const GunSaati(8, 0))
        ..tekrarSec(HaftalikTekrar(const [1]));
      expect(ozet(), ('fatura', 'hafta/1/1', '2026-12-28', '08:00'));
      // Sonradan seçilen gün, yalnız ilk seferi kaydırır.
      d.zamanSec(yarin, const GunSaati(8, 0));
      expect(ozet(), ('fatura', 'hafta/1/1', '2026-12-25', '08:00'));
      d.zamaniKaldir();
      expect(ozet(), ('fatura', null, null, null));
    });

    test('elle seçilen kaldırılınca yazılan da gider', () {
      d
        ..metinYaz('her pazartesi plan')
        ..tekrarSec(const GunlukTekrar())
        ..tekrariKaldir();
      expect(ozet(), ('her pazartesi plan', null, null, null));
    });
  });
}
