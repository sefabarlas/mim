import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';

void main() {
  final an = DateTime.utc(2026, 12, 28, 9);

  EsitlemeHali hal({
    HesapDurumu? durum,
    DateTime? son,
    int bekleyen = 0,
    Etkinlik etkinlik = const Duruyor(),
  }) => esitlemeHali(
    durum: durum,
    sonEsitleme: son,
    bekleyen: bekleyen,
    etkinlik: etkinlik,
  );

  test('sürerken ne yapıldığı görünür', () {
    expect(hal(), isA<Geliyor>());
    expect(hal(son: an, etkinlik: const Aliyor()), isA<Esitlendi>());
    expect(hal(etkinlik: const Aliyor()), isA<Geliyor>());
    expect((hal(etkinlik: const Aliyor(0.4)) as Geliyor).oran, 0.4);
    final g = hal(etkinlik: const Gonderiyor(340), bekleyen: 220) as Gidiyor;
    expect((g.giden, g.toplam), (120, 340));
    // Gönderirken yeni iş yazılırsa sayı geriye düşmez.
    final h = hal(etkinlik: const Gonderiyor(3), bekleyen: 5) as Gidiyor;
    expect((h.giden, h.toplam), (0, 5));
  });

  test('bekleyen varsa sayısı, yoksa son eşitleme görünür', () {
    expect((hal(son: an) as Esitlendi).an, an);
    final b = hal(
      son: an,
      bekleyen: 3,
      etkinlik: const Ulasamadi(internetYok: true),
    ) as Bekliyor;
    expect((b.sayi, b.internetYok), (3, true));
    // Bekleyen yokken bağlantı kopması kimseyi ilgilendirmez.
    expect(
      hal(son: an, etkinlik: const Ulasamadi(internetYok: true)),
      isA<Esitlendi>(),
    );
    // Hiç eşitlenmemişken ulaşılamadıysa "geliyor" denmez.
    expect(hal(etkinlik: const Ulasamadi(internetYok: false)), isA<Bekliyor>());
  });

  test('tanınmayan durum yok sayılır', () {
    expect(HesapDurumu.oku('dolu'), HesapDurumu.dolu);
    expect(HesapDurumu.oku('yeni sürümün'), isNull);
  });

  test('duran hesabın nedeni her şeyden önce gelir', () {
    for (final (durum, tur) in [
      (HesapDurumu.cikarildi, isA<Cikarildi>()),
      (HesapDurumu.acilamadi, isA<Acilamadi>()),
      (HesapDurumu.guncelle, isA<SurumEski>()),
      (HesapDurumu.dolu, isA<Doldu>()),
    ]) {
      expect(hal(durum: durum, son: an, bekleyen: 2), tur);
    }
  });
}
