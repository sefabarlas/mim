import 'dart:convert';
import 'dart:typed_data';

import 'package:mim/features/hesap/data/hesap_kanali.dart';

/// Kasanın içi: bu telefonun oturumu ve görevleri açan anahtar. Metne
/// dökülmez, günlüğe yazılmaz.
class KasaIcerigi {
  /// İçerik.
  const new({
    required this.cihaz,
    required this.jeton,
    this.anahtar,
    this.googleHesabi,
  });

  /// Sunucunun bu telefona verdiği ad.
  final String cihaz;

  /// Sunucunun girişte verdiği jeton.
  final String jeton;

  /// Görevlerin şifreleme anahtarı; daha bulunmadıysa boş.
  final Uint8List? anahtar;

  /// Anahtarın durduğu Drive'ın e-postası. Yalnız burada durur, hiçbir yere
  /// gönderilmez.
  final String? googleHesabi;
}

/// Oturumun telefonda durduğu yer. Telefonun yedeğine girmez.
abstract interface class Kasa {
  /// Duran içerik; boşsa veya bozuksa `null`. Telefon kasayı açamıyorsa
  /// [KasaHatasi] atar: açılamayan kasa boş sayılmaz.
  Future<KasaIcerigi?> oku();

  /// Eskisinin yerine [yeni]yi koyar.
  Future<void> yaz(KasaIcerigi yeni);

  /// Boşaltır.
  Future<void> sil();
}

/// Telefon kasaya ulaşamadı. Ayrıntı taşımaz.
class KasaHatasi implements Exception {
  /// Hata.
  const new();

  @override
  String toString() => 'KasaHatasi';
}

/// Android'de Keystore anahtarıyla şifreli dosya, iPhone'da Keychain.
class TelefonKasasi implements Kasa {
  /// Kasa.
  const new();

  @override
  Future<KasaIcerigi?> oku() async {
    final bayt = await _iste<Uint8List>('kasaOku');
    return bayt == null ? null : _coz(bayt);
  }

  @override
  Future<void> yaz(KasaIcerigi yeni) => _iste<void>(
    'kasaYaz',
    utf8.encode(
      jsonEncode({
        'cihaz': yeni.cihaz,
        'jeton': yeni.jeton,
        if (yeni.anahtar case final a?) 'anahtar': base64Url.encode(a),
        'googleHesabi': ?yeni.googleHesabi,
      }),
    ),
  );

  @override
  Future<void> sil() => _iste<void>('kasaSil');

  static Future<T?> _iste<T>(String is_, [Object? bilgi]) async {
    try {
      return await hesapKanali.invokeMethod<T>(is_, bilgi);
    } on Object {
      throw const KasaHatasi();
    }
  }

  static KasaIcerigi? _coz(Uint8List bayt) {
    try {
      final j = jsonDecode(utf8.decode(bayt));
      if (j case {'cihaz': final String cihaz, 'jeton': final String jeton}) {
        final anahtar = switch (j['anahtar']) {
          final String a => base64Url.decode(a),
          _ => null,
        };
        if (anahtar != null && anahtar.length != 32) return null;
        return KasaIcerigi(
          cihaz: cihaz,
          jeton: jeton,
          anahtar: anahtar,
          googleHesabi: j['googleHesabi'] as String?,
        );
      }
      return null;
    } on Object {
      return null;
    }
  }
}
