import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/ayarlar/presentation/ayarlar_ekrani.dart';
import 'package:mim/features/birlikte/data/birlikte_saglayicilari.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/hesap/presentation/giris_ekrani.dart';
import 'package:mim/features/hesap/presentation/hesap_metinleri.dart';
import 'package:mim/features/hesap/presentation/hesap_sayfalari.dart';
import 'package:mim/shared/bilesenler/alt_ekran.dart';
import 'package:mim/shared/bilesenler/ariza_karti.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/ilerleme_cubugu.dart';
import 'package:mim/shared/bilesenler/kisa_mesaj.dart';
import 'package:mim/shared/bilesenler/secim_sayfasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Girilmemişse giriş, girilmişse eşitlemenin durumu, telefonlar ve çıkış.
class HesapEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({super.key});

  @override
  ConsumerState<HesapEkrani> createState() => _HesapEkraniState();
}

class _HesapEkraniState extends ConsumerState<HesapEkrani> {
  /// Çıkılınca ekran kapanana kadar giriş ekranına dönmesin diye.
  Girilmis? _ayrilan;

  /// Telefonların listesi istenirken sunucuya ulaşılamadı.
  bool _tazelenemedi = false;

  @override
  void initState() {
    super.initState();
    // Telefonların listesi bu ekran açılınca yenilenir; o sırada sunucuya
    // ulaşılamadıysa bir sonraki eşitlemede yeniden denenir.
    ref
      ..listenManual(hesaptaSaglayici, (_, hesapta) {
        if (hesapta) unawaited(_tazele());
      }, fireImmediately: true)
      ..listenManual(hesapBilgisiSaglayici, (_, yeni) {
        if (!_tazelenemedi) return;
        if (yeni.value case Girilmis(hal: Esitlendi())) unawaited(_tazele());
      });
  }

  Hesap get _hesap => ref.read(hesapSaglayici)!;
  HesapIsiDenetimi get _denetim => ref.read(hesapIsiSaglayici.notifier);

  /// İnternet yoksa bilinenler görünür.
  Future<void> _tazele() async {
    _tazelenemedi = false;
    try {
      await _hesap.tazele();
    } on SunucuHatasi {
      // Durum satırı zaten söylüyor.
      _tazelenemedi = true;
    } on Object catch (hata, iz) {
      hatayiBildir(hata, iz);
    }
  }

  @override
  Widget build(BuildContext context) {
    final okunan = ref.watch(hesapBilgisiSaglayici);
    final bugun = ref.watch(bugunkuGunSaglayici);
    return switch (_ayrilan ?? okunan.value) {
      Girilmemis() => const GirisEkrani(),
      Girilmis(hal: Cikarildi()) => const GirisEkrani(cikarildi: true),
      final Girilmis b => _cerceve(
        icerik: b.hal is Acilamadi ? _acilamadi(bugun) : _parcalar(b, bugun),
      ),
      null => _cerceve(bos: okunan.hasError ? BosDurum.hata : null),
    };
  }

  Widget _cerceve({List<Widget> icerik = const [], BosDurum? bos}) => AltEkran(
    cubuk: const UstCubuk(ad: 'Hesap'),
    bos: bos,
    icerik: [
      SliverPadding(
        padding: const EdgeInsets.only(top: MimBosluk.b2),
        sliver: SliverList.list(children: icerik),
      ),
    ],
  );

