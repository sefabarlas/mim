import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Markanın halkası: açıkken noktası vardır, kapanınca içine tik çizilir.
///
/// Ölçüler logonun 100 birimlik karesindedir.
class MimIsareti extends StatelessWidget {
  /// Halkayı çizer.
  const new({
    required this.boy,
    required this.halkaRengi,
    required this.noktaRengi,
    this.nokta = true,
    this.kapanma = 0,
    this.oturma = 0,
    this.tik = 0,
    super.key,
  });

  /// Kenar uzunluğu.
  final double boy;

  /// Halkanın ve tikin rengi.
  final Color halkaRengi;

  /// Noktanın rengi.
  final Color noktaRengi;

  /// Halka açık ve noktalı mı; değilse tam çemberdir.
  final bool nokta;

  /// Açık halkanın kapanması, 0–1.
  final double kapanma;

  /// Noktanın halkaya oturması, 0–1.
  final double oturma;

  /// Tikin çizilmesi, 0–1.
  final double tik;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(boy), painter: _Ressam(this));
}

class _Ressam extends CustomPainter {
  const new(this.w);

  final MimIsareti w;

  static const _merkez = Offset(47.38, 53.62);
  static const _yaricap = 31.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final cizgi = Paint()
      ..color = w.halkaRengi
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;

    final aci = w.nokta
        ? lerpDouble(1.5, 2, w.kapanma)! * math.pi
        : 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: _merkez, radius: _yaricap),
      0,
      aci,
      false,
      cizgi,
    );

    if (w.tik > 0) {
      canvas.drawPath(
        tikYolu(const [
          Offset(34, 54.5),
          Offset(43.5, 64),
          Offset(61.5, 44),
        ], w.tik),
        cizgi
          ..strokeWidth = 10
          ..strokeJoin = StrokeJoin.round,
      );
    }

    if (w.nokta) {
      canvas.drawCircle(
        const Offset(72.1, 28.9) + const Offset(-2.8, 2.8) * w.oturma,
        12,
        Paint()..color = w.noktaRengi,
      );
    }
  }

  @override
  bool shouldRepaint(_Ressam eski) =>
      eski.w.halkaRengi != w.halkaRengi ||
      eski.w.noktaRengi != w.noktaRengi ||
      eski.w.nokta != w.nokta ||
      eski.w.kapanma != w.kapanma ||
      eski.w.oturma != w.oturma ||
      eski.w.tik != w.tik;
}

/// Üç noktalı tikin baştan [oran] kadarı.
Path tikYolu(List<Offset> n, double oran) {
  final ilk = (n[1] - n[0]).distance;
  final son = (n[2] - n[1]).distance;
  final boy = (ilk + son) * oran;
  final yol = Path()..moveTo(n[0].dx, n[0].dy);
  final a = Offset.lerp(n[0], n[1], math.min(1, boy / ilk))!;
  yol.lineTo(a.dx, a.dy);
  if (boy > ilk) {
    final b = Offset.lerp(n[1], n[2], (boy - ilk) / son)!;
    yol.lineTo(b.dx, b.dy);
  }
  return yol;
}
