import 'package:drift/drift.dart' show Value;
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
      Error.throwWithStackTrace(KayitHatasi(e), iz);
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

  /// Farklı alanları yazar ve kaydeder; hiç fark yoksa `false` döner. Yalnız
  /// işlem içinden çağrılır.
  @protected
  Future<bool> gorevDegistir(GorevKaydi eski, GorevKaydi yeni) async {
    final alanlar = [
      if (yeni.ad != eski.ad) 'ad',
      if (yeni.notMetni != eski.notMetni) 'not',
      if (yeni.tarih != eski.tarih) 'tarih',
      if (yeni.saat != eski.saat) 'saat',
      if (yeni.oncelik != eski.oncelik) 'oncelik',
      if (yeni.liste != eski.liste) 'liste',
      if (yeni.tamamlanma != eski.tamamlanma) 'tamamlanma',
      if (yeni.silinme != eski.silinme) 'silinme',
      if (yeni.tekrar != eski.tekrar) 'tekrar',
      if (yeni.seri != eski.seri) 'seri',
      if (yeni.seriTarih != eski.seriTarih) 'seri_tarih',
      if (yeni.seriSaat != eski.seriSaat) 'seri_saat',
    ];
    if (alanlar.isEmpty) return false;
    await vt.update(vt.gorevler).replace(yeni);
    await kaydet('gorev', eski.kimlik, alanlar);
    return true;
  }

  /// Görevi alt görevleri, etiket bağları ve hatırlatmalarıyla kaldırır; çöp
  /// kutusuna düşmez. Değişiklik kaydında yalnız silindi bilgisi kalır. Yalnız
  /// işlem içinden çağrılır.
  @protected
  Future<void> gorevKaldir(String kimlik) async {
    final altlar = await (vt.select(
      vt.altGorevler,
    )..where((a) => a.gorev.equals(kimlik))).get();
    await (vt.delete(
      vt.hatirlatmalar,
    )..where((h) => h.gorev.equals(kimlik))).go();
    await (vt.delete(
      vt.gorevEtiketleri,
    )..where((e) => e.gorev.equals(kimlik))).go();
    await (vt.delete(
      vt.altGorevler,
    )..where((a) => a.gorev.equals(kimlik))).go();
    await (vt.delete(vt.gorevler)..where((g) => g.kimlik.equals(kimlik))).go();
    for (final (tur, kayit) in [
      for (final a in altlar) ('alt_gorev', a.kimlik),
      ('gorev', kimlik),
    ]) {
      await (vt.delete(
        vt.degisiklikler,
      )..where((d) => d.kayit.equals(kayit))).go();
      await kaydet(tur, kayit, ['silinme']);
    }
  }
}

/// Görev kaydının ortak dönüşümleri.
extension GorevKaydiIslemleri on GorevKaydi {
  /// Seriden ayrılmış, tek seferlik hâli.
  GorevKaydi get tekrarsiz => copyWith(
    tekrar: const Value(null),
    seri: const Value(null),
    seriTarih: const Value(null),
    seriSaat: const Value(null),
  );
}

/// Yazma başarısız oldu. Yalnız hatanın türünü ve SQLite kodunu taşır.
final class KayitHatasi implements Exception {
  /// Asıl hatadan.
  new(Object neden)
    : tur = '${neden.runtimeType}',
      kod = RegExp(r'SqliteException\((\d+)\)').firstMatch('$neden')?[1];

  /// Asıl hatanın türü.
  final String tur;

  /// SQLite'ın genişletilmiş hata kodu.
  final String? kod;

  @override
  String toString() => 'KayitHatasi($tur, ${kod ?? 'kodsuz'})';
}
