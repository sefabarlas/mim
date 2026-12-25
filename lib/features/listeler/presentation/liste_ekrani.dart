import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Bir listenin açık görevleri. Buradan yazılan görev bu listeye gider.
class ListeEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({required this.kimlik, super.key});

  /// Listenin kimliği.
  final String kimlik;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref
        .watch(listelerSaglayici)
        .value
        ?.where((o) => o.liste.kimlik == kimlik)
        .firstOrNull
        ?.liste;
    void ekle() => unawaited(yazmaAlaniAc(context, ref, liste: kimlik));
    return _GorevlerEkrani(
      ad: liste?.ad,
      gorevler: ref.watch(listeGorevleriSaglayici(kimlik)),
      duzenleAdi: 'Listeyi düzenle',
      onDuzenle: () async {
        if (await listeDuzenle(context, ref, liste!) != DuzenSonucu.sil) return;
        if (!context.mounted) return;
        final depo = ref.read(listeDeposuSaglayici);
        await _sil(context, liste.ad, () => depo.listeSil(kimlik));
      },
      onEkle: ekle,
      dizi: (bolumler) => GorevDizisi(bolumler: bolumler, listeGizli: true),
      bos: BosDurum(
        baslik: 'Bu listede görev yok',
        metin: 'Buradan eklediğin görev bu listeye yazılır.',
        eylem: FilledButton.icon(
          onPressed: ekle,
          icon: const Icon(LucideIcons300.plus, size: 20),
          label: const Text('Görev ekle'),
        ),
      ),
    );
  }
}

/// Bir etiketin açık görevleri.
class EtiketEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({required this.kimlik, super.key});

  /// Etiketin kimliği.
  final String kimlik;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etiket = ref
        .watch(etiketlerSaglayici)
        .value
        ?.where((e) => e.kimlik == kimlik)
        .firstOrNull;
    return _GorevlerEkrani(
      ad: etiket?.ad,
      gorevler: ref.watch(etiketGorevleriSaglayici(kimlik)),
      duzenleAdi: 'Etiketi düzenle',
      onDuzenle: () async {
        final sonuc = await etiketDuzenle(context, ref, etiket!);
        if (sonuc != DuzenSonucu.sil || !context.mounted) return;
        final depo = ref.read(listeDeposuSaglayici);
        await _sil(context, etiket.ad, () => depo.etiketSil(kimlik));
      },
      dizi: (bolumler) => GorevDizisi(bolumler: bolumler, gizliEtiket: kimlik),
      bos: const BosDurum(
        baslik: 'Bu etikette görev yok',
        metin: 'Bu etiketi verdiğin görevler burada görünür.',
      ),
    );
  }
}

/// Önce ekranı kapatır, sonra siler; kapanırken boşalmış hâli görünmez.
Future<void> _sil(
  BuildContext context,
  String ad,
  Future<GeriAlma?> Function() sil,
) async {
  final mesajlar = ScaffoldMessenger.of(context);
  final goster = geriAlHazirla(context);
  Navigator.pop(context);
  try {
    final geriAl = await sil();
    if (geriAl == null) return;
    goster('Silindi: $ad', () async {
      try {
        await geriAl();
      } on Object catch (hata, iz) {
        kaydedilemediGoster(mesajlar);
        hatayiBildir(hata, iz);
      }
    });
  } on Object catch (hata, iz) {
    kaydedilemediGoster(mesajlar);
    hatayiBildir(hata, iz);
  }
}

class _GorevlerEkrani extends ConsumerWidget {
  const new({
    required this.ad,
    required this.gorevler,
    required this.duzenleAdi,
    required this.onDuzenle,
    required this.dizi,
    required this.bos,
    this.onEkle,
  });

  /// `null` ise daha okunmadı.
  final String? ad;
  final AsyncValue<List<Gorev>> gorevler;
  final String duzenleAdi;
  final Future<void> Function() onDuzenle;
  final Widget Function(List<Bolum>) dizi;
  final BosDurum bos;
  final VoidCallback? onEkle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cubuk = UstCubuk(
      ad: ad,
      sag: ad == null
          ? null
          : UstDugme(
              ad: duzenleAdi,
              ikon: LucideIcons300.pencil,
              onBas: () => unawaited(onDuzenle()),
            ),
    );
    final gorevler = this.gorevler.value;
    if (gorevler == null) {
      return AltEkran(
        cubuk: cubuk,
        bos: this.gorevler.hasError ? BosDurum.hata : null,
      );
    }
    if (gorevler.isEmpty) return AltEkran(cubuk: cubuk, bos: bos);
    return AltEkran(
      cubuk: cubuk,
      onEkle: onEkle,
      icerik: [dizi(listeBolumleri(gorevler, ref.watch(anSaglayici)))],
    );
  }
}
