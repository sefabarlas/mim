import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/telefon_kanali.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';

/// Açık uygulama, arka planda yazılanı bu adla duyar.
const degisiklikKapisi = 'mim/degisiklik';

/// Bildirimin düğmesine basıldı; uygulama kapalı da olsa çalışır.
@pragma('vm:entry-point')
Future<void> bildirimDugmesi(NotificationResponse yanit) async {
  final y = yanitCoz(yanit.payload, yanit.actionId);
  if (y == null) return;
  await _arkaPlanda((kap) => dugmeyiUygula(kap, y));
  IsolateNameServer.lookupPortByName(degisiklikKapisi)?.send(null);
}

/// Android telefon açılınca, uygulama güncellenince ve saat dilimi değişince:
/// `YenidenKurAlicisi.kt`.
@pragma('vm:entry-point')
Future<void> yenidenKur() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _arkaPlanda((kap) async {
    // Güncellemeden sonra bildirim düğmelerinin girişi de yenilenir.
    await kap.read(bildirimlerSaglayici).baslat();
    await kap.read(telefonEsitleyiciSaglayici).esitle(tazele: true);
  });
  await telefonKanali.invokeMethod<void>('bitti');
}

Future<void> _arkaPlanda(Future<void> Function(ProviderContainer) yap) async {
  DartPluginRegistrant.ensureInitialized();
  final kap = ProviderContainer();
  try {
    await yap(kap);
  } finally {
    await kap.read(veritabaniSaglayici).close();
    kap.dispose();
  }
}

/// Düğmenin işini yapar, hatırlatmaları ve widget'ı ona uydurur.
Future<void> dugmeyiUygula(ProviderContainer kap, BildirimYaniti y) async {
  await eylemiUygula(kap.read(gorevDeposuSaglayici), y);
  await kap.read(telefonEsitleyiciSaglayici).esitle();
}

/// Düğmenin işini görevde yapar. Bitmiş veya silinmiş görev değişmez.
Future<void> eylemiUygula(GorevDeposu depo, BildirimYaniti y) async {
  final gorev = y.gorev;
  if (gorev == null) return;
  switch (y.eylem) {
    case BildirimEylemi.tamamla:
      await depo.tamamla(gorev);
    case BildirimEylemi.birSaat:
      await depo.birSaatErtele(gorev);
    case BildirimEylemi.yarin:
      await depo.yarinaAl(gorev);
    case null:
  }
}
