import 'package:material_ui/material_ui.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Google veya Apple ile giriş. Görünümü o şirketlerin kurallarındandır.
class GirisDugmesi extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({
    required this.saglayici,
    required this.onBas,
    this.suruyor = false,
    super.key,
  });

  /// Hangisi.
  final Saglayici saglayici;

  /// Dokununca; giriş sürerken boştur.
  final VoidCallback? onBas;

  /// Giriş bununla mı sürüyor; öyleyse düğme solmaz, sürdüğünü söyler.
  final bool suruyor;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final (:zemin, :yazi, :kenar) = switch (saglayici) {
      Saglayici.google => MimGirisRenkleri.google(b),
      Saglayici.apple => MimGirisRenkleri.apple(b),
    };
    return Opacity(
      opacity: onBas == null && !suruyor ? 0.5 : 1,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: zemin,
          foregroundColor: yazi,
          disabledForegroundColor: yazi,
          side: BorderSide(color: kenar),
          minimumSize: const Size.fromHeight(MimBoyut.ekleDugmesi),
          textStyle: MimYazi.gorevAdi.copyWith(letterSpacing: 0),
        ),
        onPressed: onBas,
        // Görünmeyen yazı da yerini tutar; düğmenin boyu değişmez.
        child: IndexedStack(
          alignment: Alignment.center,
          index: suruyor ? 1 : 0,
          children: [
            _Icerik(
              isaret: CustomPaint(
                size: const Size.square(20),
                painter: switch (saglayici) {
                  Saglayici.google => const _Google(),
                  Saglayici.apple => _Apple(yazi),
                },
              ),
              yazi: switch (saglayici) {
                Saglayici.google => 'Google ile giriş yap',
                Saglayici.apple => 'Apple ile Giriş Yap',
              },
            ),
            if (suruyor)
              Semantics(
                liveRegion: true,
                child: _Icerik(
                  isaret: DonenHalka(renk: yazi),
                  yazi: 'Giriş yapılıyor',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Icerik extends StatelessWidget {
  const new({required this.isaret, required this.yazi});

  final Widget isaret;
  final String yazi;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: MimBosluk.b3,
    children: [
      isaret,
      Flexible(child: Text(yazi, textAlign: TextAlign.center)),
    ],
  );
}

/// Google'ın dört renkli işareti; 48 birimlik karede çizilidir.
class _Google extends CustomPainter {
  const new();

  static final List<(Color, Path)> _parcalar = [
    (
      MimGirisRenkleri.googleKirmizi,
      Path()
        ..moveTo(24, 9.5)
        ..cubicTo(27.54, 9.5, 30.71, 10.72, 33.21, 13.1)
        ..lineTo(40.06, 6.25)
        ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
        ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
        ..lineTo(10.54, 19.41)
        ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)
        ..close(),
    ),
    (
      MimGirisRenkleri.googleMavi,
      Path()
        ..moveTo(46.98, 24.55)
        ..cubicTo(46.98, 22.98, 46.83, 21.46, 46.6, 20)
        ..lineTo(24, 20)
        ..lineTo(24, 29.02)
        ..lineTo(36.94, 29.02)
        ..cubicTo(36.36, 31.98, 34.68, 34.5, 32.16, 36.2)
        ..lineTo(39.89, 42.2)
        ..cubicTo(44.4, 38.02, 46.98, 31.84, 46.98, 24.55)
        ..close(),
    ),
    (
      MimGirisRenkleri.googleSari,
      Path()
        ..moveTo(10.53, 28.59)
        ..cubicTo(10.05, 27.14, 9.77, 25.6, 9.77, 24)
        ..cubicTo(9.77, 22.4, 10.04, 20.86, 10.53, 19.41)
        ..lineTo(2.55, 13.22)
        ..cubicTo(0.92, 16.46, 0, 20.12, 0, 24)
        ..cubicTo(0, 27.88, 0.92, 31.54, 2.56, 34.78)
        ..lineTo(10.53, 28.59)
        ..close(),
    ),
    (
      MimGirisRenkleri.googleYesil,
      Path()
        ..moveTo(24, 48)
        ..cubicTo(30.48, 48, 35.93, 45.87, 39.89, 42.19)
        ..lineTo(32.16, 36.19)
        ..cubicTo(30.01, 37.64, 27.24, 38.49, 24, 38.49)
        ..cubicTo(17.74, 38.49, 12.43, 34.27, 10.53, 28.58)
        ..lineTo(2.55, 34.77)
        ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)
        ..close(),
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    for (final (renk, yol) in _parcalar) {
      canvas.drawPath(yol, Paint()..color = renk);
    }
  }

  @override
  bool shouldRepaint(_Google eski) => false;
}

/// Apple'ın işareti, yazının renginde; 24 birimlik karede çizilidir.
class _Apple extends CustomPainter {
  const new(this.renk);

  final Color renk;

  static final _yol = Path()
    ..moveTo(12.152, 6.896)
    ..cubicTo(11.204, 6.896, 9.737, 5.818, 8.192, 5.856)
    ..cubicTo(6.152, 5.883, 4.282, 7.039, 3.231, 8.87)
    ..cubicTo(1.114, 12.545, 2.685, 17.973, 4.75, 20.96)
    ..cubicTo(5.763, 22.414, 6.958, 24.05, 8.542, 23.999)
    ..cubicTo(10.062, 23.934, 10.632, 23.012, 12.477, 23.012)
    ..cubicTo(14.308, 23.012, 14.827, 23.999, 16.437, 23.96)
    ..cubicTo(18.074, 23.934, 19.113, 22.48, 20.113, 21.012)
    ..cubicTo(21.269, 19.324, 21.749, 17.687, 21.775, 17.597)
    ..cubicTo(21.736, 17.584, 18.593, 16.376, 18.555, 12.74)
    ..cubicTo(18.529, 9.7, 21.035, 8.246, 21.152, 8.181)
    ..cubicTo(19.723, 6.091, 17.529, 5.857, 16.762, 5.805)
    ..cubicTo(14.762, 5.649, 13.087, 6.895, 12.152, 6.895)
    ..close()
    ..moveTo(15.53, 3.83)
    ..cubicTo(16.373, 2.818, 16.93, 1.403, 16.775, 0)
    ..cubicTo(15.568, 0.052, 14.113, 0.805, 13.243, 1.818)
    ..cubicTo(12.463, 2.714, 11.789, 4.156, 11.97, 5.532)
    ..cubicTo(13.308, 5.636, 14.685, 4.844, 15.529, 3.831);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(_yol, Paint()..color = renk);
  }

  @override
  bool shouldRepaint(_Apple eski) => eski.renk != renk;
}
