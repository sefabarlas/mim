import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/gorev/presentation/zaman_sayfasi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/yazi_boyu.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Görev ekranını açar.
void gorevAc(BuildContext context, Gorev gorev) =>
    unawaited(context.push('/gorev/${gorev.kimlik}'));

/// Tek görevin adı, notu ve zamanı. Yazılanlar kendiliğinden kaydedilir.
class GorevEkrani extends ConsumerStatefulWidget {
  /// Ekranı kurar.
  const new({required this.kimlik, super.key});

  /// Görevin kimliği.
  final String kimlik;

  @override
  ConsumerState<GorevEkrani> createState() => _GorevEkraniDurumu();
}

class _GorevEkraniDurumu extends ConsumerState<GorevEkrani> {
  /// Yazma durunca kaydetmeden önce beklenen süre.
  static const _bekleme = Duration(milliseconds: 500);

  final _ad = TextEditingController();
  final _not = TextEditingController();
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
  bool _isliyor = false;
  bool _tamam = false;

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

  /// Eylemi yapar ve önceki ekrana döner; olmazsa ekran açık kalır.
  Future<void> _uygula(GorevEylemi eylem) async {
    if (_isliyor) return;
    setState(() {
      _isliyor = true;
      _tamam = eylem == GorevEylemi.tamamla;
    });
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
    if (oldu) {
      // Bu sırada geri dönüldüyse alttaki ekran kapanmasın.
      if (ModalRoute.isCurrentOf(context) ?? false) context.pop();
      return;
    }
    setState(() => _isliyor = _tamam = false);
  }

  Future<void> _zamanSor(Gorev g) async {
    FocusScope.of(context).unfocus();
    final zaman = await zamanSor(
      context,
      tarih: g.tarih,
      saat: g.saat,
      simdi: ref.read(saatSaglayici)(),
    );
    if (zaman == null) return;
    try {
      await _depo.guncelle(widget.kimlik, zaman: zaman);
    } on Object catch (hata, iz) {
      kaydedilemediGoster(_mesajlar);
      hatayiBildir(hata, iz);
    }
  }

  @override
  Widget build(BuildContext context) {
    final okunan = ref.watch(gorevSaglayici(widget.kimlik));
    if (okunan.value case final gelen?) {
      if (_gorev == null) {
        _ad.text = _sonAd = gelen.ad;
        _not.text = _sonNot = gelen.not ?? '';
      }
      _gorev = gelen;
    }
    final g = _gorev;
    final bugun = Gun.an(ref.watch(anSaglayici));
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _UstCubuk(
              onSil: g == null
                  ? null
                  : () => unawaited(_uygula(GorevEylemi.sil)),
            ),
            if (g != null)
              Expanded(child: _icerik(g, bugun))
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
          : _EylemCubugu(
              onYarina: g.tarih == bugun.ekle(1)
                  ? null
                  : () => unawaited(_uygula(GorevEylemi.yarin)),
              onTamamla: () => unawaited(_uygula(GorevEylemi.tamamla)),
            ),
    );
  }

  Widget _icerik(Gorev g, Gun bugun) => Builder(
    builder: (context) {
      final r = context.mimRenkler;
      final tarih = g.tarih;
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // Son satır, geri al çubuğu açıkken de altında kalmaz.
        padding: EdgeInsets.only(
          bottom:
              MediaQuery.paddingOf(context).bottom +
              MimBoyut.kontrol +
              2 * MimBosluk.b3,
        ),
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
                  child: _Alan(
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
                  durum: _tamam ? HalkaDurumu.tamam : HalkaDurumu.bos,
                  boy: 32,
                  onBas: () => unawaited(_uygula(GorevEylemi.tamamla)),
                ),
              ],
            ),
          ),
          _Alan(
            ad: 'Not',
            ipucu: 'Not ekle',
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
            child: _OzellikSatiri(
              ikon: LucideIcons300.bell,
              ad: 'Zaman',
              deger: tarih == null
                  ? null
                  : cipZamani(tarih, g.saat, bugun: bugun),
              onBas: () => unawaited(_zamanSor(g)),
            ),
          ),
        ],
      );
    },
  );
}

/// Geri ve sil düğmeleri.
class _UstCubuk extends StatelessWidget {
  const new({required this.onSil});

