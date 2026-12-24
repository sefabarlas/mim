import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/oncelik_isareti.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Öncelik sayfasını açar; dokunulan öncelik hemen seçilir. Vazgeçilirse
/// `null` döner.
Future<Oncelik?> oncelikSor(BuildContext context, {required Oncelik secili}) =>
    secimSayfasiAc(
      context,
      (context) => SecimSayfasi(
        ad: 'Öncelik',
        satirlar: [
          for (final o in Oncelik.values)
            SecimSatiri(
              ad: o.metin,
              sol: o == Oncelik.yok ? null : OncelikCubuklari(duzey: o),
              secili: o == secili,
              vurgulu: o == Oncelik.yuksek,
              onBas: () => Navigator.pop(context, o),
            ),
          const SizedBox(height: MimBosluk.b2),
          Text(
            'Saatsiz görevlerin sırasını belirler. Hatırlatma sayısını '
            'değiştirmez.',
            style: MimYazi.ikincil.copyWith(
              color: context.mimRenkler.metinIkincil,
            ),
          ),
        ],
      ),
    );
