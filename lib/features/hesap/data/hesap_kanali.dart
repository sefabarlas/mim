import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Kasanın, Apple girişinin ve iCloud'un yerel yanı: `HesapKanali.kt` ve
/// `HesapKanali.swift`. Hata yalnız kod taşır.
const hesapKanali = MethodChannel('mim/hesap');

/// Öbür telefonlarda görünecek ad: "Redmi Note 15", "iPhone".
Future<String> telefonAdi() async {
  try {
    final ad = (await hesapKanali.invokeMethod<String>('telefonAdi'))?.trim();
    if (ad != null && ad.isNotEmpty) return ad.substring(0, min(60, ad.length));
  } on Object {
    // Ad yalnız gösterilir; alınamaması girişi durdurmaz.
  }
  return defaultTargetPlatform == TargetPlatform.iOS
      ? 'iPhone'
      : 'Android telefon';
}
