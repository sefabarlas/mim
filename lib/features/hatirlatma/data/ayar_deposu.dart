import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Bu telefonda tutulan açık/kapalı ayarlar; adı veritabanına yazılır.
enum Ayar {
  /// Hatırlatma kontrolü kendiliğinden bir kez açıldı.
  kontrolGoruldu,

  /// Bildirim izni bir kez soruldu.
  bildirimSoruldu,

  /// Xiaomi'nin otomatik başlatma ayarı açıldı.
  otomatikBaslatmaAcildi,

  /// Rahatsız Etmeyin veya Odak açıkken de göster.
  odaktaGoster,
}

/// `ayar` tablosunu okur ve yazar.
class AyarDeposu {
  /// Verilen veritabanını kullanır.
  const new(this._vt);

  final Veritabani _vt;

  /// [ayar] açık mı; yazılmadıysa kapalıdır.
  Future<bool> acik(Ayar ayar) async =>
      (await _sorgu(ayar).getSingleOrNull())?.deger == _evet;

  /// [ayar] değiştikçe yenilenir.
  Stream<bool> izle(Ayar ayar) =>
      _sorgu(ayar).watchSingleOrNull().map((k) => k?.deger == _evet);

  /// [ayar]'ı yazar.
  Future<void> yaz(Ayar ayar, {required bool acik}) => _vt
      .into(_vt.ayarlar)
      .insertOnConflictUpdate(
        AyarKaydi(ad: ayar.name, deger: acik ? _evet : 'hayir'),
      );

  SimpleSelectStatement<$AyarlarTable, AyarKaydi> _sorgu(Ayar ayar) =>
      _vt.select(_vt.ayarlar)..where((a) => a.ad.equals(ayar.name));

  static const _evet = 'evet';
}
