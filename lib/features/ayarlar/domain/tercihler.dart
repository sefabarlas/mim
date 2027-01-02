import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Ekranın açık mı koyu mu olacağı.
enum TemaSecimi {
  /// Telefon açıksa açık, koyuysa koyu.
  telefon('Telefon ayarı'),

  /// Hep açık.
  acik('Açık'),

  /// Hep koyu.
  koyu('Koyu');

  new(this.metin);

  /// Ayarlarda yazan.
  final String metin;
}

/// Her gün veya haftada bir gelen bildirimin ayarı.
typedef GunlukBildirim = ({bool acik, GunSaati saat});

/// Ayarlar'da seçilenler. Verilmeyen, ürün belgesindeki varsayılandır.
final class Tercihler {
  /// Tercihleri kurar.
  const new({
    this.sabahOzeti = (acik: true, saat: const GunSaati(8, 30)),
    this.aksamSorusu = (acik: true, saat: const GunSaati(21, 0)),
    this.haftalikBakis = (acik: true, saat: const GunSaati(19, 0)),
    this.haftalikGun = DateTime.sunday,
    this.bolumler = const GunBolumleri(),
    this.adiGizle = false,
    this.haberler = true,
    this.tema = TemaSecimi.telefon,
  });

  /// O günün işleri ve gecikenler.
  final GunlukBildirim sabahOzeti;

  /// "Aklında kalan bir şey var mı?"
  final GunlukBildirim aksamSorusu;

  /// Bekleyen tarihsiz işler; [haftalikGun] günü gelir.
  final GunlukBildirim haftalikBakis;

  /// Haftalık bakışın günü: pazartesi 1, pazar 7.
  final int haftalikGun;

  /// "Yarın akşam" yazılınca akşamın saati.
  final GunBolumleri bolumler;

  /// Bildirimde görevin adı yerine "Bir hatırlatman var" yazsın mı.
  final bool adiGizle;

  /// Verilen işin alındığı ve bittiği, sessiz bir bildirimle görünsün mü.
  final bool haberler;

  /// Tema.
  final TemaSecimi tema;
}
