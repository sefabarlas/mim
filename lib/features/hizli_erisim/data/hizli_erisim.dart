import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Widget, kutucuk ve kısayolların telefon tarafı: `HizliErisim.kt`,
/// `HizliErisim.swift`. Testler sahtesini verir.
abstract interface class HizliErisim {
  /// Widget'ın özetini yazar ve widget'ı yeniler. Uygulama kapalıyken, bildirim
  /// düğmesinin motorunda da çalışır.
  Future<void> ozetYaz(String ozet);

  /// Uygulama kapalıyken yapılan işin hemen gitmesini ister; internet yoksa
  /// bağlanınca gider. Bildirim düğmesinin motorunda çalışır.
  Future<void> gonderIste();

  /// Uygulama açıkken yeni istek gelince [geldi] çalışır.
  void dinle(VoidCallback geldi);

  /// Bekleyen isteği alır: "yaz", "sesle", "bugun" veya `gorev/<kimlik>`. Yoksa `null`.
  Future<String?> istekAl();

  /// Ana ekranda Mim widget'ı var mı.
  Future<bool> widgetVar();

  /// Telefonun widget ekleme penceresini ister; açamıyorsa `false` döner.
  /// Yalnız Android'de vardır.
  Future<bool> widgetEkle();
}

/// Telefonun kendisi.
class TelefonHizliErisimi implements HizliErisim {
  /// Telefonla konuşur.
  const new();

  static const _kanal = MethodChannel('mim/hizli');

  @override
  Future<void> ozetYaz(String ozet) async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // App Group'un yerini yalnız yerel taraf bilir.
      return await _kanal.invokeMethod<void>('ozetYaz', ozet);
    }
    await _birak('ozet.json', ozet);
  }

  @override
  Future<void> gonderIste() => defaultTargetPlatform == TargetPlatform.iOS
      ? _kanal.invokeMethod<void>('gonder')
      : _birak('gonder', '');

  /// Android'de bildirim düğmesi, bizim kanalımızın olmadığı bir motorda
  /// çalışır. Dosyayı `MimUygulamasi.kt` izler: widget'ı yeniler veya
  /// göndermeyi başlatır.
  static Future<void> _birak(String ad, String icerik) async {
    final kok = await getApplicationSupportDirectory();
    final klasor = await Directory('${kok.path}/widget').create();
    // Uygulama ile düğmenin motoru aynı anda yazarsa birbirini bozmasın.
    final gecici = File('${klasor.path}/${Isolate.current.hashCode}.yeni');
    await gecici.writeAsString(icerik, flush: true);
    await gecici.rename('${klasor.path}/$ad');
  }

  @override
  void dinle(VoidCallback geldi) =>
      _kanal.setMethodCallHandler((_) async => geldi());

  @override
  Future<String?> istekAl() => _kanal.invokeMethod<String>('istekAl');

  @override
  Future<bool> widgetVar() async =>
      await _kanal.invokeMethod<bool>('widgetVar') ?? true;

  @override
  Future<bool> widgetEkle() async =>
      await _kanal.invokeMethod<bool>('widgetEkle') ?? false;
}
