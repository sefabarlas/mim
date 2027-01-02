import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Bir kez görünen, kapatılabilir ipucu. Safran değildir: yapılması gereken bir
/// şey yoktur.
class IpucuKutusu extends StatelessWidget {
  /// Kutuyu kurar.
  const new({
    required this.baslik,
    required this.metin,
    required this.onKapat,
    this.ikon = LucideIcons300.smartphone,
    this.kapatAdi = 'İpucunu kapat',
    this.dugme,
    this.onBas,
    super.key,
  }) : assert((dugme == null) == (onBas == null), 'Düğme işiyle verilir');

  /// Ne yapılabileceği.
  final String baslik;

  /// Ne işe yaradığı veya nasıl yapılacağı.
  final String metin;

  /// Soldaki simge.
  final IconData ikon;

  /// Çarpının ekran okuyucudaki adı.
  final String kapatAdi;

  /// Düğmenin metni.
  final String? dugme;

  /// Düğmeye basınca.
  final VoidCallback? onBas;

  /// Çarpıya basınca.
  final VoidCallback onKapat;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final kalin = MimYazi.govde.copyWith(
      color: r.metin,
      height: 22 / 16,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 650)],
    );
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.only(left: MimBosluk.b5, right: MimBosluk.b1),
        decoration: BoxDecoration(
          color: r.zeminIkincil,
          borderRadius: BorderRadius.circular(MimKose.lg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: MimBosluk.b3,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: MimBosluk.b4),
              child: Icon(ikon, size: 24, color: r.metin),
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
                    style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                  if (dugme case final dugme?)
                    // Dokunma alanı kutunun alt kenarına kadar iner.
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: r.metinMarka,
                        padding: EdgeInsets.zero,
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
            // Çarpı başlığın hizasına gelir.
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: IconButton(
                tooltip: kapatAdi,
                onPressed: onKapat,
                icon: Icon(LucideIcons300.x, size: 20, color: r.metinIkincil),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
