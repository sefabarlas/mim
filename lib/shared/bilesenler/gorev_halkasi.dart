import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/mim_isareti.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Görev kutusunun hâli.
enum HalkaDurumu {
  /// Açık görev.
  bos('Tamamla'),

  /// Hatırlatması gelmiş, henüz yanıtlanmamış.
  bekliyor('Hatırlatma yanıt bekliyor, tamamla'),

  /// Bitmiş görev.
  tamam('Tamamlandı, geri al');

  new(this.etiket);

  /// Ekran okuyucunun okuduğu ad.
  final String etiket;
}

/// Görev kutusu: listede 26 çizilir, 48 × 48 dokunulur.
class GorevHalkasi extends StatelessWidget {
  /// Halkayı kurar.
  const new({
    required this.durum,
    required this.onBas,
    this.boy = _asilBoy,
    super.key,
  });

  static const _asilBoy = 26.0;

  /// Halkanın hâli.
  final HalkaDurumu durum;

  /// Dokununca çalışır; `null` ise halka yalnız gösterir.
  final VoidCallback? onBas;

  /// Çizilen halkanın boyu.
  final double boy;

  @override
  Widget build(BuildContext context) {
    final renkler = context.mimRenkler;
    final onBas = this.onBas;
    return Semantics(
      container: true,
      enabled: onBas != null,
      checked: durum == HalkaDurumu.tamam,
      label: durum.etiket,
      child: InkResponse(
        radius: MimBoyut.dokunmaMin / 2,
        onTap: onBas == null
            ? null
            : () {
                unawaited(HapticFeedback.selectionClick());
                onBas();
              },
        child: SizedBox.square(
          dimension: MimBoyut.dokunmaMin,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: durum == HalkaDurumu.tamam ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : MimHareket.hizli,
              curve: MimHareket.egri,
              builder: (context, tik, _) => CustomPaint(
                size: Size.square(boy),
                painter: _HalkaRessami(durum: durum, tik: tik, r: renkler),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HalkaRessami extends CustomPainter {
  const new({required this.durum, required this.tik, required this.r});

  final HalkaDurumu durum;
  final double tik;
  final MimRenkler r;

  static const _merkez = Offset(13, 13);
  static const _yaricap = 11.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / GorevHalkasi._asilBoy);
    final cizgi = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    switch (durum) {
      case HalkaDurumu.bos:
        canvas.drawCircle(_merkez, _yaricap, cizgi..color = r.cizgiGuclu);
      case HalkaDurumu.bekliyor:
        canvas
          ..drawArc(
            Rect.fromCircle(center: _merkez, radius: _yaricap),
            3 * math.pi / 180,
            264 * math.pi / 180,
            false,
            cizgi..color = r.metin,
          )
          ..drawCircle(const Offset(21.9, 4.1), 4.4, Paint()..color = r.isaret);
      case HalkaDurumu.tamam:
        canvas
          ..drawCircle(_merkez, _yaricap + 1, Paint()..color = r.marka)
          ..drawPath(
            tikYolu(const [
              Offset(8, 13.4),
              Offset(11.5, 16.9),
              Offset(18.1, 9.5),
            ], tik),
            cizgi
              ..color = r.markaUstu
              ..strokeWidth = 2.4
              ..strokeJoin = StrokeJoin.round,
          );
    }
  }

  @override
  bool shouldRepaint(_HalkaRessami eski) =>
      eski.durum != durum || eski.tik != tik || eski.r != r;
}
