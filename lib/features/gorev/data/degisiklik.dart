import 'package:drift/drift.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';

/// Değişen alanları, veriyi yazan işlemin içinde işaretler. Alan başına tek
/// satır vardır; zamanı, telefonun saati geri alınsa da ilerler.
extension DegisiklikYazma on Batch {
  /// Kaydın [sutunlar]ı değişti. Kayıt daha önce kalıcı silinmişse canlanır.
  void degisti(
    String tur,
    String kayit,
    Iterable<String> sutunlar,
    DateTime an,
  ) {
    final alanlar = {for (final s in sutunlar) esitlenenAlanlar[tur]![s]!};
    if (alanlar.isEmpty) return;
    for (final alan in alanlar) {
      customStatement(
        'INSERT INTO degisiklik (tur, kayit, alan, zaman, bekliyor) '
        'VALUES (?, ?, ?, ?, 1) ON CONFLICT (kayit, alan) DO UPDATE SET '
        'zaman = max(excluded.zaman, zaman + 1), bekliyor = 1, hazir = NULL',
        [tur, kayit, alan, an.millisecondsSinceEpoch],
      );
    }
    customStatement(
      'UPDATE degisiklik SET tur = ?, silindi = 0, bekliyor = 1, '
      'zaman = max(?, zaman + 1) '
      "WHERE kayit = ? AND alan = '$isaretAlani' AND silindi = 1",
      [tur, an.millisecondsSinceEpoch, kayit],
    );
  }

  /// Kayıt kalıcı silindi; ondan yalnız silindi işareti kalır.
  void kaldirildi(String tur, String kayit, DateTime an) {
    customStatement(
      'INSERT INTO degisiklik (tur, kayit, alan, zaman, bekliyor, silindi) '
      "VALUES (?, ?, '$isaretAlani', ?, 1, 1) "
      'ON CONFLICT (kayit, alan) DO UPDATE SET '
      'zaman = max(excluded.zaman, zaman + 1), bekliyor = 1, silindi = 1',
      [tur, kayit, an.millisecondsSinceEpoch],
    );
    customStatement(
      "DELETE FROM degisiklik WHERE kayit = ? AND alan <> '$isaretAlani'",
      [kayit],
    );
  }
}
