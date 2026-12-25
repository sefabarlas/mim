/// Yedek klasöründeki dosya; `kimlik` onu okumaya ve silmeye yarar.
typedef KlasorDosyasi = ({String kimlik, String ad});

/// Seçilen klasör: `adres`i telefon verir, `ad`ı ekranda yazar.
typedef SecilenKlasor = ({String adres, String ad});

/// Klasörle ilgili iş yapılamadı.
final class KlasorHatasi implements Exception {
  /// Klasörün kendisine mi ulaşılamadı.
  const new({required this.ulasilamiyor});

  /// Klasör silinmiş, taşınmış veya izni geri alınmış; yeniden seçilmeli.
  /// Değilse klasör yerinde, dosya yazılamadı veya okunamadı.
  final bool ulasilamiyor;

  @override
  String toString() =>
      'KlasorHatasi(${ulasilamiyor ? 'ulaşılamıyor' : 'dosya'})';
}

/// Yedeklerin durduğu yer: Android'de kullanıcının seçtiği klasör, iPhone'da
/// Dosyalar'daki Mim klasörü. İşler [KlasorHatasi] atabilir.
abstract interface class YedekKlasoru {
  /// Klasörü kullanıcı mı seçer. Seçmiyorsa adres hep `null`dır.
  bool get secilir;

  /// Telefonun klasör seçicisini açar; vazgeçilirse `null`.
  Future<SecilenKlasor?> sec();

  /// Telefonun dosya seçicisini açar ve seçileni okur; vazgeçilirse `null`.
  Future<List<int>?> dosyaSec();

  /// Klasördeki dosyalar.
  Future<List<KlasorDosyasi>> dosyalar(String? klasor);

  /// Dosyanın içeriği; [enCok] verilirse yalnız başı.
  Future<List<int>> oku(String kimlik, {int? enCok});

  /// Yeni dosya yazar ve kimliğini döner. Yarım kalan dosyayı bırakmaz.
  Future<String> yaz(String? klasor, String ad, List<int> icerik);

  /// Dosyayı siler.
  Future<void> sil(String kimlik);
}
