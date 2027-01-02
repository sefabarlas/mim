import 'package:flutter/services.dart';

/// Telefonun bildirim adresi. Firebase'e yalnız buradan, yalnız girilmişken
/// gidilir; testler sahtesini verir.
abstract interface class BildirimAdresi {
  /// Adres; bu telefona bildirim gelemiyorsa `null`. Alınamazsa atar.
  Future<String?> al();

  /// Adres silinir: hesaptan çıkan telefona bildirim gelmez.
  Future<void> birak();
}

/// Firebase'e girip çıkan yerel yan: `HaberKanali.kt` ve `HaberKanali.swift`.
/// Derlemede Firebase ayarı yoksa `al` boş döner.
const haberKanali = MethodChannel('mim/haber');

/// Telefonun Firebase'deki adresi.
class TelefonAdresi implements BildirimAdresi {
  /// Yerel kanalı kullanır.
  const new();

  @override
  Future<String?> al() => haberKanali.invokeMethod<String>('adres');

  @override
  Future<void> birak() => haberKanali.invokeMethod<void>('birak');
}
