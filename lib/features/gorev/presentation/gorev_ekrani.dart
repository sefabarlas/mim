import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/gorev/presentation/alt_gorevler.dart';
import 'package:mim/features/gorev/presentation/etiket_sayfasi.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/gorev/presentation/kim_sayfasi.dart';
import 'package:mim/features/gorev/presentation/liste_sayfasi.dart';
import 'package:mim/features/gorev/presentation/oncelik_sayfasi.dart';
import 'package:mim/features/gorev/presentation/tekrar_sayfasi.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/shared/bilesenler/ayar_satiri.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/duz_alan.dart';
import 'package:mim/shared/bilesenler/eylem_cubugu.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/oncelik_isareti.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/bilesenler/renk_noktasi.dart';
import 'package:mim/shared/bilesenler/ust_cubuk.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Görev ekranını açar.
void gorevAc(BuildContext context, Gorev gorev) =>
    unawaited(context.push('/gorev/${gorev.kimlik}'));

/// Tek görevin adı, notu ve zamanı. Yazılanlar kendiliğinden kaydedilir.
class GorevEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({required this.kimlik, this.bildirimden = false, super.key});

  /// Görevin kimliği.
  final String kimlik;

  /// Bildirime dokunularak mı açıldı; öyleyse son hatırlatmadan sonra da
  /// erteleme seçenekleri önde durur.
  final bool bildirimden;

  @override
  ConsumerState<GorevEkrani> createState() => _GorevEkraniDurumu();
}

class _GorevEkraniDurumu extends ConsumerState<GorevEkrani> {
  /// Yazma durunca kaydetmeden önce beklenen süre.
  static const _bekleme = Duration(milliseconds: 500);

  final _ad = TextEditingController();
  final _not = TextEditingController();

  /// Açıldığında daha uzun olan not o boyda kalır; silinen geri alınabilir.
  int _enCokNot = 20000;
  final _adOdagi = FocusNode();
  late final GorevDeposu _depo;
  late final AppLifecycleListener _yasam;
  late ScaffoldMessengerState _mesajlar;

  /// Silinince akış boş gelir; ekran kapanana kadar son hâli gösterilir.
  Gorev? _gorev;

  /// Kaydedilmiş son ad ve not.
  String _sonAd = '';
  String _sonNot = '';

  Timer? _sayac;
  final _altlar = GlobalKey<AltGorevlerDurumu>();

  /// Süren eylem.
  GorevEylemi? _eylem;

  @override
  void initState() {
    super.initState();
    _depo = ref.read(gorevDeposuSaglayici);
    _yasam = AppLifecycleListener(onInactive: _sessizKaydet);
    _adOdagi.addListener(_adOdagiDegisti);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mesajlar = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _sessizKaydet();
    _yasam.dispose();
    _adOdagi.dispose();
    _ad.dispose();
    _not.dispose();
    super.dispose();
  }

  /// Yazılan ad; boş bırakıldıysa eskisi.
  String get _gecerliAd {
    final ad = _ad.text.trim();
    return ad.isEmpty ? _sonAd : ad;
  }

  void _adOdagiDegisti() {
    if (_adOdagi.hasFocus) return;
    if (_ad.text.trim().isEmpty) _ad.text = _sonAd;
    _sessizKaydet();
  }

  void _yazildi(String _) {
    _sayac?.cancel();
    _sayac = Timer(_bekleme, _sessizKaydet);
  }

  /// Değişen ad ve notu yazar. Kaydedilemezse bunu söyler ve `false` döner.
  Future<bool> _kaydet() async {
    _sayac?.cancel();
    if (_gorev == null) return true;
    if (!await (_altlar.currentState?.kaydet() ?? Future.syncValue(true))) {
      return false;
    }
    final ad = _gecerliAd;
    final not = _not.text.trim();
    if (ad == _sonAd && not == _sonNot) return true;
    try {
      await _depo.guncelle(widget.kimlik, ad: ad, not: not);
    } on Object catch (hata, iz) {
      kaydedilemediGoster(_mesajlar);
      hatayiBildir(hata, iz);
      return false;
    }
    _sonAd = ad;
    _sonNot = not;
    return true;
  }

  void _sessizKaydet() => unawaited(_kaydet());

  /// Seçileni yazar; olmazsa söyler.
  Future<void> _yaz(Future<void> Function() yaz) async {
    try {
      await yaz();
    } on Object catch (hata, iz) {
      kaydedilemediGoster(_mesajlar);
      hatayiBildir(hata, iz);
    }
  }

