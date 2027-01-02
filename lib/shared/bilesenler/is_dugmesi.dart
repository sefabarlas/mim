import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Düğmenin görünüşü.
enum DugmeTuru {
  /// Önerilen iş: dolu.
  ana,

  /// Öbür iş: çerçeveli.
  cerceve,

  /// Silen veya bitiren iş: hata renginde çerçeveli.
  tehlike,

  /// Küçük iş: yalnız yazı.
  metin,
}

/// İnternet bekleyebilen işin düğmesi. İş sürerken yazısının yerinde halka
/// döner, boyu değişmez.
class IsDugmesi extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({
    required this.ad,
    required this.onBas,
    this.tur = DugmeTuru.ana,
    this.suruyor = false,
    super.key,
  });

  /// Yazısı.
  final String ad;

  /// Dokununca; iş sürerken boştur.
  final VoidCallback? onBas;

  /// Görünüşü.
  final DugmeTuru tur;

  /// Bu düğmenin işi mi sürüyor.
  final bool suruyor;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final onBas = suruyor ? null : this.onBas;
    Widget icerik(Color renk) => suruyor
        ? Semantics(
            label: '$ad, sürüyor',
            liveRegion: true,
            excludeSemantics: true,
            // Görünmeyen yazı yerini tutar.
            child: Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(visible: false, child: Text(ad)),
                DonenHalka(renk: renk),
              ],
            ),
          )
        : Text(ad, textAlign: TextAlign.center);
    return switch (tur) {
      DugmeTuru.ana => FilledButton(
        style: suruyor
            ? FilledButton.styleFrom(
                disabledBackgroundColor: r.marka,
                disabledForegroundColor: r.markaUstu,
              )
            : null,
        onPressed: onBas,
        child: icerik(r.markaUstu),
      ),
      DugmeTuru.cerceve => OutlinedButton(
        onPressed: onBas,
        child: icerik(r.metin),
      ),
      DugmeTuru.tehlike => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: r.hata,
          side: BorderSide(color: r.hata, width: 1.5),
        ),
        onPressed: onBas,
        child: icerik(r.hata),
      ),
      DugmeTuru.metin => TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(MimBoyut.kontrol),
        ),
        onPressed: onBas,
        child: icerik(r.metinMarka),
      ),
    };
  }
}
