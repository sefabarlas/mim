import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/presentation/ayar_yaz.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/features/yedek/presentation/yedek_metinleri.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/onay_sayfasi.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Günlük yedek, klasörü, alınmış yedekler ve yedekten yükleme.
class YedekEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  ConsumerState<YedekEkrani> createState() => _YedekEkraniState();
}

class _YedekEkraniState extends ConsumerState<YedekEkrani> {
  /// Bir iş sürerken ikincisi başlamaz.
  bool _suruyor = false;

  @override
  Widget build(BuildContext context) {
    final okunan = ref.watch(yedekDurumuSaglayici);
    final d = okunan.value;
    final bugun = ref.watch(bugunkuGunSaglayici);
    final yedekler = ref.watch(yedeklerSaglayici);
    return AltEkran(
      cubuk: const UstCubuk(ad: 'Yedek'),
      bos: d == null && okunan.hasError ? BosDurum.hata : null,
      icerik: [
        if (d != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              MimBosluk.b3,
              MimBosluk.b2,
              MimBosluk.b3,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MimBosluk.b5,
                children: _parcalar(d, yedekler, bugun),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _parcalar(
    YedekDurumu d,
    AsyncValue<List<YedekKaydi>> yedekler,
    Gun bugun,
  ) {
    final kopuk = d.ariza == YedekAriza.klasor || yedekler.hasError;
    final kayitlar = yedekler.hasError ? null : yedekler.value;
    return [
      if (d.ariza case final ariza?)
        _Ariza(
          ad: 'Yedek alınamadı',
          metin: arizaMetni(ariza, d.son, bugun: bugun),
        )
      else if (kopuk)
        _Ariza(
          ad: 'Klasöre ulaşılamıyor',
          metin: arizaMetni(YedekAriza.klasor, d.son, bugun: bugun),
        ),
      AyarGrubu(
        satirlar: [
          AnahtarSatiri(
            ikon: LucideIcons300.upload,
            ad: 'Günlük yedek',
            aciklama: 'Son $saklananYedek yedek saklanır',
            acik: d.gunluk,
            onDegis: (acik) => unawaited(_gunlukDegis(acik: acik)),
          ),
          if (d.secilir)
            AyarSatiri(
              ikon: LucideIcons300.folder,
              ad: 'Klasör',
              deger: kopuk ? 'Ulaşılamıyor' : d.klasorAdi ?? 'Seçilmedi',
              onBas: _is(() async => await _yedekci.klasorSec()),
            ),
        ],
      ),
      _Dugmeler(
        onYedekle: _is(() => _simdiYedekle(d)),
        onYukle: _is(
          () async => await _sorVeYukle(d, await _yedekci.dosyadanAc()),
        ),
      ),
      if (kayitlar != null && kayitlar.isNotEmpty)
        _Yedekler(
          satirlar: [
            for (final (:kimlik, :ozet) in kayitlar)
              AyarSatiri(
                ad: yedekZamani(ozet.an.toLocal(), bugun: bugun),
                aciklama: yedekIcerigi(ozet),
                sayili: true,
                onBas: _is(
                  () async => await _sorVeYukle(d, await _yedekci.ac(kimlik)),
                ),
              ),
          ],
        ),
      _Not(switch (d) {
        YedekDurumu(yeriVar: false) =>
          'Yedek alınması için önce bir klasör seç.',
        _ when !kopuk && kayitlar != null && kayitlar.isEmpty =>
          'Henüz yedek yok.',
        YedekDurumu(secilir: true) =>
          'Yedek dosyasını iPhone’a taşıyıp orada da yükleyebilirsin.',
        _ =>
          'Yedekler Dosyalar’daki Mim klasöründedir. Android telefona '
              'taşıyıp orada da yükleyebilirsin.',
      }),
    ];
  }

  Yedekci get _yedekci => ref.read(yedekciSaglayici);

  Future<void> _gunlukDegis({required bool acik}) async {
    await ayarYaz(
      context,
      ref,
      (depo) => depo.yaz(Ayar.gunlukYedek, acik: acik),
    );
    if (acik && mounted) await _yedekci.gunlukAl();
  }

  Future<void> _simdiYedekle(YedekDurumu d) async {
    final mesajlar = ScaffoldMessenger.of(context);
    if (!d.yeriVar && !await _yedekci.klasorSec()) return;
    await _yedekci.elleAl();
    _soyle(mesajlar, 'Yedek alındı');
  }

  Future<void> _sorVeYukle(YedekDurumu d, YuklenecekYedek? yedek) async {
    if (yedek == null || !mounted) return;
    final mesajlar = ScaffoldMessenger.of(context);
    final onay = await secimSayfasiAc<bool>(
      context,
      (_) => yuklemeOnayi(
        yedek.ozet,
        bugun: ref.read(bugunkuGunSaglayici),
        yeriVar: d.yeriVar,
      ),
    );
    if (onay != true || !mounted) return;
    if (!d.yeriVar && !await _yedekci.klasorSec()) return;
    try {
      await _yedekci.yukle(yedek);
    } on YedekAlinamadi {
      _soyle(
        mesajlar,
        'Şimdiki hâlin yedeklenemedi, bu yüzden yükleme başlamadı.',
        hata: true,
      );
      return;
    }
    _soyle(mesajlar, 'Yedek yüklendi');
  }

  /// İş sürerken yenisi başlamaz; hatası burada söylenir.
  VoidCallback _is(Future<void> Function() yap) =>
      () => unawaited(_calistir(yap));

  Future<void> _calistir(Future<void> Function() yap) async {
    if (_suruyor) return;
    _suruyor = true;
    final mesajlar = ScaffoldMessenger.of(context);
    try {
      await yap();
    } on YedekAlinamadi {
      // Nedeni ekranın üstünde yazıyor.
    } on YedekHatasi catch (h) {
      _soyle(mesajlar, h.sorun.metin, hata: true);
    } on KlasorHatasi {
      _soyle(mesajlar, 'Dosya okunamadı. Başka bir yedek dene.', hata: true);
    } on Object catch (hata, iz) {
      _soyle(
        mesajlar,
        'Yapılamadı. Görevlerin olduğu gibi duruyor.',
        hata: true,
      );
      hatayiBildir(hata, iz);
    } finally {
      _suruyor = false;
      if (mounted) ref.invalidate(yedeklerSaglayici);
    }
  }

  static void _soyle(
    ScaffoldMessengerState mesajlar,
    String metin, {
    bool hata = false,
  }) {
    if (!mesajlar.mounted) return;
    mesajlar
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // Yapılamayan işin nedeni iki satırdır; okunana kadar durur.
          duration: Duration(seconds: hata ? 8 : 4),
          content: Text(metin),
        ),
      );
  }
}

/// "23 Aralık yedeği yüklensin mi?"; klasörün [yeriVar] değilse seçileceğini
/// de söyler.
Widget yuklemeOnayi(
  YedekOzeti ozet, {
  required Gun bugun,
  bool yeriVar = true,
}) {
  final gun = ayliGun(Gun.an(ozet.an.toLocal()), bugun: bugun);
  final icerik =
      'İçinde ${ozet.gorev} görev, ${ozet.liste} liste ve ${ozet.etiket} '
      'etiket var. Şu anki görevlerinin ve ayarlarının yerine geçer.';
  final once =
      'Önce bugünkü hâlin yedeklenir, istersen ona dönersin.'
      '${yeriVar ? '' : ' Bunun için bir klasör seçmen istenir.'}';
  return OnaySayfasi(
    soru: '$gun yedeği yüklensin mi?',
    metinler: [icerik, once],
    eylem: 'Yedekten yükle',
  );
}

/// Yan yana iki düğme; büyük yazıda alt alta.
class _Dugmeler extends StatelessWidget {
  const new({required this.onYedekle, required this.onYukle});

  final VoidCallback onYedekle;
  final VoidCallback onYukle;

  @override
  Widget build(BuildContext context) {
    // Yarım ekranlık düğmeye "Dosyadan yükle" sığsın.
    final stil = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
    );
    final dugmeler = [
      OutlinedButton(
        style: stil,
        onPressed: onYedekle,
        child: const Text('Şimdi yedekle'),
      ),
      OutlinedButton(
        style: stil,
        onPressed: onYukle,
        child: const Text('Dosyadan yükle'),
      ),
    ];
    return context.yaziBuyuk
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: MimBosluk.b3,
            children: dugmeler,
          )
        : Row(
            spacing: MimBosluk.b3,
            children: [for (final d in dugmeler) Expanded(child: d)],
          );
  }
}

