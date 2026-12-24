import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mim/features/hatirlatma/data/ayar_deposu.dart';
import 'package:mim/features/hatirlatma/data/telefon_bildirimleri.dart';
import 'package:mim/features/hatirlatma/data/telefon_kanali.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';

/// Hatırlatma için gereken telefon ayarları; testler sahtesini verir.
abstract interface class TelefonIzinleri {
  /// Gereken ayarların şimdiki durumu.
  Future<Izinler> oku();

  /// İzni ister veya ayarını açar.
  Future<void> ac(Izin izin);

  /// Rahatsız Etmeyin veya Odak açıkken gösterme izni. Android'de ayar
  /// gerekiyorsa açar ve `false` verir.
  Future<bool> odagiAc();

  /// Android'de Rahatsız Etmeyin istisnasını uygular; iPhone'da bildirimle
  /// birlikte kurulur.
  Future<void> odagiUygula({required bool acik});
}

/// Telefonun kendi ayarları.
class GercekTelefonIzinleri implements TelefonIzinleri {
  /// Bir kez istenen izinler [_ayarlar] içinde tutulur.
  new(this._ayarlar) : _paket = FlutterLocalNotificationsPlugin();

  final AyarDeposu _ayarlar;
  final FlutterLocalNotificationsPlugin _paket;

  AndroidFlutterLocalNotificationsPlugin get _android =>
      _paket.resolvePlatformSpecificImplementation()!;
  IOSFlutterLocalNotificationsPlugin get _ios =>
      _paket.resolvePlatformSpecificImplementation()!;

  bool get _iphone => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<Izinler> oku() async {
    if (_iphone) {
      final izin = await _ios.checkPermissions();
      return Izinler({Izin.bildirim: izin?.isEnabled ?? false});
    }
    final d = await _durum();
    return Izinler({
      Izin.bildirim: await _android.areNotificationsEnabled() ?? false,
      Izin.alarm: await _android.canScheduleExactNotifications() ?? false,
      Izin.pil: d.pil,
      if (d.xiaomi)
        // Telefon söylemezse ayara gidilmiş olması yeter sayılır.
        Izin.otomatikBaslatma:
            d.otomatik ?? await _ayarlar.acik(Ayar.otomatikBaslatmaAcildi),
    });
  }

  Future<({int surum, bool xiaomi, bool pil, bool? otomatik})> _durum() async {
    final d = (await telefonKanali.invokeMapMethod<String, Object?>('durum'))!;
    return (
      surum: d['surum']! as int,
      xiaomi: d['xiaomi']! as bool,
      pil: d['pil']! as bool,
      otomatik: d['otomatik'] as bool?,
    );
  }

  @override
  Future<void> ac(Izin izin) async {
    switch (izin) {
      case Izin.bildirim:
        await _bildirimIste();
      case Izin.alarm:
        await _android.requestExactAlarmsPermission();
      case Izin.pil:
        await telefonKanali.invokeMethod<void>('pilAc');
      case Izin.otomatikBaslatma:
        await telefonKanali.invokeMethod<void>('otomatikAc');
        await _ayarlar.yaz(Ayar.otomatikBaslatmaAcildi, acik: true);
    }
  }

  /// Telefon izin sorusunu bir kez gösterir; sonrasında tek yol ayarlardır.
  Future<void> _bildirimIste() async {
    // Android 13'ten önce böyle bir soru yoktur.
    final soruVar = _iphone || (await _durum()).surum >= 33;
    if (soruVar && !await _ayarlar.acik(Ayar.bildirimSoruldu)) {
      await _ayarlar.yaz(Ayar.bildirimSoruldu, acik: true);
      if (_iphone) {
        await _ios.requestPermissions(alert: true, sound: true);
      } else {
        await _android.requestNotificationsPermission();
      }
    } else {
      await _paket.openAppNotificationSettings();
    }
  }

  @override
  Future<bool> odagiAc() async {
    if (_iphone) return true;
    if (await _android.hasNotificationPolicyAccess() ?? false) return true;
    await _android.requestNotificationPolicyAccess();
    return await _android.hasNotificationPolicyAccess() ?? false;
  }

  @override
  Future<void> odagiUygula({required bool acik}) async {
    if (_iphone) return;
    await _android.createNotificationChannel(
      AndroidNotificationChannel(
        hatirlatmaKanali.id,
        hatirlatmaKanali.name,
        description: hatirlatmaKanali.description,
        importance: hatirlatmaKanali.importance,
        bypassDnd: acik,
      ),
    );
  }
}
