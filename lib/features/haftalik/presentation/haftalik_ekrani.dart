import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/eylem_cubugu.dart';
import 'package:mim/shared/bilesenler/secim_cipi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Haftaya başlamadan bekleyen tarihsiz işler. Her birine gün verilir, iş
/// silinir veya olduğu gibi kalır.
class HaftalikEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  ConsumerState<HaftalikEkrani> createState() => _HaftalikEkraniDurumu();
}

class _HaftalikEkraniDurumu extends ConsumerState<HaftalikEkrani> {
  /// "Kalsın" denenler; yalnız bu bakış için.
  final _kalan = <String>{};

  Future<void> _tarihVer(Gorev g) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final zaman = await zamanSor(
      context,
      tarih: null,
      saat: null,
      simdi: ref.read(saatSaglayici)(),
    );
    if (zaman == null || zaman.$1 == null || !mounted) return;
    try {
      await ref.read(gorevDeposuSaglayici).guncelle(g.kimlik, zaman: zaman);
    } on Object catch (hata, iz) {
      kaydedilemediGoster(mesajlar);
      return hatayiBildir(hata, iz);
    }
    if (zaman.$2 == null || !mounted) return;
    if (await kontrolGerekli(ref) && mounted) kontrolAc(context);
  }

  Future<void> _sil(Gorev g) async {
    try {
      await eylemUygula(
        context,
        depo: ref.read(gorevDeposuSaglayici),
        kimlik: g.kimlik,
        ad: g.ad,
        eylem: GorevEylemi.sil,
        simdi: ref.read(saatSaglayici)(),
      );
    } on Object catch (hata, iz) {
      hatayiBildir(hata, iz);
    }
  }

  @override
  Widget build(BuildContext context) {
    final okunan = ref.watch(tarihsizlerSaglayici);
    final gorevler = okunan.value;
    final satirlar = [
      for (final g in gorevler ?? const <Gorev>[])
        if (!_kalan.contains(g.kimlik)) g,
    ];
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Haftalık bakış'),
      altCubuk: EylemCubugu(ad: 'Bitti', onBas: () => context.go('/')),
      bos: switch (gorevler) {
        null => okunan.hasError ? BosDurum.hata : null,
        [] => const BosDurum(
          baslik: 'Tarihsiz iş yok',
          metin: 'Günü belli olmayan işler haftada bir burada toplanır.',
          tamam: true,
        ),
        _ when satirlar.isEmpty => BosDurum(
          baslik: 'Hepsine baktın',
          metin: '${gorevler.length} iş tarihsiz kaldı. Haftaya yine bakarsın.',
          tamam: true,
        ),
        _ => null,
      },
      icerik: [
        if (gorevler != null) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b5,
                MimBosluk.b1,
                MimBosluk.b5,
                MimBosluk.b4,
              ),
              child: Text(
                '${gorevler.length} işin tarihi yok. Haftaya yapacaklarına '
                'gün ver, gerisi kalsın.',
                style: MimYazi.govde.copyWith(
                  color: context.mimRenkler.metinIkincil,
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: satirlar.length,
            itemBuilder: (_, i) {
              final g = satirlar[i];
              return HaftalikSatiri(
                key: ValueKey(g.kimlik),
                gorev: g,
                onTarih: () => unawaited(_tarihVer(g)),
                onKalsin: () => setState(() => _kalan.add(g.kimlik)),
                onSil: () => unawaited(_sil(g)),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Tarihsiz iş ve üç seçeneği.
class HaftalikSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.gorev,
    required this.onTarih,
    required this.onKalsin,
    required this.onSil,
    super.key,
  });

  /// İş.
  final Gorev gorev;

  /// Gün verilir.
  final VoidCallback onTarih;

  /// Olduğu gibi kalır.
  final VoidCallback onKalsin;

  /// Çöp kutusuna gider.
  final VoidCallback onSil;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final ad = Text(gorev.ad, style: MimYazi.gorevAdi.copyWith(color: r.metin));
    final liste = switch (gorev.liste?.ad) {
      final l? => Text(
        l,
        style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
      null => null,
    };
    return Padding(
      // Çiplerin 6 birimlik dokunma payı aradan ve alttan düşülür.
      padding: const EdgeInsets.fromLTRB(MimBosluk.b5, 10, MimBosluk.b5, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MimBosluk.b1,
        children: [
          if (context.yaziBuyuk) ...[
            ad,
            ?liste,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: MimBosluk.b3,
              children: [
                Expanded(child: ad),
                if (liste != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: liste,
                  ),
              ],
            ),
          Wrap(
            spacing: MimBosluk.b2,
            children: [
              SecimCipi(
                onBas: onTarih,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(LucideIcons300.calendar, size: 18),
                    Text('Tarih ver'),
                  ],
                ),
              ),
              SecimCipi(
                sade: true,
                onBas: onKalsin,
                child: const Text('Kalsın'),
              ),
              SecimCipi(sade: true, onBas: onSil, child: const Text('Sil')),
            ],
          ),
        ],
      ),
    );
  }
}
