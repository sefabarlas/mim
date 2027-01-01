import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Ne kadar süreceği bilinmeyen iş sürerken dönen açık halka. Ne olduğunu
/// yanındaki yazı söyler; hareket azaltma açıksa durur.
class DonenHalka extends StatefulWidget {
  /// Halkayı kurar.
  const new({required this.renk, super.key});

  /// Çizginin rengi.
  final Color renk;

  @override
  State<DonenHalka> createState() => _DonenHalkaState();
}

class _DonenHalkaState extends State<DonenHalka>
    with SingleTickerProviderStateMixin {
  late final _donus = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _donus.reset();
    } else if (!_donus.isAnimating) {
      _donus.repeat();
    }
  }

  @override
  void dispose() {
    _donus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RotationTransition(
      turns: _donus,
      child: CustomPaint(
        size: const Size.square(20),
        painter: _Halka(widget.renk),
      ),
    ),
  );
}

class _Halka extends CustomPainter {
  const new(this.renk);

  final Color renk;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
    Rect.fromCircle(center: size.center(Offset.zero), radius: 8),
    -pi / 2,
    pi * 3 / 2,
    false,
    Paint()
      ..color = renk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_Halka eski) => eski.renk != renk;
}
