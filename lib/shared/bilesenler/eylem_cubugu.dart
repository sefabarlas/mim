import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Altta yüzen çubuk: sağda asıl eylem, solda varsa ikincisi. Büyük yazıda
/// yan yana sığmazlarsa asıl eylem üste, ikincisi altına gelir.
class EylemCubugu extends StatelessWidget {
  /// Çubuğu kurar.
  const new({
    required this.ad,
    required this.onBas,
    this.ikon,
    this.ikinciAd,
    this.onIkinci,
    super.key,
  });

  /// Asıl eylemin adı.
  final String ad;

  /// Asıl eylem.
  final VoidCallback onBas;

  /// Asıl eylemin ikonu.
  final IconData? ikon;

  /// İkinci eylemin adı; `null` ise yalnız asıl eylem durur.
  final String? ikinciAd;

  /// İkinci eylem; `null` ise soluktur.
  final VoidCallback? onIkinci;

  static const _bicim = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 56)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: MimBosluk.b3),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ikon = this.ikon;
    final asil = FilledButton.icon(
      style: _bicim,
      onPressed: onBas,
      // Büyük yazıda sözcüğe yer kalsın.
      icon: ikon == null || context.yaziBuyuk ? null : Icon(ikon, size: 20),
      label: Text(ad),
    );
    final ikinciAd = this.ikinciAd;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: MimBosluk.b6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
        child: ikinciAd == null
            ? DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  shadows: context.mimGolge.lg,
                ),
                child: SizedBox(width: double.infinity, child: asil),
              )
            : LayoutBuilder(
                builder: (context, sinir) => _ikili(
                  context,
                  asil: asil,
                  ikinci: TextButton(
                    style: _bicim,
                    onPressed: onIkinci,
                    child: Text(ikinciAd),
                  ),
                  yanYana: [ad, ikinciAd].every(
                    (ad) => context.dugmeyeSigar(
                      ad,
                      (sinir.maxWidth - 3 * MimBosluk.b2) / 2 -
                          2 * MimBosluk.b3,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  static Widget _ikili(
    BuildContext context, {
    required Widget asil,
    required Widget ikinci,
    required bool yanYana,
  }) {
    final r = context.mimRenkler;
    final kenar = BorderSide(color: r.cizgi);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: r.zeminYukseltilmis,
        shape: yanYana
            ? StadiumBorder(side: kenar)
            : RoundedRectangleBorder(
                side: kenar,
                borderRadius: BorderRadius.circular(MimKose.xl),
              ),
        shadows: context.mimGolge.lg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(MimBosluk.b2),
        child: yanYana
            ? Row(
                spacing: MimBosluk.b2,
                children: [
                  Expanded(child: ikinci),
                  Expanded(child: asil),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MimBosluk.b2,
                children: [asil, ikinci],
              ),
      ),
    );
  }
}
