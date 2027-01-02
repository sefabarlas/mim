import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/data/telefon_kanali.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/haber_bildirimi.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:timezone/timezone.dart' as tz;

/// Android'de hatırlatmaların kanalı; ayarlarda "Hatırlatmalar" görünür.
const hatirlatmaKanali = AndroidNotificationChannel(
  'hatirlatma',
  'Hatırlatmalar',
  description: 'Saati gelen görevler.',
  importance: Importance.max,
);

/// Android'de günlük bildirimlerin kanalı. Ayrıdır ki Rahatsız Etmeyin ayarı
/// onlara geçmesin ve telefonun ayarlarında kendi başına kısılabilsin.
const gunlukKanali = AndroidNotificationChannel(
  'gunluk',
  'Günlük bildirimler',
  description: 'Sabah özeti, akşam sorusu ve haftalık bakış.',
);

/// Android'de ortak listenin sesli haberleri; ayarlarda "Ortak işler".
const ortakKanali = AndroidNotificationChannel(
  'ortak',
  'Ortak işler',
  description: 'Sana verilen iş, değişen saat ve bırakılan iş.',
  importance: Importance.high,
);

/// Android'de alınan ve biten işlerin haberi; ses çıkarmaz.
const sessizHaberKanali = AndroidNotificationChannel(
  'haber',
  'Alınan ve biten işler',
  description: 'Verdiğin iş alınınca veya bitince.',
  importance: Importance.low,
);

/// `flutter_local_notifications` ile kurulan bildirimler.
class TelefonBildirimleri implements Bildirimler {
  /// Paketin tek örneğini kullanır.
  new() : _paket = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _paket;

  bool get _android => defaultTargetPlatform == TargetPlatform.android;
  AndroidFlutterLocalNotificationsPlugin get _androidPaketi =>
      _paket.resolvePlatformSpecificImplementation()!;
  IOSFlutterLocalNotificationsPlugin get _iosPaketi =>
      _paket.resolvePlatformSpecificImplementation()!;

  @override
  int get kapasite => _android ? 390 : 54;

