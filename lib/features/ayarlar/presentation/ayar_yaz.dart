import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/gorev/presentation/platform_secici.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Ayar ekranlarının okuduğu tercihler.
Tercihler tercihleriIzle(WidgetRef ref) =>
    ref.watch(tercihlerSaglayici).value ?? const Tercihler();

/// Ayarı hemen yazar; yazılamazsa söyler.
Future<void> ayarYaz(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(AyarDeposu) yaz,
) async {
  final mesajlar = ScaffoldMessenger.of(context);
  try {
    await yaz(ref.read(ayarDeposuSaglayici));
  } on Object catch (hata, iz) {
    kaydedilemediGoster(mesajlar);
    hatayiBildir(hata, iz);
  }
}

/// Saati sorar ve yazar.
Future<void> saatAyarla(
  BuildContext context,
  WidgetRef ref,
  SaatAyari ayar, {
  required GunSaati ilk,
}) async {
  final saat = await saatiSor(context, ilk: ilk);
  if (saat == null || saat == ilk || !context.mounted) return;
  await ayarYaz(context, ref, (depo) => depo.saatYaz(ayar, saat));
}
