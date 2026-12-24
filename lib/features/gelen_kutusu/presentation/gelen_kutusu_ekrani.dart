import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';

/// Zamanı belli olmayan görevler.
class GelenKutusuEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  static const _ad = 'Gelen kutusu';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final okunan = ref.watch(gelenKutusuSaglayici);
    final gorevler = okunan.value;
    if (gorevler == null) {
      return okunan.hasError
          ? const SekmeEkrani.hata(ad: _ad)
          : const SekmeEkrani(ad: _ad, icerik: []);
    }
    if (gorevler.isEmpty) {
      return const SekmeEkrani.bos(
        ad: _ad,
        bos: BosDurum(
          baslik: 'Gelen kutusu boş',
          metin: 'Zamanı belli olmayan işler burada bekler.',
        ),
      );
    }
    return SekmeEkrani(
      ad: _ad,
      // Listeler gelince "Zamanı ve listesi olmayan" olur (dördüncü dilim).
      alt: 'Zamanı olmayan ${gorevler.length} görev',
      icerik: [
        GorevDizisi(
          satirlar: [
            for (final g in gorevler)
              (gorev: g, zaman: null, geciken: false, bekliyor: false),
          ],
        ),
      ],
    );
  }
}
