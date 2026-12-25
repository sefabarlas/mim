import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/domain/seri.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Sabah özeti bu kadar gün için önceden kurulur.
const ozetGunu = 7;

/// Günlük bildirimlerin baktığı açık iş. `tarih` yoksa iş haftalık bakıştadır.
typedef AcikIs = ({String ad, Gun? tarih, GunSaati? saat, Seri? seri});

/// Bir sabahın özeti: günü gelmiş bütün işlerin sayısı, bunlardan gecikenler ve
/// özetten sonraki ilk saatli iş.
typedef SabahOzeti = ({
  DateTime an,
  int sayi,
  int geciken,
  ({GunSaati saat, String ad})? ilk,
});

/// Bekleyen tarihsiz işlerin sayısı.
typedef HaftalikBakis = ({DateTime an, int sayi});

/// Kurulacak günlük bildirimler. Akşam sorusu ve haftalık bakış, anından sonra
/// kendiliğinden yinelenir. `kurulmayanOzet`, yeri olmayan ilk özetin anıdır.
typedef RitimPlani = ({
  List<SabahOzeti> ozetler,
  DateTime? kurulmayanOzet,
  DateTime? aksam,
  HaftalikBakis? haftalik,
});

/// Açık [isler]e göre günlük bildirimler. Sonraki günler, hiçbir iş bitmeyecek
/// gibi hesaplanır; biten iş planı yeniden kurdurur. Gösterecek iş yoksa özet
/// ve haftalık bakış yoktur.
RitimPlani ritimPlanla(
  Iterable<AcikIs> isler, {
  required DateTime simdi,
  required Tercihler tercihler,
}) {
  final tarihli = [
    for (final i in isler)
      if (i.tarih != null) i,
  ];
  final tarihsiz = isler.length - tarihli.length;
  final Tercihler(:sabahOzeti, :aksamSorusu, :haftalikBakis) = tercihler;
  final ilkGun = _siradakiGun(sabahOzeti.saat, simdi);
  return (
    ozetler: [
      if (sabahOzeti.acik)
        for (var i = 0; i < ozetGunu; i++)
          ?_ozet(tarihli, ilkGun.ekle(i), sabahOzeti.saat),
    ],
    kurulmayanOzet: sabahOzeti.acik
        ? _kurulmayan(tarihli, ilkGun.ekle(ozetGunu))?.saatte(sabahOzeti.saat)
        : null,
    aksam: aksamSorusu.acik
        ? _siradakiGun(aksamSorusu.saat, simdi).saatte(aksamSorusu.saat)
        : null,
    haftalik: haftalikBakis.acik && tarihsiz > 0
        ? (
            an: _haftaninGunu(
              tercihler.haftalikGun,
              _siradakiGun(haftalikBakis.saat, simdi),
            ).saatte(haftalikBakis.saat),
            sayi: tarihsiz,
          )
        : null,
  );
}

SabahOzeti? _ozet(List<AcikIs> isler, Gun gun, GunSaati saat) {
  final an = gun.saatte(saat);
  var sayi = 0;
  var geciken = 0;
  ({DateTime an, String ad})? ilk;
  for (final i in isler) {
    final fark = i.tarih!.compareTo(gun);
    if (fark > 0) continue;
    sayi++;
    final isAni = _gunundekiAn(i, gun);
    final gecti =
        isAni != null && !isAni.add(hatirlatmaAraliklari.last).isAfter(an);
    if (fark < 0 || gecti) geciken++;
    if (isAni == null || isAni.isBefore(an)) continue;
    if (ilk == null || isAni.isBefore(ilk.an)) ilk = (an: isAni, ad: i.ad);
  }
  if (sayi == 0) return null;
  return (
    an: an,
    sayi: sayi,
    geciken: geciken,
    ilk: ilk == null ? null : (saat: GunSaati.an(ilk.an), ad: ilk.ad),
  );
}

/// İşin [gun] günündeki anı. Önceki seferi bitmemiş tekrarlayan iş o gün de
/// hatırlatır.
DateTime? _gunundekiAn(AcikIs i, Gun gun) {
  final tarih = i.tarih!;
  final an = i.saat == null ? null : tarih.saatte(i.saat!);
  if (tarih == gun) return an;
  final sonraki = i.seri
      ?.sonrakiler(
        sonra: an ?? tarih.saatte(const GunSaati(23, 59)),
        enErken: gun.saatte(const GunSaati(0, 0)),
      )
      .firstOrNull;
  return sonraki != null && Gun.an(sonraki) == gun ? sonraki : null;
}

/// [enErken] gününden başlayarak özeti olacak ilk gün.
Gun? _kurulmayan(List<AcikIs> isler, Gun enErken) {
  Gun? ilk;
  for (final i in isler) {
    if (ilk == null || i.tarih!.compareTo(ilk) < 0) ilk = i.tarih;
  }
  return ilk == null || ilk.compareTo(enErken) > 0 ? ilk : enErken;
}

/// [saat]in daha gelmediği ilk gün: bugün veya yarın.
Gun _siradakiGun(GunSaati saat, DateTime simdi) {
  final bugun = Gun.an(simdi);
  return bugun.saatte(saat).isAfter(simdi) ? bugun : bugun.ekle(1);
}

/// [enErken] veya sonrasında haftanın [gun]ü.
Gun _haftaninGunu(int gun, Gun enErken) =>
    enErken.ekle((gun - enErken.haftaGunu) % 7);
