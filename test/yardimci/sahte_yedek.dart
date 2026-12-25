import 'package:mim/features/yedek/data/yedek_klasoru.dart';

/// Bellekteki yedek klasörleri ve seçiciler.
class SahteYedekKlasoru implements YedekKlasoru {
  /// [secilir] değilse iPhone gibidir: tek klasörü hep vardır.
  new({this.secilir = true});

  @override
  final bool secilir;

  /// Klasör adresine göre dosyalar.
  final klasorler = <String?, Map<String, List<int>>>{
    null: {},
    'content://mim': {},
  };

  /// Klasör seçicide seçilecek olan; `null` vazgeçmektir.
  SecilenKlasor? secilecek = (adres: 'content://mim', ad: 'Belgeler/Mim');

  /// Dosya seçicide seçilecek olan; `null` vazgeçmektir.
  List<int>? secilenDosya;

  /// Klasöre ulaşılamasın.
  bool kopuk = false;

  /// Yazma başarısız olsun.
  bool dolu = false;

  /// Yazılanın yalnız bu kadarı dosyaya geçsin.
  int? yarim;

  /// Silme başarısız olsun.
  bool silinemez = false;

  /// Yapılanlar: "yaz mim-…", "sil …".
  final islemler = <String>[];

  /// Seçilen klasördeki veya iPhone'un klasöründeki dosyaların adları.
  List<String> get adlar =>
      [...klasorler[secilir ? 'content://mim' : null]!.keys]..sort();

  /// Klasöre dışarıdan dosya koyar.
  void koy(String ad, List<int> icerik) =>
      klasorler[secilir ? 'content://mim' : null]![ad] = icerik;

  Map<String, List<int>> _klasor(String? adres) =>
      (kopuk ? null : klasorler[adres]) ??
      (throw const KlasorHatasi(ulasilamiyor: true));

  @override
  Future<SecilenKlasor?> sec() async => secilecek;

  @override
  Future<List<int>?> dosyaSec() async => secilenDosya;

  @override
  Future<List<KlasorDosyasi>> dosyalar(String? klasor) async => [
    for (final ad in _klasor(klasor).keys)
      (kimlik: '${klasor ?? ''}|$ad', ad: ad),
  ];

  @override
  Future<List<int>> oku(String kimlik, {int? enCok}) async {
    final (klasor, ad) = _coz(kimlik);
    final icerik =
        _klasor(klasor)[ad] ?? (throw const KlasorHatasi(ulasilamiyor: false));
    return icerik.take(enCok ?? icerik.length).toList();
  }

  @override
  Future<String> yaz(String? klasor, String ad, List<int> icerik) async {
    final dosyalar = _klasor(klasor);
    if (dolu) throw const KlasorHatasi(ulasilamiyor: false);
    islemler.add('yaz $ad');
    dosyalar[ad] = icerik.take(yarim ?? icerik.length).toList();
    return '${klasor ?? ''}|$ad';
  }

  @override
  Future<void> sil(String kimlik) async {
    final (klasor, ad) = _coz(kimlik);
    if (silinemez) throw const KlasorHatasi(ulasilamiyor: false);
    islemler.add('sil $ad');
    _klasor(klasor).remove(ad);
  }

  static (String?, String) _coz(String kimlik) {
    final [klasor, ad] = kimlik.split('|');
    return (klasor.isEmpty ? null : klasor, ad);
  }
}
