import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_haberi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_sayfalari.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/duzenle_sayfasi.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Bir listenin açık görevleri. Buradan yazılan görev bu listeye gider.
class ListeEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({required this.kimlik, super.key});

  /// Listenin kimliği. Ortaklıktan çıkan liste yeni kimlik alır; ekran onu
  /// izler.
  final String kimlik;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final okunan = ref.watch(listeSaglayici(kimlik));
    final ozet = okunan.value;
    if (ozet == null) {
      return AltEkran(
        cubuk: const UstCubuk(),
        bos: switch (okunan) {
          AsyncValue(hasError: true) => BosDurum.hata,
          // Karşıdaki kişi veya başka telefon silmiş olabilir.
          AsyncValue(hasValue: true) => const BosDurum(
            baslik: 'Bu liste artık yok',
            metin: 'İçindeki görevler silinmedi, listesiz duruyor.',
          ),
          _ => null,
        },
      );
    }
    final liste = ozet.liste;
    void ekle() => unawaited(yazmaAlaniAc(context, ref, liste: liste.kimlik));
    return _GorevlerEkrani(
      ad: liste.ad,
      alt: liste.ortak ? ref.watch(ortakYazisiSaglayici) : null,
      onBirlikte: ref.watch(birlikteSaglayici) == null
          ? null
          : () => unawaited(_birlikte(context, ref, ozet)),
      ust: switch (ref.watch(katildinSaglayici)) {
        final b? when liste.ortak => KatildinKutusu(b),
        _ => null,
      },
      gorevler: ref.watch(listeGorevleriSaglayici(liste.kimlik)),
      duzenleAdi: 'Listeyi düzenle',
      onDuzenle: () async {
        if (await listeDuzenle(context, ref, liste) != DuzenSonucu.sil) return;
        if (!context.mounted) return;
        if (liste.ortak) return await _ortakSil(context, ref, ozet);
        final depo = ref.read(listeDeposuSaglayici);
        await _sil(context, liste.ad, () => depo.listeSil(liste.kimlik));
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

  /// İki kişi simgesi: biriyle birlikteyken kişisel liste için sorar, öbür
  /// durumlarda birlikte kullanmanın o anki ekranını açar.
  static Future<void> _birlikte(
    BuildContext context,
    WidgetRef ref,
    ListeOzeti ozet,
  ) async {
    final hizmet = ref.read(birlikteSaglayici)!;
    final bilgi = await ref.read(birlikteBilgisiSaglayici.future);
    if (!context.mounted) return;
    if (bilgi is! Birlikte || ozet.liste.ortak || !ref.read(hesaptaSaglayici)) {
      unawaited(context.push('/liste/${ozet.liste.kimlik}/birlikte'));
      return;
    }
    await secimSayfasiAc<void>(
      context,
      (_) => paylasSayfasi(
        ozet,
        kisi: bilgi.ad,
        paylas: () => hizmet.paylas(ozet.liste.kimlik),
      ),
    );
  }

  /// Ortak listeyi sormadan silmez. Silinince ekran kapanır, yalnız
  /// ortaklıktan çıkınca açık kalır.
  static Future<void> _ortakSil(
    BuildContext context,
    WidgetRef ref,
    ListeOzeti ozet,
  ) async {
    final hizmet = ref.read(birlikteSaglayici);
    final depo = ref.read(listeDeposuSaglayici);
    final bilgi = ref.read(birlikteBilgisiSaglayici).value;
    final gezgin = Navigator.of(context);
    final yol = ModalRoute.of(context);
    final kimlik = ozet.liste.kimlik;
    final sonuc = await secimSayfasiAc<String>(
      context,
      (_) => ortakSilSayfasi(
        ozet,
        // Hesaptan çıkılmışsa ortaklık görünmez ama karşıda sürer.
        katilan: bilgi is! DavetBekliyor,
        davetBekliyor: bilgi is DavetBekliyor,
        sil: () =>
            hizmet?.listeSil(kimlik) ??
            depo.ortakListeSil(kimlik, belkiBirlikte: true),
        cikar: () =>
            hizmet?.ortakliktanCikar(kimlik) ??
            depo.ortakliktanCikar(kimlik, belkiBirlikte: true),
      ),
    );
    if (sonuc == '' && (yol?.isCurrent ?? false)) gezgin.pop();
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
    this.alt,
    this.ust,
    this.onBirlikte,
    this.onEkle,
  });

  /// `null` ise daha okunmadı.
  final String? ad;

  /// Adın altındaki bilgi.
  final String? alt;

  /// Görevlerin üstündeki kutu.
  final Widget? ust;

  /// İki kişi simgesi; hesapsız derlemede ve etikette yoktur.
  final VoidCallback? onBirlikte;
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
      alt: alt,
      sag: [
        if (ad != null) ...[
          if (onBirlikte != null)
            UstDugme(
              ad: 'Birlikte kullanım',
              ikon: OrtakIsareti.simge,
              onBas: onBirlikte,
            ),
          UstDugme(
            ad: duzenleAdi,
            ikon: LucideIcons300.pencil,
            onBas: () => unawaited(onDuzenle()),
          ),
        ],
      ],
    );
    final kutu = switch (ust) {
      final ust? => SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          MimBosluk.b3,
          MimBosluk.b2,
          MimBosluk.b3,
          MimBosluk.b2,
        ),
        sliver: SliverToBoxAdapter(child: ust),
      ),
      null => null,
    };
    final gorevler = this.gorevler.value;
    if (gorevler == null) {
      return AltEkran(
        cubuk: cubuk,
        bos: this.gorevler.hasError ? BosDurum.hata : null,
      );
    }
    if (gorevler.isEmpty) {
      return AltEkran(cubuk: cubuk, bosUstu: kutu, bos: bos);
    }
    return AltEkran(
      cubuk: cubuk,
      onEkle: onEkle,
      icerik: [?kutu, dizi(listeBolumleri(gorevler, ref.watch(anSaglayici)))],
    );
  }
}
