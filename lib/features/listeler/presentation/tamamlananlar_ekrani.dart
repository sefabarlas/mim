import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Biten işler, gün gün. Halkaya basınca iş yeniden açılır.
class TamamlananlarEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final okunan = ref.watch(tamamlananlarSaglayici);
    final gorevler = okunan.value;
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Tamamlananlar'),
      bos: switch (gorevler) {
        null when okunan.hasError => BosDurum.hata,
        [] => const BosDurum(
          baslik: 'Tamamlanan iş yok',
          metin: 'Bitirdiğin işler gün gün burada görünür.',
        ),
        _ => null,
      },
      icerik: [
        if (gorevler != null)
          GorevDizisi(
            bolumler: tamamlananBolumleri(
              gorevler,
              bugun: ref.watch(bugunkuGunSaglayici),
            ),
          ),
      ],
    );
  }
}
