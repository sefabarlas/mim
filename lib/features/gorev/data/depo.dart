import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/gonderilen_hal.dart';
import 'package:mim/features/gorev/data/tasima.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';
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

  /// Değişen [sutunlar]ı, kaydın durduğu alanda işaretler. Ortak işin etiketi
  /// ve ortak listenin sırası kişiseldir. Yalnız işlem içinden çağrılır.
  @protected
  Future<void> kaydet(String tur, String kayit, List<String> sutunlar) async {
    final yer = await vt.yeri(tur, kayit);
    final an = simdi();
    final ek = [
      for (final s in sutunlar)
        if (yer == Yer.ortak && !yer.alanlar(tur).containsKey(s)) s,
    ];
    await vt.batch((b) {
      b.degisti(yer, tur, kayit, [
        for (final s in sutunlar)
          if (!ek.contains(s)) s,
      ], an);
      if (ek.isNotEmpty) {
        b.degisti(Yer.kisisel, 'ek', ekKimligi(kayit), ['kayit', ...ek], an);
      }
    });
  }

  /// Kaydın kalıcı silindiğini işaretler. Yalnız işlem içinden çağrılır.
  @protected
  Future<void> kaldirildi(
    String tur,
    String kayit, {
    Yer yer = Yer.kisisel,
    DateTime? an,
  }) => vt.batch(
    (b) => b.kaldirildi(yer, tur, kayit, an ?? simdi(), sureDoldu: an != null),
  );

  /// Kimliği [kimlik] olan görev. Ortaktan kişisele geçen işin kimliği
  /// değişir; açık ekran, bildirim ve widget onu eskisiyle de bulur.
  @protected
  Future<GorevKaydi?> gorevBul(String kimlik) => vt.izleyerek(
    kimlik,
    (k) => (vt.select(
      vt.gorevler,
    )..where((g) => g.kimlik.equals(k))).getSingleOrNull(),
  );

  /// Farklı alanları yazar ve kaydeder; hiç fark yoksa `null` döner. Yalnız
  /// işlem içinden çağrılır.
  ///
  /// Ortak listedeki açık iş ortaktır; biten ve çöpteki iş olduğu yerde kalır.
  /// Yeri değişen iş taşınır. Kişisele dönenin kimliği yenidir: sonrası, dönen
  /// kayıtla sürer.
  @protected
  Future<GorevKaydi?> gorevDegistir(GorevKaydi eski, GorevKaydi yeni) async {
    final kimBelli = eski.ortak && yeni.yapacak != eski.yapacak;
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
      if (kimBelli) 'yapacak',
    ];
    if (alanlar.isEmpty) return null;
    final yerinde = yeni.copyWith(
      ortak: eski.ortak,
      yapacak: Value(eski.ortak ? yeni.yapacak : null),
    );
    await vt.update(vt.gorevler).replace(yerinde);
    await kaydet('gorev', eski.kimlik, alanlar);
    final ortakListe =
        await vt.listeOrtakMi(yeni.liste) &&
        (eski.ortak || yeni.tamamlanma == null && yeni.silinme == null);
    if (ortakListe != eski.ortak || eski.ortak && yerinde.hal != eski.hal) {
      await vt.haliSakla(eski.kimlik, eski.ortak ? eski.hal : null);
    }
    if (ortakListe == eski.ortak) return yerinde;
    return ortakListe
        ? await vt.ortagaAl(yerinde, simdi())
        : await vt.kisiseleAl(yerinde, simdi(), liste: yerinde.liste);
  }

  /// Görevi alt görevleri, etiket bağları ve hatırlatmalarıyla kaldırır; çöp
  /// kutusuna düşmez. Değişiklik kaydında yalnız silindi işareti kalır. Yalnız
  /// işlem içinden çağrılır.
  @protected
  Future<void> gorevKaldir(String kimlik, {DateTime? an}) async {
    final yer = await vt.yeri('gorev', kimlik);
    if (yer == Yer.ortak) {
      final g = await (vt.select(
        vt.gorevler,
      )..where((g) => g.kimlik.equals(kimlik))).getSingle();
      if (g.hal.durum == IsDurumu.acik) await vt.haliSakla(kimlik, g.hal);
    }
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
      await kaldirildi('alt_gorev', a.kimlik, yer: yer, an: an);
    }
    await kaldirildi('gorev', kimlik, yer: yer, an: an);
    if (yer == Yer.ortak) await vt.ekiKaldir(kimlik, simdi());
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