  final VoidCallback? onSil;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final stil = IconButton.styleFrom(
      backgroundColor: r.zeminYukseltilmis,
      foregroundColor: r.metin,
      fixedSize: const Size.square(MimBoyut.dokunmaMin),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MimBosluk.b4,
        vertical: MimBosluk.b1,
      ),
      child: SizedBox(
        height: MimBoyut.ustBar,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Geri',
              style: stil,
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(LucideIcons300.chevronLeft, size: 24),
            ),
            if (onSil != null)
              IconButton(
                tooltip: 'Görevi sil',
                style: stil,
                onPressed: onSil,
                icon: const Icon(LucideIcons300.trash2, size: 24),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kutusuz yazı alanı; düz metin gibi durur.
class _Alan extends StatelessWidget {
  const new({
    required this.ad,
    required this.denetleyici,
    required this.stil,
    required this.bosluk,
    required this.onYaz,
    this.odak,
    this.ipucu,
    this.enCokKat = double.infinity,
    this.tekSatir = false,
  });

  /// Ekran okuyucunun okuduğu ad.
  final String ad;
  final TextEditingController denetleyici;
  final TextStyle stil;
  final EdgeInsets bosluk;
  final ValueChanged<String> onYaz;
  final FocusNode? odak;
  final String? ipucu;
  final double enCokKat;

  /// Uzun metin alta iner ama satır sonu yazılamaz.
  final bool tekSatir;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: enCokKat,
    child: Semantics(
      label: ad,
      child: TextField(
        controller: denetleyici,
        focusNode: odak,
        maxLines: null,
        keyboardType: tekSatir ? TextInputType.text : TextInputType.multiline,
        textInputAction: tekSatir
            ? TextInputAction.done
            : TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          if (tekSatir)
            FilteringTextInputFormatter.deny(
              RegExp(r'\s*[\r\n]+\s*'),
              replacementString: ' ',
            ),
        ],
        style: stil,
        cursorColor: context.mimRenkler.odak,
        decoration: InputDecoration(
          isCollapsed: true,
          contentPadding: bosluk,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: ipucu,
          hintStyle: stil,
        ),
        onChanged: onYaz,
      ),
    ),
  );
}

/// Kart içinde bir özellik: ikon, ad ve sağda değeri.
class _OzellikSatiri extends StatelessWidget {
  const new({
    required this.ikon,
    required this.ad,
    required this.deger,
    required this.onBas,
  });

  final IconData ikon;
  final String ad;

  /// Boşsa "Yok" yazar.
  final String? deger;
  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final deger = this.deger;
    final adYazisi = Text(ad, style: MimYazi.govde.copyWith(color: r.metin));
    final degerYazisi = Text(
      deger ?? 'Yok',
      style: deger == null
          ? MimYazi.ikincil.copyWith(color: r.metinIkincil)
          : MimYazi.etiketKucuk.copyWith(
              color: r.metin,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
            ),
    );
    return Material(
      color: r.zeminYukseltilmis,
      borderRadius: BorderRadius.circular(MimKose.lg),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onBas,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MimBosluk.b4,
                vertical: MimBosluk.b2,
              ),
              child: Row(
                spacing: MimBosluk.b3,
                children: [
                  Icon(ikon, size: 22, color: r.metinIkincil),
                  if (context.yaziBuyuk)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [adYazisi, degerYazisi],
                      ),
                    )
                  else ...[
                    Expanded(child: adYazisi),
                    degerYazisi,
                  ],
                  Icon(LucideIcons300.chevronRight, size: 20, color: r.metin),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Altta yüzen "Yarına al" ve "Tamamla".
class _EylemCubugu extends StatelessWidget {
  const new({required this.onYarina, required this.onTamamla});

  /// Görev zaten yarınsa `null`.
  final VoidCallback? onYarina;
  final VoidCallback onTamamla;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    const bicim = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 56)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: MimBosluk.b3),
      ),
    );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: MimBosluk.b6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b3),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: r.zeminYukseltilmis,
            shape: StadiumBorder(side: BorderSide(color: r.cizgi)),
            shadows: context.mimGolge.lg,
          ),
          child: Padding(
            padding: const EdgeInsets.all(MimBosluk.b2),
            child: Row(
              spacing: MimBosluk.b2,
              children: [
                Expanded(
                  child: TextButton(
                    style: bicim,
                    onPressed: onYarina,
                    child: const Text('Yarına al'),
                  ),
                ),
                Expanded(
                  child: FilledButton.icon(
                    style: bicim,
                    onPressed: onTamamla,
                    // Büyük yazıda sözcüğe yer kalsın.
                    icon: context.yaziBuyuk
                        ? null
                        : const Icon(LucideIcons300.check, size: 20),
                    label: const Text('Tamamla'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
