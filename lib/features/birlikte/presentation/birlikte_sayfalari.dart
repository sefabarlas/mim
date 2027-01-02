import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/presentation/ad_alani.dart';
import 'package:mim/features/birlikte/presentation/birlikte_isi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/shared/bilesenler/ariza_karti.dart';
import 'package:mim/shared/bilesenler/is_dugmesi.dart';
import 'package:mim/shared/bilesenler/kisa_mesaj.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';

/// Sayfadaki bir düğme ve işi. İşin sonucu, sayfayı açana döner.
typedef SayfaIsi<T> = ({String ad, DugmeTuru tur, Future<T> Function() yap});

/// Soran ve işi kendisi yapan sayfa: iş bitince kapanır, olmazsa nedenini
/// söyler ve açık kalır.
class IsSayfasi<T> extends ConsumerStatefulWidget {
  /// Sayfayı kurar.
  const new({
    required this.soru,
    required this.metinler,
    required this.isler,
    required this.olmadi,
    super.key,
  });

  /// Başlıktaki soru.
  final String soru;

  /// Ne olacağı.
  final List<String> metinler;

  /// Düğmeler, yukarıdan aşağıya.
  final List<SayfaIsi<T>> isler;

  /// İş olmazsa kartın başlığı: "Bırakılamadı".
  final String olmadi;

  @override
  ConsumerState<IsSayfasi<T>> createState() => _IsSayfasiDurumu<T>();
}

class _IsSayfasiDurumu<T> extends ConsumerState<IsSayfasi<T>> {
  String? _suren;
  String? _neden;

  Future<void> _bas(SayfaIsi<T> is_) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final gezgin = Navigator.of(context);
    setState(() {
      _suren = is_.ad;
      _neden = null;
    });
    late T sonuc;
    await birlikteYap(
      ref,
      () async => sonuc = await is_.yap(),
      bitti: () {
        if (mounted) gezgin.pop(sonuc);
      },
      olmadi: (neden) {
        if (mounted) return setState(() => _neden = neden);
        soyle(mesajlar, '${widget.olmadi}. $neden', hata: true);
      },
    );
    if (mounted) setState(() => _suren = null);
  }

  @override
  Widget build(BuildContext context) {
    final mesgul = ref.watch(hesapIsiSaglayici) != HesapIsi.yok;
    return SoruSayfasi(
      soru: widget.soru,
      metinler: [for (final m in widget.metinler) TextSpan(text: m)],
      kart: switch (_neden) {
        final neden? => ArizaKarti(ad: widget.olmadi, metin: neden),
        null => null,
      },
      eylemler: [
        for (final is_ in widget.isler)
          IsDugmesi(
            ad: is_.ad,
            tur: is_.tur,
            suruyor: mesgul && is_.ad == _suren,
            onBas: mesgul ? null : () => unawaited(_bas(is_)),
          ),
      ],
    );
  }
}

/// "“İş” listesi de ortak olsun mu?"
Widget paylasSayfasi(
  ListeOzeti liste, {
  required String? kisi,
  required Future<void> Function() paylas,
}) => IsSayfasi<void>(
  soru: '“${liste.liste.ad}” listesi de ortak olsun mu?',
  metinler: [ortakOlurMetni(liste.acik, kisi)],
  olmadi: 'Paylaşılamadı',
  isler: [(ad: 'Paylaş', tur: DugmeTuru.ana, yap: paylas)],
);

/// "“Ev” ortak olmaktan çıksın mı?" Listenin yeni kimliğini döndürür.
Widget cikarSayfasi(
  ListeOzeti liste, {
  required Future<String?> Function() cikar,
}) => IsSayfasi<String?>(
  soru: '“${liste.liste.ad}” ortak olmaktan çıksın mı?',
  metinler: [listeKalirMetni(liste.acik)],
  olmadi: 'Ortaklıktan çıkarılamadı',
  isler: [(ad: 'Ortaklıktan çıkar', tur: DugmeTuru.ana, yap: cikar)],
);

