import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/etiket_sayfasi.dart';
import 'package:mim/features/gorev/presentation/kim_sayfasi.dart';
import 'package:mim/features/gorev/presentation/liste_sayfasi.dart';
import 'package:mim/features/gorev/presentation/oncelik_sayfasi.dart';
import 'package:mim/features/gorev/presentation/tekrar_sayfasi.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/ses/presentation/dinleme.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/isaretli_denetleyici.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/bilesenler/bilgi_cipi.dart';
import 'package:mim/shared/bilesenler/ortak_isareti.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Yazma alanını klavyeyle birlikte açar; alan kapanınca biter.
///
/// İki sayfa üst üste açılmaz: seçim istenince kart kapanır, seçimden sonra
/// taslağıyla geri gelir.
///
/// [liste] verilirse yazılan görevler o listeye gider; alan boş kapanınca liste
/// taslakta kalmaz. [sesle] ise klavye yerine mikrofonla açılır.
Future<void> yazmaAlaniAc(
  BuildContext context,
  WidgetRef ref, {
  String? liste,
  bool sesle = false,
}) async {
  if (liste == null) return await _ac(context, ref, null, sesle: sesle);
  final denetim = ref.read(taslakSaglayici.notifier)..listeSec(liste);
  await _ac(context, ref, liste, sesle: sesle);
  denetim.bosKapandi();
}

Future<void> _ac(
  BuildContext context,
  WidgetRef ref,
  String? liste, {
  required bool sesle,
}) async {
  final dinleme = ref.read(dinlemeSaglayici.notifier);
  var dinleyerek = sesle;
  while (true) {
    if (!context.mounted) return;
    final zemin = context.mimRenkler.zemin;
    final secim = await showModalBottomSheet<IsaretTuru>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      barrierLabel: 'Kapat',
      elevation: 0,
      backgroundColor: zemin.withValues(alpha: 0),
      // Arkadaki ekran solar, kararmaz.
      barrierColor: zemin.withValues(alpha: 0.78),
      builder: (_) => HizliEkleme(liste: liste, sesle: dinleyerek),
    );
    if (secim == null) return dinleme.kapandi();
    dinleyerek = false;
    dinleme.birak();
    if (!context.mounted) return;
    await _elleSec(context, ref, secim);
  }
}

Future<void> _elleSec(
  BuildContext context,
  WidgetRef ref,
  IsaretTuru tur,
) async {
  final denetim = ref.read(taslakSaglayici.notifier);
  final simdi = ref.read(saatSaglayici)();
  final c = ref
      .read(taslakSaglayici)
      .cozumle(simdi, ref.read(gunBolumleriSaglayici));
  // Aynısı seçilirse metindeki geçerli kalır; sonra düzeltilirse o izlenir.
  switch (tur) {
    case IsaretTuru.zaman:
      final z = await zamanSor(
        context,
        tarih: c.tarih,
        saat: c.saat,
        simdi: simdi,
      );
      if (z != null && z != (c.tarih, c.saat)) denetim.zamanSec(z.$1, z.$2);
    case IsaretTuru.tekrar:
      final t = await tekrarSor(
        context,
        secili: c.tekrar,
        gun: c.tarih ?? Gun.an(simdi),
      );
      if (t == null || t.tekrar == c.tekrar) return;
      if (t.tekrar case final tekrar?) {
        denetim.tekrarSec(tekrar);
      } else {
        denetim.tekrariKaldir();
      }
    case IsaretTuru.etiket:
      final e = await etiketSor(context, secili: c.etiketler);
      if (e != null) denetim.etiketleriSec(e);
    case IsaretTuru.oncelik:
      final o = await oncelikSor(context, secili: c.oncelik);
      if (o != null && o != c.oncelik) denetim.oncelikSec(o);
    case IsaretTuru.liste:
      final l = await listeSor(context, ref, secili: c.liste);
      if (l != null) denetim.listeSec(l.liste);
    case IsaretTuru.kim:
      final ad = ref.read(karsiAdiSaglayici);
      if (ad == null) return;
      final k = await kimSor(context, ad: ad, secili: c.kim);
      if (k != null) denetim.kimSec(k.kim);
  }
}

