import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/yazma/presentation/hizli_ekleme.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/zaman_metni.dart';

/// Şimdi yapılacak tek iş ve günün geri kalanı.
class BugunEkrani extends ConsumerWidget {
  /// Ekranı kurar.
  const new({super.key});

  static const _ad = 'Bugün';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final an = ref.watch(anSaglayici);
    final tarih = uzunGun(Gun.an(an));
    final okunan = ref.watch(bugunSaglayici);
    final ozet = ref.watch(gunOzetiSaglayici).value;
    final liste = okunan.value;
    if (liste == null) {
      return okunan.hasError
          ? SekmeEkrani.hata(ad: _ad, alt: tarih)
          : SekmeEkrani(ad: _ad, alt: tarih, icerik: const []);
    }
    if (liste case (:final siradaki?, :final neden?, :final kalan)) {
      return SekmeEkrani(
        ad: _ad,
        alt: tarih,
        icerik: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              MimBosluk.b3,
              0,
              MimBosluk.b3,
              14,
            ),
            sliver: SliverToBoxAdapter(
              child: _Blok(gorev: siradaki, ust: _ust(siradaki, neden, an)),
            ),
          ),
          GorevDizisi(satirlar: _satirlar(kalan, an)),
        ],
      );
    }
    if (ozet == null) return SekmeEkrani(ad: _ad, alt: tarih, icerik: const []);
    return SekmeEkrani.bos(
      ad: _ad,
      alt: tarih,
      bos: ozet.ilk
          ? BosDurum(
              baslik: 'Aklındakini buraya bırak',
              // Hatırlatma ikinci dilimde gelir; metin o zaman tuvaldeki olur.
              metin: 'Zamanını da yazarsan günü gelince burada görürsün.',
              mim: true,
              eylem: FilledButton.icon(
                onPressed: () => unawaited(yazmaAlaniAc(context, ref)),
                icon: const Icon(LucideIcons300.plus, size: 20),
                label: const Text('İlk görevi yaz'),
              ),
            )
          : _bitti(ozet),
    );
  }
}

/// Bugüne açık iş kalmadığında. "Yarına bak" Yaklaşan ile gelir (dördüncü
/// dilim).
BosDurum _bitti(GunOzeti o) {
  final yarin = o.yarin > 0 ? 'Yarın ${o.yarin} iş var.' : null;
  if (o.biten == 0) {
    return BosDurum(
      baslik: 'Bugün için iş yok',
      metin: yarin ?? 'Yarın için de iş yok.',
    );
  }
  return BosDurum(
    baslik: 'Bugünlük bu kadar',
    metin: ['Bugün ${o.biten} iş bitti.', ?yarin].join(' '),
    tamam: true,
  );
}

/// İşin neden blokta olduğu.
String _ust(Gorev g, SiradakiNeden neden, DateTime an) {
  final bugun = Gun.an(an);
  final saat = g.saat;
  if (g.tarih!.compareTo(bugun) < 0) return gundenBeri(g.tarih!, bugun: bugun);
  if (saat == null) return 'Bugün, saatsiz';
  if (neden == SiradakiNeden.geciken) return 'Geciken, ${saat.metin}';
  final geldi = saat.saat * 60 + saat.dakika <= an.hour * 60 + an.minute;
  return '${geldi ? 'Şimdi' : 'Sıradaki'}, ${saat.metin}';
}

List<DiziSatiri> _satirlar(List<Gorev> kalan, DateTime an) {
  final bugun = Gun.an(an);
  final ilkSaatsiz = kalan.indexWhere(
    (g) => g.tarih == bugun && g.saat == null,
  );
  return [
    for (final (i, g) in kalan.indexed)
      (
        gorev: g,
        zaman: ilkSaatsiz >= 0 && i > ilkSaatsiz
            ? ''
            : satirZamani(g.tarih!, g.saat, bugun: bugun),
        geciken: gecikenMi(g, an),
      ),
  ];
}

/// Koyu blok ve üç düğmesi.
class _Blok extends ConsumerStatefulWidget {
  const new({required this.gorev, required this.ust});

  final Gorev gorev;
  final String ust;

  @override
  ConsumerState<_Blok> createState() => _BlokDurumu();
}

class _BlokDurumu extends ConsumerState<_Blok> {
  /// Çift dokunuşun ikincisi, bloğa yeni gelen işe değmesin.
  static const _kilitSuresi = Duration(milliseconds: 400);
  Timer? _kilit;

  @override
  void dispose() {
    _kilit?.cancel();
    super.dispose();
  }

  Future<void> _uygula(Gorev g, GorevEylemi eylem) async {
    setState(() {
      _kilit?.cancel();
      _kilit = Timer(_kilitSuresi, () => setState(() => _kilit = null));
    });
    await eylemUygula(
      context,
      depo: ref.read(gorevDeposuSaglayici),
      kimlik: g.kimlik,
      ad: g.ad,
      eylem: eylem,
      simdi: ref.read(saatSaglayici)(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gorev;
    void ertele(GorevEylemi eylem) =>
        unawaited(_uygula(g, eylem).then((_) {}, onError: hatayiBildir));
    return AbsorbPointer(
      absorbing: _kilit != null,
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : MimHareket.orta,
        switchInCurve: MimHareket.egri,
        switchOutCurve: MimHareket.egri,
        layoutBuilder: (simdiki, eskiler) => Stack(
          alignment: Alignment.topCenter,
          children: [...eskiler, ?simdiki],
        ),
        child: SiradakiIs(
          key: ValueKey(g.kimlik),
          ust: widget.ust,
          ad: g.ad,
          alt: g.etiketler.isEmpty
              ? null
              : [for (final e in g.etiketler) e.ad].join(', '),
          onTamamla: () => _uygula(g, GorevEylemi.tamamla),
          onBirSaat: () => ertele(GorevEylemi.birSaat),
          onYarin: () => ertele(GorevEylemi.yarin),
          onBas: () => gorevAc(context, g),
        ),
      ),
    );
  }
}
