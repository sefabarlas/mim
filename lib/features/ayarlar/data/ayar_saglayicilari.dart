import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';

/// Bu telefonun ayarları.
final ayarDeposuSaglayici = Provider<AyarDeposu>(
  (ref) => AyarDeposu(ref.watch(veritabaniSaglayici)),
);

/// Tercihler; değiştikçe yenilenir.
final tercihlerSaglayici = StreamProvider<Tercihler>(
  (ref) => ref.watch(ayarDeposuSaglayici).tercihler(),
);

/// Yazarken "akşam" gibi sözcüklerin saati.
final gunBolumleriSaglayici = Provider<GunBolumleri>(
  (ref) =>
      ref.watch(tercihlerSaglayici).value?.bolumler ?? const GunBolumleri(),
);
