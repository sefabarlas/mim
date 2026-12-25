import 'package:meta/meta.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/geri_alma.dart';

/// Depoların ortak tabanı: tek işlem ve değişiklik kaydı.
///
/// Her yazma, değişen alanları aynı işlemde `degisiklik` tablosuna da yazar.
abstract class Depo {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(this.vt, {required this.simdi, required this.kimlikUret});

  /// Veritabanı.
  @protected
  final Veritabani vt;

  /// Şu an.
  @protected
  final DateTime Function() simdi;

  /// Yeni kimlik.
  @protected
  final String Function() kimlikUret;

  /// [yap] işlevini tek işlemde çalıştırır. Veritabanının hatası yazılan
  /// değerleri de taşır; görev metni günlüğe düşmesin diye yerine
  /// [KayitHatasi] atılır.
  @protected
  Future<T> islem<T>(Future<T> Function() yap) async {
    try {
      return await vt.transaction(yap);
    } on Object catch (e, iz) {
      Error.throwWithStackTrace(KayitHatasi._(e), iz);
    }
  }

  /// [yap] işlevini tek işlemde ve en çok bir kez çalıştıran geri alma;
  /// başaramazsa yeniden denenebilir.
  @protected
  GeriAlma birKez(Future<void> Function() yap) {
    var yapildi = false;
    return () async {
      if (yapildi) return;
      yapildi = true;
      try {
        await islem(yap);
      } on Object {
        yapildi = false;
        rethrow;
      }
    };
  }

  /// Değişen [alanlar]ı yazar. Yalnız işlem içinden çağrılır.
  @protected
  Future<void> kaydet(String tur, String kayit, List<String> alanlar) async {
    final an = simdi().toUtc();
    for (final alan in alanlar) {
      await vt
          .into(vt.degisiklikler)
          .insert(
            DegisikliklerCompanion.insert(
              tur: tur,
              kayit: kayit,
              alan: alan,
              an: an,
            ),
          );
    }
  }
}

/// Yazma başarısız oldu. Yalnız hatanın türünü ve SQLite kodunu taşır.
final class KayitHatasi implements Exception {
  new _(Object neden)
    : tur = '${neden.runtimeType}',
      kod = RegExp(r'SqliteException\((\d+)\)').firstMatch('$neden')?[1];

  /// Asıl hatanın türü.
  final String tur;

  /// SQLite'ın genişletilmiş hata kodu.
  final String? kod;

  @override
  String toString() => 'KayitHatasi($tur, ${kod ?? 'kodsuz'})';
}
