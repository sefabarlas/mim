import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Kutusuz yazı alanı; düz metin gibi durur.
class DuzAlan extends StatelessWidget {
  /// Alanı kurar.
  const new({
    required this.ad,
    required this.denetleyici,
    required this.stil,
    required this.bosluk,
    this.onYaz,
    this.odak,
    this.ipucu,
    this.enCokKat = double.infinity,
    this.tekSatir = false,
    this.odakla = false,
    this.onBitti,
    super.key,
  });

  /// Ekran okuyucunun okuduğu ad.
  final String ad;

  /// Yazılan metin.
  final TextEditingController denetleyici;

  /// Yazının ve ipucunun biçimi.
  final TextStyle stil;

  /// Metnin çevresi; dokununca burası da alanı açar.
  final EdgeInsets bosluk;

  /// Metin değişince çalışır.
  final ValueChanged<String>? onYaz;

  /// Klavye odağı.
  final FocusNode? odak;

  /// Alan boşken görünen metin.
  final String? ipucu;

  /// Yazının en çok kaç kat büyüyeceği.
  final double enCokKat;

  /// Uzun metin alta iner ama satır sonu yazılamaz.
  final bool tekSatir;

  /// Açılınca klavye de açılsın mı.
  final bool odakla;

  /// Klavyedeki tamam tuşuna basılınca çalışır; klavye açık kalır.
  /// Verilmezse klavye kapanır.
  final VoidCallback? onBitti;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: enCokKat,
    child: Semantics(
      label: ad,
      child: TextField(
        controller: denetleyici,
        focusNode: odak,
        autofocus: odakla,
        maxLines: null,
        keyboardType: tekSatir ? TextInputType.text : TextInputType.multiline,
        textInputAction: tekSatir
            ? TextInputAction.done
            : TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          if (tekSatir)
            FilteringTextInputFormatter.deny(
              RegExp(r'\s*[\r\n]+\s*'),
              replacementString: ' ',
            ),
        ],
        style: stil,
        cursorColor: context.mimRenkler.odak,
        decoration: InputDecoration(
          isCollapsed: true,
          contentPadding: bosluk,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: ipucu,
          hintStyle: stil.copyWith(color: context.mimRenkler.metinIkincil),
        ),
        onChanged: onYaz,
        onEditingComplete: onBitti,
      ),
    ),
  );
}
