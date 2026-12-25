import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Çöp kutusunun deposu.
final copDeposuSaglayici = Provider<CopDeposu>(
  (ref) => CopDeposu(
    ref.watch(veritabaniSaglayici),
    simdi: ref.watch(saatSaglayici),
    kimlikUret: ref.watch(kimlikSaglayici),
  ),
);

/// Çöptekiler; kalan günler dakikada bir yenilenir.
final copSaglayici = StreamProvider<List<Silinen>>(
  (ref) => ref.watch(copDeposuSaglayici).cop(ref.watch(anSaglayici)),
);
