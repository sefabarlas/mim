import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Büyüteçli, uçları yuvarlak arama alanı.
class AramaAlani extends StatelessWidget {
  /// Alanı kurar.
  const new({
    required this.denetleyici,
    required this.ipucu,
    required this.onYaz,
    this.eylem = TextInputAction.search,
    this.onBitti,
    this.odakla = false,
    super.key,
  });

  /// Yazılan metin.
  final TextEditingController denetleyici;

  /// Alan boşken görünen, neyin arandığını söyleyen metin.
  final String ipucu;

  /// Metin değişince çalışır.
  final ValueChanged<String> onYaz;

  /// Klavyenin sağ altındaki tuş.
  final TextInputAction eylem;

  /// O tuşa basılınca çalışır; klavye açık kalır. Verilmezse klavye kapanır.
  final VoidCallback? onBitti;

  /// Açılınca klavye de açılsın mı.
  final bool odakla;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    OutlineInputBorder kenar(BorderSide cizgi) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(MimKose.tam),
      borderSide: cizgi,
    );
    return TextField(
      controller: denetleyici,
      autofocus: odakla,
      style: MimYazi.govde.copyWith(color: r.metin),
      textInputAction: eylem,
      onChanged: onYaz,
      onEditingComplete: onBitti,
      decoration: InputDecoration(
        hintText: ipucu,
        fillColor: r.zeminIkincil,
        prefixIcon: Icon(LucideIcons300.search, size: 20, color: r.metin),
        border: kenar(BorderSide.none),
        enabledBorder: kenar(BorderSide.none),
        focusedBorder: kenar(BorderSide(color: r.odak, width: 2)),
      ),
    );
  }
}
