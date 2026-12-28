import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/geri_alma.dart';

/// Çöp kutusundaki görev; `kalan`, kalıcı silinmesine kalan gündür.
typedef Silinen = ({String kimlik, String ad, int kalan});

/// Silinen görevin çöp kutusunda kaldığı gün sayısı.
const copGunu = 30;

/// Çöp kutusu: silinen görevi gösterir, geri getirir, kalıcı siler.
class CopDeposu extends Depo {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(super.vt, {required super.simdi, required super.kimlikUret});

  /// [an]'da çöpte duranlar, son silinen üstte. Süresi dolan görünmez.
  Stream<List<Silinen>> cop(DateTime an) =>
      (vt.select(vt.gorevler)
            ..where((g) => g.silinme.isNotNull())
            ..orderBy([
              (g) => OrderingTerm.desc(g.silinme),
              (g) => OrderingTerm.desc(g.sira),
              (g) => OrderingTerm.desc(g.kimlik),
            ]))
          .watch()
          .map(
            (gorevler) => [
              for (final g in gorevler)
                if (_kalan(g, an) case final kalan when kalan > 0)
                  (kimlik: g.kimlik, ad: g.ad, kalan: kalan),
            ],
          );

  /// Görevi silinmeden önceki hâline döndürür. Bir serinin tek açık görevi
  /// olur: bu arada başkası açıldıysa dönen görev seriden ayrılır. Görev çöpte
  /// değilse `null` döner.
  Future<GeriAlma?> geriGetir(String kimlik) => islem(() async {
    final eski = await _copten(kimlik);
    if (eski == null) return null;
    final donen = eski.copyWith(silinme: const Value(null));
    final yeni = await _seridekiYeriDolu(donen) ? donen.tekrarsiz : donen;
    await gorevDegistir(eski, yeni);
    return birKez(() async {
      final simdiki = await _oku(kimlik);
      if (simdiki == yeni) await gorevDegistir(yeni, eski);
    });
  });

  /// Verilen görevleri kalıcı siler. Çöpte olmayan görev durur.
  Future<void> bosalt(Iterable<String> kimlikler) => islem(() async {
    for (final k in kimlikler) {
      if (await _copten(k) != null) await gorevKaldir(k);
    }
  });

  /// [copGunu] gündür çöpte duranları kalıcı siler.
  ///
  /// Kişinin değil sürenin silmesidir: anı, çöpe atıldığı andır. Görev bu
  /// arada başka telefonda geri getirildiyse geri getirme daha yenidir ve
  /// kazanır; yoksa uzun kapalı kalan telefon kullanılan işi silerdi.
  Future<void> suresiDolanlariSil() => islem(() async {
    final an = simdi();
    final silinenler = await (vt.select(
      vt.gorevler,
    )..where((g) => g.silinme.isNotNull())).get();
    for (final g in silinenler) {
      if (_kalan(g, an) == 0) await gorevKaldir(g.kimlik, an: g.silinme);
    }
  });

  /// Kalan gün, yukarı yuvarlanır; süresi dolanda sıfır.
  static int _kalan(GorevKaydi g, DateTime an) {
    final kalan = g.silinme!
        .add(const Duration(days: copGunu))
        .difference(an.toUtc());
    return (kalan.inMicroseconds / Duration.microsecondsPerDay).ceil().clamp(
      0,
      copGunu,
    );
  }

  Future<bool> _seridekiYeriDolu(GorevKaydi g) async {
    if (g.seri == null || g.tamamlanma != null) return false;
    final acik =
        await (vt.select(vt.gorevler)..where(
              (d) =>
                  d.seri.equals(g.seri!) &
                  d.kimlik.equals(g.kimlik).not() &
                  d.tamamlanma.isNull() &
                  d.silinme.isNull(),
            ))
            .get();
    return acik.isNotEmpty;
  }

  Future<GorevKaydi?> _copten(String kimlik) async {
    final g = await _oku(kimlik);
    return g?.silinme == null ? null : g;
  }

  Future<GorevKaydi?> _oku(String kimlik) => (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(kimlik))).getSingleOrNull();
}
