import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/birlikte/data/birlikte_hizmeti.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';

/// Birlikte kullanma; hesapsız derlemede `null`.
final birlikteSaglayici = Provider<BirlikteHizmeti?>((ref) {
  final ayar = ref.watch(hesapAyariSaglayici);
  final hesap = ref.watch(hesapSaglayici);
  if (ayar == null || hesap == null) return null;
  return BirlikteHizmeti(
    ref.watch(veritabaniSaglayici),
    hesap,
    ref.watch(listeDeposuSaglayici),
    adres: ayar.sunucu,
    simdi: ref.watch(saatSaglayici),
  );
});

/// Ortaklığın ekranlarda görünen hâli; hesapsız derlemede `null`.
final birlikteBilgisiSaglayici = StreamProvider<BirlikteBilgisi?>(
  (ref) => ref.watch(birlikteSaglayici)?.izle() ?? Stream.value(null),
);
