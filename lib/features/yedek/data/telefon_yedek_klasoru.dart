import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';

/// Klasör ve dosya seçicileri: `YedekKlasoru.kt`, `YedekDosyasi.swift`.
const yedekKanali = MethodChannel('mim/yedek');

/// Kullanıcının seçtiği Android klasörü. Dosyalara depolama izniyle değil,
/// seçilen klasöre verilen kalıcı erişimle ulaşılır.
class AndroidYedekKlasoru implements YedekKlasoru {
  /// Telefonla konuşur.
  const new();

  @override
  bool get secilir => true;

  @override
  Future<SecilenKlasor?> sec() async {
    final secilen = await _cagir<Map<Object?, Object?>>('klasorSec');
    if (secilen == null) return null;
    return (
      adres: secilen['adres']! as String,
      ad: _ad(secilen['belge']! as String, secilen['ad']! as String),
    );
  }

  /// "primary:Documents/Mim" yolu söyler: "Documents/Mim". Yolu olmayan
  /// klasörün yalnız [gorunen] adı vardır.
  static String _ad(String belge, String gorunen) => switch (belge.split(':')) {
    [final kok, final yol]
        when yol.isNotEmpty &&
            RegExp(r'^(primary|\w{4}-\w{4})$').hasMatch(kok) =>
      yol,
    _ => gorunen,
  };

  @override
  Future<List<int>?> dosyaSec() => _dosyaSec();

  @override
  Future<List<KlasorDosyasi>> dosyalar(String? klasor) async => [
    for (final d
        in await _cagir<List<Object?>>('dosyalar', {'klasor': klasor}) ??
            const [])
      if (d case [final String kimlik, final String ad])
        (kimlik: kimlik, ad: ad),
  ];

  @override
  Future<List<int>> oku(String kimlik, {int? enCok}) async =>
      (await _cagir<Uint8List>('oku', {'kimlik': kimlik, 'enCok': enCok}))!;

  @override
  Future<String> yaz(String? klasor, String ad, List<int> icerik) async =>
      (await _cagir<String>('yaz', {
        'klasor': klasor,
        'ad': ad,
        'icerik': Uint8List.fromList(icerik),
      }))!;

  @override
  Future<void> sil(String kimlik) => _cagir<void>('sil', {'kimlik': kimlik});
}

/// iPhone'da Mim'in Belgeler klasörü; Dosyalar'da "Mim" adıyla görünür.
class IphoneYedekKlasoru implements YedekKlasoru {
  /// `kok`, Belgeler klasörünü verir.
  const new(this._kok);

  final Future<Directory> Function() _kok;

  @override
  bool get secilir => false;

  @override
  Future<SecilenKlasor?> sec() async => null;

  @override
  Future<List<int>?> dosyaSec() => _dosyaSec();

  @override
  Future<List<KlasorDosyasi>> dosyalar(String? klasor) => _dene(() async {
    final icindekiler = await (await _kok()).list().toList();
    return [
      for (final d in icindekiler)
        if (d is File)
          if (d.uri.pathSegments.last case final ad when !ad.startsWith('.'))
            (kimlik: ad, ad: ad),
    ];
  });

  @override
  Future<List<int>> oku(String kimlik, {int? enCok}) => _dene(() async {
    final dosya = await _dosya(kimlik);
    if (enCok == null) return await dosya.readAsBytes();
    return [for (final p in await dosya.openRead(0, enCok).toList()) ...p];
  });

  @override
  Future<String> yaz(String? klasor, String ad, List<int> icerik) =>
      _dene(() async {
        // Yarım kalırsa Dosyalar'da görünmesin.
        final gecici = await _dosya('.$ad.yeni');
        try {
          await gecici.writeAsBytes(icerik, flush: true);
          await gecici.rename((await _dosya(ad)).path);
        } on FileSystemException {
          if (gecici.existsSync()) await gecici.delete();
          rethrow;
        }
        return ad;
      });

  @override
  Future<void> sil(String kimlik) =>
      _dene(() async => await (await _dosya(kimlik)).delete());

  Future<File> _dosya(String ad) async => File('${(await _kok()).path}/$ad');

  static Future<T> _dene<T>(Future<T> Function() yap) async {
    try {
      return await yap();
    } on FileSystemException {
      throw const KlasorHatasi(ulasilamiyor: false);
    }
  }
}

Future<List<int>?> _dosyaSec() => _cagir<Uint8List>('dosyaSec');

/// Telefonun hatasında metin tutulmaz; yalnız klasörün mü dosyanın mı olduğu.
Future<T?> _cagir<T>(String ad, [Map<String, Object?>? bilgi]) async {
  try {
    return await yedekKanali.invokeMethod<T>(ad, bilgi);
  } on PlatformException catch (h) {
    throw KlasorHatasi(ulasilamiyor: h.code == 'klasor');
  }
}
