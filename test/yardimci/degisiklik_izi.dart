import 'package:mim/features/gorev/data/veritabani.dart';

/// `degisiklik` tablosunda son bakıştan beri işaretlenenler.
///
/// Alan başına tek satır olduğu için satır saymak yetmez; zamanı ilerleyen
/// satır da yeniden yazılmıştır.
class DegisiklikIzi {
  new(this._vt);

  final Veritabani _vt;
  final _gorulen = <(String, String), int>{};

  /// Son bakıştan beri yazılanlar, "gorev ad" diye; [kayit] verilirse yalnız
  /// onunkiler. Silindi işareti "gorev silindi", canlandı "gorev canlandi".
  Future<Set<String>> yeni([String? kayit]) async {
    final yeni = <String>{};
    for (final d in await _vt.select(_vt.degisiklikler).get()) {
      if (kayit != null && d.kayit != kayit) continue;
      if (_gorulen[(d.kayit, d.alan)] == d.zaman) continue;
      _gorulen[(d.kayit, d.alan)] = d.zaman;
      yeni.add(
        '${d.tur} ${switch (d.silindi) {
          true => 'silindi',
          false => 'canlandi',
          null => d.alan,
        }}',
      );
    }
    return yeni;
  }
}
