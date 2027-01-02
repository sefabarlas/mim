import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/ad_alani.dart';
import 'package:mim/features/birlikte/presentation/birlikte_isi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/birlikte/presentation/birlikte_sayfalari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ariza_karti.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/buyuk_ekran.dart';
import 'package:mim/shared/bilesenler/is_dugmesi.dart';
import 'package:mim/shared/bilesenler/kisa_mesaj.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/paylasim.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Birlikte kullanmanın o anki yeri: giriş, davet, bekleyen davet veya
/// birlikte kullanılan kişi.
class BirlikteEkrani extends ConsumerWidget {
  /// [liste], ekranın açıldığı listedir; Ayarlar'dan açılınca yoktur.
  const new({this.liste, super.key});

  /// Paylaşılacak listenin kimliği.
  final String? liste;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hesap = ref.watch(hesapBilgisiSaglayici);
    final bilgi = ref.watch(birlikteBilgisiSaglayici);
    final listeler = ref.watch(listelerSaglayici).value;
    final secili = switch (liste) {
      final l? => ref.watch(listeSaglayici(l)),
      null => const AsyncData<ListeOzeti?>(null),
    };
    if (hesap.value != null && !ref.watch(hesaptaSaglayici)) {
      return liste == null
          ? GirisEkrani(cikarildi: hesap.value is Girilmis)
          : GirisEkrani(
              cikarildi: hesap.value is Girilmis,
              baslik: birlikteGirisBasligi,
              metinler: birlikteGirisMetinleri,
            );
    }
    final ortaklar = [
      for (final l in listeler ?? const <ListeOzeti>[])
        if (l.liste.ortak) l,
    ];
    return switch (bilgi.value) {
      _ when hesap.value == null || listeler == null || secili.isLoading =>
        _bos(hesap.hasError || bilgi.hasError ? BosDurum.hata : null),
      null => _bos(bilgi.hasError ? BosDurum.hata : null),
      Yalniz(:final adim) => switch (secili.value) {
        final l? => DavetEtEkrani(liste: l, adim: adim),
        null => _bos(
          const BosDurum(
            baslik: 'Birlikte kullandığın kimse yok',
            metin:
                'Bir listeyi birlikte kullanmak için o listeyi aç, üstteki '
                'iki kişi simgesine bas.',
          ),
        ),
      },
      DavetBekliyor(:final bitis) => DavetBekliyorEkrani(
        bitis: bitis,
        liste: ortaklar.firstOrNull?.liste.ad,
      ),
      final Birlikte b => KisiEkrani(
        ad: b.ad,
        adim: b.adim,
        listeler: ortaklar,
      ),
      Acilamiyor() => const KisiEkrani.acilamadi(),
    };
  }

  static Widget _bos(BosDurum? bos) =>
      AltEkran(cubuk: const UstCubuk(), bos: bos);
}

/// "“Ev” listesini birlikte kullan": ad sorulur, bağlantı hazırlanıp telefonun
/// paylaşma penceresi açılır.
class DavetEtEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({required this.liste, required this.adim, this.sorun, super.key});

  /// Paylaşılacak liste ve açık işleri.
  final ListeOzeti liste;

  /// Daha önce yazılan ad.
  final String? adim;

  /// Açılışta görünen sorun; yalnız görüntü testleri verir.
  @visibleForTesting
  final String? sorun;

  @override
  ConsumerState<DavetEtEkrani> createState() => _DavetEtDurumu();
}

class _DavetEtDurumu extends ConsumerState<DavetEtEkrani> {
  late final _ad = TextEditingController(text: widget.adim);
  late String? _neden = widget.sorun;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    final ad = _ad.text.trim();
    if (ad.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _neden = null);
    final hizmet = ref.read(birlikteSaglayici)!;
    final ac = _paylasHazirla(context, ref);
    final mesajlar = ScaffoldMessenger.of(context);
    late Uri baglanti;
    await birlikteYap(
      ref,
      () async =>
          baglanti = await hizmet.davetEt(widget.liste.liste.kimlik, ad: ad),
      bitti: () => ac(baglanti),
      olmadi: (neden) {
        if (mounted) return setState(() => _neden = neden);
        soyle(mesajlar, 'Davet hazırlanamadı. $neden', hata: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final is_ = ref.watch(hesapIsiSaglayici);
    return BuyukEkran(
      baslik: '“${widget.liste.liste.ad}” listesini birlikte kullan',
      metinler: [neyiGorur(widget.liste.acik), neGitmez],
      icerik: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
          child: AdAlani(
            denetleyici: _ad,
            aciklama: 'Davet ettiğin kişi seni bu adla görür.',
            onBitir: null,
          ),
        ),
        if (_neden case final neden?)
          ArizaKarti(ad: 'Davet hazırlanamadı', metin: neden),
      ],
      alt: [
        ListenableBuilder(
          listenable: _ad,
          builder: (context, _) => IsDugmesi(
            ad: 'Davet bağlantısı gönder',
            suruyor: is_ == HesapIsi.suruyor,
            onBas: _ad.text.trim().isEmpty || is_ != HesapIsi.yok
                ? null
                : () => unawaited(_gonder()),
          ),
        ),
        const AltNot('Bağlantı bir kez kullanılır ve 24 saat geçerlidir.'),
      ],
    );
  }
}

