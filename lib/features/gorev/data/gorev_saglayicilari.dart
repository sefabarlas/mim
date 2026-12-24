import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Telefondaki veritabanı; testler bellek içi bir veritabanı verir.
final veritabaniSaglayici = Provider<Veritabani>((ref) {
  final vt = Veritabani(
    driftDatabase(
      name: 'mim',
      // Belgeler klasörü iPhone'da Dosyalar uygulamasına açılabilir;
      // veritabanı orada görünmemeli.
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );
  ref.onDispose(() => unawaited(vt.close()));
  return vt;
});

/// Yeni kayıt kimliği: UUID v7.
final kimlikSaglayici = Provider<String Function()>((ref) => const Uuid().v7);

/// Görev deposu.
final gorevDeposuSaglayici = Provider<GorevDeposu>(
  (ref) => GorevDeposu(
    ref.watch(veritabaniSaglayici),
    simdi: ref.watch(saatSaglayici),
    kimlikUret: ref.watch(kimlikSaglayici),
  ),
);
