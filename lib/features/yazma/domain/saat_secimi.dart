import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/features/yazma/domain/saat_kaliplari.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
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
    final bolumSaati = bolumler.saati(yazilan.bolum!);
    final gun = tarih ?? bugun;
    if (_ertesiGune(yazilan.bolum!, bolumSaati)) {
      // "Bu gece" 00:10'da yazıldıysa 00:30 daha bugündür.
      final bugune = gun == bugun && _gelecekte(gun, bolumSaati, simdi);
      return (bugune ? gun : gun.ekle(1), bolumSaati);
    }
    return (gun, _gelecekte(gun, bolumSaati, simdi) ? bolumSaati : null);
  }

  final adaylar = _adaylar(saat, yazilan);
  if (tarih != null && tarih != bugun) {
    // "Yarın gece 12", yarının sonudur; başı değil.
    final a = adaylar.first.saat == 0 && yazilan.bolum != null
        ? adaylar.last
        : adaylar.first;
    final (:gun, :saat) = _an(a, yazilan);
    return (tarih.ekle(gun), saat);
  }

  for (final gun in [bugun, if (tarih == null) bugun.ekle(1)]) {
    for (final a in adaylar) {
      final an = _an(a, yazilan);
      final adayGun = gun.ekle(an.gun);
      if (_gelecekte(adayGun, an.saat, simdi)) return (adayGun, an.saat);
    }
  }
  return (bugun, null);
}

/// Tekrarın her seferindeki saati. Yazıldığı ana bağlı değildir: "her gün
/// 9’da" akşam yazılsa da 09:00'dur. `ertesi`, "her cuma gece 12’de" gibi
/// takvimde ertesi güne düşen saattir.
({GunSaati saat, bool ertesi}) tekrarSaati(
  YazilanSaat yazilan,
  GunBolumleri bolumler,
) {
  final saat = yazilan.saat;
  if (saat == null) {
    final bolumSaati = bolumler.saati(yazilan.bolum!);
    return (saat: bolumSaati, ertesi: _ertesiGune(yazilan.bolum!, bolumSaati));
  }
  final adaylar = _adaylar(saat, yazilan);
  return (
    saat: _an(adaylar.first, yazilan).saat,
    ertesi: _an(adaylar.last, yazilan).gun > 0,
  );
}

/// [baslangic] gününden başlayan tekrarın kuralı ve ilk seferi. O gün saat
/// geçmişse sonraki seferdir.
(Tekrar, Gun, GunSaati?) tekrarSec(
  Tekrar Function(Gun) kur, {
  required Gun baslangic,
  required YazilanSaat? yazilan,
  required DateTime simdi,
  required GunBolumleri bolumler,
}) {
  final kural = kur(baslangic);
  if (yazilan == null) return (kural, kural.ilk(baslangic), null);

  final (:saat, :ertesi) = tekrarSaati(yazilan, bolumler);
  final tekrar = ertesi && kural is HaftalikTekrar
      ? HaftalikTekrar([for (final g in kural.gunler) g % 7 + 1], kural.aralik)
      : kural;
  final ilk = tekrar.ilk(baslangic);
  return (
    tekrar,
    _gelecekte(ilk, saat, simdi) ? ilk : tekrar.ilk(ilk.ekle(1)),
    saat,
  );
}

/// Adayın dakikalı anı. "Gece on ikiye çeyrek kala" bir önceki güne düşer.
({int gun, GunSaati saat}) _an(_Aday a, YazilanSaat yazilan) {
  final dakika = a.saat * 60 + yazilan.dakika - yazilan.once;
  return (
    gun: a.gun + (dakika < 0 ? -1 : 0),
    saat: GunSaati(dakika % 1440 ~/ 60, dakika % 60),
  );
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

/// Gece yarısından sonraya ayarlanan gece, takvimde ertesi güne düşer.
bool _ertesiGune(GunBolumu bolum, GunSaati saat) =>
    bolum == GunBolumu.gece && saat.saat < 6;

bool _gelecekte(Gun gun, GunSaati saat, DateTime simdi) =>
    DateTime(gun.yil, gun.ay, gun.gun, saat.saat, saat.dakika).isAfter(simdi);
