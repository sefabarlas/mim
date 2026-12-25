import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Seçilen veya bir yere götüren çip. 36 yüksekliğinde görünür, 48'lik alandan
/// dokunulur.
class SecimCipi extends StatelessWidget {
  /// Çipi kurar.
  const new({
    required this.child,
    required this.onBas,
    this.secili,
    this.enAz = 0,
    super.key,
  });

  /// Çipin içi; yazısı ve rengi çipten gelir.
  final Widget child;

  /// `null` ise dokunulamaz ve soluktur.
  final VoidCallback? onBas;

  /// Seçilebilen çipte seçili mi; düğmede `null`.
  final bool? secili;

  /// En az genişlik.
  final double enAz;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final renk = onBas == null ? r.metinDevreDisi : r.metin;
    return Semantics(
      container: true,
      button: true,
      enabled: onBas != null,
      selected: secili,
      onTap: onBas,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onBas,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 36,
              minWidth: enAz > 0 ? enAz : MimBoyut.dokunmaMin,
            ),
            padding: EdgeInsets.symmetric(horizontal: enAz > 0 ? 0 : 14),
            decoration: BoxDecoration(
              color: (secili ?? false) ? r.zeminSecili : r.zeminIkincil,
              border: Border.all(
                width: 1.5,
                color: (secili ?? false) ? r.marka : r.zeminIkincil,
              ),
              borderRadius: BorderRadius.circular(MimKose.tam),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: IconTheme.merge(
                data: IconThemeData(color: renk),
                child: DefaultTextStyle.merge(
                  style: MimYazi.etiketKucuk.copyWith(color: renk),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