  /// Eylemi yapar ve önceki ekrana döner. Olmazsa ve görev yeniden açılınca
  /// ekran açık kalır.
  Future<void> _uygula(GorevEylemi eylem) async {
    if (_eylem != null) return;
    setState(() => _eylem = eylem);
    var oldu = false;
    try {
      if (await _kaydet() && mounted) {
        oldu = await eylemUygula(
          context,
          depo: _depo,
          kimlik: widget.kimlik,
          ad: _sonAd,
          eylem: eylem,
          simdi: ref.read(saatSaglayici)(),
        );
      }
    } on Object catch (hata, iz) {
      hatayiBildir(hata, iz);
    }
    if (!mounted) return;
    if (oldu && eylem != GorevEylemi.yenidenAc) {
      // Bu sırada geri dönüldüyse alttaki ekran kapanmasın.
      if (ModalRoute.isCurrentOf(context) ?? false) context.pop();
      return;
    }
    setState(() => _eylem = null);
  }

  /// Halka, eylem bitmeden yeni hâlini gösterir.
  bool get _halkaDegisiyor =>
      _eylem == GorevEylemi.tamamla || _eylem == GorevEylemi.yenidenAc;

  /// Yeni zamanı sorar. [erteleme], tekrarlayan görevin yalnız bu seferini
  /// kaydırır.
  Future<void> _zamanSor(Gorev g, {bool erteleme = false}) async {
    FocusScope.of(context).unfocus();
    final zaman = await zamanSor(
      context,
      tarih: g.tarih,
      saat: g.saat,
      simdi: ref.read(saatSaglayici)(),
    );
    if (zaman == null) return;
    try {
      await _depo.guncelle(widget.kimlik, zaman: zaman, erteleme: erteleme);
    } on Object catch (hata, iz) {
      kaydedilemediGoster(_mesajlar);
      return hatayiBildir(hata, iz);
    }
    if (zaman.$2 == null || !mounted) return;
    if (await kontrolGerekli(ref) && mounted) kontrolAc(context);
  }

