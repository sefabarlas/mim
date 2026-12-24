import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mim/shared/bilesenler/ekle_dugmesi.dart';
import 'package:mim/shared/tema/mim_theme.dart';

/// Ana sekmeler.
enum Sekme {
  /// Bugün ekranı.
  bugun('Bugün', LucideIcons300.sun),

  /// Gelen kutusu.
  gelen('Gelen', LucideIcons300.inbox),

  /// Yaklaşan görevler.
  yaklasan('Yaklaşan', LucideIcons300.calendarDays),

  /// Listeler.
  listeler('Listeler', LucideIcons300.list);

  new(this.ad, this.ikon);

  /// Çubukta yazan ad.
  final String ad;

  /// Çubuktaki ikon.
  final IconData ikon;
}

/// Yüzen sekme çubuğu ve + düğmesi.
///
/// `Scaffold(extendBody: true, bottomNavigationBar: …)` içinde kullanılır.
class SekmeCubugu extends StatelessWidget {
  /// Çubuğu kurar.
  const new({
    required this.secili,
    required this.onSec,
    required this.onEkle,
    this.gelenSayisi = 0,
    this.sekmeler = Sekme.values,
    super.key,
  });

  /// [sekmeler] içindeki seçili sıra.
  final int secili;

  /// Sekmeye dokununca sırasıyla çalışır; seçili sekmede de çalışır.
  final ValueChanged<int> onSec;

  /// Gelen kutusu rozetindeki sayı; sıfırsa rozet görünmez.
  final int gelenSayisi;

  /// + düğmesine dokununca çalışır.
  final VoidCallback onEkle;

  /// Gösterilen sekmeler.
  final List<Sekme> sekmeler;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      // Çubuğun yüksekliği sabittir; yazısı büyümez.
      child: MediaQuery.withNoTextScaling(
        child: Container(
          height: MimBoyut.sekmeCubugu,
          padding: const EdgeInsets.only(left: 9, right: 7),
          decoration: BoxDecoration(
            color: r.zeminYukseltilmis,
            border: Border.all(color: r.cizgi),
            borderRadius: BorderRadius.circular(MimKose.tam),
            boxShadow: context.mimGolge.lg,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Row(
              spacing: 6,
              children: [
                for (final (i, sekme) in sekmeler.indexed)
                  Expanded(
                    child: _SekmeDugmesi(
                      sekme: sekme,
                      secili: i == secili,
                      sayi: sekme == Sekme.gelen ? gelenSayisi : 0,
                      onBas: () => onSec(i),
                    ),
                  ),
                EkleDugmesi(onBas: onEkle, golgeli: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SekmeDugmesi extends StatelessWidget {
  const new({
    required this.sekme,
    required this.secili,
    required this.sayi,
    required this.onBas,
  });

  final Sekme sekme;
  final bool secili;
  final int sayi;
  final VoidCallback onBas;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    final renk = secili ? r.metin : r.metinIkincil;
    return Semantics(
      container: true,
      button: true,
      selected: secili,
      label: sayi > 0 ? '${sekme.ad}, $sayi görev' : sekme.ad,
      onTap: onBas,
      excludeSemantics: true,
      child: InkWell(
        onTap: onBas,
        borderRadius: BorderRadius.circular(MimKose.tam),
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(sekme.ikon, size: 24, color: renk),
                  if (sayi > 0)
                    Positioned(left: 17, top: -5.5, child: _Rozet(sayi: sayi)),
                ],
              ),
              Text(
                sekme.ad,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: MimYazi.aciklama.copyWith(
                  color: renk,
                  fontWeight: secili ? FontWeight.w700 : null,
                  fontVariations: secili
                      ? const [FontVariation('wght', 700)]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rozet extends StatelessWidget {
  const new({required this.sayi});

  final int sayi;

  @override
  Widget build(BuildContext context) {
    final r = context.mimRenkler;
    return Container(
      height: 18,
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: r.isaret,
        borderRadius: BorderRadius.circular(MimKose.tam),
      ),
      child: Text(
        '$sayi',
        textAlign: TextAlign.center,
        style: MimYazi.rozet.copyWith(color: r.isaretUstu),
      ),
    );
  }
}
