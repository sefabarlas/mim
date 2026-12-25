import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Yarından sonrası, gün gün.
class YaklasanEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  static const _ad = 'Yaklaşan';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final okunan = ref.watch(yaklasanSaglayici);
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
          baslik: 'Önün açık',
          metin:
              'Yarından sonrası için iş yok. Tarih yazdığın görevler gün gün '
              'burada görünür.',
        ),
      );
    }
    return SekmeEkrani(
      ad: _ad,
      icerik: [
        GorevDizisi(
          bolumler: yaklasanBolumleri(
            gorevler,
            bugun: ref.watch(bugunkuGunSaglayici),
          ),
        ),
      ],
    );
  }
}
