import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/etiket_yazisi.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/secim_cipi.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';
import 'package:mim/shared/bilesenler/tasinan_satir.dart';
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
        _Listeler(listeler: listeler),
        SliverList.list(
          children: [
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

/// Kullanıcının listeleri; uzun basıp sürükleyince taşınır.
class _Listeler extends ConsumerStatefulWidget {
  const new({required this.listeler});

  final List<ListeOzeti> listeler;

  @override
  ConsumerState<_Listeler> createState() => _ListelerDurumu();
}

class _ListelerDurumu extends ConsumerState<_Listeler> {
  /// Ekrandaki sıra; bırakılan satır, kaydı beklemeden yerinde durur.
  late List<ListeOzeti> _satirlar = widget.listeler;

  @override
  void didUpdateWidget(_Listeler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listeler != widget.listeler) _satirlar = widget.listeler;
  }

  Future<void> _tasi(int eski, int yeni) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final tasinan = _satirlar[eski];
    setState(() {
      _satirlar = [..._satirlar]
        ..removeAt(eski)
        ..insert(yeni, tasinan);
    });
    try {
      await ref
          .read(listeDeposuSaglayici)
          .listeTasi(tasinan.liste.kimlik, yeni);
    } on Object catch (hata, iz) {
      if (mounted) setState(() => _satirlar = widget.listeler);
      kaydedilemediGoster(mesajlar);
      hatayiBildir(hata, iz);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ortak = ref.watch(ortakYazisiSaglayici);
    return SliverReorderableList(
      itemCount: _satirlar.length,
      onReorderStart: (_) => unawaited(satirKalkti()),
      onReorderItem: (eski, yeni) => unawaited(_tasi(eski, yeni)),
      proxyDecorator: (satir, _, _) => tasinanSatir(context, satir),
      itemBuilder: (_, i) {
        final (:liste, :acik) = _satirlar[i];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(liste.kimlik),
          index: i,
          child: _Satir(
            sol: RenkNoktasi(renk: liste.renk),
            ad: liste.ad,
            alt: liste.ortak ? ortak : null,
            sayi: acik,
            onBas: () => unawaited(context.push('/liste/${liste.kimlik}')),
          ),
        );
      },
    );
  }
}

/// Bir yere götüren satır: solda nokta veya simge, ad, varsa sayı.
class _Satir extends StatelessWidget {
  const new({
    required this.sol,
    required this.ad,
    required this.onBas,
    this.alt,
    this.sayi,
    this.renk,
  });

  final Widget sol;
  final String ad;
  final VoidCallback onBas;

  /// Adın altındaki bilgi.
  final String? alt;

  /// İçindeki görev sayısı.
  final int? sayi;

  /// Verilirse satır bir yere götürmez, bir şey ekler: ok çizilmez.
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    // Ayrı düğüm açmaz ki listenin taşıma eylemleri adıyla birlikte okunsun.
    return Semantics(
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          ad,
                          style: MimYazi.gorevAdi.copyWith(
                            color: renk ?? r.metin,
                          ),
                        ),
                        if (alt case final alt?)
                          Text(
                            alt,
                            style: MimYazi.ikincil.copyWith(
                              color: r.metinIkincil,
                            ),
                          ),
                      ],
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
                    Icon(LucideIcons300.chevronRight, size: 18, color: r.metin),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
