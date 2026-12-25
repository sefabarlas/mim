import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/duz_alan.dart';
import 'package:mim/shared/bilesenler/geri_al.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Görev ekranının alt görevleri; kaydırılan ekranın bir dilimidir.
///
/// Halka işaretler, ada dokununca yerinde düzenlenir, uzun basıp sürükleyince
/// taşınır. Yazılan, alan kapanınca kendiliğinden kaydedilir.
class AltGorevler extends ConsumerStatefulWidget {
  /// Bölümü kurar.
  const new({
    required this.gorev,
    required this.altGorevler,
    required this.ilerleme,
    required this.duzenlenir,
    super.key,
  });

  /// Ana görevin kimliği.
  final String gorev;

  /// Alt görevler, sırasıyla.
  final List<AltGorev> altGorevler;

  /// Bitenlerin sayısı: "2/5".
  final String? ilerleme;

  /// Bitmiş görevde yalnız okunur.
  final bool duzenlenir;

  @override
  ConsumerState<AltGorevler> createState() => AltGorevlerDurumu();
}

/// Bir anda tek alan açıktır: ya bir satırın adı ya yeni satır.
class AltGorevlerDurumu extends ConsumerState<AltGorevler> {
  final _metin = TextEditingController();
  final _odak = FocusNode();
  final GlobalKey _alan = GlobalKey();
  late final AltGorevDeposu _depo;
  late ScaffoldMessengerState _mesajlar;
  late void Function(String, Future<void> Function()) _geriAlGoster;

  /// Ekrandaki sıra; bırakılan satır, kaydı beklemeden yerinde durur.
  late List<AltGorev> _satirlar = widget.altGorevler;

  /// Adı düzenlenen alt görev.
  AltGorev? _acik;

  /// Yeni alt görev mi yazılıyor.
  bool _ekliyor = false;

  @override
  void initState() {
    super.initState();
    _depo = ref.read(altGorevDeposuSaglayici);
    _odak.addListener(_odakDegisti);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mesajlar = ScaffoldMessenger.of(context);
    _geriAlGoster = geriAlHazirla(context);
  }