  List<Widget> _parcalar(Girilmis b, Gun bugun) => [
    _Durum(hal: b.hal, bugun: bugun),
    AyarBolumu(
      ad: 'Telefonların',
      satirlar: [
        for (final t in b.telefonlar)
          AyarSatiri(
            ikon: LucideIcons300.smartphone,
            ad: telefonAdiMetni(t),
            aciklama: telefonAltMetni(t, bugun: bugun),
            onBas: t.bu ? null : () => _baslat(() => _telefonCikar(t)),
          ),
      ],
    ),
    AyarBolumu(
      ad: 'Giriş',
      satirlar: [
        for (final (s, ad) in const [
          (Saglayici.apple, 'Apple'),
          (Saglayici.google, 'Google'),
        ])
          if (b.girisler.contains(s))
            AyarSatiri(ad: ad, deger: 'Bağlı', onBas: null),
        if (!b.girisler.contains(Saglayici.google))
          AyarSatiri(
            ad: 'Google’ı da ekle',
            aciklama: 'Android’e geçersen görevlerin orada da açılsın',
            onBas: () => _baslat(_googleEkle),
          ),
      ],
    ),
    _ayrilma(),
  ];

  List<Widget> _acilamadi(Gun bugun) {
    final d = esitlemeDurumu(const Acilamadi(), bugun: bugun);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          MimBosluk.b3,
          0,
          MimBosluk.b3,
          MimBosluk.b3,
        ),
        child: ArizaKarti(ad: d.baslik, metin: d.metin),
      ),
      _Dugmeler([
        FilledButton(
          onPressed: _is(_yenidenAra),
          child: const Text('Yeniden dene'),
        ),
        OutlinedButton(
          onPressed: _is(_sifirla),
          child: const Text('Sıfırdan başla'),
        ),
      ]),
      _ayrilma(),
    ];
  }

  Widget _ayrilma() => _Dugmeler([
    OutlinedButton(onPressed: _is(_cik), child: const Text('Çıkış yap')),
    TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(MimBoyut.kontrol),
      ),
      onPressed: _is(_hesapSil),
      child: const Text('Hesabı sil'),
    ),
  ]);

  Future<bool> _sor(Widget sayfa) async =>
      await _denetim.sor<bool?>(
        () => secimSayfasiAc<bool>(context, (_) => sayfa),
      ) ??
      false;

  Future<void> _telefonCikar(TelefonBilgisi t) async {
    if (!await _sor(telefonCikarOnayi(telefonAdiMetni(t)))) return;
    await _hesap.telefonCikar(t.cihaz);
  }

  Future<void> _googleEkle() async {
    final mesajlar = ScaffoldMessenger.of(context);
    if (await _hesap.googleEkle() case Girilemedi(:final neden)) {
      soyle(mesajlar, girisSorunuMetni(neden, Saglayici.google), hata: true);
    }
  }

  Future<void> _yenidenAra() async {
    final mesajlar = ScaffoldMessenger.of(context);
    if (await _hesap.anahtariYenidenAra()) return;
    soyle(
      mesajlar,
      'Anahtar yine bulunamadı. Eski telefonunda Mim’i açıp yeniden dene.',
      hata: true,
    );
  }

  Future<void> _sifirla() async {
    if (await _sor(sifirlaOnayi())) await _hesap.sifirla();
  }

  Future<void> _cik([int? kalan]) async {
    final mesajlar = ScaffoldMessenger.of(context);
    final bekleyen = kalan ?? _bekleyen;
    final secim = await _denetim.sor(
      () => secimSayfasiAc<CikisSecimi>(context, (_) => cikisSorusu(bekleyen)),
    );
    if (secim == null || !mounted) return;
    // Soru açıkken yazılan iş de sorulmadan silinmez.
    if (secim == CikisSecimi.sil && bekleyen == 0 && _bekleyen > 0) {
      return await _cik();
    }
    try {
      await _ayril(
        () => _hesap.cik(sil: secim == CikisSecimi.sil, bekleyen: bekleyen),
      );
    } on GonderilmemisVar catch (h) {
      if (mounted) return await _cik(h.bekleyen);
      soyle(
        mesajlar,
        'Çıkış yapılmadı. ${gonderilmediMetni(h.bekleyen)}.',
        hata: true,
      );
    }
  }

  int get _bekleyen => switch (ref.read(hesapBilgisiSaglayici).value) {
    Girilmis(:final bekleyen) => bekleyen,
    _ => 0,
  };

  Future<void> _hesapSil() async {
    final birlikte = switch (ref.read(birlikteBilgisiSaglayici).value) {
      Birlikte() || Acilamiyor() => true,
      _ => false,
    };
    if (await _sor(hesapSilOnayi(birlikte: birlikte))) {
      await _ayril(_hesap.hesapSil);
    }
  }

  /// Hesaptan ayrılan işi yapar, bitince Ayarlar'a döner.
  Future<void> _ayril(Future<void> Function() yap) async {
    if (!mounted) return;
    if (ref.read(hesapBilgisiSaglayici).value case final Girilmis b) {
      _ayrilan = b;
    }
    try {
      await yap();
    } on Object {
      if (mounted) setState(() => _ayrilan = null);
      rethrow;
    }
    if (!mounted || await Navigator.maybePop(context) || !mounted) return;
    setState(() => _ayrilan = null);
  }

  /// İş sürerken düğmeler solar; hatası burada söylenir.
  VoidCallback? _is(Future<void> Function() yap) =>
      ref.watch(hesapIsiSaglayici) == HesapIsi.suruyor
      ? null
      : () => _baslat(yap);

  void _baslat(Future<void> Function() yap) => unawaited(_calistir(yap));

  Future<void> _calistir(Future<void> Function() yap) async {
    final denetim = _denetim;
    if (!denetim.basla()) return;
    // Ekrandan çıkılsa da iş sürer; hatası yine söylenir.
    final mesajlar = ScaffoldMessenger.of(context);
    final yer = _anahtarinYeri;
    try {
      await yap();
    } on GirisGerekli {
      // Telefon hesaptan çıkarılmış; ekran bunu söyleyene dönüşür.
    } on Object catch (hata, iz) {
      final sorun = Hesap.sorunu(hata);
      soyle(
        mesajlar,
        sorun == null
            ? 'Yapılamadı. Görevlerin olduğu gibi duruyor.'
            : girisSorunuMetni(sorun, yer),
        hata: true,
      );
      if (sorun == null) hatayiBildir(hata, iz);
    } finally {
      denetim.bitir();
    }
  }

  Saglayici get _anahtarinYeri =>
      switch (ref.read(hesapBilgisiSaglayici).value) {
        Girilmis(:final girisler) when !girisler.contains(Saglayici.google) =>
          Saglayici.apple,
        _ => Saglayici.google,
      };
}

