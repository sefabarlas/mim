import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Ortak listenin adının altındaki yazı; ortaklık yoksa `null`.
final ortakYazisiSaglayici = Provider<String?>((ref) {
  final b = ref.watch(birlikteBilgisiSaglayici).value;
  if (b == null || b is Yalniz) return null;
  return ortakYazisi(
    b,
    an: ref.watch(anSaglayici),
    kopuk: switch (ref.watch(hesapBilgisiSaglayici).value) {
      Girilmis(:final kopuk) => kopuk,
      _ => null,
    },
  );
});

/// Karşıdakinin, işi kimin yapacağı yazarken geçen adı; karşı tarafta kimse
/// yokken `null`.
final karsiAdiSaglayici = Provider<String?>(
  (ref) => switch (ref.watch(birlikteBilgisiSaglayici).value) {
    Birlikte(:final ad) => ad ?? 'Öbür kişi',
    _ => null,
  },
);

/// Ortak listedeki işin yanındaki iki kişi simgesinin okunuşu. Karşı tarafta
/// kimse yokken `null`: simge "öbür telefonda da görünür" demektir.
final ortakIsaretiSaglayici = Provider<String?>(
  (ref) => switch (ref.watch(birlikteBilgisiSaglayici).value) {
    Birlikte(:final ad) => birlikteAdi(ad),
    _ => null,
  },
);
