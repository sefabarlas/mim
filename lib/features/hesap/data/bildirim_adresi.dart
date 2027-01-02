import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Telefonun bildirim adresi. Firebase'e yalnız buradan, yalnız girilmişken
/// gidilir; testler sahtesini verir.
abstract interface class BildirimAdresi {
  /// Adres; bu telefona bildirim gelemiyorsa `null`. Alınamazsa atar.
  Future<String?> al();

  /// iPhone'da bildirimi açan eklentiye gerekenleri bırakır; `null` ise
  /// duranı siler. Android'de bildirimi Mim'in kendisi açar.
  Future<void> eklentiyeBirak(EklentiBilgisi? bilgi);

  /// Adres ve eklentiye bırakılan silinir: hesaptan çıkan telefona bildirim
  /// gelmez.
  Future<void> birak();
}

/// Kapalı Mim'in haberini açan `MimBildirim` eklentisine gerekenler. `anahtar`
/// yalnız bildirimleri açar; asıl anahtar eklentiye verilmez.
typedef EklentiBilgisi = ({
  String jeton,
  String alan,
  String nesil,
  Uint8List anahtar,
  String? karsiAd,
  bool gizli,
  bool odakta,
});

/// Firebase'e girip çıkan yerel yan: `HaberKanali.kt` ve `HaberKanali.swift`.
/// Derlemede Firebase ayarı yoksa `al` boş döner.
const haberKanali = MethodChannel('mim/haber');

/// Telefonun Firebase'deki adresi.
class TelefonAdresi implements BildirimAdresi {
  /// Yerel kanalı kullanır; eklenti `sunucu`ya "ulaştı" der.
  const new(this._sunucu);

  final Uri _sunucu;

  // Firebase yanıt vermezse eşitleme onu beklemez; sonrakinde yine sorulur.
  @override
  Future<String?> al() => haberKanali
      .invokeMethod<String>('adres')
      .timeout(const Duration(seconds: 10));

  @override
  Future<void> eklentiyeBirak(EklentiBilgisi? b) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await haberKanali.invokeMethod<void>(
      'eklenti',
      b == null
          ? null
          : jsonEncode({
              'sunucu': _sunucu.origin,
              'jeton': b.jeton,
              'alan': b.alan,
              'nesil': b.nesil,
              'anahtar': base64UrlEncode(b.anahtar),
              'karsiAd': b.karsiAd,
              'gizli': b.gizli,
              'odakta': b.odakta,
            }),
    );
  }

  @override
  Future<void> birak() => haberKanali.invokeMethod<void>('birak');
}
