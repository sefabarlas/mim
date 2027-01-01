import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Yazıyı [enCok] harfte durdurur; yalnız yeni eklenenin sığmayanı girmez,
/// duran metne dokunulmaz. Sınırdan önce yazılmış daha uzun metin kısaltılmaz:
/// düzeltilir, silinir ama uzatılamaz.
class HarfSiniri extends TextInputFormatter {
  /// Sınırı kurar.
  new(this.enCok);

  /// En çok harf.
  final int enCok;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue eski,
    TextEditingValue yeni,
  ) {
    final sinir = max(enCok, eski.text.length);
    if (yeni.text.length <= sinir) return yeni;
    // Eklenen, imleçte biter; öncesi ve sonrası eskiden duran metindir.
    final imlec = yeni.selection.isValid
        ? yeni.selection.end
        : yeni.text.length;
    final son = yeni.text.substring(imlec);
    if (!eski.text.endsWith(son)) return eski;
    final duran = min(eski.text.length - son.length, imlec);
    var bas = 0;
    while (bas < duran &&
        eski.text.codeUnitAt(bas) == yeni.text.codeUnitAt(bas)) {
      bas++;
    }
    // Emoji iki parçadır, ortasından bölünmez.
    if (bas > 0 && yeni.text.codeUnitAt(bas - 1) & 0xFC00 == 0xD800) bas--;
    final yer = sinir - bas - son.length;
    final sigan = StringBuffer();
    for (final harf in yeni.text.substring(bas, imlec).characters) {
      if (sigan.length + harf.length > yer) break;
      sigan.write(harf);
    }
    if (sigan.isEmpty) return eski;
    return TextEditingValue(
      text: '${yeni.text.substring(0, bas)}$sigan$son',
      selection: TextSelection.collapsed(offset: bas + sigan.length),
    );
  }
}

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
    this.enCokHarf,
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

  /// Yazılabilecek en çok harf; daha uzun eski metin kısaltılmaz.
  final int? enCokHarf;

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
          if (enCokHarf case final enCok?) HarfSiniri(enCok),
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
