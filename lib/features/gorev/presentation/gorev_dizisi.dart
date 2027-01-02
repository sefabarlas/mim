import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/gorev/presentation/kim_sayfasi.dart';
import 'package:mim/shared/bilesenler/bolum_basligi.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Kaydırılan görev listesi, varsa bölüm başlıklarıyla. Halka ve sağa kaydırma
/// tamamlar, sola kaydırma yarına alır; bitmiş görevde halka yeniden açar.
class GorevDizisi extends ConsumerStatefulWidget {
  /// Bölümleri kurar.
  const new({
    required this.bolumler,
    this.listeGizli = false,
    this.gizliEtiket,
    super.key,
  });

  /// Başlıksız tek listeyi kurar.
  new tek({required List<DiziSatiri> satirlar, super.key})
    : bolumler = [(ad: null, geciken: false, satirlar: satirlar)],
      listeGizli = false,
      gizliEtiket = null;

  /// Bölümler, gösterilecek sırayla.
  final List<Bolum> bolumler;

  /// Satırda liste adı yazmaz; ekran o listenindir.
  final bool listeGizli;

  /// Satırda yazmayan etiketin kimliği; ekran o etiketindir.
  final String? gizliEtiket;

  @override
  ConsumerState<GorevDizisi> createState() => _GorevDizisiDurumu();
}

/// Görevin eylemle değişen yanı.
typedef _Hal = (Gun?, GunSaati?, DateTime?);

class _GorevDizisiDurumu extends ConsumerState<GorevDizisi> {
  late final GorevDeposu _depo;

  /// Halkasına dokunulmuş, birazdan tamamlanacak veya açılacak görevler.
  final Map<String, ({Timer sayac, GorevEylemi eylem})> _bekleyen = {};

  /// Eylemi yapılmış ama veritabanından henüz yeni hâli gelmemiş görevler,
  /// eski hâlleriyle.
  final Map<String, _Hal> _gizli = {};

  /// Satırın kaçıncı kez geri geldiği. Kaydırılıp atılan satır aynı anahtarla
  /// yeniden çizilemez.
  final Map<String, int> _donus = {};

  static _Hal _hal(Gorev g) => (g.tarih, g.saat, g.tamamlanma);

  @override
  void initState() {
    super.initState();
    _depo = ref.read(gorevDeposuSaglayici);
  }

  @override
  void didUpdateWidget(GorevDizisi eski) {
    super.didUpdateWidget(eski);
    final gelen = {
      for (final b in widget.bolumler)
        for (final s in b.satirlar) s.gorev.kimlik: _hal(s.gorev),
    };
    // Yeni hâliyle gelen görev, başka bir bölümde de olsa yeniden görünür.
    _gizli.removeWhere((kimlik, eskiHal) {
      final yeniHal = gelen[kimlik];
      if (yeniHal == eskiHal) return false;
      if (yeniHal != null) _donduSay(kimlik);
      return true;
    });
  }

  @override
  void dispose() {
    // Liste kapansa da dokunulan görevin eylemi yapılır.
    for (final MapEntry(key: kimlik, value: b) in _bekleyen.entries) {
      b.sayac.cancel();
      final yapilan = b.eylem == GorevEylemi.yenidenAc
          ? _depo.yenidenAc(kimlik)
          : _depo.tamamla(kimlik);
      unawaited(yapilan.then((_) {}, onError: hatayiBildir));
    }
    super.dispose();
  }

  void _halka(Gorev g) => setState(() {
    final bekleyen = _bekleyen.remove(g.kimlik);
    if (bekleyen != null) return bekleyen.sayac.cancel();
    final eylem = g.tamamlanma == null
        ? GorevEylemi.tamamla
        : GorevEylemi.yenidenAc;
    _bekleyen[g.kimlik] = (
      sayac: Timer(
        MimHareket.tamamlananBekler,
        () => unawaited(_uygula(g, eylem)),
      ),
      eylem: eylem,
    );
  });

  Future<void> _uygula(Gorev g, GorevEylemi eylem) async {
    setState(() {
      _bekleyen.remove(g.kimlik)?.sayac.cancel();
      _gizli[g.kimlik] = _hal(g);
    });
    try {
      final oldu = await eylemUygula(
        context,
        depo: _depo,
        kimlik: g.kimlik,
        ad: g.ad,
        eylem: eylem,
        simdi: ref.read(saatSaglayici)(),
        geriAlinca: () => _goster(g.kimlik),
      );
      if (!oldu) _goster(g.kimlik);
    } on Object catch (hata, iz) {
      _goster(g.kimlik);
      hatayiBildir(hata, iz);
    }
  }

