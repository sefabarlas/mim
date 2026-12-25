import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Liste bölümünün başlığı ve görev sayısı.
class BolumBasligi extends StatelessWidget {
  /// Başlığı kurar.
  const new({
    required this.ad,
    this.sayi,
    this.ilerleme,
    this.geciken = false,
    super.key,
  });

  /// Bölümün adı.
  final String ad;

  /// Bölümdeki görev sayısı.
  final int? sayi;

  /// Sayının yerine yazan ilerleme: "2/5".
  final String? ilerleme;

  /// Geciken görevlerin bölümü mü.
  final bool geciken;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MimBosluk.b5,
        MimBosluk.b5,
        MimBosluk.b5,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: MimBosluk.b3,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                ad,
                style: MimYazi.bolum.copyWith(
                  color: geciken ? r.geciken : r.metin,
                ),
              ),
            ),
          ),
          if (ilerleme ?? sayi?.toString() case final sayi?)
            Text(
              sayi,
              style: MimYazi.ikincil.copyWith(
                color: r.metinIkincil,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}
