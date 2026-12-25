import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/secim_cipi.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Listeler, etiketler ve geçmişe giden yollar.
class ListelerEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  static const _ad = 'Listeler';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.mimRenkler;
    final okunan = ref.watch(listelerSaglayici);
    final listeler = okunan.value;
    final etiketler = ref.watch(etiketlerSaglayici).value;
    final silinen = ref.watch(copSaglayici).value?.length ?? 0;
    if (listeler == null || etiketler == null) {
      return okunan.hasError
          ? const SekmeEkrani.hata(ad: _ad)
          : const SekmeEkrani(ad: _ad, icerik: []);
    }
    return SekmeEkrani(
      ad: _ad,
      eylem: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: MimBosluk.b2,
        children: [
          UstDugme(
            ad: 'Ara',
            ikon: LucideIcons300.search,
            onBas: () => unawaited(context.push('/ara')),
          ),
          UstDugme(
            ad: 'Ayarlar',
            ikon: LucideIcons300.settings,
            onBas: () => unawaited(context.push('/ayarlar')),
          ),
        ],
      ),
      icerik: [
        SliverList.list(
          children: [
            for (final (:liste, :acik) in listeler)
              _Satir(
                key: ValueKey(liste.kimlik),
                sol: RenkNoktasi(renk: liste.renk),
                ad: liste.ad,
                sayi: acik,
                onBas: () => unawaited(context.push('/liste/${liste.kimlik}')),
              ),
            _Satir(
              sol: Icon(LucideIcons300.plus, size: 20, color: r.metinMarka),
              ad: 'Yeni liste',
              renk: r.metinMarka,
              onBas: () => unawaited(yeniListeSor(context, ref)),
            ),
            if (etiketler.isNotEmpty) ...[
              const BolumBasligi(ad: 'Etiketler'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MimBosluk.b5,
                  vertical: 6,
                ),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (final e in etiketler)
                      SecimCipi(
                        onBas: () =>
                            unawaited(context.push('/etiket/${e.kimlik}')),
                        child: EtiketYazisi.cip(ad: e.ad, renk: e.renk),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: MimBosluk.b3),
            _Satir(
              sol: Icon(LucideIcons300.check, size: 20, color: r.metinIkincil),
              ad: 'Tamamlananlar',
              onBas: () => unawaited(context.push('/tamamlananlar')),
            ),
            _Satir(
              sol: Icon(LucideIcons300.trash2, size: 20, color: r.metinIkincil),
              ad: 'Çöp kutusu',
              sayi: silinen == 0 ? null : silinen,
              onBas: () => unawaited(context.push('/cop')),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bir yere götüren satır: solda nokta veya simge, ad, varsa sayı.
class _Satir extends StatelessWidget {
  const new({
    required this.sol,
    required this.ad,
    required this.onBas,
    this.sayi,
    this.renk,
    super.key,
  });

  final Widget sol;
  final String ad;
  final VoidCallback onBas;

  /// İçindeki görev sayısı.
  final int? sayi;

  /// Verilirse satır bir yere götürmez, bir şey ekler: ok çizilmez.
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onBas,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MimBosluk.b5,
                  vertical: MimBosluk.b1,
                ),
                child: Row(
                  spacing: MimBosluk.b3,
                  children: [
                    SizedBox(width: 22, child: Center(child: sol)),
                    Expanded(
                      child: Text(
                        ad,
                        style: MimYazi.gorevAdi.copyWith(
                          color: renk ?? r.metin,
                        ),
                      ),
                    ),
                    if (sayi case final sayi?)
                      Text(
                        '$sayi',
                        semanticsLabel: '$sayi görev',
                        style: MimYazi.ikincil.copyWith(
                          color: r.metinIkincil,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    if (renk == null)
                      Icon(
                        LucideIcons300.chevronRight,
                        size: 18,
                        color: r.metin,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