/// Klavyenin üstünde yüzen yazma kartı. Elle seçim istenince türüyle kapanır.
class HizliEkleme extends ConsumerStatefulWidget {
  /// Kartı kurar.
  const new({this.liste, this.sesle = false, super.key});

  /// Ekranı açık olan liste; her yeni görev ona yazılır.
  final String? liste;

  /// Açılınca dinlemeye başlasın mı.
  final bool sesle;

  @override
  ConsumerState<HizliEkleme> createState() => _HizliEklemeDurumu();
}

class _HizliEklemeDurumu extends ConsumerState<HizliEkleme> {
  final GlobalKey _alanKutusu = GlobalKey();
  final _kaydirma = ScrollController();
  final _odak = FocusNode();
  late final AppLifecycleListener _yasam;
  late final IsaretliDenetleyici _metin = IsaretliDenetleyici(
    text: ref.read(taslakSaglayici).metin,
  );
  Offset _dokunulan = Offset.zero;

  /// Söylenen metin okunurken klavye önünü kapatmasın. Açılışta bir kez karar
  /// verilir; sonradan değişse alan kendiliğinden odaklanırdı.
  late final bool _klavyeyle;

  @override
  void initState() {
    super.initState();
    final hal = ref.read(dinlemeSaglayici);
    _klavyeyle =
        !widget.sesle &&
        hal != DinlemeHali.dinliyor &&
        hal != DinlemeHali.bitti;
    // İzin sorusu da öne gelir ama Mim'i gizlemez; dinleme sürer.
    _yasam = AppLifecycleListener(
      onHide: _dinleme.birak,
      onShow: _dinleme.oneGelindi,
    );
    if (widget.sesle) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_sesleBasla()),
      );
    }
  }

  @override
  void dispose() {
    _yasam.dispose();
    _odak.dispose();
    _metin.dispose();
    _kaydirma.dispose();
    super.dispose();
  }

  TaslakDenetimi get _denetim => ref.read(taslakSaglayici.notifier);
  DinlemeDenetimi get _dinleme => ref.read(dinlemeSaglayici.notifier);

  Future<void> _sesleBasla() async {
    if (!mounted) return;
    if (!await _dinleme.sesleAc() && mounted) _odak.requestFocus();
  }

  /// Dinlerken klavye kapalıdır; dinlenemiyorsa yazılsın diye açılır.
  void _halDegisti(DinlemeHali? onceki, DinlemeHali hal) {
    switch (hal) {
      case DinlemeHali.dinliyor:
        _odak.unfocus();
      case DinlemeHali.izinYok ||
          DinlemeHali.paketYok ||
          DinlemeHali.hata ||
          DinlemeHali.taslakVar:
        _odak.requestFocus();
      case _:
    }
  }

  /// Söylenen, taslaktan alana gelir; yazılan zaten alandadır.
  void _metinGeldi(String metin) {
    if (metin == _metin.text) return;
    _metin.value = TextEditingValue(
      text: metin,
      selection: TextSelection.collapsed(offset: metin.length),
    );
  }

  /// Taslak hemen boşalır: ikinci dokunuş aynı görevi bir daha eklemez ve
  /// beklemeden yenisi yazılabilir.
  Future<void> _kaydet() async {
    final cozum = ref
        .read(taslakSaglayici)
        .cozumle(ref.read(saatSaglayici)(), ref.read(gunBolumleriSaglayici));
    if (cozum.ad.isEmpty) return;
    final denetim = _denetim;
    final depo = ref.read(gorevDeposuSaglayici);
    final eski = denetim.bosalt(liste: widget.liste);
    _metin.clear();
    _dinleme.elleYazildi();
    try {
      await depo.ekle(cozum);
    } on Object catch (e, iz) {
      denetim.geriKoy(eski);
      if (mounted) _metin.text = ref.read(taslakSaglayici).metin;
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: iz, library: 'mim'),
      );
      return;
    }
    if (cozum.saat == null || !mounted) return;
    final gezgin = Navigator.of(context);
    if (await kontrolGerekli(ref) && gezgin.mounted) {
      gezgin.pop();
      kontrolAc(gezgin.context);
    }
  }

  void _sec(IsaretTuru tur) => Navigator.pop(context, tur);

  RenderEditable? get _yazi {
    RenderEditable? bulunan;
    void ara(RenderObject n) {
      if (n is RenderEditable) {
        bulunan = n;
      } else if (bulunan == null) {
        n.visitChildren(ara);
      }
    }

    final kok = _alanKutusu.currentContext?.findRenderObject();
    if (kok != null) ara(kok);
    return bulunan;
  }

  /// İşaret grubunun satır satır yeri, yazı alanına göre.
  Iterable<Rect> _kutular(List<Isaret> grup) {
    final yazi = _yazi;
    final kok = _alanKutusu.currentContext?.findRenderObject();
    if (yazi == null || kok == null) return const [];
    final kayma = yazi.localToGlobal(Offset.zero, ancestor: kok);
    return yazi
        .getBoxesForSelection(
          TextSelection(
            baseOffset: grup.first.bas,
            extentOffset: grup.last.son,
          ),
        )
        .map((k) {
          final d = k.toRect().shift(kayma);
          return Rect.fromLTRB(
            d.left - 5,
            d.top - 1,
            d.right + 5,
            d.bottom + 1,
          );
        });
  }

  /// Dokunulan yer bir işaretse kapatır: bilgi kalkar, sözcük adda kalır.
  void _isareteDokun() {
    _dinleme.birak();
    for (final grup in _metin.gruplar) {
      if (_kutular(grup).any((k) => k.contains(_dokunulan))) {
        _denetim.isaretleriKapat(grup);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final simdi = ref.watch(saatSaglayici)();
    final taslak = ref.watch(taslakSaglayici);
    final hal = ref.watch(dinlemeSaglayici);
    final mesaj = _mesaj(hal);
    ref
      ..listen(dinlemeSaglayici, _halDegisti)
      ..listen(taslakSaglayici.select((t) => t.metin), (_, m) {
        _metinGeldi(m);
      });
    final dinliyor = hal == DinlemeHali.dinliyor;
    final cozum = taslak.cozumle(simdi, ref.watch(gunBolumleriSaglayici));
    // Silinmiş liste çip olmaz; görev de listesiz kaydedilir.
    final liste = ref
        .watch(listelerSaglayici)
        .value
        ?.where((o) => o.liste.kimlik == cozum.liste)
        .firstOrNull
        ?.liste;
    final karsi = liste?.ortak ?? false ? ref.watch(karsiAdiSaglayici) : null;
    _metin
      ..isaretler = cozum.isaretler
      ..isaretRengi = r.metinIsaret;
    final alt = max(
      MediaQuery.viewInsetsOf(context).bottom,
      MediaQuery.viewPaddingOf(context).bottom,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        MimBosluk.b2,
        MimBosluk.b2,
        MimBosluk.b2,
        alt + MimBosluk.b2,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(0, 20, 12, 12),
        decoration: BoxDecoration(
          color: r.zeminYukseltilmis,
          border: Border.all(color: r.cizgi),
          borderRadius: BorderRadius.circular(MimKose.xl),
          boxShadow: context.mimGolge.lg,
        ),
        child: LayoutBuilder(
          builder: (context, sinir) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: hal == DinlemeHali.bitti
                    ? Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 20, right: 48),
                            child: _yazmaAlani(r, dinliyor: dinliyor),
                          ),
                          Positioned(
                            top: MimBosluk.b3 - MimBosluk.b5,
                            right: 0,
                            child: _YenidenDugmesi(
                              onBas: () => unawaited(_dinleme.yeniden()),
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.only(left: 20, right: 8),
                        child: _yazmaAlani(r, dinliyor: dinliyor),
                      ),
              ),
              if (taslak.kaydedilemedi)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: MimBosluk.b2),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Kaydedilemedi. Yeniden dene.',
                      style: MimYazi.ikincil.copyWith(color: r.hata),
                    ),
                  ),
                )
              else if (mesaj != null)
                _Mesaj(
                  metin: mesaj.metin,
                  dugme: mesaj.dugme,
                  onBas: mesaj.is_,
                ),
              // Mesajın düğmesi boşluğu kendi dokunma alanıyla verir.
              if (taslak.kaydedilemedi || mesaj?.dugme == null)
                const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    // Büyük yazıda çipler yazma alanını kapatmaz, kayar.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: max(56, sinir.maxHeight * 0.45),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(left: 10),
                        child: Wrap(
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ..._bilgiler(
                              cozum,
                              liste,
                              Gun.an(simdi),
                              ortak: liste?.ortak ?? false
                                  ? ref.watch(ortakIsaretiSaglayici)
                                  : null,
                              karsi: karsi,
                            ),
                            if (dinliyor)
                              _SesDuzeyi(_dinleme.duzey)
                            else
                              ..._secenekler(cozum, liste, karsi),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (dinliyor)
                    _GonderDugmesi(
                      ikon: LucideIcons300.square,
                      ad: 'Dinlemeyi bitir',
                      onBas: () => unawaited(_dinleme.bitir()),
                    )
                  else if (taslak.metin.trim().isEmpty &&
                      ref.watch(mikrofonVarSaglayici))
                    _GonderDugmesi(
                      ikon: LucideIcons300.mic,
                      ad: 'Sesle ekle',
                      onBas: () => unawaited(_dinleme.basla()),
                    )
                  else
                    _GonderDugmesi(
                      ikon: LucideIcons300.arrowUp,
                      ad: 'Kaydet',
                      onBas: cozum.ad.isEmpty
                          ? null
                          : () => unawaited(_kaydet()),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Alanın altındaki tek cümle ve en çok bir iş.
  ({String metin, String? dugme, VoidCallback? is_})? _mesaj(DinlemeHali hal) =>
      switch (hal) {
        DinlemeHali.bos || DinlemeHali.dinliyor || DinlemeHali.bitti => null,
        DinlemeHali.duyulmadi => (
          metin: 'Bir şey duyulmadı. Yeniden söyle ya da yaz.',
          dugme: null,
          is_: null,
        ),
        DinlemeHali.izinYok => (
          metin: 'Sesle eklemek için mikrofon izni gerekir.',
          dugme: 'Ayarları aç',
          is_: _dinleme.ayarlariAc,
        ),
        DinlemeHali.paketYok => (
          metin:
              'Telefonunda Türkçe ses paketi yok. Bir kez indirince '
              'internetsiz çalışır.',
          dugme: 'Paketi indir',
          is_: () => unawaited(_dinleme.paketIndir()),
        ),
        DinlemeHali.paketIniyor => (
          metin: 'Türkçe ses paketi iniyor. Bu sırada yazarak ekleyebilirsin.',
          dugme: null,
          is_: null,
        ),
        DinlemeHali.paketInmedi => (
          metin: 'Paket inmedi.',
          dugme: 'Yeniden dene',
          is_: () => unawaited(_dinleme.paketIndir()),
        ),
        DinlemeHali.hata => (
          metin: 'Şu an dinlenemiyor. Yazarak ekleyebilirsin.',
          dugme: null,
          is_: null,
        ),
        DinlemeHali.taslakVar => (
          metin: 'Yarım kalan görevin duruyor.',
          dugme: null,
          is_: null,
        ),
      };

  Widget _yazmaAlani(MimRenkler r, {required bool dinliyor}) => Listener(
    onPointerDown: (e) {
      final kok = _alanKutusu.currentContext!.findRenderObject()! as RenderBox;
      _dokunulan = kok.globalToLocal(e.position);
    },
    child: CustomPaint(
      key: _alanKutusu,
      painter: IsaretZemini(
        kutular: () => _metin.gruplar.expand(_kutular),
        renk: r.zeminIsaret,
        kose: MimKose.sm,
        repaint: Listenable.merge([_metin, _kaydirma]),
      ),
      child: Semantics(
        label: 'Yeni görev',
        child: TextField(
          controller: _metin,
          scrollController: _kaydirma,
          focusNode: _odak,
          autofocus: _klavyeyle,
          minLines: 2,
          maxLines: null,
          keyboardType: TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.deny(
              RegExp(r'\s*[\r\n]+\s*'),
              replacementString: ' ',
            ),
          ],
          style: MimYazi.yazma.copyWith(color: r.metin),
          cursorColor: r.odak,
          cursorWidth: 2.5,
          decoration: InputDecoration(
            isCollapsed: true,
            contentPadding: EdgeInsets.zero,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            // Ekran okuyucu dinlerken konuşursa telefon onu yazar.
            hint: dinliyor
                ? ExcludeSemantics(child: _ipucu(r, 'Dinliyorum'))
                : _ipucu(r, 'Aklında ne var?'),
          ),
          onChanged: (metin) {
            _denetim.metinYaz(metin);
            _dinleme.elleYazildi();
          },
          onTap: _isareteDokun,
          // Kendi işimizi veriyoruz ki klavye açık kalsın.
          onEditingComplete: () => unawaited(_kaydet()),
        ),
      ),
    ),
  );

  Widget _ipucu(MimRenkler r, String metin) => Text(
    metin,
    style: MimYazi.yazma.copyWith(
      color: r.metinIkincil,
      fontWeight: FontWeight.w500,
      fontVariations: const [FontVariation('wght', 500)],
    ),
  );

  Widget _cip({
    required IconData ikon,
    required String ad,
    required String kaldirAdi,
    required IsaretTuru tur,
    required VoidCallback onKaldir,
    String? ikonAdi,
  }) => Padding(
    padding: const EdgeInsets.only(right: MimBosluk.b1),
    child: BilgiCipi(
      ikon: ikon,
      ikonAdi: ikonAdi,
      ad: ad,
      kaldirAdi: kaldirAdi,
      onBas: () => _sec(tur),
      onKaldir: onKaldir,
    ),
  );

  /// Verilen bilgiler çiptir ve öndedir.
  List<Widget> _bilgiler(
    Cozum c,
    Liste? liste,
    Gun bugun, {
    required String? ortak,
    required String? karsi,
  }) => [
    if (c.tarih case final tarih?)
      _cip(
        ikon: c.saat == null ? LucideIcons300.calendar : LucideIcons300.bell,
        ad: cipZamani(tarih, c.saat, bugun: bugun),
        kaldirAdi: 'Zamanı kaldır',
        tur: IsaretTuru.zaman,
        onKaldir: _denetim.zamaniKaldir,
      ),
    // Tekrar yokken simgesi de yoktur; yazılınca veya görev ekranından gelir.
    if (c.tekrar case final tekrar?)
      _cip(
        ikon: LucideIcons300.repeat,
        ad: tekrarMetni(tekrar),
        kaldirAdi: 'Tekrarı kaldır',
        tur: IsaretTuru.tekrar,
        onKaldir: _denetim.tekrariKaldir,
      ),
    if (liste != null)
      _cip(
        ikon: ortak == null ? LucideIcons300.list : OrtakIsareti.simge,
        ikonAdi: ortak,
        ad: liste.ad,
        kaldirAdi: 'Listeyi kaldır',
        tur: IsaretTuru.liste,
        onKaldir: () => _denetim.listeSec(null),
      ),
    if (c.kim case final kim? when karsi != null)
      _cip(
        ikon: LucideIcons300.userRound,
        ikonAdi: 'Kim yapacak',
        ad: kisiMetni(kim, karsi),
        kaldirAdi: 'Kişiyi kaldır',
        tur: IsaretTuru.kim,
        onKaldir: () => _denetim.kimSec(null),
      ),
    for (final e in c.etiketler)
      _cip(
        ikon: LucideIcons300.tag,
        ad: e,
        kaldirAdi: 'Etiketi kaldır: $e',
        tur: IsaretTuru.etiket,
        onKaldir: () => _denetim.etiketKaldir(e),
      ),
    if (c.oncelik != Oncelik.yok)
      _cip(
        ikon: LucideIcons300.flag,
        ad: c.oncelik.metin,
        kaldirAdi: 'Önceliği kaldır',
        tur: IsaretTuru.oncelik,
        onKaldir: () => _denetim.oncelikSec(Oncelik.yok),
      ),
  ];

  /// Verilmeyenler arkada simge olur.
  List<Widget> _secenekler(Cozum c, Liste? liste, String? karsi) => [
    for (final (verilmedi, ikon, ad, tur) in [
      (c.tarih == null, LucideIcons300.calendar, 'Zaman seç', IsaretTuru.zaman),
      (liste == null, LucideIcons300.list, 'Liste seç', IsaretTuru.liste),
      (
        karsi != null && c.kim == null,
        LucideIcons300.userRound,
        'Kim yapacak',
        IsaretTuru.kim,
      ),
      (
        c.etiketler.isEmpty,
        LucideIcons300.tag,
        'Etiket ekle',
        IsaretTuru.etiket,
      ),
      (
        c.oncelik == Oncelik.yok,
        LucideIcons300.flag,
        'Öncelik ver',
        IsaretTuru.oncelik,
      ),
    ])
      if (verilmedi)
        _SecenekDugmesi(ikon: ikon, ad: ad, onBas: () => _sec(tur)),
  ];
}

