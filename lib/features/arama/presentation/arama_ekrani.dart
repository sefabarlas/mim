import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/arama_alani.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Görev adında, notta ve alt görevlerde arar; tamamlananlar da bulunur.
class AramaEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({this.aranan = '', super.key});

  /// Açılınca aranan.
  final String aranan;

  @override
  ConsumerState<AramaEkrani> createState() => _AramaEkraniDurumu();
}

class _AramaEkraniDurumu extends ConsumerState<AramaEkrani> {
  late final TextEditingController _metin = TextEditingController(
    text: widget.aranan,
  );

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aranan = _metin.text.trim();
    final okunan = ref.watch(butunGorevlerSaglayici);
    final bolumler = switch (okunan.value) {
      final gorevler? => aramaBolumleri(
        gorevler,
        aranan,
        ref.watch(anSaglayici),
      ),
      null => null,
    };
    return AltEkran(
      cubuk: Padding(
        padding: const EdgeInsets.fromLTRB(
          MimBosluk.b3,
          MimBosluk.b1,
          MimBosluk.b3,
          MimBosluk.b2,
        ),
        child: Row(
          spacing: MimBosluk.b2,
          children: [
            const GeriDugmesi(),
            Expanded(
              child: AramaAlani(
                denetleyici: _metin,
                ipucu: 'Görev, not veya alt görev ara',
                odakla: true,
                onYaz: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      ),
      bos: switch (bolumler) {
        null when okunan.hasError => BosDurum.hata,
        [] when aranan.isNotEmpty => BosDurum(
          baslik: '“$aranan” bulunamadı',
          metin: 'Görev adında, notta ve alt görevlerde arandı.',
        ),
        _ => null,
      },
      icerik: [GorevDizisi(bolumler: bolumler ?? const [])],
    );
  }
}
