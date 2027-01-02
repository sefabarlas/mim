import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:drift/drift.dart' show TableUpdate, TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/disaridan_ac.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim_saglayicilari.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/shared/telefon_hatasi.dart';

/// Uygulama açık kaldıkça hatırlatmaları ve widget'ı görevlerle eşit tutar:
/// açılınca, öne gelince, görev veya ayar değişince ve bildirim düğmesi arka
/// planda yazınca. Dokunulan bildirimin, widget'ın ve kısayolun ekranını da
/// açar.
final hatirlatmaBekcisiSaglayici = Provider<void>((ref) {
  final vt = ref.watch(veritabaniSaglayici);
  final kurucu = ref.watch(hatirlatmaKurucuSaglayici);
  final esitleyici = ref.watch(telefonEsitleyiciSaglayici);
  final bildirimler = ref.watch(bildirimlerSaglayici);

  final acici = DisaridanAcici(ref);

  // Telefonda widget veya kısayol tarafı çalışmasa da uygulama açılır.
  final erisim = ref.watch(hizliErisimSaglayici);
  void istegiKarsila() => _calistir(() async {
    final istek = await erisim.istekAl();
    if (istek != null) await acici.istek(istek);
  });
  erisim.dinle(istegiKarsila);
  istegiKarsila();

  Future<void> basla() async {
    await bildirimler.baslat(
      onDokun: (y) => _calistir(() => acici.bildirim(y)),
    );
    final acan = await bildirimler.acilis();
    if (acan != null) _calistir(() => acici.bildirim(acan));
  }

  final hazir = basla();
  void kur({bool tazele = false}) => _calistir(() async {
    await hazir;
    await esitleyici.esitle(tazele: tazele);
  });

  Future<void> acildi() async {
    await hazir;
    await kurucu.acildi();
  }

  // Başka bağlantının yazdığını Drift kendiliğinden görmez.
  void disaridanDegisti() =>
      vt.notifyUpdates({for (final t in vt.allTables) TableUpdate.onTable(t)});

  final degisen = vt
      .tableUpdates(TableUpdateQuery.onAllTables([vt.gorevler, vt.ayarlar]))
      .listen((_) => kur());
  final gorunum = vt
      .tableUpdates(TableUpdateQuery.onTable(vt.ayarlar))
      .listen(
        (_) => _calistir(
          () async => await ref.read(hesapSaglayici)?.eklentiyiYenile(),
        ),
      );
  final yasam = AppLifecycleListener(
    onResume: () {
      // Türkçe paketi bu arada inmiş veya silinmiş olabilir.
      ref.invalidate(sesDurumuSaglayici);
      _calistir(() => acildi().whenComplete(disaridanDegisti));
    },
  );
  // Widget'ın mikrofonu; yalnız değişince yazılır, yazılan özeti yeniletir.
  final ayarlar = ref.watch(ayarDeposuSaglayici);
  ref.listen(sesDurumuSaglayici, (_, durum) {
    if (durum.isLoading || !durum.hasValue) return;
    if (durum.requireValue == SesDurumu.bilinmiyor) return;
    final var_ = durum.requireValue != SesDurumu.yok;
    _calistir(() async {
      if (await ayarlar.acik(Ayar.mikrofonVar) != var_) {
        await ayarlar.yaz(Ayar.mikrofonVar, acik: var_);
      }
    });
  }, fireImmediately: true);
  final kapi = ReceivePort()..listen((_) => disaridanDegisti());
  IsolateNameServer.removePortNameMapping(degisiklikKapisi);
  IsolateNameServer.registerPortWithName(kapi.sendPort, degisiklikKapisi);
  ref.onDispose(() {
    unawaited(degisen.cancel());
    unawaited(gorunum.cancel());
    yasam.dispose();
    kapi.close();
    IsolateNameServer.removePortNameMapping(degisiklikKapisi);
  });
  _calistir(() => acildi().whenComplete(() => kur(tazele: true)));
});

void _calistir(Future<void> Function() yap) =>
    unawaited(yap().then((_) {}, onError: TelefonHatasi.bildir));
