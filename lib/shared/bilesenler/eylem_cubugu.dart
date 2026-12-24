import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Altta yüzen çubuk: sağda asıl eylem, solda varsa ikincisi.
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
    final r = context.mimRenkler;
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
            : DecoratedBox(
                decoration: ShapeDecoration(
                  color: r.zeminYukseltilmis,
                  shape: StadiumBorder(side: BorderSide(color: r.cizgi)),
                  shadows: context.mimGolge.lg,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(MimBosluk.b2),
                  child: Row(
                    spacing: MimBosluk.b2,
                    children: [
                      Expanded(
                        child: TextButton(
                          style: _bicim,
                          onPressed: onIkinci,
                          child: Text(ikinciAd),
                        ),
                      ),
                      Expanded(child: asil),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
