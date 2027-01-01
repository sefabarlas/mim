import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/data/telefon_bildirimleri.dart';
import 'package:mim/features/hatirlatma/data/telefon_esitleyici.dart';
import 'package:mim/features/hatirlatma/data/telefon_izinleri.dart';
import 'package:mim/features/hizli_erisim/data/hizli_erisim_saglayicilari.dart';
import 'package:mim/shared/telefon_hatasi.dart';

/// Telefonun bildirimleri; testler sahtesini verir.
final bildirimlerSaglayici = Provider<Bildirimler>(
  (ref) => TelefonBildirimleri(),
);

/// Telefonun izinleri; testler sahtesini verir.
final telefonIzinleriSaglayici = Provider<TelefonIzinleri>(
  (ref) => GercekTelefonIzinleri(ref.watch(ayarDeposuSaglayici)),
);

/// Hatırlatmaları kuran.
final hatirlatmaKurucuSaglayici = Provider<HatirlatmaKurucu>(
  (ref) => HatirlatmaKurucu(
    ref.watch(veritabaniSaglayici),
    ref.watch(gorevDeposuSaglayici),
    ref.watch(bildirimlerSaglayici),
    simdi: ref.watch(saatSaglayici),
  ),
);

/// Bildirimleri ve widget'ı görevlerle eşitleyen.
final telefonEsitleyiciSaglayici = Provider<TelefonEsitleyici>(
  (ref) => TelefonEsitleyici(
    ref.watch(hatirlatmaKurucuSaglayici),
    ref.watch(widgetYaziciSaglayici),
  ),
);

/// Bütün veri değişti: hatırlatmaları ve widget'ı baştan kurar. Veri yerine
/// geçmiştir; telefon tarafının hatası onu bozmaz, bildirilir.
Future<void> telefonuTazele(Ref ref) async {
  try {
    await ref.read(telefonEsitleyiciSaglayici).esitle(tazele: true);
  } on Object catch (e, iz) {
    TelefonHatasi.bildir(e, iz);
  }
}
