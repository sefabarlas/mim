import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';

/// Değişen alanları, veriyi yazan işlemin içinde işaretler. Alan başına tek
/// satır vardır; zamanı, telefonun saati geri alınsa da ilerler.
extension DegisiklikYazma on Batch {
  // Bekleyen sayısını ve eşitlemeyi izleyenler bununla öğrenir.
  static const _guncel = [TableUpdate('degisiklik')];

  /// Kaydın [sutunlar]ı değişti. Kayıt daha önce kalıcı silinmişse canlanır.
  void degisti(
    String tur,
    String kayit,
    Iterable<String> sutunlar,
    DateTime an,
  ) {
    final alanlar = {for (final s in sutunlar) esitlenenAlanlar[tur]![s]!};
    if (alanlar.isEmpty) return;
    // Sunucu silindiğini öğrenmemişse eski değerler orada durur. Canlanan
    // kaydın boş alanları da gider ki eskileri geri gelmesin.
    customStatement(
      'INSERT OR IGNORE INTO degisiklik (tur, kayit, alan, zaman, bekliyor) '
      'SELECT ?, kayit, a.value, max(?, zaman + 1), 1 '
      'FROM degisiklik, json_each(?) a '
      "WHERE kayit = ? AND alan = '$isaretAlani' AND silindi = 1",
      [
        tur,
        an.millisecondsSinceEpoch,
        jsonEncode({...esitlenenAlanlar[tur]!.values}.toList()),
        kayit,
      ],
    );
    for (final alan in alanlar) {
      customStatement(
        'INSERT INTO degisiklik (tur, kayit, alan, zaman, bekliyor) '
        'VALUES (?, ?, ?, ?, 1) ON CONFLICT (ortak, kayit, alan) DO UPDATE SET '
        'zaman = max(excluded.zaman, zaman + 1), bekliyor = 1, hazir = NULL',
        [tur, kayit, alan, an.millisecondsSinceEpoch],
        _guncel,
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
  ///
  /// [sureDoldu] çöpteki sürenin dolduğunu söyler; o zaman [an] çöpe atıldığı
  /// andır ve sonraki geri getirme işaretten yeni kalır.
  void kaldirildi(
    String tur,
    String kayit,
    DateTime an, {
    bool sureDoldu = false,
  }) {
    // İşaret, alanların hepsinden yenidir; yeniden açılan kayıt da ondan.
    customStatement(
      'INSERT OR REPLACE INTO degisiklik '
      '(tur, kayit, alan, zaman, bekliyor, silindi) '
      "SELECT ?, ?, '$isaretAlani', max(?, coalesce(max(zaman), 0) + 1), 1, 1 "
      'FROM degisiklik WHERE kayit = ?'
      "${sureDoldu ? " AND alan IN ('$isaretAlani', 'silinme')" : ''}",
      [tur, kayit, an.millisecondsSinceEpoch, kayit],
      _guncel,
    );
    customStatement(
      "DELETE FROM degisiklik WHERE kayit = ? AND alan <> '$isaretAlani'",
      [kayit],
    );
  }
}
