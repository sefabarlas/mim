import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/gorev/presentation/gorev_ekrani.dart';
import 'package:mim/features/gorev/presentation/gorev_eylemleri.dart';
import 'package:mim/shared/bilesenler/gorev_halkasi.dart';
import 'package:mim/shared/bilesenler/gorev_satiri.dart';
import 'package:mim/shared/tekrar/tekrar_metni.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Listedeki bir görev. `zaman` boşsa sütun boş kalır, `null` ise açılmaz.
/// `bekliyor`, hatırlatmanın yanıtlanmadığını söyler.
typedef DiziSatiri = ({
  Gorev gorev,
  String? zaman,
  bool geciken,
  bool bekliyor,
});

/// Kaydırılan görev listesi. Halka ve sağa kaydırma tamamlar, sola kaydırma
/// yarına alır.
class GorevDizisi extends ConsumerStatefulWidget {
  /// Listeyi kurar.
  const new({required this.satirlar, super.key});

  /// Görevler, gösterilecek sırayla.
  final List<DiziSatiri> satirlar;

  @override
  ConsumerState<GorevDizisi> createState() => _GorevDizisiDurumu();
}

class _GorevDizisiDurumu extends ConsumerState<GorevDizisi> {
  late final GorevDeposu _depo;

  /// Halkasına dokunulmuş, birazdan tamamlanacak görevler.
  final Map<String, Timer> _bitenler = {};

  /// Eylemi yapılmış ama veritabanından henüz yeni listesi gelmemiş görevler.
  final Set<String> _gizli = {};

  /// Satırın kaçıncı kez geri geldiği. Kaydırılıp atılan satır aynı anahtarla
  /// yeniden çizilemez.
  final Map<String, int> _donus = {};

  @override
  void initState() {
    super.initState();
    _depo = ref.read(gorevDeposuSaglayici);
  }

  @override
  void didUpdateWidget(GorevDizisi eski) {
    super.didUpdateWidget(eski);
    final gelen = {for (final s in widget.satirlar) s.gorev.kimlik};
    _gizli.removeWhere((k) => !gelen.contains(k));
  }

  @override
  void dispose() {
    // Liste kapansa da dokunulan görev tamamlanır.
    for (final MapEntry(key: kimlik, value: sayac) in _bitenler.entries) {
      sayac.cancel();
      unawaited(_depo.tamamla(kimlik).then((_) {}, onError: hatayiBildir));
    }
    super.dispose();
  }

  void _halka(Gorev g) => setState(() {
    final sayac = _bitenler.remove(g.kimlik);
    if (sayac != null) return sayac.cancel();
    _bitenler[g.kimlik] = Timer(
      MimHareket.tamamlananBekler,
      () => unawaited(_uygula(g, GorevEylemi.tamamla)),
    );
  });

  Future<void> _uygula(Gorev g, GorevEylemi eylem) async {
    setState(() {
      _bitenler.remove(g.kimlik)?.cancel();
      _gizli.add(g.kimlik);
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
      _donus.update(kimlik, (n) => n + 1, ifAbsent: () => 1);
    });
  }

  ValueKey<(String, int)> _anahtar(Gorev g) =>
      ValueKey((g.kimlik, _donus[g.kimlik] ?? 0));

  @override
  Widget build(BuildContext context) {
    final gorunen = [
      for (final s in widget.satirlar)
        if (!_gizli.contains(s.gorev.kimlik)) s,
    ];
    return SliverList.builder(
      itemCount: gorunen.length,
      findChildIndexCallback: (anahtar) {
        final i = gorunen.indexWhere((s) => _anahtar(s.gorev) == anahtar);
        return i < 0 ? null : i;
      },
      itemBuilder: (context, i) {
        final (:gorev, :zaman, :geciken, :bekliyor) = gorunen[i];
        final bitiyor = _bitenler.containsKey(gorev.kimlik);
        return Dismissible(
          key: _anahtar(gorev),
          direction: bitiyor
              ? DismissDirection.none
              : DismissDirection.horizontal,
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
            durum: bitiyor
                ? HalkaDurumu.tamam
                : bekliyor
                ? HalkaDurumu.bekliyor
                : HalkaDurumu.bos,
            tekrar: switch (gorev.tekrar) {
              final t? => tekrarMetni(t),
              null => null,
            },
            oncelik: gorev.oncelik,
            etiketler: [for (final e in gorev.etiketler) e.ad],
            onHalka: () => _halka(gorev),
            onBas: () => gorevAc(context, gorev),
            onYarina: () => unawaited(_uygula(gorev, GorevEylemi.yarin)),
          ),
        );
      },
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
