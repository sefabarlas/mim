import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/hazirlik.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/cop/data/cop_saglayicilari.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/presentation/yedek_metinleri.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Bütün ayarlar.
class AyarlarEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tercihleriIzle(ref);
    final izinler = ref.watch(izinlerSaglayici).value;
    final yedek = ref.watch(yedekDurumuSaglayici).value;
    final silinen = ref.watch(copSaglayici).value?.length ?? 0;
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Ayarlar'),
      icerik: [
        SliverList.list(
          children: [
            AyarBolumu(
              ad: 'Hatırlatma',
              satirlar: [
                AyarSatiri(
                  ikon: LucideIcons300.shieldCheck,
                  ad: 'Hatırlatma kontrolü',
                  deger: izinler == null ? null : _hazirMi(izinler),
                  onBas: () => kontrolAc(context),
                ),
                AyarSatiri(
                  ikon: LucideIcons300.bellRing,
                  ad: 'Günlük bildirimler',
                  onBas: () => unawaited(context.push('/ayarlar/bildirimler')),
                ),
                AyarSatiri(
                  ikon: LucideIcons300.clock,
                  ad: 'Gün bölümleri',
                  aciklama: 'Sabah, öğlen, akşam, gece',
                  onBas: () => unawaited(context.push('/ayarlar/gun')),
                ),
                AnahtarSatiri(
                  ikon: LucideIcons300.smartphone,
                  ad: 'Bildirimlerde adı gizle',
                  aciklama:
                      '“Bir hatırlatman var” yazar. '
                      'Kilit ekranı widget’ı da adı göstermez.',
                  acik: t.adiGizle,
                  onDegis: (acik) => unawaited(
                    ayarYaz(
                      context,
                      ref,
                      (depo) => depo.yaz(Ayar.adiGizle, acik: acik),
                    ),
                  ),
                ),
              ],
            ),
            AyarBolumu(
              ad: 'Görünüm',
              satirlar: [
                AyarSatiri(
                  ikon: LucideIcons300.moon,
                  ad: 'Tema',
                  deger: t.tema.metin,
                  onBas: () => unawaited(_temaSec(context, ref, t.tema)),
                ),
              ],
            ),
            AyarBolumu(
              ad: 'Veri',
              satirlar: [
                if (ref.watch(hesapSaglayici) != null)
                  AyarSatiri(
                    ikon: LucideIcons300.circleUserRound,
                    ad: 'Hesap',
                    deger: switch (ref.watch(hesapBilgisiSaglayici).value) {
                      final b? => hesapDegeri(b),
                      null => null,
                    },
                    onBas: () => unawaited(context.push('/hesap')),
                  ),
                if (ref.watch(birlikteBilgisiSaglayici).value case final b?
                    when b is! Yalniz)
                  AyarSatiri(
                    ikon: OrtakIsareti.simge,
                    ad: 'Birlikte',
                    deger: birlikteDegeri(b),
                    onBas: () => unawaited(context.push('/birlikte')),
                  ),
                AyarSatiri(
                  ikon: LucideIcons300.folder,
                  ad: 'Yedek',
                  deger: yedek == null
                      ? null
                      : yedekDegeri(
                          yedek,
                          bugun: ref.watch(bugunkuGunSaglayici),
                        ),
                  onBas: () => unawaited(context.push('/yedek')),
                ),
                AyarSatiri(
                  ikon: LucideIcons300.trash2,
                  ad: 'Çöp kutusu',
                  deger: silinen == 0 ? null : '$silinen',
                  onBas: () => unawaited(context.push('/cop')),
                ),
              ],
            ),
            AyarBolumu(
              satirlar: [
                AyarSatiri(
                  ikon: LucideIcons300.fileText,
                  ad: 'Lisanslar',
                  deger: 'Sürüm $surum',
                  onBas: () => showLicensePage(
                    context: context,
                    applicationName: 'Mim',
                    applicationVersion: 'Sürüm $surum',
                    useRootNavigator: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static String _hazirMi(Izinler izinler) {
    final kapali = izinler.gerekenler.where((i) => !izinler.acik(i)).length;
    return kapali == 0 ? 'Hazır' : '$kapali ayar kapalı';
  }

  Future<void> _temaSec(
    BuildContext context,
    WidgetRef ref,
    TemaSecimi secili,
  ) async {
    final tema = await secimSayfasiAc<TemaSecimi>(
      context,
      (_) => TemaSayfasi(secili: secili),
    );
    if (tema == null || tema == secili || !context.mounted) return;
    await ayarYaz(context, ref, (depo) => depo.temaYaz(tema));
  }
}

/// Açık, koyu veya telefonun ayarı; dokunulan hemen seçilir.
class TemaSayfasi extends StatelessWidget {
  /// Sayfayı kurar.
  const new({required this.secili, super.key});

  /// Şimdiki seçim.
  final TemaSecimi secili;

  @override
  Widget build(BuildContext context) => SecimSayfasi(
    ad: 'Tema',
    satirlar: [
      for (final t in TemaSecimi.values)
        SecimSatiri(
          ad: t.metin,
          secili: t == secili,
          onBas: () => Navigator.pop(context, t),
        ),
    ],
  );
}

/// Ayar kartı ve varsa üstündeki başlık.
class AyarBolumu extends StatelessWidget {
  /// Bölümü kurar.
  const new({required this.satirlar, this.ad, super.key});

  /// Başlığı.
  final String? ad;

  /// Karttaki satırlar.
  final List<Widget> satirlar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      MimBosluk.b3,
      MimBosluk.b2,
      MimBosluk.b3,
      MimBosluk.b3,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MimBosluk.b2,
      children: [
        if (ad case final ad?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
            child: Semantics(
              header: true,
              child: Text(
                ad,
                style: MimYazi.bolum.copyWith(color: context.mimRenkler.metin),
              ),
            ),
          ),
        AyarGrubu(satirlar: satirlar),
      ],
    ),
  );
}
