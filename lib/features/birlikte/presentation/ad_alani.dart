import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Kişinin karşı tarafta görünen adı.
class AdAlani extends StatelessWidget {
  /// Alanı kurar.
  const new({
    required this.denetleyici,
    required this.aciklama,
    required this.onBitir,
    this.odakla = false,
    super.key,
  });

  /// Yazılan ad.
  final TextEditingController denetleyici;

  /// Kimin göreceği: "Ayşe seni bu adla görür."
  final String aciklama;

  /// Klavyedeki bitti tuşu.
  final VoidCallback? onBitir;

  /// Açılınca klavye gelsin mi.
  final bool odakla;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: Text(
            'Adın',
            style: MimYazi.ikincil.copyWith(
              color: r.metin,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
            ),
          ),
        ),
        Semantics(
          label: 'Adın',
          child: TextField(
            controller: denetleyici,
            autofocus: odakla,
            style: MimYazi.govde.copyWith(color: r.metin),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(adEnCok)],
            autofillHints: const [AutofillHints.givenName],
            onEditingComplete: () {
              FocusScope.of(context).unfocus();
              onBitir?.call();
            },
          ),
        ),
        Text(aciklama, style: MimYazi.ikincil.copyWith(color: r.metinIkincil)),
      ],
    );
  }
}
