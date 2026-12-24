import 'package:drift/drift.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

part 'veritabani.g.dart';

/// Görevler. Tarih ve saat yereldir; olmuş anlar UTC'dir.
@DataClassName('GorevKaydi')
class Gorevler extends Table {
  @override
  String get tableName => 'gorev';

  /// UUID v7.
  TextColumn get kimlik => text()();

  /// Görevin adı.
  TextColumn get ad => text()();

  /// Not.
  TextColumn get notMetni => text().nullable()();

  /// `YYYY-MM-DD`.
  TextColumn get tarih => text().map(const GunCevirici()).nullable()();

  /// `HH:MM`.
  TextColumn get saat => text().map(const GunSaatiCevirici()).nullable()();

  /// `Oncelik` adı.
  TextColumn get oncelik => textEnum<Oncelik>()();

  /// Eklenme sırası; yeni görev en büyük sayıyı alır.
  IntColumn get sira => integer()();

  /// Tamamlandığı an.
  DateTimeColumn get tamamlanma => dateTime().nullable()();

  /// Çöp kutusuna atıldığı an.
  DateTimeColumn get silinme => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};

  @override
  List<String> get customConstraints => [
    'CHECK (saat IS NULL OR tarih IS NOT NULL)',
  ];
}

/// Etiketler.
@DataClassName('EtiketKaydi')
class Etiketler extends Table {
  @override
  String get tableName => 'etiket';

  /// UUID v7.
  TextColumn get kimlik => text()();

  /// İlk yazıldığı gibi ad.
  TextColumn get ad => text()();

  /// Mobil Sistem'deki renk adı.
  TextColumn get renk => text().withDefault(const Constant('gri'))();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
}

/// Hangi görevde hangi etiketler var.
@DataClassName('GorevEtiketKaydi')
class GorevEtiketleri extends Table {
  @override
  String get tableName => 'gorev_etiket';

  /// Görevin kimliği.
  TextColumn get gorev => text().references(Gorevler, #kimlik)();

  /// Etiketin kimliği.
  TextColumn get etiket => text().references(Etiketler, #kimlik)();

  /// Görevde yazıldığı sıra.
  IntColumn get sira => integer()();

  @override
  Set<Column<Object>> get primaryKey => {gorev, etiket};
}

/// Hangi kaydın hangi alanı ne zaman değişti. Senkron sonradan buna dayanır.
/// Alanın değeri yazılmaz.
@DataClassName('DegisiklikKaydi')
class Degisiklikler extends Table {
  @override
  String get tableName => 'degisiklik';

  /// Yazılma sırası.
  IntColumn get no => integer().autoIncrement()();

  /// Kaydın tablosu: `gorev` veya `etiket`.
  TextColumn get tur => text()();

  /// Kaydın kimliği.
  TextColumn get kayit => text()();

  /// Değişen alan.
  TextColumn get alan => text()();

  /// Değiştiği an.
  DateTimeColumn get an => dateTime()();
}

/// Telefondaki veritabanı.
@DriftDatabase(tables: [Gorevler, Etiketler, GorevEtiketleri, Degisiklikler])
class Veritabani extends _$Veritabani {
  /// Verilen bağlantıyla açar; testler bellek içi bağlantı verir.
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// [Gun] ile `YYYY-MM-DD` arasında çevirir.
class GunCevirici extends TypeConverter<Gun, String> {
  /// Sabit kurucu.
  const new();

  @override
  Gun fromSql(String fromDb) => Gun.coz(fromDb);

  @override
  String toSql(Gun value) => value.iso;
}

/// [GunSaati] ile `HH:MM` arasında çevirir.
class GunSaatiCevirici extends TypeConverter<GunSaati, String> {
  /// Sabit kurucu.
  const new();

  @override
  GunSaati fromSql(String fromDb) {
    final [saat, dakika] = fromDb.split(':').map(int.parse).toList();
    return GunSaati(saat, dakika);
  }

  @override
  String toSql(GunSaati value) => value.metin;
}
