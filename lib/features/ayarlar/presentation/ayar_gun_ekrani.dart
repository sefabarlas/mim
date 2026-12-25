import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// "Yarın akşam" yazılınca akşamın saati.
class AyarGunEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bolumler = tercihleriIzle(ref).bolumler;
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Gün bölümleri'),
      icerik: [
        SliverList.list(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b5,
                MimBosluk.b2,
                MimBosluk.b5,
                MimBosluk.b3,
              ),
              child: Text(
                '“yarın akşam annemi ara” yazdığında akşam buradaki saat '
                'olur.',
                style: MimYazi.ikincil.copyWith(
                  color: context.mimRenkler.metinIkincil,
                ),
              ),
            ),
            AyarBolumu(
              satirlar: [
                for (final b in GunBolumu.values)
                  AyarSatiri(
                    ad: _adi(b),
                    deger: bolumler.saati(b).metin,
                    onBas: () => unawaited(
                      saatAyarla(
                        context,
                        ref,
                        SaatAyari.bolum(b),
                        ilk: bolumler.saati(b),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static String _adi(GunBolumu b) => switch (b) {
    GunBolumu.sabah => 'Sabah',
    GunBolumu.oglen => 'Öğlen',
    GunBolumu.aksam => 'Akşam',
    GunBolumu.gece => 'Gece',
  };
}
