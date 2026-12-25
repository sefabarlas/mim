import 'package:flutter/foundation.dart' show immutable;

/// Son yedek neden alınamadı.
enum YedekAriza {
  /// Klasöre ulaşılamıyor.
  klasor,

  /// Klasör yerinde ama yazılamıyor.
  yazma,
}

/// Bu telefonun yedekleri ne durumda.
@immutable
class YedekDurumu {
  /// Alanlarıyla.
  const new({
    required this.gunluk,
    required this.secilir,
    this.klasor,
    this.klasorAdi,
    this.son,
    this.ariza,
  });

  /// Her gün kendiliğinden alınsın mı.
  final bool gunluk;

  /// Klasörü kullanıcı mı seçer; iPhone'da yeri bellidir.
  final bool secilir;

  /// Seçilen klasörün adresi.
  final String? klasor;

  /// Seçilen klasörün ekrandaki adı.
  final String? klasorAdi;

  /// Son başarılı yedeğin anı.
  final DateTime? son;

  /// Son deneme başarısızsa nedeni.
  final YedekAriza? ariza;

  /// Yedek alınabilecek bir yer var mı.
  bool get yeriVar => !secilir || klasor != null;
}
