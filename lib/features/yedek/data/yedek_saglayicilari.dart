import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/hazirlik.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yedek/data/telefon_yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:path_provider/path_provider.dart';

/// Yedeklerin durduğu yer; testler bellekteki sahtesini verir.
final yedekKlasoruSaglayici = Provider<YedekKlasoru>(
  (ref) => defaultTargetPlatform == TargetPlatform.iOS
      ? const IphoneYedekKlasoru(getApplicationDocumentsDirectory)
      : const AndroidYedekKlasoru(),
);

/// Yedek yükleyen, internet yavaşsa eşitlemeyi en çok bu kadar bekler.
const _enCokEsitleme = Duration(seconds: 15);

/// Yedek alan ve yükleyen.
final yedekciSaglayici = Provider<Yedekci>(
  (ref) => Yedekci(
    ref.watch(veritabaniSaglayici),
    ref.watch(yedekKlasoruSaglayici),
    simdi: ref.watch(saatSaglayici),
    surum: surum,
    onceEsitle: () async {
      final hesap = ref.read(hesapSaglayici);
      if (hesap == null) return true;
      try {
        final son = await hesap.esitle().timeout(
          _enCokEsitleme,
          onTimeout: () => const Olmadi(),
        );
        if (son is Bitti) return true;
      } on Object catch (e, iz) {
        TelefonHatasi.bildir(e, iz);
      }
      final vt = ref.read(veritabaniSaglayici);
      return await vt.select(vt.hesaplar).getSingleOrNull() == null;
    },
    yuklendi: () => telefonuTazele(ref),
  ),
);

/// Yedeklerin durumu.
final yedekDurumuSaglayici = StreamProvider<YedekDurumu>(
  (ref) => ref.watch(yedekciSaglayici).durum(),
);

/// Klasördeki yedekler; yeni yedek alınınca ve klasör değişince yenilenir.
// ignore: specify_nonobvious_property_types
final yedeklerSaglayici = FutureProvider.autoDispose<List<YedekKaydi>>(
  retry: (_, _) => null,
  (ref) async {
    ref.watch(
      yedekDurumuSaglayici.select((d) => (d.value?.klasor, d.value?.son)),
    );
    return await ref.watch(yedekciSaglayici).yedekler();
  },
);