/// Eşitlemenin durumu; sürerken altında çubuk ilerler.
class _Durum extends StatelessWidget {
  const new({required this.hal, required this.bugun});

  final EsitlemeHali hal;
  final Gun bugun;

  @override
  Widget build(BuildContext context) {
    final d = esitlemeDurumu(hal, bugun: bugun);
    final oran = switch (hal) {
      Gidiyor(:final giden, :final toplam) when toplam > 0 => giden / toplam,
      Geliyor(:final oran) => oran,
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MimBosluk.b3,
        0,
        MimBosluk.b3,
        MimBosluk.b3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MimBosluk.b3,
        children: [
          AyarGrubu(
            satirlar: [
              AyarSatiri(
                ikon: switch (hal) {
                  Esitlendi() => LucideIcons300.check,
                  Gidiyor() => LucideIcons300.upload,
                  Geliyor() => LucideIcons300.download,
                  Bekliyor() => LucideIcons300.clock,
                  _ => LucideIcons300.triangleAlert,
                },
                ad: d.baslik,
                aciklama: d.metin,
                onBas: null,
              ),
            ],
          ),
          if (oran != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b2),
              child: IlerlemeCubugu(ad: d.baslik, oran: oran),
            ),
        ],
      ),
    );
  }
}

class _Dugmeler extends StatelessWidget {
  const new(this.dugmeler);

  final List<Widget> dugmeler;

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
      children: dugmeler,
    ),
  );
}