  void _goster(String kimlik) {
    if (!mounted) return;
    setState(() {
      _gizli.remove(kimlik);
      _donduSay(kimlik);
    });
  }

  void _donduSay(String kimlik) =>
      _donus.update(kimlik, (n) => n + 1, ifAbsent: () => 1);

  ValueKey<(String, int)> _anahtar(Gorev g) =>
      ValueKey((g.kimlik, _donus[g.kimlik] ?? 0));

  @override
  Widget build(BuildContext context) {
    final zemin = context.mimRenkler.zemin;
    final yarin = ref.watch(bugunkuGunSaglayici).ekle(1);
    final isaret = ref.watch(ortakIsaretiSaglayici);
    final karsi = ref.watch(karsiAdiSaglayici);
    return SliverMainAxisGroup(
      slivers: [
        for (final b in widget.bolumler)
          if ([
                for (final s in b.satirlar)
                  if (!_gizli.containsKey(s.gorev.kimlik)) s,
              ]
              case final satirlar when satirlar.isNotEmpty)
            SliverMainAxisGroup(
              key: ValueKey(b.ad),
              slivers: [
                if (b.ad case final ad?)
                  PinnedHeaderSliver(
                    child: ColoredBox(
                      color: zemin,
                      child: BolumBasligi(
                        ad: ad,
                        sayi: satirlar.length,
                        geciken: b.geciken,
                      ),
                    ),
                  ),
                SliverList.builder(
                  itemCount: satirlar.length,
                  findChildIndexCallback: (anahtar) {
                    final i = satirlar.indexWhere(
                      (s) => _anahtar(s.gorev) == anahtar,
                    );
                    return i < 0 ? null : i;
                  },
                  itemBuilder: (context, i) =>
                      _satir(satirlar[i], yarin, isaret, karsi),
                ),
              ],
            ),
      ],
    );
  }

  Widget _satir(DiziSatiri satir, Gun yarin, String? isaret, String? karsi) {
    final (:gorev, :zaman, :geciken, :bekliyor) = satir;
    final bitti = gorev.tamamlanma != null;
    final dokunuldu = _bekleyen.containsKey(gorev.kimlik);
    final yarinaAlinir = !bitti && gorev.tarih != yarin;
    return Dismissible(
      key: _anahtar(gorev),
      direction: switch (yarinaAlinir) {
        _ when bitti || dokunuldu => DismissDirection.none,
        true => DismissDirection.horizontal,
        false => DismissDirection.startToEnd,
      },
      background: const _KaydirmaZemini(
        ikon: LucideIcons300.check,
        hiza: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: const _KaydirmaZemini(
        ikon: LucideIcons300.sunrise,
        hiza: AlignmentDirectional.centerEnd,
      ),
      onDismissed: (yon) => unawaited(
        _uygula(
          gorev,
          yon == DismissDirection.startToEnd
              ? GorevEylemi.tamamla
              : GorevEylemi.yarin,
        ),
      ),
      child: GorevSatiri(
        ad: gorev.ad,
        zaman: zaman,
        geciken: geciken,
        durum: bitti != dokunuldu
            ? HalkaDurumu.tamam
            : bekliyor
            ? HalkaDurumu.bekliyor
            : HalkaDurumu.bos,
        tekrar: switch (gorev.tekrar) {
          final t? => tekrarMetni(t),
          null => null,
        },
        altGorev: gorev.ilerleme,
        oncelik: gorev.oncelik,
        liste: widget.listeGizli ? null : gorev.liste?.ad,
        ortak: gorev.liste?.ortak ?? false ? isaret : null,
        kim: switch (gorev.kimde) {
          final k? when !bitti && karsi != null => kimdeMetni(k, karsi),
          _ => null,
        },
        etiketler: [
          for (final e in gorev.etiketler)
            if (e.kimlik != widget.gizliEtiket) (ad: e.ad, renk: e.renk),
        ],
        onHalka: () => _halka(gorev),
        onBas: () => gorevAc(context, gorev),
        onYarina: yarinaAlinir
            ? () => unawaited(_uygula(gorev, GorevEylemi.yarin))
            : null,
      ),
    );
  }
}

/// Satır kayarken arkasında kalan, ne olacağını gösteren alan.
class _KaydirmaZemini extends StatelessWidget {
  const new({required this.ikon, required this.hiza});

  final IconData ikon;
  final AlignmentDirectional hiza;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return ColoredBox(
      color: r.zeminIkincil,
      child: Align(
        alignment: hiza,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MimBosluk.b5),
          child: Icon(ikon, size: 24, color: r.metin),
        ),
      ),
    );
  }
}
