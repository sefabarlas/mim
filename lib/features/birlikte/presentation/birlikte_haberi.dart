import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/ipucu_kutusu.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';

/// Bugün'de "katıldı" veya "bıraktı" haberi; yoksa `null`.
final birlikteHaberiSaglayici = Provider<BirlikteBilgisi?>(
  (ref) => switch (ref.watch(birlikteBilgisiSaglayici).value) {
    final Birlikte b when b.yeni && b.davetEden => b,
    final Yalniz y when y.ayrilan != null => y,
    _ => null,
  },
);

/// Katılanın ortak listesinde, kapatana kadar duran karşılama; yoksa `null`.
final katildinSaglayici = Provider<Birlikte?>(
  (ref) => switch (ref.watch(birlikteBilgisiSaglayici).value) {
    final Birlikte b when b.yeni && !b.davetEden => b,
    _ => null,
  },
);

Future<void> _kapat(BuildContext context, WidgetRef ref) async {
  final mesajlar = ScaffoldMessenger.of(context);
  try {
    await ref.read(birlikteSaglayici)!.haberiKapat();
  } on Object catch (hata, iz) {
    kaydedilemediGoster(mesajlar);
    hatayiBildir(hata, iz);
  }
}

/// "Ayşe katıldı" veya "Ayşe birlikte kullanmayı bıraktı".
class BirlikteHaberi extends ConsumerWidget {
  /// Kutuyu kurar.
  const new(this.haber, {super.key});

  /// Söylenecek.
  final BirlikteBilgisi haber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void kapat() => unawaited(_kapat(context, ref));
    final ayrilan = switch (haber) {
      Yalniz(:final ayrilan) => ayrilan ?? '',
      _ => null,
    };
    if (ayrilan != null) {
      return IpucuKutusu(
        ikon: OrtakIsareti.simge,
        kapatAdi: 'Haberi kapat',
        baslik: ayrilan.isEmpty
            ? 'Birlikte kullanım bitti'
            : '$ayrilan birlikte kullanmayı bıraktı',
        metin:
            'Ortak listeler sende kişisel olarak duruyor, görevlerin yerinde.',
        onKapat: kapat,
      );
    }
    final ad = switch (haber) {
      Birlikte(:final ad?) => ad,
      _ => 'Davet ettiğin kişi',
    };
    return IpucuKutusu(
      ikon: OrtakIsareti.simge,
      kapatAdi: 'Haberi kapat',
      baslik: '$ad katıldı',
      metin: katildiMetni([
        for (final l in ref.watch(listelerSaglayici).value ?? const <Never>[])
          if (l.liste.ortak) l.liste.ad,
      ]),
      dugme: 'Ayrıntıları gör',
      onBas: () => unawaited(context.push('/birlikte')),
      onKapat: kapat,
    );
  }
}

/// "Sefa ile birliktesin".
class KatildinKutusu extends ConsumerWidget {
  /// Kutuyu kurar.
  const new(this.bilgi, {super.key});

  /// Kiminle.
  final Birlikte bilgi;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IpucuKutusu(
    ikon: OrtakIsareti.simge,
    baslik: '${bilgi.ad ?? 'Davet eden kişi'} ile birliktesin',
    metin: 'Buraya eklediğin görev iki telefonda da görünür.',
    onKapat: () => unawaited(_kapat(context, ref)),
  );
}
