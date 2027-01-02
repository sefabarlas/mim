import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/birlikte/data/birlikte_hizmeti.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/birlikte/presentation/ad_alani.dart';
import 'package:mim/features/birlikte/presentation/birlikte_isi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_metinleri.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ariza_karti.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/buyuk_ekran.dart';
import 'package:mim/shared/bilesenler/donen_halka.dart';
import 'package:mim/shared/bilesenler/is_dugmesi.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Dokunulan davet bağlantısını ekrana taşır. Gizlisi olduğu için yola
/// yazılmaz; ekran onu bir kez alır, ekran kapanınca unutulur.
class DavetKutusu {
  /// Açılacak ekranın alacağı; gizlisi okunamadıysa `null`.
  DavetBaglantisi? baglanti;

  /// Bırakılanı verir ve unutur.
  DavetBaglantisi? al() {
    final b = baglanti;
    baglanti = null;
    return b;
  }
}

/// [DavetKutusu].
final davetKutusuSaglayici = Provider<DavetKutusu>((ref) => DavetKutusu());

/// Davetin neden açılamadığı.
enum _Engel { gecmiyor, kendi, davetin }

/// Davet bağlantısıyla açılan ekran: gerekirse önce giriş, sonra Katıl.
class DavetEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  ConsumerState<DavetEkrani> createState() => _DavetEkraniDurumu();
}

class _DavetEkraniDurumu extends ConsumerState<DavetEkrani> {
  late final DavetBaglantisi? _baglanti = ref.read(davetKutusuSaglayici).al();
  late _Engel? _engel = _baglanti == null ? _Engel.gecmiyor : null;
  DavetOnizlemesi? _onizleme;
  String? _neden;

  /// Katılınca ekran kapanana kadar "zaten birlikte" görünmesin diye.
  bool _katiliyor = false;
  bool _bakiliyor = false;

