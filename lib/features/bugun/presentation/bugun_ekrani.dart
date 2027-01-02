import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/birlikte/presentation/birlikte_haberi.dart';
import 'package:mim/features/birlikte/presentation/birlikte_yazilari.dart';
import 'package:mim/features/bugun/presentation/ilk_ekran.dart';
import 'package:mim/features/bugun/presentation/widget_ipucu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/bolumler.dart';
import 'package:mim/features/gorev/domain/bugun_listesi.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_dizisi.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/features/hatirlatma/domain/izinler.dart';
import 'package:mim/features/hatirlatma/presentation/hatirlatma_kontrolu.dart';
import 'package:mim/features/hatirlatma/presentation/izin_saglayicilari.dart';
import 'package:mim/features/yedek/presentation/yedek_uyarisi.dart';
import 'package:mim/shared/bilesenler/bos_durum.dart';
import 'package:mim/shared/bilesenler/sekme_ekrani.dart';
import 'package:mim/shared/bilesenler/siradaki_is.dart';
import 'package:mim/shared/bilesenler/uyari_seridi.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';
import 'package:mim/shared/zaman/an_saglayici.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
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
    final eksik = ref.watch(uyariSaglayici);
    final uyari = switch (eksik) {
      final eksik? => _uyari(context, eksik),
      null when ref.watch(yedekUyarisiSaglayici) => const YedekUyarisi(),
      null => null,
    };
    final haber = switch (ref.watch(birlikteHaberiSaglayici)) {
      final h? => BirlikteHaberi(h),
      null => null,
    };
    if (liste == null) {
      return okunan.hasError
          ? SekmeEkrani.hata(ad: _ad, alt: tarih)
          : SekmeEkrani(ad: _ad, alt: tarih, icerik: const []);
    }
    if (liste case (:final siradaki?, :final neden?, :final kalan)) {
      return SekmeEkrani(
        ad: _ad,
        alt: tarih,
        uyari: uyari,
        icerik: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              MimBosluk.b3,
              0,
              MimBosluk.b3,
              14,
            ),
            sliver: SliverToBoxAdapter(
              child: _Blok(
                gorev: siradaki,
                ust: _ust(siradaki, neden, an),
                bekliyor: neden == SiradakiNeden.bekliyor,
              ),
            ),
          ),
          GorevDizisi.tek(satirlar: _satirlar(kalan, an)),
          // Aynı anda tek kutu; haber ipucundan önce gelir.
          if (haber ??
                  (ref.watch(widgetIpucuSaglayici) ? const WidgetIpucu() : null)
              case final kutu?)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                MimBosluk.b3,
                MimBosluk.b3,
                MimBosluk.b3,
                0,
              ),
              sliver: SliverToBoxAdapter(child: kutu),
            ),
        ],
      );
    }
    if (ozet == null) return SekmeEkrani(ad: _ad, alt: tarih, icerik: const []);
    return SekmeEkrani.bos(
      ad: _ad,
      alt: tarih,
      uyari: haber == null
          ? uyari
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MimBosluk.b2,
              children: [?uyari, haber],
            ),
      bos: ozet.ilk ? ilkEkran(context, ref, an) : _bitti(context, ozet),
    );
  }
}

/// Hatırlatmayı geciktiren veya durduran kapalı ayar.
Widget _uyari(BuildContext context, Izin eksik) {
  const gec = 'Hatırlatmalar geç gelebilir';
  const gelmez = 'Hatırlatmalar gelmeyebilir';
  final (ikon, baslik, metin) = switch (eksik) {
    Izin.bildirim => (
      LucideIcons300.bellOff,
      'Hatırlatmalar gelmiyor',
      'Bildirim izni kapalı. Telefon hatırlatmayı gösteremiyor.',
    ),
    Izin.alarm => (
      LucideIcons300.alarmClock,
      gec,
      'Alarm izni kapalı. Hatırlatmalar yaklaşık zamanda gelir.',
    ),
    Izin.pil => (
      LucideIcons300.batteryWarning,
      gec,
      'Pil kısıtlaması açık. Telefon hatırlatmayı durdurabilir.',
    ),
    Izin.otomatikBaslatma => (
      LucideIcons300.power,
      gelmez,
      'Otomatik başlatma kapalı. Telefon yeniden başlayınca durabilir.',
    ),
  };
  return UyariSeridi(
    ikon: ikon,
    baslik: baslik,
    metin: metin,
    dugme: 'Ayarı düzelt',
    onBas: () => kontrolAc(context),
  );
}

/// Bugüne açık iş kalmadığında.
BosDurum _bitti(BuildContext context, GunOzeti o) {
  final yarinaBak = o.yarin > 0
      ? FilledButton(
          onPressed: () => context.go('/yaklasan'),
          child: const Text('Yarına bak'),
        )
      : null;
  final yarin = o.yarin > 0 ? 'Yarın ${o.yarin} iş var.' : null;
  if (o.biten == 0) {
    return BosDurum(
      baslik: 'Bugün için iş yok',
      metin: yarin ?? 'Yarın için de iş yok.',
      eylem: yarinaBak,
    );
  }
  return BosDurum(
    baslik: 'Bugünlük bu kadar',
    metin: ['Bugün ${o.biten} iş bitti.', ?yarin].join(' '),
    tamam: true,
    eylem: yarinaBak,
  );
}

/// İşin neden blokta olduğu.
String _ust(Gorev g, SiradakiNeden neden, DateTime an) {
  final bugun = Gun.an(an);
  final saat = g.saat;
  if (neden == SiradakiNeden.bekliyor) {
    final son = hatirlatmaHali(g, an)!.son;
    return '${saatinde(GunSaati(son.hour, son.minute))} hatırlattı';
  }
  if (g.tarih!.compareTo(bugun) < 0) return gundenBeri(g.tarih!, bugun: bugun);
  if (saat == null) return 'Bugün, saatsiz';
  if (neden == SiradakiNeden.geciken) return 'Geciken, ${saat.metin}';
  final geldi = saat.saat * 60 + saat.dakika <= an.hour * 60 + an.minute;
  return '${geldi ? 'Şimdi' : 'Sıradaki'}, ${saat.metin}';
}

/// Adın altındaki bilgiler: "Her gün, 2/5, Ev, sağlık".
String? _alt(Gorev g) {
  final bilgiler = [
    if (g.tekrar case final t?) tekrarMetni(t),
    ?g.ilerleme,
    ?g.liste?.ad,
    for (final e in g.etiketler) e.ad,
  ];
  return bilgiler.isEmpty ? null : bilgiler.join(', ');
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
        bekliyor: yanitBekliyor(g, an),
      ),
  ];
}

/// Koyu blok ve üç düğmesi.
class _Blok extends ConsumerStatefulWidget {
  const new({required this.gorev, required this.ust, required this.bekliyor});

  final Gorev gorev;
  final String ust;

  /// Hatırlattı, yanıt bekliyor.
  final bool bekliyor;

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
          bekliyor: widget.bekliyor,
          ad: g.ad,
          alt: _alt(g),
          ortak: g.liste?.ortak ?? false
              ? ref.watch(ortakIsaretiSaglayici)
              : null,
          onTamamla: () => _uygula(g, GorevEylemi.tamamla),
          onBirSaat: () => ertele(GorevEylemi.birSaat),
          onYarin: () => ertele(GorevEylemi.yarin),
          onBas: () => gorevAc(context, g),
        ),
      ),
    );
  }
}
