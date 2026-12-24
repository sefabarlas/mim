import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hatirlatma/data/ayar_deposu.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/data/hatirlatma_kurucu.dart';
import 'package:mim/features/hatirlatma/data/telefon_bildirimleri.dart';
import 'package:mim/features/hatirlatma/data/telefon_izinleri.dart';

/// Telefonun bildirimleri; testler sahtesini verir.
final bildirimlerSaglayici = Provider<Bildirimler>(
  (ref) => TelefonBildirimleri(),
);

/// Bu telefonun ayarları.
final ayarDeposuSaglayici = Provider<AyarDeposu>(
  (ref) => AyarDeposu(ref.watch(veritabaniSaglayici)),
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