  @override
  Future<void> baslat({void Function(BildirimYaniti)? onDokun}) =>
      _paket.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('bildirim_ikonu'),
          iOS: DarwinInitializationSettings(
            // İzin, nedeni söylenerek Hatırlatma kontrolü ekranında istenir.
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
            defaultPresentBadge: false,
            notificationCategories: [
              for (final t in BildirimTuru.values)
                if (t.eylemler.isNotEmpty)
                  DarwinNotificationCategory(
                    t.name,
                    actions: [
                      for (final e in t.eylemler)
                        DarwinNotificationAction.plain(e.name, e.metin),
                    ],
                  ),
            ],
          ),
        ),
        onDidReceiveNotificationResponse: (y) {
          final yanit = yanitCoz(y.payload, y.actionId);
          if (yanit != null) onDokun?.call(yanit);
        },
        onDidReceiveBackgroundNotificationResponse: bildirimDugmesi,
      );

  @override
  Future<BildirimYaniti?> acilis() async {
    final a = await _paket.getNotificationAppLaunchDetails();
    final y = a?.notificationResponse;
    if (a == null || !a.didNotificationLaunchApp || y == null) return null;
    return yanitCoz(y.payload, y.actionId);
  }

  @override
  Future<bool> izinVar() async => _android
      ? await _androidPaketi.areNotificationsEnabled() ?? false
      : (await _iosPaketi.checkPermissions())?.isEnabled ?? false;

  @override
  Future<bool> kesinOlur() async =>
      !_android ||
      (await _androidPaketi.canScheduleExactNotifications() ?? false);

  @override
  Future<Map<int, String>> bekleyenler() async => {
    for (final b in await _paket.pendingNotificationRequests())
      b.id: bildirimImzasi(b.title, b.body, b.payload),
  };

  @override
  Future<Map<int, String>> gorunenler() async => {
    for (final b in await _paket.getActiveNotifications())
      ?b.id: bildirimImzasi(b.title, b.body, b.payload),
  };

  @override
  Future<void> kur(Bildirim b) {
    final kanal = b.tur.gunluk ? gunlukKanali : hatirlatmaKanali;
    return _paket.zonedSchedule(
      id: b.no,
      title: b.baslik,
      body: b.govde,
      payload: b.veri,
      // An bellidir; saat dilimi değişince kurucu yeniden hesaplar.
      scheduledDate: tz.TZDateTime.from(b.an, tz.UTC),
      matchDateTimeComponents: switch (b.tekrar) {
        BildirimTekrari.gunluk => DateTimeComponents.time,
        BildirimTekrari.haftalik => DateTimeComponents.dayOfWeekAndTime,
        null => null,
      },
      androidScheduleMode: b.kesin
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          kanal.id,
          kanal.name,
          channelDescription: kanal.description,
          channelBypassDnd: b.odakta,
          importance: kanal.importance,
          priority: b.tur.gunluk ? Priority.defaultPriority : Priority.max,
          styleInformation: b.tur.gunluk
              ? BigTextStyleInformation(b.govde ?? '')
              : null,
          category: AndroidNotificationCategory.reminder,
          color: MimRenkler.acik.marka,
          when: b.an.millisecondsSinceEpoch,
          timeoutAfter: b.omur?.inMilliseconds,
          actions: [
            for (final e in b.tur.eylemler)
              AndroidNotificationAction(e.name, e.metin),
          ],
        ),
        iOS: DarwinNotificationDetails(
          categoryIdentifier: b.tur.name,
          // Aynı görevin hatırlatmaları kilit ekranında tek grupta durur.
          threadIdentifier: b.gorev ?? b.tur.name,
          interruptionLevel: b.odakta
              ? InterruptionLevel.timeSensitive
              : InterruptionLevel.active,
        ),
      ),
    );
  }

  // Haberin sırası grubunda durur: iki telefonda da geri okunan tek yer odur.
  static const _grup = 'haber:';

  @override
  Future<Map<int, int>> haberler() async => {
    for (final b in await _paket.getActiveNotifications())
      if (b.id case final no? when haberMi(no))
        no: switch (b.groupKey) {
          final g? when g.startsWith(_grup) =>
            int.tryParse(g.substring(_grup.length)) ?? 0,
          _ => 0,
        },
  };

  @override
  Future<void> goster(Bildirim b) {
    final kanal = b.sessiz ? sessizHaberKanali : ortakKanali;
    final grup = '$_grup${b.sira}';
    return _paket.show(
      id: b.no,
      title: b.baslik,
      body: b.govde,
      payload: b.veri,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          kanal.id,
          kanal.name,
          channelDescription: kanal.description,
          importance: kanal.importance,
          priority: b.sessiz ? Priority.low : Priority.high,
          styleInformation: BigTextStyleInformation(b.govde ?? ''),
          category: AndroidNotificationCategory.social,
          color: MimRenkler.acik.marka,
          groupKey: grup,
          actions: [
            for (final e in b.tur.eylemler)
              AndroidNotificationAction(e.name, e.metin),
          ],
        ),
        iOS: DarwinNotificationDetails(
          categoryIdentifier: b.tur.name,
          threadIdentifier: grup,
          presentSound: !b.sessiz,
          interruptionLevel: b.sessiz
              ? InterruptionLevel.passive
              : InterruptionLevel.active,
        ),
      ),
    );
  }

  @override
  Future<void> kaldir(int no) async {
    await _paket.cancel(id: no);
    // iPhone'da haberi sunucu gönderir; telefondaki adı numarası değildir.
    if (!_android && haberMi(no)) {
      await haberKanali.invokeMethod<void>('kaldir', no);
    }
  }

  @override
  Future<void> tazele() async {
    if (_android) await telefonKanali.invokeMethod<void>('tazele');
  }
}
