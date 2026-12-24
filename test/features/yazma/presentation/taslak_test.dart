import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  // 24 Aralık 2026 Perşembe, 20:00.
  final simdi = DateTime(2026, 12, 24, 20);
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

  late ProviderContainer kap;
  late TaslakDenetimi d;
  Cozum c() => kap.read(taslakSaglayici).cozumle(simdi);

  setUp(() {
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
      ..isaretiKapat(c().isaretler.single)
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
}
