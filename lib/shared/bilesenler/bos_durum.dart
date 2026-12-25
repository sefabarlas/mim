import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/mim_isareti.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Boş ekranın ne işe yaradığını söyleyen alan.
class BosDurum extends StatelessWidget {
  /// Alanı kurar.
  const new({
    required this.baslik,
    required this.metin,
    this.mim = false,
    this.tamam = false,
    this.eylem,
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

  /// En çok bir eylem.
  final Widget? eylem;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Padding(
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
          if (eylem case final eylem?) ...[
            const SizedBox(height: MimBosluk.b5),
            eylem,
          ],
        ],
      ),
    );
  }
}