  @override
  void didUpdateWidget(AltGorevler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.altGorevler == widget.altGorevler) return;
    _satirlar = widget.altGorevler;
    // Yeni satır alanı aşağı iter; yazılan yer görünür kalsın.
    if (_ekliyor) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_alan.currentContext case final alan? when mounted) {
          Scrollable.ensureVisible(alan, alignment: 0.5);
        }
      });
    }
  }

  @override
  void dispose() {
    unawaited(kaydet());
    _odak
      ..removeListener(_odakDegisti)
      ..dispose();
    _metin.dispose();
    super.dispose();
  }

  void _odakDegisti() {
    if (!_odak.hasFocus) unawaited(_kapat());
  }

  /// Açık alanda yazılanı kaydeder; kaydedilemezse söyler ve `false` döner.
  Future<bool> kaydet() async {
    final ad = _metin.text.trim();
    final acik = _acik;
    if (acik != null) {
      // Boş ad ancak alan kapanınca siler.
      if (ad.isEmpty || ad == acik.ad) return true;
      if (!await _yaz(() => _depo.adlandir(acik.kimlik, ad))) return false;
      if (_acik == acik) {
        _acik = AltGorev(kimlik: acik.kimlik, ad: ad, tamam: acik.tamam);
      }
      return true;
    }
    if (!_ekliyor || ad.isEmpty) return true;
    // Hemen boşalır ki ikinci Enter aynısını eklemesin.
    if (mounted) _metin.clear();
    final oldu = await _yaz(() => _depo.ekle(widget.gorev, ad));
    if (!oldu && mounted) {
      setState(() {
        _ekliyor = true;
        _acik = null;
      });
      _metin.text = ad;
    }
    return oldu;
  }

  Future<bool> _yaz(Future<void> Function() yaz) async {
    try {
      await yaz();
      return true;
    } on Object catch (hata, iz) {
      kaydedilemediGoster(_mesajlar);
      hatayiBildir(hata, iz);
      return false;
    }
  }

  /// Alanı kapatır; adı boşaltılan alt görev silinir.
  Future<void> _kapat() async {
    final acik = _acik;
    if (acik != null && _metin.text.trim().isEmpty) return await _sil(acik);
    if (!await kaydet() || !mounted) return;
    // Bu sırada başka satır açıldıysa o kalır.
    if (_acik?.kimlik != acik?.kimlik || _odak.hasFocus) return;
    setState(() {
      _acik = null;
      _ekliyor = false;
    });
  }

  Future<void> _duzenle(AltGorev a) async {
    if (!await _birak() || !mounted) return;
    setState(() {
      _acik = a;
      _ekliyor = false;
      _metin.text = a.ad;
    });
    _odak.requestFocus();
  }

  Future<void> _yeniAc() async {
    if (!await _birak() || !mounted) return;
    setState(() {
      _acik = null;
      _ekliyor = true;
      _metin.clear();
    });
    _odak.requestFocus();
  }

  /// Başka satır açılmadan önce açık olanı bitirir.
  Future<bool> _birak() async {
    final acik = _acik;
    if (acik != null && _metin.text.trim().isEmpty) {
      await _sil(acik);
      return true;
    }
    return await kaydet();
  }

  Future<void> _enter() async {
    if (_ekliyor && _metin.text.trim().isNotEmpty) {
      await kaydet();
    } else {
      _odak.unfocus();
    }
  }

  Future<void> _sil(AltGorev a) async {
    if (_acik?.kimlik == a.kimlik) {
      setState(() => _acik = null);
      _odak.unfocus();
    }
    await _yaz(() async {
      final geriAl = await _depo.sil(a.kimlik);
      if (geriAl == null) return;
      _geriAlGoster('Silindi: ${a.ad}', () async {
        await _yaz(geriAl);
      });
    });
  }

  void _tasi(int eski, int yeni) {
    final a = _satirlar[eski];
    setState(() {
      _satirlar = [..._satirlar]
        ..removeAt(eski)
        ..insert(yeni, a);
    });
    unawaited(
      _yaz(() => _depo.tasi(a.kimlik, yeni)).then((oldu) {
        if (!oldu && mounted) setState(() => _satirlar = widget.altGorevler);
      }),
    );
  }

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverToBoxAdapter(
        child: _satirlar.isEmpty
            ? const SizedBox(height: MimBosluk.b2)
            : BolumBasligi(ad: 'Alt görevler', ilerleme: widget.ilerleme),
      ),
      SliverReorderableList(
        itemCount: _satirlar.length,
        onReorderStart: (_) => unawaited(HapticFeedback.mediumImpact()),
        onReorderItem: _tasi,
        proxyDecorator: (satir, _, _) => Material(
          color: context.mimRenkler.zeminYukseltilmis,
          borderRadius: BorderRadius.circular(MimKose.md),
          child: satir,
        ),
        itemBuilder: (_, i) {
          final a = _satirlar[i];
          return ReorderableDelayedDragStartListener(
            key: ValueKey(a.kimlik),
            index: i,
            enabled: widget.duzenlenir && _acik == null,
            child: _satir(a),
          );
        },
      ),
      if (widget.duzenlenir) SliverToBoxAdapter(child: _ekleme()),
    ],
  );

  Widget _satir(AltGorev a) {
    final r = context.mimRenkler;
    final acik = widget.duzenlenir && _acik?.kimlik == a.kimlik;
    final stil = MimYazi.govde.copyWith(
      color: a.tamam && !acik ? r.metinIkincil : r.metin,
      decoration: a.tamam && !acik ? TextDecoration.lineThrough : null,
    );
    const bosluk = EdgeInsets.fromLTRB(MimBosluk.b5, 12, MimBosluk.b2, 12);
    return Padding(
      padding: const EdgeInsets.only(right: MimBosluk.b2),
      child: Row(
        children: [
          Expanded(
            child: acik
                ? DuzAlan(
                    key: _alan,
                    ad: 'Alt görevin adı',
                    denetleyici: _metin,
                    odak: _odak,
                    stil: stil,
                    bosluk: bosluk,
                    tekSatir: true,
                    onBitti: () => unawaited(_enter()),
                  )
                : InkWell(
                    onTap: widget.duzenlenir
                        ? () => unawaited(_duzenle(a))
                        : null,
                    child: Padding(
                      padding: bosluk,
                      child: Text(a.ad, style: stil),
                    ),
                  ),
          ),
          if (acik)
            IconButton(
              tooltip: 'Alt görevi sil',
              constraints: const BoxConstraints.tightFor(
                width: MimBoyut.dokunmaMin,
                height: MimBoyut.dokunmaMin,
              ),
              onPressed: () => unawaited(_sil(a)),
              icon: Icon(LucideIcons300.x, size: 20, color: r.metinIkincil),
            )
          else
            GorevHalkasi(
              durum: a.tamam ? HalkaDurumu.tamam : HalkaDurumu.bos,
              boy: 20,
              onBas: widget.duzenlenir
                  ? () => unawaited(
                      _yaz(() => _depo.isaretle(a.kimlik, tamam: !a.tamam)),
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  Widget _ekleme() {
    final r = context.mimRenkler;
    final arti = Icon(LucideIcons300.plus, size: 20, color: r.metinMarka);
    const bosluk = EdgeInsets.symmetric(vertical: 12);
    if (_ekliyor) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b5),
        child: Row(
          spacing: MimBosluk.b2,
          children: [
            arti,
            Expanded(
              child: DuzAlan(
                key: _alan,
                ad: 'Yeni alt görev',
                ipucu: 'Alt görevin adı',
                denetleyici: _metin,
                odak: _odak,
                stil: MimYazi.govde.copyWith(color: r.metin),
                bosluk: bosluk,
                tekSatir: true,
                onBitti: () => unawaited(_enter()),
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => unawaited(_yeniAc()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b5),
          child: Row(
            spacing: MimBosluk.b2,
            children: [
              arti,
              Expanded(
                child: Padding(
                  padding: bosluk,
                  child: Text(
                    'Alt görev ekle',
                    style: MimYazi.govde.copyWith(
                      color: r.metinMarka,
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