/// Paylaşma penceresini açan işi, ekran değişse de çalışsın diye önceden
/// hazırlar.
void Function(Uri) _paylasHazirla(BuildContext context, WidgetRef ref) {
  final paylasim = ref.read(paylasimSaglayici);
  final mesajlar = ScaffoldMessenger.of(context);
  return (baglanti) => unawaited(
    paylasim
        .ac(davetMesaji(baglanti))
        .then(
          (_) {},
          onError: (Object hata, StackTrace iz) {
            soyle(
              mesajlar,
              'Paylaşma penceresi açılmadı. Yeniden gönder’e bas.',
              hata: true,
            );
            // Hatanın kendisi bağlantıyı taşıyabilir.
            hatayiBildir(StateError('Paylaşma penceresi açılmadı'), iz);
          },
        ),
  );
}

/// Gönderilen davetin durumu: süresi, yeniden gönderme ve iptal.
class DavetBekliyorEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({required this.bitis, required this.liste, super.key});

  /// Bağlantının geçersiz olacağı an.
  final DateTime bitis;

  /// Katılanın ilk göreceği listenin adı.
  final String? liste;

  @override
  ConsumerState<DavetBekliyorEkrani> createState() => _DavetBekliyorDurumu();
}

class _DavetBekliyorDurumu extends ConsumerState<DavetBekliyorEkrani> {
  ({String ad, String neden})? _sorun;
  bool _iptal = false;

  Future<void> _yap(
    Future<void> Function() yap, {
    required String olmadi,
    void Function()? bitti,
  }) async {
    final mesajlar = ScaffoldMessenger.of(context);
    setState(() => _sorun = null);
    await birlikteYap(
      ref,
      yap,
      bitti: bitti,
      olmadi: (neden) {
        if (mounted) {
          return setState(() => _sorun = (ad: olmadi, neden: neden));
        }
        soyle(mesajlar, '$olmadi. $neden', hata: true);
      },
    );
  }

  Future<void> _gonder({required bool yeni}) async {
    final hizmet = ref.read(birlikteSaglayici)!;
    final ac = _paylasHazirla(context, ref);
    setState(() => _iptal = false);
    Uri? baglanti;
    await _yap(
      () async => baglanti = yeni
          ? await hizmet.davetiYenile()
          : await hizmet.yenidenGonder(),
      olmadi: 'Davet hazırlanamadı',
      // O arada biri katıldıysa bağlantı yoktur; ekran zaten değişir.
      bitti: () {
        if (baglanti case final b?) ac(b);
      },
    );
  }

  Future<void> _iptalEt() async {
    final hizmet = ref.read(birlikteSaglayici)!;
    final gezgin = Navigator.of(context);
    final yol = ModalRoute.of(context);
    final mesajlar = ScaffoldMessenger.of(context);
    setState(() => _iptal = true);
    var oldu = false;
    await _yap(
      () async => oldu = await hizmet.davetIptal(),
      olmadi: 'Davet iptal edilemedi',
      bitti: () {
        if (!oldu) {
          return soyle(mesajlar, 'Davet iptal edilmedi, katılan olmuş.');
        }
        soyle(mesajlar, 'Davet iptal edildi');
        if (yol?.isCurrent ?? false) gezgin.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final an = ref.watch(anSaglayici);
    final is_ = ref.watch(hesapIsiSaglayici);
    final bos = is_ == HesapIsi.yok;
    final suruyor = is_ == HesapIsi.suruyor;
    final gecer = an.isBefore(widget.bitis);
    final b = widget.bitis;
    return BuyukEkran(
      baslik: gecer ? 'Davet bekliyor' : davetDoldu,
      metinler: [
        if (gecer)
          'Bağlantıyı ilk açan kişi '
              '${switch (widget.liste) {
                final l? => '“$l” listesine katılır',
                null => 'seninle birlikte kullanmaya başlar',
              }}. '
              'Yalnız birlikte kullanacağın kişiye gönder.'
        else
          'Bu listeye kimse katılmadı. Yeni bir bağlantı gönderebilirsin.',
      ],
      icerik: [
        if (gecer)
          AyarGrubu(
            satirlar: [
              AyarSatiri(
                ikon: LucideIcons300.clock,
                ad: 'Son geçerlilik',
                deger: cipZamani(
                  Gun.an(b),
                  GunSaati(b.hour, b.minute),
                  bugun: Gun.an(an),
                ),
                onBas: null,
              ),
            ],
          ),
        if (_sorun case (:final ad, :final neden))
          ArizaKarti(ad: ad, metin: neden),
      ],
      alt: [
        IsDugmesi(
          ad: gecer ? 'Yeniden gönder' : 'Yeni bağlantı gönder',
          suruyor: suruyor && !_iptal,
          onBas: bos ? () => unawaited(_gonder(yeni: !gecer)) : null,
        ),
        IsDugmesi(
          ad: 'Daveti iptal et',
          tur: DugmeTuru.metin,
          suruyor: suruyor && _iptal,
          onBas: bos ? () => unawaited(_iptalEt()) : null,
        ),
      ],
    );
  }
}

