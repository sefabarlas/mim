import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_dugmesi.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
import 'package:mim/shared/bilesenler/ariza_karti.dart';
import 'package:mim/shared/bilesenler/kisa_mesaj.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Girmeden önce: ne olacağı ve düğmeler. Girilince yerini Hesap alır.
class GirisEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({this.cikarildi = false, this.sorun, super.key});

  /// Telefon hesaptan çıkarılmış mı.
  final bool cikarildi;

  /// Açılışta görünen sorun; yalnız görüntü testleri verir.
  @visibleForTesting
  final GirisSorunu? sorun;

  @override
  ConsumerState<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends ConsumerState<GirisEkrani> {
  late GirisSorunu? _sorun = widget.sorun;
  Saglayici _saglayici = Saglayici.google;

  bool get _iphone => defaultTargetPlatform == TargetPlatform.iOS;

  String get _not => _iphone
      ? 'Bir gün Android’e geçebilirsen Google’ı seç. Apple ile giriş orada '
            'açılmaz.'
      : 'Google, Mim’in kendi verisini Drive’ında saklamasına bir kez izin '
            'ister. Mim öbür dosyalarını göremez.';

  Future<void> _gir(Saglayici saglayici) async {
    final is_ = ref.read(hesapIsiSaglayici.notifier);
    if (!is_.basla()) return;
    setState(() {
      _sorun = null;
      _saglayici = saglayici;
    });
    final hesap = ref.read(hesapSaglayici)!;
    final mesajlar = ScaffoldMessenger.of(context);
    GirisSorunu? sorun;
    try {
      var sonuc = await hesap.gir(saglayici);
      if (sonuc case Birlesecek(:final gorev)) {
        final birlessin =
            mounted &&
            (await is_.sor(
                  () => secimSayfasiAc<bool>(
                    context,
                    (_) => birlesmeOnayi(gorev),
                  ),
                ) ??
                false);
        if (birlessin) {
          sonuc = await hesap.birlestir();
        } else {
          await hesap.vazgec();
        }
      }
      if (sonuc case Girilemedi(:final neden)) sorun = neden;
    } on Object catch (hata, iz) {
      soyle(
        mesajlar,
        'Yapılamadı. Görevlerin olduğu gibi duruyor.',
        hata: true,
      );
      hatayiBildir(hata, iz);
    } finally {
      is_.bitir();
    }
    if (mounted) return setState(() => _sorun = sorun);
    // Kartı gösterecek ekran kapandıysa altta söylenir.
    if (sorun != null) {
      soyle(mesajlar, girisSorunuMetni(sorun, saglayici), hata: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ikincil = context.mimRenkler.metinIkincil;
    final suruyor = ref.watch(hesapIsiSaglayici) == HesapIsi.suruyor;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const UstCubuk(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, yer) => SingleChildScrollView(
                  // Düğmeler altta durur; yazı büyükse metinle birlikte kayar.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: yer.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Metinler(
                          kart: switch (_sorun) {
                            final sorun? => ArizaKarti(
                              ad: 'Eşitleme başlamadı',
                              metin: girisSorunuMetni(sorun, _saglayici),
                            ),
                            null when widget.cikarildi => _cikarildiKarti(),
                            null => null,
                          },
                        ),
                        _Alt(
                          children: [
                            for (final s in [
                              if (_iphone) Saglayici.apple,
                              Saglayici.google,
                            ])
                              GirisDugmesi(
                                saglayici: s,
                                onBas: suruyor
                                    ? null
                                    : () => unawaited(_gir(s)),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(top: MimBosluk.b1),
                              child: Semantics(
                                liveRegion: suruyor,
                                child: Text(
                                  suruyor ? 'Giriş yapılıyor' : _not,
                                  style: MimYazi.ikincil.copyWith(
                                    color: ikincil,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cikarildiKarti() {
    final d = esitlemeDurumu(
      const Cikarildi(),
      bugun: ref.watch(bugunkuGunSaglayici),
    );
    return ArizaKarti(ad: d.baslik, metin: d.metin);
  }
}

/// "Görevlerin birleşecek".
Widget birlesmeOnayi(int gorev) => OnaySayfasi(
  soru: 'Görevlerin birleşecek',
  metinler: [TextSpan(text: birlesmeMetni(gorev))],
  eylem: 'Birleştir',
);

class _Metinler extends StatelessWidget {
  const new({this.kart});

  final Widget? kart;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final govde = MimYazi.govde.copyWith(color: r.metinIkincil);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MimBosluk.b5,
            MimBosluk.b2,
            MimBosluk.b5,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: MimBosluk.b3,
            children: [
              Semantics(
                header: true,
                // Başlık zaten büyük; en uzun sözcük bölünmesin.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.6,
                  child: Text(
                    'Görevlerin her telefonunda',
                    style: MimYazi.buyukBaslik.copyWith(color: r.metin),
                  ),
                ),
              ),
              Text(
                'Girince bütün görevlerin şifreli olarak hesabınla eşitlenir. '
                'Başka telefonda girince hepsi gelir.',
                style: govde,
              ),
              Text(
                'Onları yalnız sen görürsün, Mim’in sunucusu da okuyamaz.',
                style: govde,
              ),
            ],
          ),
        ),
        if (kart case final kart?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              MimBosluk.b3,
              MimBosluk.b6,
              MimBosluk.b3,
              0,
            ),
            child: kart,
          ),
      ],
    );
  }
}

class _Alt extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      MimBosluk.b5,
      MimBosluk.b6,
      MimBosluk.b5,
      max(36, MediaQuery.viewPaddingOf(context).bottom + MimBosluk.b3),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MimBosluk.b3,
      children: children,
    ),
  );
}
