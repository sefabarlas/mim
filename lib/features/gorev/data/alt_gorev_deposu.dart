import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/tasima.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/geri_alma.dart';

/// Alt görevleri yazar; okunmaları görevle birliktedir. Hepsi bitince ana görev
/// kendiliğinden tamamlanmaz.
class AltGorevDeposu extends Depo {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(super.vt, {required super.simdi, required super.kimlikUret});

  static const _tur = 'alt_gorev';

  /// Görevin sonuna ekler ve kimliğini verir. Ad boşsa veya görev yoksa
  /// eklemez.
  Future<String?> ekle(String gorev, String ad) => islem(() async {
    final temiz = ad.trim();
    final ana = await _gorev(gorev);
    if (temiz.isEmpty || ana == null) return null;
    final kayit = AltGorevKaydi(
      kimlik: kimlikUret(),
      gorev: ana,
      ad: temiz,
      sira: ((await _kardesler(ana)).lastOrNull?.sira ?? 0) + 1,
    );
    await vt.into(vt.altGorevler).insert(kayit);
    await kaydet(_tur, kayit.kimlik, ['gorev', 'ad', 'sira']);
    return kayit.kimlik;
  });

  /// Adını değiştirir; boş ad eskisini korur.
  Future<void> adlandir(String kimlik, String ad) => islem(() async {
    final eski = await _oku(kimlik);
    final temiz = ad.trim();
    if (eski == null || temiz.isEmpty || temiz == eski.ad) return;
    await vt.update(vt.altGorevler).replace(eski.copyWith(ad: temiz));
    await kaydet(_tur, eski.kimlik, ['ad']);
  });

  /// Bitti işaretini koyar veya kaldırır.
  Future<void> isaretle(String kimlik, {required bool tamam}) =>
      islem(() async {
        final eski = await _oku(kimlik);
        if (eski == null || (eski.tamamlanma != null) == tamam) return;
        await vt
            .update(vt.altGorevler)
            .replace(
              eski.copyWith(tamamlanma: Value(tamam ? simdi().toUtc() : null)),
            );
        await kaydet(_tur, eski.kimlik, ['tamamlanma']);
      });

  /// Görevin içinde [yer]. sıraya taşır; ilk yer sıfırdır.
  Future<void> tasi(String kimlik, int yer) => islem(() async {
    final a = await _oku(kimlik);
    if (a == null) return;
    final eski = await _kardesler(a.gorev);
    final yeni = [
      for (final k in eski)
        if (k.kimlik != a.kimlik) k,
    ]..insert(yer, a);
    for (final (i, k) in yeni.indexed) {
      final sira = eski[i].sira;
      if (k.sira == sira) continue;
      await vt.update(vt.altGorevler).replace(k.copyWith(sira: sira));
      await kaydet(_tur, k.kimlik, ['sira']);
    }
  });

  /// Siler; geri alınca yerine döner.
  Future<GeriAlma?> sil(String kimlik) => islem(() async {
    final eski = await _oku(kimlik);
    if (eski == null) return null;
    final yer = await vt.yeri(_tur, eski.kimlik);
    await (vt.delete(
      vt.altGorevler,
    )..where((a) => a.kimlik.equals(eski.kimlik))).go();
    await kaldirildi(_tur, eski.kimlik, yer: yer);
    return birKez(() async {
      // Başka telefon onu geri getirmiş veya görevi silmiş olabilir.
      final ana = await _gorev(eski.gorev);
      if (await _oku(eski.kimlik) != null || ana == null) return;
      await vt.into(vt.altGorevler).insert(eski.copyWith(gorev: ana));
      await kaydet(_tur, eski.kimlik, [
        'gorev',
        'ad',
        'sira',
        if (eski.tamamlanma != null) 'tamamlanma',
      ]);
    });
  });

  Future<AltGorevKaydi?> _oku(String kimlik) => vt.izleyerek(
    kimlik,
    (k) => (vt.select(
      vt.altGorevler,
    )..where((a) => a.kimlik.equals(k))).getSingleOrNull(),
  );

  Future<List<AltGorevKaydi>> _kardesler(String gorev) =>
      (vt.select(vt.altGorevler)
            ..where((a) => a.gorev.equals(gorev))
            ..orderBy([
              (a) => OrderingTerm.asc(a.sira),
              (a) => OrderingTerm.asc(a.kimlik),
            ]))
          .get();

  /// Görevin bugünkü kimliği; yoksa veya çöpteyse `null`.
  Future<String?> _gorev(String kimlik) async {
    final g = await gorevBul(kimlik);
    return g?.silinme == null ? g?.kimlik : null;
  }
}
