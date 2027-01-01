import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';

/// Kaydın `degisiklik` tablosundaki yeri.
typedef KayitYeri = ({Yer yer, String tur, String kimlik});

/// Değişen alanları, veriyi yazan işlemin içinde işaretler. Alan başına tek
/// satır vardır; zamanı, telefonun saati geri alınsa da ilerler.
extension DegisiklikYazma on Batch {
  // Bekleyen sayısını ve eşitlemeyi izleyenler bununla öğrenir.
  static const _guncel = [TableUpdate('degisiklik')];

  /// Kaydın [sutunlar]ı değişti. Kayıt daha önce kalıcı silinmişse canlanır.
  void degisti(
    Yer yer,
    String tur,
    String kayit,
    Iterable<String> sutunlar,
    DateTime an,
  ) {
    final bilinen = yer.alanlar(tur);
    final alanlar = {for (final s in sutunlar) bilinen[s]!};
    if (alanlar.isEmpty) return;
    // Sunucu silindiğini öğrenmemişse eski değerler orada durur. Canlanan
    // kaydın boş alanları da gider ki eskileri geri gelmesin.
    customStatement(
      'INSERT INTO degisiklik (ortak, tur, kayit, alan, zaman, bekliyor) '
      'SELECT ortak, ?, kayit, a.value, max(?, zaman + 1), 1 '
      'FROM degisiklik, json_each(?) a '
      "WHERE ortak = ? AND kayit = ? AND alan = '$isaretAlani' "
      'AND silindi = 1 '
      // Öbür telefonda kalkmış, burada duran kaydın değerleri de sunucudan
      // gitmiştir; zamanlarıyla yeniden gider.
      'ON CONFLICT (ortak, kayit, alan) DO UPDATE SET '
      'bekliyor = 1, hazir = NULL',
      [
        tur,
        an.millisecondsSinceEpoch,
        jsonEncode({...bilinen.values}.toList()),
        yer.index,
        kayit,
      ],
    );
    for (final alan in alanlar) {
      customStatement(
        'INSERT INTO degisiklik (ortak, tur, kayit, alan, zaman, bekliyor) '
        'VALUES (?, ?, ?, ?, ?, 1) $_yenile',
        [yer.index, tur, kayit, alan, an.millisecondsSinceEpoch],
        _guncel,
      );
    }
    _canlandir(yer, tur, kayit, an);
  }

  /// Kayıt kalıcı silindi; ondan yalnız silindi işareti kalır.
  ///
  /// [sureDoldu] çöpteki sürenin dolduğunu söyler; o zaman [an] çöpe atıldığı
  /// andır ve sonraki geri getirme işaretten yeni kalır.
  void kaldirildi(
    Yer yer,
    String tur,
    String kayit,
    DateTime an, {
    bool sureDoldu = false,
  }) {
    // İşaret, alanların hepsinden yenidir; yeniden açılan kayıt da ondan.
    customStatement(
      'INSERT OR REPLACE INTO degisiklik '
      '(ortak, tur, kayit, alan, zaman, bekliyor, silindi) '
      "SELECT ?, ?, ?, '$isaretAlani', "
      'max(?, coalesce(max(zaman), 0) + 1), 1, 1 '
      'FROM degisiklik WHERE ortak = ? AND kayit = ?'
      "${sureDoldu ? " AND alan IN ('$isaretAlani', 'silinme')" : ''}",
      [yer.index, tur, kayit, an.millisecondsSinceEpoch, yer.index, kayit],
      _guncel,
    );
    customStatement(
      'DELETE FROM degisiklik '
      "WHERE ortak = ? AND kayit = ? AND alan <> '$isaretAlani'",
      [yer.index, kayit],
    );
  }

  /// [eski] yerindeki [alanlar] artık [yeni] yerindedir ve oraya gönderilecek.
  /// Değiştikleri an korunur; hiç değişmemiş alan kaydın ilk anını alır.
  void tasindi(
    KayitYeri eski,
    KayitYeri yeni,
    Iterable<String> alanlar,
    DateTime an,
  ) {
    for (final alan in alanlar) {
      customStatement(
        'INSERT INTO degisiklik (ortak, tur, kayit, alan, zaman, bekliyor) '
        'SELECT ?, ?, ?, ?, '
        'coalesce(max(CASE WHEN alan = ? THEN zaman END), min(zaman), ?), 1 '
        'FROM degisiklik '
        "WHERE ortak = ? AND kayit = ? AND alan <> '$isaretAlani' $_yenile",
        [
          yeni.yer.index,
          yeni.tur,
          yeni.kimlik,
          alan,
          alan,
          an.millisecondsSinceEpoch,
          eski.yer.index,
          eski.kimlik,
        ],
        _guncel,
      );
    }
    _canlandir(yeni.yer, yeni.tur, yeni.kimlik, an);
  }

  /// Hiç silinmemiş kaydın da açıldığı anı yazar: liste önceki paylaşılmasında
  /// çıkarılmışsa o işaret bu anla bayatlar.
  void acildi(Yer yer, String tur, String kayit, DateTime an) =>
      customStatement(
        'INSERT INTO degisiklik '
        '(ortak, tur, kayit, alan, zaman, bekliyor, silindi) '
        "VALUES (?, ?, ?, '$isaretAlani', ?, 1, 0) "
        'ON CONFLICT (ortak, kayit, alan) DO NOTHING',
        [yer.index, tur, kayit, an.millisecondsSinceEpoch],
      );

  /// Kaydın bu alandaki izini siler; silindi işareti bırakmaz.
  void unutuldu(Yer yer, String kayit) {
    for (final tablo in ['degisiklik', 'esitlenen']) {
      customStatement('DELETE FROM $tablo WHERE ortak = ? AND kayit = ?', [
        yer.index,
        kayit,
      ], _guncel);
    }
  }

  static const _yenile =
      'ON CONFLICT (ortak, kayit, alan) DO UPDATE SET '
      'zaman = max(excluded.zaman, zaman + 1), bekliyor = 1, hazir = NULL';

  void _canlandir(Yer yer, String tur, String kayit, DateTime an) =>
      customStatement(
        'UPDATE degisiklik SET tur = ?, silindi = 0, bekliyor = 1, '
        'zaman = max(?, zaman + 1) WHERE ortak = ? AND kayit = ? '
        "AND alan = '$isaretAlani' AND silindi = 1",
        [tur, an.millisecondsSinceEpoch, yer.index, kayit],
      );
}
