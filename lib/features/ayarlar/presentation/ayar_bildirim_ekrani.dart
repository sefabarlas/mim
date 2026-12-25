import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/ayarlar/presentation/gun_saat_sayfasi.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Sabah özeti, akşam sorusu ve haftalık bakış: açık mı, ne zaman.
class AyarBildirimEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tercihleriIzle(ref);
    final kapali =
        !(ref.watch(izinlerSaglayici).value?.acik(Izin.bildirim) ?? true);

    AyarBolumu gunluk(
      Ayar ayar,
      SaatAyari saatAyari,
      GunlukBildirim b,
      String ad,
      String aciklama,
    ) => _bolum(
      context,
      ref,
      ayar: ayar,
      acik: b.acik,
      ad: ad,
      aciklama: aciklama,
      zaman: AyarSatiri(
        ad: 'Saat',
        deger: b.saat.metin,
        onBas: () =>
            unawaited(saatAyarla(context, ref, saatAyari, ilk: b.saat)),
      ),
    );

    return AltEkran(
      cubuk: const UstCubuk(ad: 'Günlük bildirimler'),
      icerik: [
        SliverList.list(
          children: [
            if (kapali)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MimBosluk.b3,
                  MimBosluk.b2,
                  MimBosluk.b3,
                  MimBosluk.b3,
                ),
                child: UyariSeridi(
                  ikon: LucideIcons300.bellOff,
                  baslik: 'Bildirimler kapalı',
                  metin: 'Bunlar ancak telefon izin verince gelir.',
                  dugme: 'Ayarı düzelt',
                  onBas: () => kontrolAc(context),
                ),
              ),
            gunluk(
              Ayar.sabahOzeti,
              SaatAyari.sabahOzeti,
              t.sabahOzeti,
              'Sabah özeti',
              'O günün işleri ve gecikenler',
            ),
            gunluk(
              Ayar.aksamSorusu,
              SaatAyari.aksamSorusu,
              t.aksamSorusu,
              'Akşam sorusu',
              'Aklında kalanları sorar',
            ),
            _bolum(
              context,
              ref,
              ayar: Ayar.haftalikBakis,
              acik: t.haftalikBakis.acik,
              ad: 'Haftalık bakış',
              aciklama: 'Tarihi olmayan işler',
              zaman: AyarSatiri(
                ad: 'Gün ve saat',
                deger:
                    '${gunAdlari[t.haftalikGun - 1]} '
                    '${t.haftalikBakis.saat.metin}',
                onBas: () => unawaited(_haftalikSec(context, ref, t)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b5,
                MimBosluk.b2,
                MimBosluk.b5,
                0,
              ),
              child: Text(
                'Gösterecek iş yoksa sabah özeti ve haftalık bakış gelmez.',
                style: MimYazi.ikincil.copyWith(
                  color: context.mimRenkler.metinIkincil,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Anahtar ve açıkken altında zamanı.
  AyarBolumu _bolum(
    BuildContext context,
    WidgetRef ref, {
    required Ayar ayar,
    required bool acik,
    required String ad,
    required String aciklama,
    required Widget zaman,
  }) => AyarBolumu(
    satirlar: [
      AnahtarSatiri(
        ad: ad,
        aciklama: aciklama,
        acik: acik,
        onDegis: (acik) => unawaited(
          ayarYaz(context, ref, (depo) => depo.yaz(ayar, acik: acik)),
        ),
      ),
      if (acik) zaman,
    ],
  );

  Future<void> _haftalikSec(
    BuildContext context,
    WidgetRef ref,
    Tercihler t,
  ) async {
    final secilen = await gunVeSaatSor(
      context,
      gun: t.haftalikGun,
      saat: t.haftalikBakis.saat,
    );
    if (secilen == null || !context.mounted) return;
    final (gun, saat) = secilen;
    await ayarYaz(context, ref, (depo) => depo.haftalikYaz(gun, saat));
  }
}
