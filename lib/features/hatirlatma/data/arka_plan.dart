import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/telefon_kanali.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim_saglayicilari.dart';
import 'package:mim/shared/telefon_hatasi.dart';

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

/// Bildirim gelince veya arkada gönderilecek iş olunca telefon Mim'i ekransız
/// çalıştırır: `ArkaMotor.kt`, `ArkaMotor.swift`. Yerel yana eşitlenip
/// eşitlenemediğini söyler.
@pragma('vm:entry-point')
Future<void> arkadaUyan() async {
  WidgetsFlutterBinding.ensureInitialized();
  var oldu = false;
  try {
    final gelen = await haberKanali.invokeMapMethod<String, String>('gelen');
    await _arkaPlanda((kap) async {
      await kap.read(bildirimlerSaglayici).baslat();
      oldu = await kap.read(haberAliciSaglayici)?.uyan(gelen) ?? true;
    });
    IsolateNameServer.lookupPortByName(degisiklikKapisi)?.send(null);
  } on Object catch (e, iz) {
    TelefonHatasi.bildir(e, iz);
  }
  await telefonKanali.invokeMethod<void>('bitti', oldu);
}

Future<void> _arkaPlanda(Future<void> Function(ProviderContainer) yap) async {
  DartPluginRegistrant.ensureInitialized();
  final kap = ProviderContainer(
    overrides: [arkadaSaglayici.overrideWithValue(true)],
  );
  try {
    await yap(kap);
  } finally {
    await kap.read(veritabaniSaglayici).close();
    kap.dispose();
  }
}

/// Düğmenin işini yapar, hatırlatmaları ve widget'ı ona uydurur.
Future<void> dugmeyiUygula(ProviderContainer kap, BildirimYaniti y) async {
  final depo = kap.read(gorevDeposuSaglayici);
  await eylemiUygula(depo, y);
  // Hatırlatmaları kurmak saniyeler sürebilir; gönderme onu beklemez.
  if (await gonderilecekVar(kap.read(veritabaniSaglayici), depo)) {
    await kap.read(hizliErisimSaglayici).gonderIste();
  }
  await kap.read(telefonEsitleyiciSaglayici).esitle();
}

/// Hesaba girilmiş ve gitmemiş değişiklik var mı. Düğmenin motoru kasayı
/// açamaz; gönderen, telefonun uyandıracağı Mim'dir: [arkadaUyan].
Future<bool> gonderilecekVar(Veritabani vt, GorevDeposu depo) async =>
    (await vt.select(vt.hesaplar).get()).isNotEmpty &&
    ((await (vt.select(vt.degisiklikler)
                  ..where((d) => d.bekliyor)
                  ..limit(1))
                .get())
            .isNotEmpty ||
        await depo.bekleyenAldimVar());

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
    case BildirimEylemi.aldim:
      await depo.bildirimdenAldim(gorev);
    case null:
  }
}
