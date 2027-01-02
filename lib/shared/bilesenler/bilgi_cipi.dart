import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Anlaşılan veya seçilen bilgi. Gövdesi değiştirir, çarpısı kaldırır.
class BilgiCipi extends StatelessWidget {
  /// Çipi kurar.
  const new({
    required this.ad,
    required this.kaldirAdi,
    required this.onBas,
    required this.onKaldir,
    this.ikon,
    this.ikonAdi,
    super.key,
  });

  /// Görünen bilgi: "Yarın 10:30".
  final String ad;

  /// Çarpının ekran okuyucudaki adı: "Zamanı kaldır".
  final String kaldirAdi;

  /// Gövdeye dokununca çalışır.
  final VoidCallback onBas;

  /// Çarpıya dokununca çalışır.
  final VoidCallback onKaldir;

  /// Bilginin türü.
  final IconData? ikon;

  /// İkonun ekran okuyucudaki adı; yalnız ikon bir şey söylüyorsa.
  final String? ikonAdi;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    // Görünen çip 40, dokunma alanı 48 yüksekliğindedir.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MimBoyut.dokunmaMin),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBas,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: MimBosluk.b1),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                  decoration: BoxDecoration(
                    color: r.zeminIkincil,
                    borderRadius: BorderRadius.circular(MimKose.tam),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      if (ikon != null)
                        Icon(
                          ikon,
                          size: 18,
                          color: r.metin,
                          semanticLabel: ikonAdi,
                        ),
                      Flexible(
                        child: Text(
                          ad,
                          style: MimYazi.etiketKucuk.copyWith(color: r.metin),
                        ),
                      ),
                      Icon(LucideIcons300.x, size: 16, color: r.metin),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: MimBoyut.dokunmaMin,
            child: Semantics(
              button: true,
              label: kaldirAdi,
              onTap: onKaldir,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: onKaldir,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
