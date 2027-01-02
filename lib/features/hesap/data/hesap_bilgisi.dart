import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';

/// Girişin veya ikinci girişi eklemenin sonucu.
sealed class GirisSonucu {
  const new();
}

/// Tamam.
final class Girdi extends GirisSonucu {
  /// Sonuç.
  const new();
}

/// Kişi Google veya Apple penceresini kapattı; hata değildir.
final class Vazgecildi extends GirisSonucu {
  /// Sonuç.
  const new();
}

/// Hem telefonda hem hesapta veri var; `birlestir` veya `vazgec` beklenir.
final class Birlesecek extends GirisSonucu {
  /// Sonuç.
  const new(this.gorev);

  /// Telefondaki açık görev sayısı.
  final int gorev;
}

/// Olmadı; telefonda ve sunucuda bir şey değişmedi.
final class Girilemedi extends GirisSonucu {
  /// Sonuç.
  const new(this.neden);

  /// Neden olmadığı.
  final GirisSorunu neden;
}

/// Girişin neden başlamadığı.
enum GirisSorunu {
  /// Mim'in sunucusuna ulaşılamadı.
  baglanamadi,

  /// Google'a, Apple'a veya anahtarın durduğu yere ulaşılamadı.
  saglayici,

  /// Sunucu yeni hesap açmıyor.
  kayitKapali,

  /// Drive izni verilmedi.
  izinYok,

  /// iPhone'da iCloud kapalı.
  icloudKapali,

  /// Anahtarı koyacak yer yok: Drive veya iCloud dolu.
  yerDolu,

  /// Bu Google hesabı başka bir Mim hesabında.
  kullaniliyor,

  /// Bu Mim sunucu için eski.
  guncelle,

  /// Telefon oturumu saklayamadı.
  telefon,
}

/// Silerek çıkılmadı: telefonda, kişinin kabul ettiğinden çok gönderilmemiş
/// değişiklik var.
class GonderilmemisVar implements Exception {
  /// Hata.
  const new(this.bekleyen);

  /// Şu an gönderilmeyi bekleyen kayıt sayısı.
  final int bekleyen;

  @override
  String toString() => 'GonderilmemisVar';
}

/// Ekranların gördüğü hesap.
sealed class HesapBilgisi {
  const new();
}

/// Hesaba girilmemiş.
final class Girilmemis extends HesapBilgisi {
  /// Bilgi.
  const new();
}

/// Hesaba girilmiş.
final class Girilmis extends HesapBilgisi {
  /// Bilgi.
  const new({
    required this.hal,
    required this.bekleyen,
    required this.girisler,
    required this.telefonlar,
    this.kopuk,
  });

  /// Eşitlemenin durumu.
  final EsitlemeHali hal;

  /// Hesaba ulaşmamış kayıt sayısı; [hal] ne olursa olsun bilinir. Görevler
  /// telefondan silinmeden önce bu söylenir.
  final int bekleyen;

  /// Bağlı girişler.
  final Set<Saglayici> girisler;

  /// Hesaptaki telefonlar; bu telefon başta.
  final List<TelefonBilgisi> telefonlar;

  /// Şu an eşitlenemiyorsa son eşitlemenin anı; eşitleniyorsa `null`.
  final DateTime? kopuk;
}

/// Hesaptaki bir telefon. `ad` ve `sonEsitleme` daha öğrenilmediyse boştur.
typedef TelefonBilgisi = ({
  String cihaz,
  String? ad,
  String? platform,
  DateTime? sonEsitleme,
  bool bu,
});
