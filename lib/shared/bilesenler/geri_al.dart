import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Yapılan eylemi [metin] ile söyler ve 5 saniye geri alma sunar; ekran
/// okuyucu açıkken 10 saniye. Yeni eylem öncekinin yerine geçer.
void geriAlGoster(BuildContext context, String metin, GeriAlma geriAl) =>
    geriAlHazirla(context)(metin, geriAl);

/// [geriAlGoster]'in, [context] kapandıktan sonra da çalışan hâli: listenin son
/// görevi bitince liste kapanır ama çubuk yine gösterilir.
void Function(String metin, GeriAlma geriAl) geriAlHazirla(
  BuildContext context,
) {
  final mesajlar = ScaffoldMessenger.of(context);
  final zemin = context.mimRenkler.zeminMarka;
  final sure = Duration(
    seconds: MediaQuery.accessibleNavigationOf(context) ? 10 : 5,
  );
  return (metin, geriAl) {
    if (mesajlar.mounted) _goster(mesajlar, metin, geriAl, zemin, sure);
  };
}

void _goster(
  ScaffoldMessengerState mesajlar,
  String metin,
  GeriAlma geriAl,
  Color zemin,
  Duration sure,
) {
  mesajlar.removeCurrentSnackBar();
  var basildi = false;
  mesajlar.showSnackBar(
    SnackBar(
      duration: sure,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.zero,
      elevation: 0,
      backgroundColor: zemin,
      clipBehavior: Clip.none,
      content: GeriAlCubugu(
        metin: metin,
        onGeriAl: () {
          if (basildi) return;
          basildi = true;
          mesajlar.hideCurrentSnackBar();
          unawaited(geriAl());
        },
      ),
    ),
  );
}

/// Geri alma çubuğunun görünümü.
class GeriAlCubugu extends StatelessWidget {
  /// Çubuğu kurar.
  const new({required this.metin, required this.onGeriAl, super.key});

  /// Ne olduğu ve görevin adı: "Tamamlandı: Market".
  final String metin;

  /// "Geri al" düğmesine dokununca çalışır.
  final VoidCallback onGeriAl;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: r.zeminMarka,
        shape: const StadiumBorder(),
        shadows: context.mimGolge.lg,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.only(left: 22, right: 10),
          child: Row(
            spacing: MimBosluk.b3,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: MimBosluk.b3),
                  child: Text(
                    metin,
                    style: MimYazi.ikincil.copyWith(color: r.metinTers),
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: r.metinTers,
                  padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
                  textStyle: MimYazi.ikincil.copyWith(
                    fontWeight: FontWeight.w700,
                    fontVariations: const [FontVariation('wght', 650)],
                    decoration: TextDecoration.underline,
                  ),
                ),
                onPressed: onGeriAl,
                child: const Text('Geri al'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
