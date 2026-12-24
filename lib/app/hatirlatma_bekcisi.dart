import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:drift/drift.dart' show TableUpdate, TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/yonlendirme.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/arka_plan.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';

/// Uygulama açık kaldıkça hatırlatmaları görevlerle eşit tutar: açılınca, öne
/// gelince, görev değişince ve bildirim düğmesi arka planda yazınca. Dokunulan
/// bildirimin ekranını da açar.
final hatirlatmaBekcisiSaglayici = Provider<void>((ref) {
  final vt = ref.watch(veritabaniSaglayici);
  final kurucu = ref.watch(hatirlatmaKurucuSaglayici);
  final bildirimler = ref.watch(bildirimlerSaglayici);

  Future<void> dokunuldu(BildirimYaniti y) async {
    final yollar = ref.read(yonlendirmeSaglayici)..go('/');
    if (y.tur == BildirimTuru.deneme) {
      return unawaited(yollar.push('/kontrol?geldi'));
    }
    final gorev = y.gorev;
    if (gorev == null) return;
    // Bildirim eski kalmış olabilir; olmayan görevin ekranı açılmaz.
    if (await ref.read(gorevDeposuSaglayici).varMi(gorev)) {
      unawaited(yollar.push('/gorev/$gorev?bildirim'));
    }
  }

  Future<void> basla() async {
    await bildirimler.baslat(onDokun: (y) => _calistir(() => dokunuldu(y)));
    final acan = await bildirimler.acilis();
    if (acan != null) _calistir(() => dokunuldu(acan));
  }

  final hazir = basla();
  void kur({bool tazele = false}) => _calistir(() async {
    await hazir;
    await kurucu.kur(tazele: tazele);
  });

  /// Mim açıldı: "Mim'i bir kez aç" bildiriminin işi bitti. Aynı numara
  /// yeniden kurulabildiği için kurmadan önce biter.
  Future<void> acildi() async {
    await hazir;
    final gorunen = await bildirimler.gorunenler();
    if (gorunen.contains(uygulamayiAcBildirimi)) {
      await bildirimler.kaldir(uygulamayiAcBildirimi);
    }
  }

  // Başka bağlantının yazdığını Drift kendiliğinden görmez.
  void disaridanDegisti() =>
      vt.notifyUpdates({for (final t in vt.allTables) TableUpdate.onTable(t)});

  final degisen = vt
      .tableUpdates(TableUpdateQuery.onTable(vt.gorevler))
      .listen((_) => kur());
  final yasam = AppLifecycleListener(
    onResume: () => _calistir(() => acildi().whenComplete(disaridanDegisti)),
  );
  final kapi = ReceivePort()..listen((_) => disaridanDegisti());
  IsolateNameServer.removePortNameMapping(degisiklikKapisi);
  IsolateNameServer.registerPortWithName(kapi.sendPort, degisiklikKapisi);
  ref.onDispose(() {
    unawaited(degisen.cancel());
    yasam.dispose();
    kapi.close();
    IsolateNameServer.removePortNameMapping(degisiklikKapisi);
  });
  _calistir(() => acildi().whenComplete(() => kur(tazele: true)));
});

void _calistir(Future<void> Function() yap) => unawaited(
  yap().then(
    (_) {},
    onError: (Object hata, StackTrace iz) => FlutterError.reportError(
      FlutterErrorDetails(
        exception: BildirimHatasi(hata),
        stack: iz,
        library: 'mim',
      ),
    ),
  ),
);
