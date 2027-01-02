import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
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
        setup: kilidiBekle,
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

/// Liste ve etiket deposu.
final listeDeposuSaglayici = Provider<ListeDeposu>(
  (ref) => ListeDeposu(
    ref.watch(veritabaniSaglayici),
    simdi: ref.watch(saatSaglayici),
    kimlikUret: ref.watch(kimlikSaglayici),
  ),
);

/// Alt görev deposu.
final altGorevDeposuSaglayici = Provider<AltGorevDeposu>(
  (ref) => AltGorevDeposu(
    ref.watch(veritabaniSaglayici),
    simdi: ref.watch(saatSaglayici),
    kimlikUret: ref.watch(kimlikSaglayici),
  ),
);

/// Listeler ve açık görev sayıları.
final listelerSaglayici = StreamProvider<List<ListeOzeti>>(
  (ref) => ref.watch(listeDeposuSaglayici).listeler(),
);

/// Kimliği verilen liste; ortaklıktan çıkıp kimlik değiştirse de izlenir.
// ignore: specify_nonobvious_property_types
final listeSaglayici = StreamProvider.autoDispose.family<ListeOzeti?, String>(
  (ref, kimlik) => ref.watch(listeDeposuSaglayici).liste(kimlik),
);

/// Bütün etiketler.
final etiketlerSaglayici = StreamProvider<List<Etiket>>(
  (ref) => ref.watch(listeDeposuSaglayici).etiketler(),
);

/// Bugün ekranının blok ve listesi; dakikada bir ve görev değişince yenilenir.
final bugunSaglayici = StreamProvider<BugunListesi>(
  (ref) => ref.watch(gorevDeposuSaglayici).bugun(ref.watch(anSaglayici)),
);

/// Bugün listesi boşken gösterilen sayılar.
final gunOzetiSaglayici = StreamProvider<GunOzeti>(
  (ref) => ref.watch(gorevDeposuSaglayici).gunOzeti(ref.watch(anSaglayici)),
);

/// Gelen kutusu; sekmedeki rozet de bunu sayar.
final gelenKutusuSaglayici = StreamProvider<List<Gorev>>(
  (ref) => ref.watch(gorevDeposuSaglayici).gelenKutusu(),
);

/// Haftalık bakıştaki tarihsiz görevler; yalnız ekranı açıkken okunur.
// ignore: specify_nonobvious_property_types
final tarihsizlerSaglayici = StreamProvider.autoDispose<List<Gorev>>(
  (ref) => ref.watch(gorevDeposuSaglayici).tarihsizler(),
);

/// Yarından sonrası; gün dönünce ve görev değişince yenilenir.
final yaklasanSaglayici = StreamProvider<List<Gorev>>(
  (ref) =>
      ref.watch(gorevDeposuSaglayici).yaklasan(ref.watch(bugunkuGunSaglayici)),
);

/// Tek görev; yoksa veya silindiyse `null`.
// Aile türünün adı Riverpod'da dışa açık değil.
// ignore: specify_nonobvious_property_types
final gorevSaglayici = StreamProvider.autoDispose.family<Gorev?, String>(
  (ref, kimlik) => ref.watch(gorevDeposuSaglayici).gorev(kimlik),
);

/// Listenin açık görevleri.
// ignore: specify_nonobvious_property_types
final listeGorevleriSaglayici = StreamProvider.autoDispose
    .family<List<Gorev>, String>(
      (ref, liste) => ref.watch(gorevDeposuSaglayici).listedekiler(liste),
    );

/// Etiketin açık görevleri.
// ignore: specify_nonobvious_property_types
final etiketGorevleriSaglayici = StreamProvider.autoDispose
    .family<List<Gorev>, String>(
      (ref, etiket) => ref.watch(gorevDeposuSaglayici).etikettekiler(etiket),
    );

/// Bitmiş görevler; yalnız ekranı açıkken okunur.
// ignore: specify_nonobvious_property_types
final tamamlananlarSaglayici = StreamProvider.autoDispose<List<Gorev>>(
  (ref) => ref.watch(gorevDeposuSaglayici).tamamlananlar(),
);

/// Arananlar: açık ve bitmiş bütün görevler; yalnız arama açıkken okunur.
// ignore: specify_nonobvious_property_types
final butunGorevlerSaglayici = StreamProvider.autoDispose<List<Gorev>>(
  (ref) => ref.watch(gorevDeposuSaglayici).hepsi(),
);
