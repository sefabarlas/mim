import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Safran kutu: bakılması gereken bir durum ve en çok bir eylem.
class UyariSeridi extends StatelessWidget {
  /// Kutuyu kurar.
  const new({
    required this.baslik,
    required this.metin,
    this.ikon,
    this.dugme,
    this.onBas,
    this.onKapat,
    super.key,
  }) : assert((dugme == null) == (onBas == null), 'Düğme işiyle verilir');

  /// Ne olduğu.
  final String baslik;

  /// Nedeni veya sonucu.
  final String metin;

  /// Solundaki ikon.
  final IconData? ikon;

  /// Düğmenin metni.
  final String? dugme;

  /// Düğmeye basınca.
  final VoidCallback? onBas;

  /// Sağ üstteki çarpıya basınca; `null` ise şerit kapatılamaz. Hatırlatmayı
  /// etkileyen uyarı kapatılmaz.
  final VoidCallback? onKapat;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final kalin = MimYazi.govde.copyWith(
      color: r.metinIsaret,
      height: 22 / 16,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 650)],
    );
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: MimBosluk.b5,
          right: onKapat == null ? MimBosluk.b5 : MimBosluk.b1,
        ),
        decoration: BoxDecoration(
          color: r.zeminIsaret,
          borderRadius: BorderRadius.circular(MimKose.lg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: MimBosluk.b3,
          children: [
            if (ikon case final ikon?)
              Padding(
                padding: const EdgeInsets.only(top: MimBosluk.b4),
                child: Icon(ikon, size: 24, color: r.metinIsaret),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: MimBosluk.b4),
                  Text(baslik, style: kalin),
                  const SizedBox(height: 2),
                  Text(
                    metin,
                    style: MimYazi.ikincil.copyWith(color: r.metinIsaret),
                  ),
                  if (dugme case final dugme?)
                    // Dokunma alanı kutunun alt kenarına kadar iner.
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: r.metinIsaret,
                        padding: EdgeInsets.zero,
                        // Kısa düğme de metnin hizasında başlar.
                        alignment: AlignmentDirectional.centerStart,
                        textStyle: kalin.copyWith(
                          fontSize: MimYazi.ikincil.fontSize,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      onPressed: onBas,
                      child: Text(dugme),
                    )
                  else
                    const SizedBox(height: MimBosluk.b4),
                ],
              ),
            ),
            if (onKapat case final onKapat?)
              // Çarpı başlığın hizasına gelir.
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: IconButton(
                  tooltip: 'Uyarıyı kapat',
                  onPressed: onKapat,
                  icon: Icon(LucideIcons300.x, size: 20, color: r.metinIsaret),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
