import 'package:drift/drift.dart' show Value;
import 'package:meta/meta.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/shared/geri_alma.dart';

/// [yap] işlevini tek işlemde çalıştırır. Veritabanının hatası yazılan
/// değerleri de taşır; görev metni günlüğe düşmesin diye yerine [KayitHatasi]
/// atılır.
Future<T> kayitIslemi<T>(Veritabani vt, Future<T> Function() yap) async {
  try {
    return await vt.transaction(yap);
  } on Object catch (e, iz) {
    Error.throwWithStackTrace(KayitHatasi(e), iz);
  }
}

/// Depoların ortak tabanı: tek işlem ve değişiklik kaydı.
///
/// Her yazma, değişen alanları aynı işlemde `degisiklik` tablosunda işaretler.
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

  /// [kayitIslemi], bu deponun veritabanında.
  @protected
  Future<T> islem<T>(Future<T> Function() yap) => kayitIslemi(vt, yap);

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

  /// Değişen [sutunlar]ı eşitlenmek üzere işaretler. Yalnız işlem içinden
  /// çağrılır.
  @protected
  Future<void> kaydet(String tur, String kayit, List<String> sutunlar) =>
      vt.batch((b) => b.degisti(tur, kayit, sutunlar, simdi()));

  /// Kaydın kalıcı silindiğini işaretler. Yalnız işlem içinden çağrılır.
  @protected
  Future<void> kaldirildi(String tur, String kayit, {DateTime? an}) => vt.batch(
    (b) => b.kaldirildi(tur, kayit, an ?? simdi(), sureDoldu: an != null),
  );

  /// Farklı alanları yazar ve kaydeder; hiç fark yoksa `false` döner. Yalnız
  /// işlem içinden çağrılır.
  @protected
  Future<bool> gorevDegistir(GorevKaydi eski, GorevKaydi yeni) async {
    final alanlar = [
      if (yeni.ad != eski.ad) 'ad',
      if (yeni.notMetni != eski.notMetni) 'not_metni',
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
  /// kutusuna düşmez. Değişiklik kaydında yalnız silindi işareti kalır. Yalnız
  /// işlem içinden çağrılır.
  @protected
  Future<void> gorevKaldir(String kimlik, {DateTime? an}) async {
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
    for (final a in altlar) {
      await kaldirildi('alt_gorev', a.kimlik, an: an);
    }
    await kaldirildi('gorev', kimlik, an: an);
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
