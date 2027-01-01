import 'package:flutter/services.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';

/// Kişinin iCloud'undaki özel veritabanı; içerik ayrıca Apple'ın şifreli
/// alanındadır. Yalnız iPhone'da çalışır.
class IcloudDolabi implements Dolap {
  /// Dolap.
  const new();

  @override
  Future<List<DolapDosyasi>> listele() async => [
    for (final d
        in await _iste<List<Object?>>('icloudListele') ?? const <Object?>[])
      if (d case [final String ad, final int ms])
        (
          kimlik: ad,
          ad: ad,
          olusma: DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
        ),
  ];

  @override
  Future<List<int>?> oku(DolapDosyasi dosya) =>
      _iste<Uint8List>('icloudOku', {'ad': dosya.ad});

  @override
  Future<void> koy(String ad, List<int> icerik) => _iste<void>('icloudKoy', {
    'ad': ad,
    'icerik': Uint8List.fromList(icerik),
  });

  @override
  Future<void> sil(DolapDosyasi dosya) =>
      _iste<void>('icloudSil', {'ad': dosya.ad});

  static Future<T?> _iste<T>(String is_, [Object? bilgi]) async {
    try {
      return await hesapKanali.invokeMethod<T>(is_, bilgi);
    } on PlatformException catch (h) {
      throw switch (h.code) {
        'kapali' => const IcloudKapali(),
        'dolu' => const YerDolu(),
        _ => const AnahtarYerineUlasilamadi(),
      };
    } on Object {
      throw const AnahtarYerineUlasilamadi();
    }
  }
}
