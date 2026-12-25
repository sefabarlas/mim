import 'package:material_ui/material_ui.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

/// Tanınan sözcükleri ayrı renkte yazan metin denetleyicisi. Sözcüğün
/// arkasındaki zemini [IsaretZemini] çizer.
class IsaretliDenetleyici extends TextEditingController {
  /// Denetleyiciyi [text] ile kurar.
  new({super.text});

  /// Metinde tanınan yerler.
  List<Isaret> isaretler = const [];

  /// İşaretli sözcüğün yazı rengi.
  Color? isaretRengi;

  /// Şimdiki metne uyan işaretler; metin değişip işaretler henüz
  /// yenilenmediyse uymayanlar atlanır.
  Iterable<Isaret> get gecerliIsaretler => isaretler.where(
    (i) => i.son <= text.length && text.substring(i.bas, i.son) == i.metin,
  );

  /// Birlikte çizilen ve dokununca birlikte kapanan işaretler. Yan yana duran
  /// tekrar ve zaman bir gruptur: "her pazartesi 9’da".
  List<List<Isaret>> get gruplar {
    final sonuc = <List<Isaret>>[];
    for (final i in gecerliIsaretler) {
      final onceki = sonuc.lastOrNull?.last;
      final yanyana =
          onceki != null &&
          _zamanla(onceki) &&
          _zamanla(i) &&
          text.substring(onceki.son, i.bas).trim().isEmpty;
      if (yanyana) {
        sonuc.last.add(i);
      } else {
        sonuc.add([i]);
      }
    }
    return sonuc;
  }

  static bool _zamanla(Isaret i) =>
      i.tur == IsaretTuru.zaman || i.tur == IsaretTuru.tekrar;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) {
    final yazilan = value.composing;
    final altCizgi = withComposing && value.isComposingRangeValid
        ? yazilan
        : TextRange.empty;
    final isaretli = gecerliIsaretler.toList();
    final sinirlar = {
      0,
      text.length,
      for (final i in isaretli) ...[i.bas, i.son],
      if (altCizgi.isValid) ...[altCizgi.start, altCizgi.end],
    }.toList()..sort();
    return TextSpan(
      style: style,
      children: [
        for (var n = 0; n + 1 < sinirlar.length; n++)
          TextSpan(
            text: text.substring(sinirlar[n], sinirlar[n + 1]),
            style: TextStyle(
              color:
                  isaretli.any(
                    (i) => i.bas <= sinirlar[n] && sinirlar[n] < i.son,
                  )
                  ? isaretRengi
                  : null,
              decoration:
                  altCizgi.isValid &&
                      altCizgi.start <= sinirlar[n] &&
                      sinirlar[n] < altCizgi.end
                  ? TextDecoration.underline
                  : null,
            ),
          ),
      ],
    );
  }
}

/// İşaretli sözcüklerin yuvarlak köşeli zemini; yazının arkasına çizilir.
class IsaretZemini extends CustomPainter {
  /// Zemini kurar. [kutular], işaretlerin yerini çizim anında verir.
  new({
    required this.kutular,
    required this.renk,
    required this.kose,
    required Listenable super.repaint,
  });

  /// İşaretlerin, çizilen alana göre yeri.
  final Iterable<Rect> Function() kutular;

  /// Zemin rengi.
  final Color renk;

  /// Köşe yarıçapı.
  final double kose;

  @override
  void paint(Canvas canvas, Size size) {
    final boya = Paint()..color = renk;
    canvas
      ..save()
      // Alan kendi içinde kayınca zemin dışarı taşmasın; yanlarda pay kalır.
      ..clipRect(Rect.fromLTRB(-8, 0, size.width + 8, size.height));
    for (final k in kutular()) {
      canvas.drawRRect(RRect.fromRectAndRadius(k, Radius.circular(kose)), boya);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IsaretZemini eski) => true;
}