class _SecenekDugmesi extends StatelessWidget {
  const new({required this.ikon, required this.ad, required this.onBas});

  final IconData ikon;
  final String ad;
  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: ad,
    excludeFromSemantics: true,
    child: IconButton(
      // Dört simge ve bir zaman çipi tek satıra sığsın diye 44 geniştir.
      constraints: const BoxConstraints.tightFor(
        width: 44,
        height: MimBoyut.dokunmaMin,
      ),
      padding: EdgeInsets.zero,
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      onPressed: onBas,
      icon: Icon(
        ikon,
        size: 22,
        color: context.mimRenkler.metinIkincil,
        semanticLabel: ad,
      ),
    ),
  );
}

/// Alanın altındaki açıklama; bakılması gereken hâl değişince okunur.
class _Mesaj extends StatelessWidget {
  const new({required this.metin, required this.dugme, required this.onBas});

  final String metin;
  final String? dugme;
  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Padding(
      padding: const EdgeInsets.only(
        left: 20,
        right: MimBosluk.b2,
        top: MimBosluk.b2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              metin,
              style: MimYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ),
          if (dugme case final dugme?)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: r.metinMarka,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, MimBoyut.dokunmaMin),
                textStyle: MimYazi.ikincil.copyWith(
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 650)],
                  decoration: TextDecoration.underline,
                ),
              ),
              onPressed: onBas,
              child: Text(dugme),
            ),
        ],
      ),
    );
  }
}