  /// Katılmanın yanıtı gelmedi; sunucuda olmuş olabilir. Ekran böyle kapanırsa
  /// bundan vazgeçilir.
  BirlikteHizmeti? _yarim;

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(hesaptaSaglayici, (_, _) => _bak(), fireImmediately: true)
      ..listenManual(birlikteBilgisiSaglayici, (_, b) {
        // Yarım kalan katılmayı eşitleme tamamlamış.
        if (_yarim != null && !_katiliyor && b.value is Birlikte) {
          _yarim = null;
          _katiliyor = true;
          return unawaited(_listeyeGit());
        }
        _bak();
      });
  }

  @override
  void dispose() {
    _vazgec();
    super.dispose();
  }

  void _vazgec() {
    final hizmet = _yarim;
    _yarim = null;
    if (hizmet == null) return;
    unawaited(hizmet.katilmaktanVazgec().onError<Object>(hatayiBildir));
  }

  /// Girilmiş ve kimseyle birlikte değilse davete bir kez bakar.
  void _bak() {
    if (_bakiliyor || _engel != null || _onizleme != null) return;
    if (!ref.read(hesaptaSaglayici)) return;
    final bilgi = ref.read(birlikteBilgisiSaglayici).value;
    if (bilgi is! Yalniz && bilgi is! DavetBekliyor) return;
    _bakiliyor = true;
    unawaited(_sor(ref.read(birlikteSaglayici)!, bilgi is DavetBekliyor));
  }

  Future<void> _sor(BirlikteHizmeti hizmet, bool bekleyenVar) async {
    _Engel? engel;
    DavetOnizlemesi? onizleme;
    String? neden;
    try {
      onizleme = await hizmet.davetBak(_baglanti!);
    } on KendiDavetin {
      engel = _Engel.kendi;
    } on ZatenBirlikte catch (h) {
      // Açık davet de sunucuda bir ortaklıktır.
      bekleyenVar ? engel = _Engel.davetin : neden = birlikteSorunu(h);
    } on DavetYok {
      engel = _Engel.gecmiyor;
    } on Ulasilamadi catch (h) {
      neden = h.internetYok
          ? 'İnternet yok. Bağlanınca bağlantıya yeniden dokun.'
          : birlikteSorunu(h);
    } on Object catch (hata, iz) {
      neden = birlikteSorunu(hata);
      if (neden == null) {
        neden = 'Bağlantıya yeniden dokun.';
        hatayiBildir(hata, iz);
      }
    }
    if (!mounted) return;
    setState(() {
      _engel = engel;
      _onizleme = onizleme;
      _neden = neden;
    });
  }

  Future<void> _katil(String ad) async {
    final hizmet = ref.read(birlikteSaglayici)!;
    setState(() => _katiliyor = true);
    String? neden;
    _Engel? engel;
    var oldu = false;
    await birlikteYap(ref, () async {
      try {
        await hizmet.katil(_baglanti!, ad: ad);
        oldu = true;
        _yarim = null;
        // Liste bulunana kadar düğme yeniden basılamaz.
        if (mounted) await _listeyeGit();
      } on DavetYok {
        engel = _Engel.gecmiyor;
      } on KendiDavetin {
        engel = _Engel.kendi;
      }
    }, olmadi: (n) => neden = n);
    if (oldu) return;
    _yarim = neden == null ? null : hizmet;
    if (!mounted) return _vazgec();
    setState(() {
      _katiliyor = false;
      _engel = engel;
      _neden = neden;
    });
  }

  Future<void> _listeyeGit() async {
    final yollar = GoRouter.of(context);
    final liste = await _ortakListe();
    if (!mounted) return;
    yollar.go('/');
    unawaited(yollar.push(liste == null ? '/birlikte' : '/liste/$liste'));
  }

  /// Az önce gelen ortak liste; daha gelmediyse `null`.
  Future<String?> _ortakListe() async {
    final ortaklar = await ref.read(listeDeposuSaglayici).ortaklar();
    return (ortaklar.where((l) => l.ad == _onizleme!.liste).firstOrNull ??
            ortaklar.firstOrNull)
        ?.kimlik;
  }

  @override
  Widget build(BuildContext context) {
    final hesapOkumasi = ref.watch(hesapBilgisiSaglayici);
    final bilgiOkumasi = ref.watch(birlikteBilgisiSaglayici);
    final hesap = hesapOkumasi.value;
    final bilgi = bilgiOkumasi.value;
    final hesapta = ref.watch(hesaptaSaglayici);
    final engel = _engel;
    if (engel == _Engel.gecmiyor) {
      return _dur(
        'Bu davet artık geçerli değil',
        'Süresi dolmuş, kullanılmış veya iptal edilmiş olabilir. Gönderen '
            'kişiden yeni bir bağlantı iste.',
      );
    }
    if (hesap != null && !hesapta) {
      return GirisEkrani(
        cikarildi: hesap is Girilmis,
        baslik: katilGirisBasligi,
        metinler: katilGirisMetinleri,
      );
    }
    if (engel == _Engel.kendi) {
      return _dur(
        'Bu davet senin',
        'Bağlantıyı birlikte kullanacağın kişi açmalı.',
      );
    }
    if (engel == _Engel.davetin) {
      return _dur(
        'Açık bir davetin var',
        'Bu davete katılmak için önce kendi davetini iptal et.',
      );
    }
    if (!_katiliyor && (bilgi is Birlikte || bilgi is Acilamiyor)) {
      final kisi = bilgi is Birlikte ? bilgi.ad : null;
      return _dur(
        kisi == null
            ? 'Zaten biriyle birlikte kullanıyorsun'
            : 'Zaten $kisi ile birliktesin',
        'Mim’de birlikte kullanım tek kişiyledir. Bu davete katılmak için '
        'önce onu bırakman gerekir.',
      );
    }
    if (_onizleme case final o?) {
      return KatilEkrani(
        onizleme: o,
        adim: bilgi?.adim,
        sorun: _neden,
        onKatil: (ad) => unawaited(_katil(ad)),
      );
    }
    if (_neden case final neden?) return _dur('Davet açılamadı', neden);
    if (!_bakiliyor && (hesapOkumasi.hasError || bilgiOkumasi.hasError)) {
      return _dur(
        'Davet açılamadı',
        'Mim’i kapatıp aç, sonra bağlantıya yeniden dokun.',
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const UstCubuk(),
            Expanded(
              child: Center(
                child: Semantics(
                  label: 'Davet açılıyor',
                  child: DonenHalka(renk: context.mimRenkler.metinIkincil),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dur(String baslik, String metin) => AltEkran(
    cubuk: const UstCubuk(),
    bos: BosDurum(
      baslik: baslik,
      metin: metin,
      eylem: FilledButton(
        onPressed: () => context.go('/'),
        child: const Text('Bugün’e dön'),
      ),
    ),
  );
}

/// "Sefa seninle bir liste paylaşıyor". Katıl denmeden hiçbir görev gidip
/// gelmez.
class KatilEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({
    required this.onizleme,
    required this.adim,
    required this.onKatil,
    this.sorun,
    super.key,
  });

  /// Kimin, hangi listeyi paylaştığı.
  final DavetOnizlemesi onizleme;

  /// Daha önce yazılan ad.
  final String? adim;

  /// Katılma neden tamamlanamadı.
  final String? sorun;

  /// Yazılan adla katılır.
  final void Function(String ad) onKatil;

  @override
  ConsumerState<KatilEkrani> createState() => _KatilDurumu();
}

class _KatilDurumu extends ConsumerState<KatilEkrani> {
  late final _ad = TextEditingController(text: widget.adim);

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.onizleme;
    final is_ = ref.watch(hesapIsiSaglayici);
    return BuyukEkran(
      baslik: o.ad.isEmpty
          ? katilGirisBasligi
          : '${o.ad} seninle bir liste paylaşıyor',
      metinler: const [neyiPaylasir],
      icerik: [
        if (o.liste.isNotEmpty)
          AyarGrubu(
            satirlar: [
              AyarSatiri(
                isaret: RenkNoktasi(
                  renk: Renk.values.asNameMap()[o.renk] ?? Renk.values.first,
                ),
                ad: o.liste,
                aciklama: gorevSayisi(o.sayi),
                onBas: null,
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
          child: AdAlani(
            denetleyici: _ad,
            aciklama: adAciklamasi(o.ad.isEmpty ? null : o.ad),
            onBitir: null,
          ),
        ),
        if (widget.sorun case final neden?)
          ArizaKarti(ad: 'Katılma tamamlanamadı', metin: neden),
      ],
      alt: [
        ListenableBuilder(
          listenable: _ad,
          builder: (context, _) => IsDugmesi(
            ad: 'Katıl',
            suruyor: is_ == HesapIsi.suruyor,
            onBas: _ad.text.trim().isEmpty || is_ != HesapIsi.yok
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    widget.onKatil(_ad.text.trim());
                  },
          ),
        ),
        IsDugmesi(
          ad: 'Şimdi değil',
          tur: DugmeTuru.metin,
          onBas: is_ == HesapIsi.suruyor
              ? null
              : () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}
