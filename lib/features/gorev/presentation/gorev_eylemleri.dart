import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Geri alınabilen eylemler.
enum GorevEylemi {
  /// Görevi tamamlar.
  tamamla,

  /// Bitmiş görevi yeniden açar.
  yenidenAc,

  /// Şu andan bir saat sonraya alır.
  birSaat,

  /// Yarına alır.
  yarin,

  /// Çöp kutusuna atar.
  sil,
}

/// Eylemi uygular ve geri alma çubuğunu gösterir. Görev uygun durumda değilse
/// `false` döner. Kaydedilemezse bunu söyler ve hatayı yeniden atar.
///
/// [simdi], "16:05’e alındı" metni içindir; [geriAlinca] geri alma başlamadan
/// hemen önce çalışır.
Future<bool> eylemUygula(
  BuildContext context, {
  required GorevDeposu depo,
  required String kimlik,
  required String ad,
  required GorevEylemi eylem,
  required DateTime simdi,
  VoidCallback? geriAlinca,
}) async {
  final mesajlar = ScaffoldMessenger.of(context);
  final goster = geriAlHazirla(context);
  final GeriAlma? geriAl;
  try {
    geriAl = await switch (eylem) {
      GorevEylemi.tamamla => depo.tamamla(kimlik),
      GorevEylemi.yenidenAc => depo.yenidenAc(kimlik),
      GorevEylemi.birSaat => depo.birSaatErtele(kimlik),
      GorevEylemi.yarin => depo.yarinaAl(kimlik),
      GorevEylemi.sil => depo.sil(kimlik),
    };
  } on Object {
    kaydedilemediGoster(mesajlar);
    rethrow;
  }
  if (geriAl == null) return false;

  final yapilan = switch (eylem) {
    GorevEylemi.tamamla => 'Tamamlandı',
    GorevEylemi.yenidenAc => 'Yeniden açıldı',
    GorevEylemi.birSaat => _ertelendi(simdi),
    GorevEylemi.yarin => 'Yarına alındı',
    GorevEylemi.sil => 'Silindi',
  };
  goster('$yapilan: $ad', () async {
    geriAlinca?.call();
    try {
      await geriAl!();
    } on Object catch (hata, iz) {
      kaydedilemediGoster(mesajlar);
      hatayiBildir(hata, iz);
    }
  });
  return true;
}

/// Hatayı, görev metni taşımayan hata raporuna yazar.
void hatayiBildir(Object hata, StackTrace iz) => FlutterError.reportError(
  FlutterErrorDetails(exception: hata, stack: iz, library: 'mim'),
);

String _ertelendi(DateTime simdi) {
  final an = simdi.add(const Duration(hours: 1));
  final gun = Gun.an(an) == Gun.an(simdi) ? '' : 'Yarın ';
  return '$gun${saateDogru(GunSaati(an.hour, an.minute))} alındı';
}

/// Değişikliğin yazılamadığını söyler.
void kaydedilemediGoster(ScaffoldMessengerState mesajlar) {
  if (!mesajlar.mounted) return;
  mesajlar
    ..removeCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Kaydedilemedi. Yeniden dene.')),
    );
}
