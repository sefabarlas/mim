import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Telefonda açılması gereken bir ayar: sırası, nedeni ve düğmesi.
class IzinAdimi extends StatelessWidget {
  /// Adımı kurar.
  const new({
    required this.no,
    required this.ad,
    required this.neden,
    required this.dugme,
    required this.onBas,
    this.acik = false,
    super.key,
  });

  /// Kaçıncı adım.
  final int no;

  /// Ayarın adı.
  final String ad;

  /// Neden gerektiği.
  final String neden;

  /// Düğmenin metni: "Aç".
  final String dugme;

  /// Düğmeye basınca.
  final VoidCallback onBas;

  /// Ayar açık mı; açıksa düğme yerine "Açık" yazar.
  final bool acik;

  static const _halka = 28.0;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final kalin = [const FontVariation('wght', 600)];
    final sag = acik
        ? Text(
            'Açık',
            style: MimYazi.etiketKucuk.copyWith(
              color: r.basari,
              height: 2,
              fontWeight: FontWeight.w600,
              fontVariations: kalin,
            ),
          )
        : OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b4),
              textStyle: MimYazi.etiket.copyWith(
                fontSize: MimYazi.etiketKucuk.fontSize,
              ),
            ),
            onPressed: onBas,
            // Ekran okuyucu düğmeyi tek başına okuyunca da anlaşılsın.
            child: Text(dugme, semanticsLabel: '$dugme: $ad'),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MimBosluk.b3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MimBosluk.b3,
        children: [
          ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(
                minWidth: _halka,
                minHeight: _halka,
              ),
              alignment: Alignment.center,
              width: _halka,
              height: _halka,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: acik ? r.basariZemin : null,
                border: Border.all(
                  width: 2,
                  color: acik ? r.basari : r.cizgiGuclu,
                ),
              ),
              child: acik
                  ? Icon(LucideIcons300.check, size: 16, color: r.basari)
                  : Text(
                      '$no',
                      textScaler: TextScaler.noScaling,
                      style: MimYazi.etiketKucuk.copyWith(
                        color: r.metin,
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 650)],
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad,
                  style: MimYazi.govde.copyWith(
                    color: r.metin,
                    fontWeight: FontWeight.w600,
                    fontVariations: kalin,
                  ),
                ),
                Text(
                  neden,
                  style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
                if (context.yaziBuyuk) ...[
                  const SizedBox(height: MimBosluk.b2),
                  sag,
                ],
              ],
            ),
          ),
          if (!context.yaziBuyuk) sag,
        ],
      ),
    );
  }
}
