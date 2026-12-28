import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/ilerleme_cubugu.dart';
import 'package:mim/shared/bilesenler/mim_isareti.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Yazılabilecek bir cümle ve ondan ne anlaşıldığı.
typedef Ornek = ({
  String cumle,
  IconData ikon,
  String sonuc,
  VoidCallback onBas,
});

/// Boş ekranın ne işe yaradığını söyleyen alan.
class BosDurum extends StatelessWidget {
  /// Alanı kurar.
  const new({
    required this.baslik,
    required this.metin,
    this.mim = false,
    this.tamam = false,
    this.ornekler = const [],
    this.eylem,
    this.ilerleme,
    this.dip,
    super.key,
  }) : assert(!mim || !tamam, 'Halka ya noktalıdır ya tikli');

  /// Veritabanı okunamadığında.
  static const hata = BosDurum(
    baslik: 'Görevler açılamadı',
    metin: 'Uygulamayı kapatıp yeniden aç.',
  );

  /// Başlık.
  final String baslik;

  /// Açıklama.
  final String metin;

  /// Halkanın noktası var mı; yalnız eylem varken kullanılır.
  final bool mim;

  /// Günün işi bitti mi; halkaya tik çizilir.
  final bool tamam;

  /// Dokunulabilen örnek cümleler; yalnız ilk açılışta.
  final List<Ornek> ornekler;

  /// En çok bir eylem.
  final Widget? eylem;

  /// Süren işin oranı, 0–1; altında ince çubuk olarak ilerler.
  final double? ilerleme;

  /// Düğmenin altındaki tek cümle.
  final String? dip;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final alan = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MimBosluk.b6,
        vertical: MimBosluk.b10,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MimIsareti(
            boy: 112,
            halkaRengi: r.metin,
            noktaRengi: r.isaret,
            nokta: mim,
            tik: tamam ? 1 : 0,
          ),
          const SizedBox(height: MimBosluk.b5),
          Semantics(
            header: true,
            child: Text(
              baslik,
              textAlign: TextAlign.center,
              style: MimYazi.sayfaBasligi.copyWith(color: r.metin),
            ),
          ),
          const SizedBox(height: MimBosluk.b2),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.textScalerOf(context).scale(312),
            ),
            child: Text(
              metin,
              textAlign: TextAlign.center,
              style: MimYazi.govde.copyWith(color: r.metinIkincil),
            ),
          ),
          if (ornekler.isNotEmpty) ...[
            const SizedBox(height: MimBosluk.b5),
            _Ornekler(ornekler),
          ],
          if (eylem case final eylem?) ...[
            const SizedBox(height: MimBosluk.b5),
            eylem,
          ],
          if (dip case final dip?) ...[
            const SizedBox(height: MimBosluk.b4),
            Text(
              dip,
              textAlign: TextAlign.center,
              style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ],
        ],
      ),
    );
    final oran = ilerleme;
    if (oran == null) return alan;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        alan,
        Padding(
          padding: const EdgeInsets.fromLTRB(80, MimBosluk.b4, 80, 0),
          child: IlerlemeCubugu(ad: baslik, oran: oran),
        ),
      ],
    );
  }
}

/// [bos]'u kayan ekranın kalan yerinde ortalar; sığmazsa ekran kayar.
/// `SliverFillRemaining` eni sınırlı metnin boyunu eksik ölçer ve kısa ekranda
/// taşar.
class OrtadaBos extends StatelessWidget {
  /// Sliver'ı kurar.
  const new(this.bos, {required this.altBosluk, super.key});

  /// Ortalanan alan.
  final BosDurum bos;

  /// Altta yüzen çubuğun veya klavyenin payı.
  final double altBosluk;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, yer) => SliverToBoxAdapter(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(
            0,
            yer.viewportMainAxisExtent - yer.precedingScrollExtent,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: altBosluk),
          child: Center(child: bos),
        ),
      ),
    ),
  );
}

class _Ornekler extends StatelessWidget {
  const new(this.ornekler);

  final List<Ornek> ornekler;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Material(
      color: r.zeminYukseltilmis,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MimKose.lg),
        side: BorderSide(color: r.cizgi),
      ),
      child: Column(
        children: [
          for (final (i, o) in ornekler.indexed)
            InkWell(
              onTap: o.onBas,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 60),
                padding: const EdgeInsets.symmetric(
                  horizontal: MimBosluk.b5,
                  vertical: 9,
                ),
                decoration: i == 0
                    ? null
                    : BoxDecoration(
                        border: Border(top: BorderSide(color: r.cizgi)),
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.cumle,
                      style: MimYazi.govde.copyWith(
                        color: r.metin,
                        height: 22 / 16,
                        fontWeight: FontWeight.w600,
                        fontVariations: const [FontVariation('wght', 600)],
                      ),
                    ),
                    Row(
                      spacing: 6,
                      children: [
                        Icon(o.ikon, size: 16, color: r.metinIkincil),
                        Flexible(
                          child: Text(
                            o.sonuc,
                            style: MimYazi.ikincil.copyWith(
                              color: r.metinIkincil,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
