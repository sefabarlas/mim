import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/saat_kaliplari.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Yazılan günden kaç gün sonra, saat kaçta.
typedef _Aday = ({int gun, int saat});

/// Yazılan saatin gününü ve günün hangi yarısında olduğunu seçer.
///
/// Gün yazılmadıysa sıradaki uygun an alınır: "8’de" bugün 08:00, geçtiyse
/// 20:00, o da geçtiyse yarın 08:00'dir. Gün yazıldıysa değişmez; bugünse ve
/// saat geçtiyse görev saatsiz kalır.
(Gun, GunSaati?) saatSec(
  YazilanSaat yazilan, {
  required Gun? tarih,
  required DateTime simdi,
  required GunBolumleri bolumler,
}) {
  final bugun = Gun.an(simdi);

  final saat = yazilan.saat;
  if (saat == null) {
    final gun = tarih ?? bugun;
    final bolumSaati = bolumler.saati(yazilan.bolum!);
    return (gun, _gelecekte(gun, bolumSaati, simdi) ? bolumSaati : null);
  }

  final adaylar = _adaylar(saat, yazilan);
  GunSaati saati(_Aday a) => GunSaati(a.saat, yazilan.dakika);

  if (tarih != null && tarih != bugun) {
    // "Yarın gece 12", yarının sonudur; başı değil.
    final a = adaylar.first.saat == 0 && yazilan.bolum != null
        ? adaylar.last
        : adaylar.first;
    return (tarih.ekle(a.gun), saati(a));
  }

  for (final gun in [bugun, if (tarih == null) bugun.ekle(1)]) {
    for (final a in adaylar) {
      final adayGun = gun.ekle(a.gun);
      if (_gelecekte(adayGun, saati(a), simdi)) return (adayGun, saati(a));
    }
  }
  return (bugun, null);
}

/// [saat] yazımının gösterebileceği anlar, erkenden geçe.
List<_Aday> _adaylar(int saat, YazilanSaat yazilan) {
  final bolum = yazilan.bolum;
  final geceMi = bolum == GunBolumu.gece || bolum == GunBolumu.aksam;

  // Gece yarısı ve sonrası, takvimde ertesi güne düşer.
  if (geceMi && (saat == 0 || saat == 12 && !yazilan.kesin)) {
    return const [(gun: 0, saat: 0), (gun: 1, saat: 0)];
  }
  if (bolum == GunBolumu.gece && saat <= 6) {
    return [(gun: 0, saat: saat), (gun: 1, saat: saat)];
  }
  if (yazilan.kesin) return [(gun: 0, saat: saat)];

  final aksamustu = (gun: 0, saat: saat % 12 + 12);
  return switch (bolum) {
    GunBolumu.sabah => [(gun: 0, saat: saat)],
    GunBolumu.oglen => [if (saat <= 6) aksamustu else (gun: 0, saat: saat)],
    GunBolumu.aksam || GunBolumu.gece => [aksamustu],
    // 1–6 arası öğleden sonradır, 12 öğlendir.
    null when saat <= 6 || saat == 12 => [aksamustu],
    null => [(gun: 0, saat: saat), aksamustu],
  };
}

bool _gelecekte(Gun gun, GunSaati saat, DateTime simdi) =>
    DateTime(gun.yil, gun.ay, gun.gun, saat.saat, saat.dakika).isAfter(simdi);
