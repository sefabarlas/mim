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
import 'package:mim/features/yazma/presentation/yazma_istegi.dart';

/// Uygulama açık kaldıkça hatırlatmaları görevlerle eşit tutar: açılınca, öne
/// gelince, görev veya ayar değişince ve bildirim düğmesi arka planda yazınca.
/// Dokunulan bildirimin ekranını da açar.
final hatirlatmaBekcisiSaglayici = Provider<void>((ref) {
  final vt = ref.watch(veritabaniSaglayici);
  final kurucu = ref.watch(hatirlatmaKurucuSaglayici);
  final bildirimler = ref.watch(bildirimlerSaglayici);

  Future<void> dokunuldu(BildirimYaniti y) async {
    final yollar = ref.read(yonlendirmeSaglayici);
    // Alttan açılmış sayfa, dönülen ekranın üstünde kalmasın.
    yollar.routerDelegate.navigatorKey.currentState?.popUntil(
      (yol) => yol.settings is Page,
    );
    yollar.go('/');
    switch (y.tur) {
      case BildirimTuru.gorev:
        final gorev = y.gorev;
        // Bildirim eski kalmış olabilir; olmayan görevin ekranı açılmaz.
        if (gorev != null &&
            await ref.read(gorevDeposuSaglayici).varMi(gorev)) {
          unawaited(yollar.push('/gorev/$gorev?bildirim'));
        }
      case BildirimTuru.deneme:
        unawaited(yollar.push('/kontrol?geldi'));
      case BildirimTuru.aksamSorusu:
        ref.read(yazmaIstegiSaglayici.notifier).iste();
      case BildirimTuru.haftalikBakis:
        unawaited(yollar.push('/haftalik'));
      case BildirimTuru.sabahOzeti || BildirimTuru.uygulamayiAc:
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