class _Yedekler extends StatelessWidget {
  const new({required this.satirlar});

  final List<Widget> satirlar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: MimBosluk.b2,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
        child: Semantics(
          header: true,
          child: Text(
            'Yedekler',
            style: MimYazi.bolum.copyWith(color: context.mimRenkler.metin),
          ),
        ),
      ),
      AyarGrubu(satirlar: satirlar),
    ],
  );
}

class _Not extends StatelessWidget {
  const new(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
    child: Text(
      metin,
      style: MimYazi.ikincil.copyWith(color: context.mimRenkler.metinIkincil),
    ),
  );
}

/// Yedeğin neden alınamadığı ve ne yapılacağı.
class _Ariza extends StatelessWidget {
  const new({required this.ad, required this.metin});

  final String ad;
  final String metin;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: r.hataZemin,
          borderRadius: BorderRadius.circular(MimKose.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MimBosluk.b5,
            vertical: MimBosluk.b4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MimBosluk.b3,
            children: [
              Icon(LucideIcons300.triangleAlert, size: 24, color: r.hata),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      ad,
                      style: MimYazi.etiket.copyWith(
                        color: r.hata,
                        height: 22 / 16,
                        fontVariations: const [FontVariation('wght', 650)],
                      ),
                    ),
                    Text(metin, style: MimYazi.ikincil.copyWith(color: r.hata)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
