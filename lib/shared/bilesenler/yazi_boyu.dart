import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Telefondaki yazı boyutunun yerleşime etkisi.
extension YaziBoyu on BuildContext {
  /// Yazı kaç kat büyütülmüş.
  double get yaziKati => MediaQuery.textScalerOf(this).scale(16) / 16;

  /// Yan yana yerleşimin sığmadığı büyük yazı; öğeler alt alta gelir.
  bool get yaziBuyuk => yaziKati >= 1.5;

  /// [ad], [genislik] genişliğindeki düğme yazısına sözcükleri bölünmeden
  /// sığar mı. Sığmıyorsa yan yana düğmeler alt alta gelir.
  bool dugmeyeSigar(String ad, double genislik) {
    final cizer = TextPainter(
      text: TextSpan(
        text: ad,
        style: MediaQuery.boldTextOf(this)
            ? MimYazi.etiket.copyWith(fontWeight: FontWeight.bold)
            : MimYazi.etiket,
      ),
      textDirection: Directionality.of(this),
      textScaler: MediaQuery.textScalerOf(this),
    )..layout();
    final enUzunSozcuk = cizer.minIntrinsicWidth;
    cizer.dispose();
    return enUzunSozcuk <= genislik;
  }
}
