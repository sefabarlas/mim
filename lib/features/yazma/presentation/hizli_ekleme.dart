import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/ayarlar/data/ayar_saglayicilari.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/presentation/etiket_sayfasi.dart';
import 'package:mim/features/gorev/presentation/liste_sayfasi.dart';
import 'package:mim/features/gorev/presentation/oncelik_sayfasi.dart';
import 'package:mim/features/gorev/presentation/tekrar_sayfasi.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/presentation/isaretli_denetleyici.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';
import 'package:mim/shared/bilesenler/bilgi_cipi.dart';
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
/// taslakta kalmaz.
Future<void> yazmaAlaniAc(
  BuildContext context,
  WidgetRef ref, {
  String? liste,
}) async {
  if (liste == null) return await _ac(context, ref, null);
  final denetim = ref.read(taslakSaglayici.notifier)..listeSec(liste);
  await _ac(context, ref, liste);
  denetim.bosKapandi();
}

Future<void> _ac(BuildContext context, WidgetRef ref, String? liste) async {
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
      builder: (_) => HizliEkleme(liste: liste),
    );
    if (secim == null || !context.mounted) return;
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
  }
}

/// Klavyenin üstünde yüzen yazma kartı. Elle seçim istenince türüyle kapanır.
class HizliEkleme extends ConsumerStatefulWidget {
  /// Kartı kurar.
  const new({this.liste, super.key});

  /// Ekranı açık olan liste; her yeni görev ona yazılır.
  final String? liste;

  @override
  ConsumerState<HizliEkleme> createState() => _HizliEklemeDurumu();
}

class _HizliEklemeDurumu extends ConsumerState<HizliEkleme> {
  final GlobalKey _alanKutusu = GlobalKey();
  final _kaydirma = ScrollController();
  late final IsaretliDenetleyici _metin = IsaretliDenetleyici(
    text: ref.read(taslakSaglayici).metin,
  );
  Offset _dokunulan = Offset.zero;

  @override
  void dispose() {
    _metin.dispose();
    _kaydirma.dispose();
    super.dispose();
  }

  TaslakDenetimi get _denetim => ref.read(taslakSaglayici.notifier);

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
    final cozum = taslak.cozumle(simdi, ref.watch(gunBolumleriSaglayici));
    // Silinmiş liste çip olmaz; görev de listesiz kaydedilir.
    final liste = ref
        .watch(listelerSaglayici)
        .value
        ?.where((o) => o.liste.kimlik == cozum.liste)
        .firstOrNull
        ?.liste
        .ad;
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
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 8),
                  child: _yazmaAlani(r),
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
                ),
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
                          children: _bilgiler(cozum, liste, Gun.an(simdi)),
                        ),
                      ),
                    ),
                  ),
                  _KaydetDugmesi(
                    onBas: cozum.ad.isEmpty ? null : () => unawaited(_kaydet()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _yazmaAlani(MimRenkler r) => Listener(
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
          autofocus: true,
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
            hintText: 'Aklında ne var?',
            hintStyle: MimYazi.yazma.copyWith(
              color: r.metinIkincil,
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
            ),
          ),
          onChanged: _denetim.metinYaz,
          onTap: _isareteDokun,
          // Kendi işimizi veriyoruz ki klavye açık kalsın.
          onEditingComplete: () => unawaited(_kaydet()),
        ),
      ),
    ),
  );

  Widget _cip({
    required IconData ikon,
    required String ad,
    required String kaldirAdi,
    required IsaretTuru tur,
    required VoidCallback onKaldir,
  }) => Padding(
    padding: const EdgeInsets.only(right: MimBosluk.b1),
    child: BilgiCipi(
      ikon: ikon,
      ad: ad,
      kaldirAdi: kaldirAdi,
      onBas: () => _sec(tur),
      onKaldir: onKaldir,
    ),
  );

  /// Verilen bilgiler çiptir ve öndedir; verilmeyenler arkada simge olur.
  List<Widget> _bilgiler(Cozum c, String? liste, Gun bugun) => [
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
        ikon: LucideIcons300.list,
        ad: liste,
        kaldirAdi: 'Listeyi kaldır',
        tur: IsaretTuru.liste,
        onKaldir: () => _denetim.listeSec(null),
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
    for (final (verilmedi, ikon, ad, tur) in [
      (c.tarih == null, LucideIcons300.calendar, 'Zaman seç', IsaretTuru.zaman),
      (liste == null, LucideIcons300.list, 'Liste seç', IsaretTuru.liste),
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

class _KaydetDugmesi extends StatelessWidget {
  const new({required this.onBas});

  final VoidCallback? onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Tooltip(
      message: 'Kaydet',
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
        icon: const Icon(
          LucideIcons300.arrowUp,
          size: 24,
          semanticLabel: 'Kaydet',
        ),
      ),
    );
  }
}
