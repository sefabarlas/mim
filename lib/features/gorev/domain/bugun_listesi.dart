import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/hatirlatma/domain/hatirlatma_hali.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Bloktaki işin oraya gelme nedeni.
enum SiradakiNeden {
  /// Hatırlattı, yanıt bekliyor.
  bekliyor,

  /// Günü geçti veya saatinin üstünden bir saat geçti.
  geciken,

  /// Bugünün ilk saatli işi.
  saatli,

  /// Saatli iş yok; ilk saatsiz iş.
  saatsiz,
}

/// Bugün ekranı: bloktaki iş ve altındaki liste.
typedef BugunListesi = ({
  Gorev? siradaki,
  SiradakiNeden? neden,
  List<Gorev> kalan,
});

/// Bugün listesi boşken gösterilen bilgi: hiç görev yazılmamış mı (`ilk`),
/// bugün kaç iş bitti, yarın kaç iş var.
typedef GunOzeti = ({bool ilk, int biten, int yarin});

/// [an] için Bugün ekranını kurar. [gorevler], günü gelmiş açık görevlerdir ve
/// eklenme sırasındadır; eşitlikte bu sıra korunur.
///
/// Sıra: gecikenler eskiden yeniye, saatliler saate göre, saatsizler önceliğe
/// göre. Bloğa, varsa saati en eski olan yanıt bekleyen görev, yoksa ilk görev
/// gider ve listede yinelenmez.
BugunListesi bugunListesi(List<Gorev> gorevler, DateTime an) {
  final bugun = Gun.an(an);
  final sirali =
      [for (final (i, g) in gorevler.indexed) (g, _neden(g, bugun, an), i)]
        ..sort((a, b) {
          final (ga, na, ia) = a;
          final (gb, nb, ib) = b;
          final fark = [
            na.index.compareTo(nb.index),
            if (na == nb)
              ...switch (na) {
                SiradakiNeden.geciken => [
                  ga.tarih!.compareTo(gb.tarih!),
                  _dakika(ga).compareTo(_dakika(gb)),
                ],
                SiradakiNeden.bekliyor ||
                SiradakiNeden.saatli => [_dakika(ga).compareTo(_dakika(gb))],
                SiradakiNeden.saatsiz => [
                  gb.oncelik.index.compareTo(ga.oncelik.index),
                ],
              },
            ia.compareTo(ib),
          ];
          return fark.firstWhere((f) => f != 0, orElse: () => 0);
        });

  if (sirali.isEmpty) return (siradaki: null, neden: null, kalan: const []);
  final bekleyenler = [
    for (final (g, _, _) in sirali)
      if (bekleyenHal(g, an) case final hal?) (g, hal.gorevAni),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  final (siradaki, neden) = switch (bekleyenler) {
    [(final ilk, _), ...] => (ilk, SiradakiNeden.bekliyor),
    _ => (sirali.first.$1, sirali.first.$2),
  };
  return (
    siradaki: siradaki,
    neden: neden,
    kalan: [
      for (final (g, _, _) in sirali)
        if (g != siradaki) g,
    ],
  );
}

/// Görev [an] itibarıyla gecikmiş mi: günü geçti veya saatinin üstünden bir
/// saat geçti. Yanıt bekleyen görev daha gecikmiş sayılmaz.
bool gecikenMi(Gorev g, DateTime an) =>
    !yanitBekliyor(g, an) && _neden(g, Gun.an(an), an) == SiradakiNeden.geciken;

SiradakiNeden _neden(Gorev g, Gun bugun, DateTime an) {
  if (g.tarih!.compareTo(bugun) < 0) return SiradakiNeden.geciken;
  if (g.saat == null) return SiradakiNeden.saatsiz;
  final gecen = an.hour * 60 + an.minute - _dakika(g);
  return gecen >= 60 ? SiradakiNeden.geciken : SiradakiNeden.saatli;
}

/// Günün kaçıncı dakikası; saatsiz görev günün sonundadır.
int _dakika(Gorev g) => switch (g.saat) {
  null => 24 * 60,
  final s => s.saat * 60 + s.dakika,
};