/// Birlikte kullanılan kişi: ortak listeler, adın ve bırakma.
class KisiEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({
    required this.ad,
    required this.adim,
    required this.listeler,
    super.key,
  }) : acilamadi = false;

  /// Ortak alan bu hesabın anahtarıyla açılamıyorsa.
  const new acilamadi({super.key})
    : ad = null,
      adim = null,
      listeler = const [],
      acilamadi = true;

  /// Karşıdaki kişinin adı; daha gelmediyse `null`.
  final String? ad;

  /// Kişinin kendi adı.
  final String? adim;

  /// Ortak listeler.
  final List<ListeOzeti> listeler;

  /// Yalnız bırakılabilir mi.
  final bool acilamadi;

  Future<void> _birak(BuildContext context, WidgetRef ref) async {
    final hizmet = ref.read(birlikteSaglayici)!;
    final gezgin = Navigator.of(context);
    final yol = ModalRoute.of(context);
    final mesajlar = ScaffoldMessenger.of(context);
    final birakildi = await secimSayfasiAc<bool>(
      context,
      (_) => birakSayfasi(listeler.length, birak: hizmet.birak),
    );
    if (birakildi != true) return;
    soyle(mesajlar, 'Birlikte kullanım bitti');
    if (yol?.isCurrent ?? false) gezgin.pop();
  }

  /// Sunucu kapalı haberi görünmeden iletir; hemen söylenir.
  Future<void> _haberler(BuildContext context, WidgetRef ref, bool acik) async {
    final hesap = ref.read(hesapSaglayici);
    await ayarYaz(context, ref, (depo) => depo.yaz(Ayar.haberler, acik: acik));
    await hesap?.adresiBildir();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ikincil = MimYazi.ikincil.copyWith(
      color: context.mimRenkler.metinIkincil,
    );
    return AltEkran(
      cubuk: UstCubuk(ad: birlikteAdi(ad)),
      icerik: [
        SliverList.list(
          children: [
            if (acilamadi)
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  MimBosluk.b3,
                  MimBosluk.b2,
                  MimBosluk.b3,
                  MimBosluk.b3,
                ),
                child: ArizaKarti(
                  ad: 'Ortak listeler açılamadı',
                  metin:
                      'Hesabın sıfırdan başladığı için eski anahtar yok. '
                      'Bırakıp yeniden davet edebilirsin.',
                ),
              )
            else ...[
              AyarBolumu(
                ad: 'Ortak listeler',
                satirlar: [
                  for (final l in listeler)
                    AyarSatiri(
                      isaret: RenkNoktasi(renk: l.liste.renk),
                      ad: l.liste.ad,
                      aciklama: gorevSayisi(l.acik),
                      onBas: () => unawaited(
                        secimSayfasiAc<String>(
                          context,
                          (_) => cikarSayfasi(
                            l,
                            cikar: () => ref
                                .read(birlikteSaglayici)!
                                .ortakliktanCikar(l.liste.kimlik),
                          ),
                        ),
                      ),
                    ),
                  if (listeler.isEmpty)
                    const AyarSatiri(ad: 'Ortak liste yok', onBas: null),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MimBosluk.b5,
                  0,
                  MimBosluk.b5,
                  MimBosluk.b2,
                ),
                child: Text(
                  'Başka bir listeyi paylaşmak için o listeyi aç, üstteki iki '
                  'kişi simgesine bas.',
                  style: ikincil,
                ),
              ),
              AyarBolumu(
                ad: 'Sen',
                satirlar: [
                  AyarSatiri(
                    ad: 'Adın',
                    aciklama:
                        '${ad ?? 'Birlikte kullandığın kişi'} seni bu adla '
                        'görür',
                    deger: adim,
                    onBas: () => unawaited(
                      secimSayfasiAc<void>(
                        context,
                        (_) => AdSayfasi(
                          ad: adim ?? '',
                          kisi: ad,
                          kaydet: ref.read(birlikteSaglayici)!.adDegistir,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              AyarBolumu(
                ad: 'Bildirimler',
                satirlar: [
                  AnahtarSatiri(
                    ad: 'Alındı ve bitti haberleri',
                    aciklama: 'Verdiğin işten haber gelir, ses çıkarmaz',
                    acik: tercihleriIzle(ref).haberler,
                    onDegis: (acik) => unawaited(_haberler(context, ref, acik)),
                  ),
                ],
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b3,
                MimBosluk.b2,
                MimBosluk.b3,
                MimBosluk.b3,
              ),
              child: TehlikeDugmesi(
                ad: 'Birlikte kullanmayı bırak',
                onBas: () => unawaited(_birak(context, ref)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
