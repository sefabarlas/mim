import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ekran_basligi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Sekme ekranlarının yerleşimi: başlıkla birlikte kayan içerik.
class SekmeEkrani extends StatelessWidget {
  /// Yerleşimi kurar.
  const new({
    required this.ad,
    required this.icerik,
    this.alt,
    this.eylem,
    this.uyari,
    super.key,
  }) : bos = null;

  /// İçerik yerine ortada [bos] gösterir.
  const new bos({
    required this.ad,
    required this.bos,
    this.alt,
    this.uyari,
    super.key,
  }) : icerik = const [],
       eylem = null;

  /// Görevler okunamayınca gösterilir.
  const new hata({required this.ad, this.alt, super.key})
    : icerik = const [],
      eylem = null,
      uyari = null,
      bos = BosDurum.hata;

  /// Ekranın adı.
  final String ad;

  /// Başlığın altındaki bilgi.
  final String? alt;

  /// Başlığın sağındaki yuvarlak düğmeler.
  final Widget? eylem;

  /// Başlığın hemen altındaki uyarı.
  final Widget? uyari;

  /// Başlığın altında kayan parçalar.
  final List<Widget> icerik;

  /// Liste boşken ortada duran alan.
  final BosDurum? bos;

  @override
  Widget build(BuildContext context) {
    final cubuk = MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: EkranBasligi(ad: ad, alt: alt, eylem: eylem),
          ),
          if (uyari case final uyari?)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b3,
                0,
                MimBosluk.b3,
                MimBosluk.b2,
              ),
              sliver: SliverToBoxAdapter(child: uyari),
            ),
          if (bos case final bos?)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: cubuk),
                child: Center(child: bos),
              ),
            )
          else ...[
            ...icerik,
            // Son görev, geri al çubuğu açıkken de altında kalmaz.
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: cubuk + MimBoyut.kontrol + 2 * MimBosluk.b3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
