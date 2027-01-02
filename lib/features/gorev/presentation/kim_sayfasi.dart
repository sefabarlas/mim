import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Listede işin altında yazan: "Sende", "Ayşe aldı". [ad] karşıdakinin adıdır.
String kimdeMetni(Kimde k, String ad) => switch (k) {
  Kimde.sendeVerildi || Kimde.sende => 'Sende',
  Kimde.onda => ad,
  Kimde.ondaUlasmadi => '$ad · henüz ulaşmadı',
  Kimde.ondaAldi => '$ad aldı',
};

/// Kişinin Kim yapacak sayfasında ve yazarken görünen adı.
String kisiMetni(Kisi k, String ad) => switch (k) {
  Kisi.ben => 'Ben',
  Kisi.karsi => ad,
};

/// Kim yapacak sayfasını açar; [ad] karşıdakinin adıdır. Dokunulan hemen
/// seçilir, `kim` boşsa belli değildir. Vazgeçilirse `null` döner.
Future<({Kisi? kim})?> kimSor(
  BuildContext context, {
  required String ad,
  required Kisi? secili,
}) => secimSayfasiAc(context, (_) => KimSayfasi(ad: ad, secili: secili));

/// Belli değil, ben veya karşıdaki; altında seçilinin ne demek olduğu.
class KimSayfasi extends StatelessWidget {
  /// Sayfayı kurar.
  const new({required this.ad, required this.secili, super.key});

  /// Karşıdakinin adı.
  final String ad;

  /// Şu an seçili olan; `null` belli değildir.
  final Kisi? secili;

  @override
  Widget build(BuildContext context) => SecimSayfasi(
    ad: 'Kim yapacak',
    satirlar: [
      for (final k in [null, ...Kisi.values])
        SecimSatiri(
          ad: k == null ? 'Belli değil' : kisiMetni(k, ad),
          secili: k == secili,
          onBas: () => Navigator.pop(context, (kim: k)),
        ),
      const SizedBox(height: MimBosluk.b2),
      Text(
        switch (secili) {
          null =>
            'İkinizin de Bugün’ünde durur. Biri alana kadar ikinize de '
                'hatırlatır.',
          Kisi.ben => 'Senin Bugün’ünde durur, yalnız sana hatırlatır.',
          Kisi.karsi => 'Onun Bugün’ünde durur, yalnız ona hatırlatır.',
        },
        style: MimYazi.ikincil.copyWith(color: context.mimRenkler.metinIkincil),
      ),
    ],
  );
}
