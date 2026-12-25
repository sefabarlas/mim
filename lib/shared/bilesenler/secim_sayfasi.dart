import 'dart:math';

import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Seçim sayfasını alttan açar. Aşağı kaydırma, dışına dokunma ve geri tuşu
/// kapatır; o zaman sonuç `null` olur.
Future<T?> secimSayfasiAc<T>(BuildContext context, WidgetBuilder kur) =>
    showModalBottomSheet<T>(
      context: context,
      // Sekmenin içinden açılınca da çubuğun üstünde durur.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      // Tasarımdaki tutamaç sayfanın içindedir.
      showDragHandle: false,
      barrierLabel: 'Kapat',
      builder: kur,
    );

/// Kısa seçim için alttan açılan sayfa: tutamaç, başlık ve satırlar.
class SecimSayfasi extends StatelessWidget {
  /// Sayfayı kurar.
  const new({required this.ad, required this.satirlar, this.alt, super.key});

  /// Başlık.
  final String ad;

  /// Kaydırılan satırlar.
  final List<Widget> satirlar;

  /// Altta duran düğmeler.
  final Widget? alt;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final klavye = MediaQuery.viewInsetsOf(context).bottom;
    final guvenli = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        MimBosluk.b5,
        MimBosluk.b2,
        MimBosluk.b5,
        klavye > 0 ? klavye + MimBosluk.b3 : max(guvenli, MimBosluk.b8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: r.cizgiGuclu,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: MimBosluk.b4),
          Semantics(header: true, child: Text(ad, style: MimYazi.sayfaBasligi)),
          const SizedBox(height: MimBosluk.b3),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: satirlar,
              ),
            ),
          ),
          if (alt != null) ...[const SizedBox(height: MimBosluk.b5), alt!],
        ],
      ),
    );
  }
}

/// Seçim sayfasında bir seçenek.
class SecimSatiri extends StatelessWidget {
  /// Satırı kurar.
  const new({
    required this.ad,
    required this.onBas,
    this.sol,
    this.aciklama,
    this.secili = false,
    this.vurgulu = false,
    this.marka = false,
    this.ileri = false,
    super.key,
  });

  /// Seçeneğin adı.
  final String ad;

  /// Dokununca çalışır.
  final VoidCallback onBas;

  /// Adın solundaki işaret.
  final Widget? sol;

  /// Sağdaki ikincil bilgi: "24 Ara Per".
  final String? aciklama;

  /// Seçiliyse yazısı kalındır ve yanında onay imi vardır.
  final bool secili;

  /// Seçili olmasa da yazısı kalındır; yüksek öncelik gibi.
  final bool vurgulu;

  /// Seçenek değil eylemdir; yazısı kalın ve marka rengindedir.
  final bool marka;

  /// Başka bir seçici açıyorsa sağında ok vardır.
  final bool ileri;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final kalin = secili || vurgulu || marka;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: secili,
        child: InkWell(
          onTap: onBas,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Row(
              spacing: MimBosluk.b3,
              children: [
                ?sol,
                Expanded(
                  // Yan yana sığmayan açıklama alta iner.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: MimBosluk.b1),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: MimBosluk.b3,
                      children: [
                        Text(
                          ad,
                          style: MimYazi.gorevAdi.copyWith(
                            color: marka ? r.metinMarka : r.metin,
                            letterSpacing: 0,
                            fontWeight: kalin
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontVariations: [
                              FontVariation('wght', kalin ? 650 : 400),
                            ],
                          ),
                        ),
                        if (aciklama case final aciklama?)
                          Text(
                            aciklama,
                            style: MimYazi.ikincil.copyWith(
                              color: r.metinIkincil,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (secili)
                  Icon(LucideIcons300.check, size: 22, color: r.metin)
                else if (ileri)
                  Icon(LucideIcons300.chevronRight, size: 20, color: r.metin),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
