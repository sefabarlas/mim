import 'package:material_ui/material_ui.dart';

/// Telefondaki yazı boyutunun yerleşime etkisi.
extension YaziBoyu on BuildContext {
  /// Yazı kaç kat büyütülmüş.
  double get yaziKati => MediaQuery.textScalerOf(this).scale(16) / 16;

  /// Yan yana yerleşimin sığmadığı büyük yazı; öğeler alt alta gelir.
  bool get yaziBuyuk => yaziKati >= 1.5;
}
