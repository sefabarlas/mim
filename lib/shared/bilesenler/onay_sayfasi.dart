import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Geri dönüşü zor bir işten önce sorar. Onaylanınca `true` döner; vazgeçme,
/// dışına dokunma ve geri tuşu `null` döndürür.
class OnaySayfasi extends StatelessWidget {
  /// Sayfayı kurar.
  const new({
    required this.soru,
    required this.metinler,
    required this.eylem,
    this.tehlike = false,
    super.key,
  });

  /// Başlıktaki soru.
  final String soru;

  /// Ne olacağını anlatan paragraflar.
  final List<String> metinler;

  /// Onay düğmesinin yazısı.
  final String eylem;

  /// Geri alınamaz mı; düğme hata renginde çizilir.
  final bool tehlike;

  @override
  Widget build(BuildContext context) {
    void onayla() => Navigator.pop(context, true);
    return SecimSayfasi(
      ad: soru,
      satirlar: [
        for (final (i, metin) in metinler.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : MimBosluk.b3),
            child: Text(
              metin,
              style: MimYazi.govde.copyWith(
                color: context.mimRenkler.metinIkincil,
              ),
            ),
          ),
      ],
      alt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MimBosluk.b2,
        children: [
          if (tehlike)
            TehlikeDugmesi(ad: eylem, onBas: onayla)
          else
            FilledButton(onPressed: onayla, child: Text(eylem)),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(MimBoyut.kontrol),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
        ],
      ),
    );
  }
}

/// Silen düğme: hata renginde çerçeve.
class TehlikeDugmesi extends StatelessWidget {
  /// Düğmeyi kurar.
  const new({required this.ad, required this.onBas, super.key});

  /// Yazısı.
  final String ad;

  /// Dokununca.
  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) {
    final renk = context.mimRenkler.hata;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: renk,
        side: BorderSide(color: renk, width: 1.5),
      ),
      onPressed: onBas,
      child: Text(ad),
    );
  }
}