  @override
  Widget build(BuildContext context) {
    final okunan = ref.watch(gorevSaglayici(widget.kimlik));
    if (okunan.value case final gelen?) {
      if (_gorev == null) {
        _ad.text = _sonAd = gelen.ad;
        _not.text = _sonNot = gelen.not ?? '';
        _enCokNot = max(_enCokNot, _sonNot.length);
      }
      // Kapanan ekran, eylemin sonucunu göstermeden önceki hâliyle gider.
      if (_eylem == null) _gorev = gelen;
    }
    final g = _gorev;
    final an = ref.watch(anSaglayici);
    final bugun = Gun.an(an);
    final hal =
        g != null &&
            g.tamamlanma == null &&
            (widget.bildirimden || yanitBekliyor(g, an))
        ? hatirlatmaHali(g, an)
        : null;
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            UstCubuk(
              sag: [
                if (g != null)
                  UstDugme(
                    ad: 'Görevi sil',
                    ikon: LucideIcons300.trash2,
                    onBas: () => unawaited(_uygula(GorevEylemi.sil)),
                  ),
              ],
            ),
            if (g != null)
              Expanded(child: _icerik(g, an, hal))
            else if (okunan.hasError)
              const Expanded(
                child: Center(
                  child: BosDurum(
                    baslik: 'Görev açılamadı',
                    metin: 'Uygulamayı kapatıp yeniden aç.',
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: g == null
          ? null
          : g.tamamlanma != null
          ? EylemCubugu(
              ad: 'Yeniden aç',
              onBas: () => unawaited(_uygula(GorevEylemi.yenidenAc)),
            )
          : EylemCubugu(
              ad: 'Tamamla',
              ikon: LucideIcons300.check,
              onBas: () => unawaited(_uygula(GorevEylemi.tamamla)),
              ikinciAd: hal == null ? 'Yarına al' : null,
              onIkinci: g.tarih == bugun.ekle(1)
                  ? null
                  : () => unawaited(_uygula(GorevEylemi.yarin)),
            ),
    );
  }

  Future<void> _tekrarSor(Gorev g) async {
    FocusScope.of(context).unfocus();
    final secim = await tekrarSor(
      context,
      secili: g.tekrar,
      gun: g.seri?.tarih ?? g.tarih ?? Gun.an(ref.read(saatSaglayici)()),
    );
    if (secim == null) return;
    await _yaz(() => _depo.tekrarla(widget.kimlik, secim.tekrar));
  }

  Future<void> _listeSor(Gorev g) async {
    FocusScope.of(context).unfocus();
    final secim = await listeSor(context, ref, secili: g.liste?.kimlik);
    if (secim == null) return;
    await _yaz(() => _depo.listeyeTasi(widget.kimlik, secim.liste));
  }

  Future<void> _kimSor(Gorev g, String karsi) async {
    FocusScope.of(context).unfocus();
    final secim = await kimSor(context, ad: karsi, secili: _kisi(g));
    if (secim == null || secim.kim == _kisi(g)) return;
    await _yaz(() => _depo.yapacakSec(widget.kimlik, secim.kim));
  }

  static Kisi? _kisi(Gorev g) => switch (g.kimde) {
    null => null,
    final k => k.karsida ? Kisi.karsi : Kisi.ben,
  };

  Future<void> _oncelikSor(Gorev g) async {
    FocusScope.of(context).unfocus();
    final oncelik = await oncelikSor(context, secili: g.oncelik);
    if (oncelik == null) return;
    await _yaz(() => _depo.oncelikVer(widget.kimlik, oncelik));
  }

  Future<void> _etiketSor(Gorev g) async {
    FocusScope.of(context).unfocus();
    final adlar = await etiketSor(
      context,
      secili: [for (final e in g.etiketler) e.ad],
    );
    if (adlar == null) return;
    await _yaz(() => _depo.etiketle(widget.kimlik, adlar));
  }

  Widget _tekrar(Gorev g) => OzellikSatiri(
    ikon: LucideIcons300.repeat,
    ad: 'Tekrar',
    deger: switch (g.tekrar) {
      final t? => tekrarMetni(t),
      null => null,
    },
    bosDeger: 'Yok',
    onBas: () => unawaited(_tekrarSor(g)),
  );

  /// Karşıdakinin adı; iş ortak ve açık değilse veya kimse katılmadıysa `null`.
  String? _karsi(Gorev g) => (g.liste?.ortak ?? false) && g.tamamlanma == null
      ? ref.watch(karsiAdiSaglayici)
      : null;

  List<Widget> _duzen(Gorev g) => [
    OzellikSatiri(
      ikon: LucideIcons300.list,
      ad: 'Liste',
      isaret: switch (g.liste) {
        final l? => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: MimBosluk.b2,
          children: [
            if (ref.watch(ortakIsaretiSaglayici) case final ad? when l.ortak)
              OrtakIsareti(ad: ad, renk: context.mimRenkler.metinIkincil),
            RenkNoktasi(renk: l.renk),
          ],
        ),
        null => null,
      },
      deger: g.liste?.ad,
      bosDeger: 'Yok',
      onBas: () => unawaited(_listeSor(g)),
    ),
    if (_karsi(g) case final karsi?)
      OzellikSatiri(
        ikon: LucideIcons300.userRound,
        ad: 'Kim yapacak',
        deger: switch (g.kimde) {
          null => null,
          final k when k.karsida => kimdeMetni(k, karsi),
          _ => kisiMetni(Kisi.ben, karsi),
        },
        bosDeger: 'Belli değil',
        onBas: () => unawaited(_kimSor(g, karsi)),
      ),
    OzellikSatiri(
      ikon: LucideIcons300.flag,
      ad: 'Öncelik',
      isaret: g.oncelik == Oncelik.yok
          ? null
          : OncelikCubuklari(duzey: g.oncelik),
      deger: g.oncelik == Oncelik.yok ? null : g.oncelik.metin,
      bosDeger: 'Yok',
      onBas: () => unawaited(_oncelikSor(g)),
    ),
    OzellikSatiri(
      ikon: LucideIcons300.tag,
      ad: 'Etiketler',
      etiketler: [for (final e in g.etiketler) (ad: e.ad, renk: e.renk)],
      bosDeger: 'Yok',
      onBas: () => unawaited(_etiketSor(g)),
    ),
  ];

  /// Hatırlatan görevin yeni zamanı.
  List<Widget> _erteleme(Gorev g, DateTime an) => [
    OzellikSatiri(
      ikon: LucideIcons300.clock,
      ad: '1 saat sonra',
      deger: GunSaati.an(an.add(const Duration(hours: 1))).metin,
      onBas: () => unawaited(_uygula(GorevEylemi.birSaat)),
    ),
    OzellikSatiri(
      ikon: LucideIcons300.sunrise,
      ad: 'Yarın',
      deger: g.yarinSaati(an)?.metin,
      onBas: () => unawaited(_uygula(GorevEylemi.yarin)),
    ),
    OzellikSatiri(
      ikon: LucideIcons300.calendar,
      ad: 'Başka zaman',
      onBas: () => unawaited(_zamanSor(g, erteleme: true)),
    ),
  ];

  Widget _icerik(Gorev g, DateTime an, HatirlatmaHali? hal) => Builder(
    builder: (context) {
      final r = context.mimRenkler;
      final bugun = Gun.an(an);
      final tarih = g.tarih;
      final bitis = g.tamamlanma;
      return CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MimBosluk.b5,
                  4,
                  MimBosluk.b3,
                  0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: MimBosluk.b2,
                  children: [
                    Expanded(
                      child: DuzAlan(
                        ad: 'Görevin adı',
                        denetleyici: _ad,
                        odak: _adOdagi,
                        stil: MimYazi.siradaki.copyWith(color: r.metin),
                        bosluk: const EdgeInsets.only(top: 6, bottom: 7),
                        // Başlık zaten büyük; 2 kat yazıda 48'de durur.
                        enCokKat: 1.6,
                        tekSatir: true,
                        onYaz: _yazildi,
                      ),
                    ),
                    GorevHalkasi(
                      durum: (bitis != null) != _halkaDegisiyor
                          ? HalkaDurumu.tamam
                          : hal != null
                          ? HalkaDurumu.bekliyor
                          : HalkaDurumu.bos,
                      boy: 32,
                      onBas: () => unawaited(
                        _uygula(
                          bitis == null
                              ? GorevEylemi.tamamla
                              : GorevEylemi.yenidenAc,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              DuzAlan(
                ad: 'Not',
                ipucu: 'Not ekle',
                enCokHarf: _enCokNot,
                denetleyici: _not,
                stil: MimYazi.govde.copyWith(color: r.metinIkincil),
                bosluk: const EdgeInsets.fromLTRB(
                  MimBosluk.b5,
                  4,
                  MimBosluk.b5,
                  MimBosluk.b5,
                ),
                onYaz: _yazildi,
              ),
              if (_karsi(g) case final karsi?
                  when g.kimde == Kimde.sendeVerildi)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MimBosluk.b3,
                    0,
                    MimBosluk.b3,
                    MimBosluk.b3,
                  ),
                  child: UyariSeridi(
                    ikon: LucideIcons300.userRound,
                    baslik: '$karsi bu işi sana verdi',
                    metin: 'Aldım dersen $karsi görür.',
                    dugme: 'Aldım',
                    onBas: () =>
                        unawaited(_yaz(() => _depo.aldim(widget.kimlik))),
                  ),
                ),
              if (hal != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MimBosluk.b3,
                    0,
                    MimBosluk.b3,
                    MimBosluk.b3,
                  ),
                  child: UyariSeridi(
                    baslik: '${saatinde(GunSaati.an(hal.son))} hatırlattı',
                    metin: switch (hal.sonraki) {
                      final s? =>
                        'Bir şey seçmezsen ${saatinde(GunSaati.an(s))} yeniden '
                            'hatırlatır.',
                      null when g.tekrar != null =>
                        'Bu seferin son hatırlatmasıydı. Yeni bir zaman '
                            'seçebilirsin.',
                      null =>
                        'Bu son hatırlatmaydı. Yeni bir zaman seçebilirsin.',
                    },
                  ),
                ),
              if (hal != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MimBosluk.b3,
                    0,
                    MimBosluk.b3,
                    MimBosluk.b3,
                  ),
                  child: AyarGrubu(satirlar: _erteleme(g, an)),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
                child: AyarGrubu(
                  satirlar: [
                    if (bitis != null)
                      OzellikSatiri(
                        ikon: LucideIcons300.check,
                        ad: 'Tamamlandı',
                        deger: cipZamani(
                          Gun.an(bitis),
                          GunSaati.an(bitis),
                          bugun: bugun,
                        ),
                        onBas: null,
                      ),
                    if (bitis == null && hal == null)
                      OzellikSatiri(
                        ikon: LucideIcons300.bell,
                        ad: 'Zaman',
                        deger: tarih == null
                            ? null
                            : cipZamani(tarih, g.saat, bugun: bugun),
                        bosDeger: 'Yok',
                        onBas: () => unawaited(_zamanSor(g)),
                      ),
                    if (bitis == null) _tekrar(g),
                    ..._duzen(g),
                  ],
                ),
              ),
            ],
          ),
          AltGorevler(
            key: _altlar,
            gorev: g.kimlik,
            altGorevler: g.altGorevler,
            ilerleme: g.ilerleme,
            duzenlenir: bitis == null,
          ),
          // Son satır, geri al çubuğu açıkken de altında kalmaz.
          SliverPadding(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.paddingOf(context).bottom +
                  MimBoyut.kontrol +
                  2 * MimBosluk.b3,
            ),
          ),
        ],
      );
    },
  );
}
