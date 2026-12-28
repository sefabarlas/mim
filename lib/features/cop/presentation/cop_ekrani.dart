import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Silinen görevler: geri getirilir veya hepsi kalıcı silinir.
class CopEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.mimRenkler;
    final okunan = ref.watch(copSaglayici);
    final silinenler = okunan.value;
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Çöp kutusu'),
      bos: switch (silinenler) {
        null when okunan.hasError => BosDurum.hata,
        [] => const BosDurum(
          baslik: 'Çöp kutusu boş',
          metin: 'Sildiğin görevler $copGunu gün burada kalır.',
        ),
        _ => null,
      },
      icerik: [
        if (silinenler != null)
          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MimBosluk.b5,
                  MimBosluk.b1,
                  MimBosluk.b5,
                  MimBosluk.b2,
                ),
                child: Text(
                  'Silinen görev $copGunu gün burada kalır, sonra kalıcı '
                  'olarak silinir.',
                  style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ),
              for (final s in silinenler)
                _SilinenSatiri(
                  key: ValueKey(s.kimlik),
                  silinen: s,
                  onGeriGetir: () => unawaited(_geriGetir(context, ref, s)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MimBosluk.b3,
                  MimBosluk.b6,
                  MimBosluk.b3,
                  0,
                ),
                child: TehlikeDugmesi(
                  ad: 'Çöpü boşalt',
                  onBas: () => unawaited(_bosalt(context, ref, silinenler)),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _geriGetir(
    BuildContext context,
    WidgetRef ref,
    Silinen silinen,
  ) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final goster = geriAlHazirla(context);
    await _dene(mesajlar, () async {
      final geriAl = await ref
          .read(copDeposuSaglayici)
          .geriGetir(silinen.kimlik);
      if (geriAl == null) return;
      goster('Geri getirildi: ${silinen.ad}', () => _dene(mesajlar, geriAl));
    });
  }

  Future<void> _bosalt(
    BuildContext context,
    WidgetRef ref,
    List<Silinen> silinenler,
  ) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final depo = ref.read(copDeposuSaglayici);
    final onay = await secimSayfasiAc<bool>(
      context,
      (_) => copBosaltmaOnayi(silinenler.length),
    );
    if (onay != true) return;
    // Az önceki silmenin "Geri al"ı artık bir şey getiremez.
    if (mesajlar.mounted) mesajlar.removeCurrentSnackBar();
    await _dene(
      mesajlar,
      () => depo.bosalt([for (final s in silinenler) s.kimlik]),
    );
  }

  static Future<void> _dene(
    ScaffoldMessengerState mesajlar,
    Future<void> Function() yap,
  ) async {
    try {
      await yap();
    } on Object catch (hata, iz) {
      kaydedilemediGoster(mesajlar);
      hatayiBildir(hata, iz);
    }
  }
}

/// "2 görev kalıcı olarak silinsin mi?"
Widget copBosaltmaOnayi(int n) {
  final bulunur = n == 1 ? 'bulunur' : 'bulunurlar';
  return OnaySayfasi(
    soru: '$n görev kalıcı olarak silinsin mi?',
    metinler: [
      TextSpan(
        text: 'Bu işlem geri alınamaz. Eski yedeklerde yine de $bulunur.',
      ),
    ],
    eylem: 'Kalıcı olarak sil',
    tehlike: true,
  );
}

class _SilinenSatiri extends StatelessWidget {
  const new({required this.silinen, required this.onGeriGetir, super.key});

  final Silinen silinen;
  final VoidCallback onGeriGetir;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          MimBosluk.b5,
          MimBosluk.b1,
          MimBosluk.b3,
          MimBosluk.b1,
        ),
        child: Row(
          spacing: MimBosluk.b3,
          children: [
            SizedBox(
              width: 22,
              child: Center(
                child: Icon(
                  LucideIcons300.trash2,
                  size: 20,
                  color: r.metinIkincil,
                ),
              ),
            ),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      silinen.ad,
                      style: MimYazi.gorevAdi.copyWith(color: r.metin),
                    ),
                    Text(
                      '${silinen.kalan} gün kaldı',
                      style: MimYazi.ikincil.copyWith(
                        color: r.metinIkincil,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            UstDugme(
              ad: 'Geri getir: ${silinen.ad}',
              ikon: LucideIcons300.undo2,
              onBas: onGeriGetir,
            ),
          ],
        ),
      ),
    );
  }
}