/// "“Ev” iki telefondan da silinsin mi?" Yalnız ortaklıktan çıkarılırsa
/// listenin yeni kimliğini, silinirse boş metin döndürür. [katilan] yoksa daha
/// kimse katılmamıştır.
Widget ortakSilSayfasi(
  ListeOzeti liste, {
  required bool katilan,
  required bool davetBekliyor,
  required Future<void> Function() sil,
  required Future<String?> Function() cikar,
}) => IsSayfasi<String?>(
  soru: katilan
      ? '“${liste.liste.ad}” iki telefondan da silinsin mi?'
      : '“${liste.liste.ad}” silinsin mi?',
  metinler: [
    if (liste.acik > 0)
      'İçindeki ${liste.acik} görev silinmez, '
          '${katilan ? 'iki telefonda da listesiz ve kişisel' : 'listesiz'} '
          'kalır.'
    else
      'İçinde görev yok.',
    if (davetBekliyor)
      'Gönderdiğin davet açık kalır. İstemiyorsan önce onu iptal et.',
  ],
  olmadi: 'Silinemedi',
  isler: [
    (
      ad: 'Listeyi sil',
      tur: DugmeTuru.tehlike,
      yap: () async {
        await sil();
        return '';
      },
    ),
    if (katilan)
      (ad: 'Yalnız ortaklıktan çıkar', tur: DugmeTuru.cerceve, yap: cikar),
  ],
);

/// "Birlikte kullanmayı bırakıyor musun?" Bırakılınca `true` döner. [liste],
/// ortak listelerin sayısıdır.
Widget birakSayfasi(int liste, {required Future<void> Function() birak}) =>
    IsSayfasi<bool>(
      soru: 'Birlikte kullanmayı bırakıyor musun?',
      metinler: [
        birakmaMetni(liste),
        'Yeniden birlikte kullanmak için yeni davet gerekir.',
      ],
      olmadi: 'Bırakılamadı',
      isler: [
        (
          ad: 'Bırak',
          tur: DugmeTuru.tehlike,
          yap: () async {
            await birak();
            return true;
          },
        ),
      ],
    );

/// Kişinin karşı tarafta görünen adını değiştirir.
class AdSayfasi extends ConsumerStatefulWidget {
  /// Sayfayı kurar.
  const new({
    required this.ad,
    required this.kisi,
    required this.kaydet,
    super.key,
  });

  /// Şimdiki ad.
  final String ad;

  /// Karşıdaki kişi; adı bilinmiyorsa `null`.
  final String? kisi;

  /// Yeni adı yazar.
  final Future<void> Function(String ad) kaydet;

  @override
  ConsumerState<AdSayfasi> createState() => _AdSayfasiDurumu();
}

class _AdSayfasiDurumu extends ConsumerState<AdSayfasi> {
  late final _ad = TextEditingController(text: widget.ad);
  String? _neden;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final gezgin = Navigator.of(context);
    final ad = _ad.text.trim();
    if (ad.isEmpty) return;
    setState(() => _neden = null);
    await birlikteYap(
      ref,
      () => widget.kaydet(ad),
      bitti: () {
        if (mounted) gezgin.pop();
      },
      olmadi: (neden) {
        if (mounted) setState(() => _neden = neden);
      },
    );
  }

  @override
  Widget build(BuildContext context) => SecimSayfasi(
    ad: 'Adını değiştir',
    satirlar: [
      AdAlani(
        denetleyici: _ad,
        aciklama: adAciklamasi(widget.kisi),
        odakla: true,
        onBitir: () => unawaited(_kaydet()),
      ),
      if (_neden case final neden?)
        ArizaKarti(ad: 'Kaydedilemedi', metin: neden),
    ],
    alt: ListenableBuilder(
      listenable: _ad,
      builder: (context, _) => IsDugmesi(
        ad: 'Kaydet',
        onBas:
            _ad.text.trim().isEmpty ||
                ref.watch(hesapIsiSaglayici) != HesapIsi.yok
            ? null
            : () => unawaited(_kaydet()),
      ),
    ),
  );
}
