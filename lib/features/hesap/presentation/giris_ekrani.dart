import 'dart:async';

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
import 'package:mim/shared/bilesenler/buyuk_ekran.dart';
import 'package:mim/shared/bilesenler/kisa_mesaj.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';

/// Girmeden önce: ne olacağı ve düğmeler. Girilince yerini Hesap alır.
class GirisEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({
    this.cikarildi = false,
    this.baslik = 'Görevlerin her telefonunda',
    this.metinler = _metinler,
    this.sorun,
    super.key,
  });

  static const List<String> _metinler = [_neOlur, _kimGorur];
  static const _neOlur =
      'Girince bütün görevlerin şifreli olarak hesabınla eşitlenir. Başka '
      'telefonda girince hepsi gelir.';
  static const _kimGorur =
      'Onları yalnız sen görürsün, Mim’in sunucusu da okuyamaz.';

  /// Büyük başlık.
  final String baslik;

  /// Girince ne olacağı.
  final List<String> metinler;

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
    if (!is_.basla(saglayici)) return;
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
    final suruyor = ref.watch(hesapIsiSaglayici) == HesapIsi.suruyor;
    // Ekrandan çıkılıp dönülmüş olabilir; neyle girildiğini iş bilir.
    final giren = suruyor ? ref.read(hesapIsiSaglayici.notifier).giren : null;
    return BuyukEkran(
      baslik: widget.baslik,
      metinler: widget.metinler,
      icerik: [
        ?switch (_sorun) {
          final sorun? => ArizaKarti(
            ad: 'Eşitleme başlamadı',
            metin: girisSorunuMetni(sorun, _saglayici),
          ),
          null when widget.cikarildi => _cikarildiKarti(),
          null => null,
        },
      ],
      alt: [
        for (final s in [if (_iphone) Saglayici.apple, Saglayici.google])
          GirisDugmesi(
            saglayici: s,
            suruyor: s == giren,
            onBas: suruyor ? null : () => unawaited(_gir(s)),
          ),
        AltNot(_not),
      ],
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
