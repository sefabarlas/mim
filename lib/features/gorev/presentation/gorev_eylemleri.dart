import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Listelerden yapılan, geri alınabilen eylemler.
enum GorevEylemi {
  /// Görevi tamamlar.
  tamamla,

  /// Şu andan bir saat sonraya alır.
  birSaat,

  /// Yarına alır.
  yarin,
}

/// Eylemi uygular ve geri alma çubuğunu gösterir. Görev uygun durumda değilse
/// `false` döner. Kaydedilemezse bunu söyler ve hatayı yeniden atar.
///
/// [simdi], "16:05’e alındı" metni içindir; [geriAlinca] geri alma başlamadan
/// hemen önce çalışır.
Future<bool> eylemUygula(
  BuildContext context, {
  required GorevDeposu depo,
  required Gorev gorev,
  required GorevEylemi eylem,
  required DateTime simdi,
  VoidCallback? geriAlinca,
}) async {
  final GeriAlma? geriAl;
  try {
    geriAl = await switch (eylem) {
      GorevEylemi.tamamla => depo.tamamla(gorev.kimlik),
      GorevEylemi.birSaat => depo.birSaatErtele(gorev.kimlik),
      GorevEylemi.yarin => depo.yarinaAl(gorev.kimlik),
    };
  } on Object {
    if (context.mounted) _kaydedilemedi(context);
    rethrow;
  }
  if (geriAl == null) return false;
  if (!context.mounted) return true;

  final yapilan = switch (eylem) {
    GorevEylemi.tamamla => 'Tamamlandı',
    GorevEylemi.birSaat => _ertelendi(simdi),
    GorevEylemi.yarin => 'Yarına alındı',
  };
  geriAlGoster(context, '$yapilan: ${gorev.ad}', () async {
    geriAlinca?.call();
    try {
      await geriAl!();
    } on Object catch (hata, iz) {
      if (context.mounted) _kaydedilemedi(context);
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

void _kaydedilemedi(BuildContext context) => ScaffoldMessenger.of(context)
  ..removeCurrentSnackBar()
  ..showSnackBar(const SnackBar(content: Text('Kaydedilemedi. Yeniden dene.')));