/// Dinlerken simgelerin yerinde duran beş çizgi. Hareketi azalt açıksa durur.
class _SesDuzeyi extends StatelessWidget {
  const new(this.duzey);

  final ValueListenable<double> duzey;

  static const _boylar = [8.0, 18.0, 28.0, 14.0, 8.0];
  static const _enAz = 6.0;

  @override
  Widget build(BuildContext context) {
    final sabit = MediaQuery.disableAnimationsOf(context);
    final renk = context.mimRenkler.metinMarka;
    return SizedBox(
      height: MimBoyut.dokunmaMin,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
        child: ValueListenableBuilder(
          valueListenable: duzey,
          builder: (context, d, _) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              for (final boy in _boylar)
                AnimatedContainer(
                  duration: sabit
                      ? Duration.zero
                      : const Duration(milliseconds: 120),
                  width: 4,
                  height: sabit ? boy : _enAz + (boy - _enAz) * d,
                  decoration: BoxDecoration(
                    color: renk,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YenidenDugmesi extends StatelessWidget {
  const new({required this.onBas});

  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Yeniden söyle',
    excludeFromSemantics: true,
    child: IconButton(
      constraints: const BoxConstraints.tightFor(
        width: MimBoyut.dokunmaMin,
        height: MimBoyut.dokunmaMin,
      ),
      onPressed: onBas,
      icon: Icon(
        LucideIcons300.mic,
        size: 22,
        color: context.mimRenkler.metinIkincil,
        semanticLabel: 'Yeniden söyle',
      ),
    ),
  );
}

/// Kartın tek dolu düğmesi: Sesle ekle, Dinlemeyi bitir veya Kaydet.
class _GonderDugmesi extends StatelessWidget {
  const new({required this.ikon, required this.ad, required this.onBas});

  final IconData ikon;
  final String ad;
  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Tooltip(
      message: ad,
      excludeFromSemantics: true,
      child: IconButton(
        onPressed: onBas,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(MimBoyut.kontrol),
          backgroundColor: r.marka,
          foregroundColor: r.markaUstu,
          disabledBackgroundColor: r.zeminIkincil,
          disabledForegroundColor: r.metinDevreDisi,
        ),
        icon: Icon(ikon, size: 24, semanticLabel: ad),
      ),
    );
  }
}
