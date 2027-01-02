import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Haber veren bildirimin şifreli içeriği. Not ve alt görev taşınmaz.
/// iPhone eklentisi de okur; biçimi `haber.json` örnekleri sabitler.
typedef HaberIcerigi = ({
  HaberTuru tur,

  /// Haberi gönderen kişinin adı.
  String kim,

  /// İşin kimliği.
  String gorev,

  /// İşin adı; uzunsa kesilir.
  String ad,
  Gun? tarih,
  GunSaati? saat,
});

/// Sunucudan gelen bildirimin açılmış hâli. `okundu`, bu telefon o değişikliği
/// zaten eşitlemişse doğrudur.
typedef GelenHaber = ({
  HaberIcerigi icerik,
  int sira,
  String? karsiAd,
  bool okundu,
});

/// Bildirimde taşınan adın en çok harfi.
const enUzunHaberAdi = 200;

/// [h]nin şifrelenecek hâli.
Map<String, Object?> haberJson(HaberIcerigi h) => {
  'tur': h.tur.name,
  'kim': h.kim,
  'gorev': h.gorev,
  'ad': h.ad.runes.length <= enUzunHaberAdi
      ? h.ad
      : '${String.fromCharCodes(h.ad.runes.take(enUzunHaberAdi))}…',
  if (h.tarih case final t?) 'tarih': t.iso,
  if (h.saat case final s?) 'saat': s.metin,
};

/// Açılan içerik; bu sürüm tanımıyorsa `null`.
HaberIcerigi? haberCoz(Object? json) {
  if (json
      case {
        'tur': final String tur,
        'kim': final String kim,
        'gorev': final String gorev,
        'ad': final String ad,
      }
      when HaberTuru.values.asNameMap().containsKey(tur)) {
    try {
      final tarih = json['tarih'] as String?;
      final saat = json['saat'] as String?;
      return (
        tur: HaberTuru.values.byName(tur),
        kim: kim,
        gorev: gorev,
        ad: ad,
        tarih: tarih == null ? null : Gun.coz(tarih),
        saat: saat == null ? null : GunSaati.dene(saat),
      );
    } on Object {
      return null;
    }
  }
  return null;
}
