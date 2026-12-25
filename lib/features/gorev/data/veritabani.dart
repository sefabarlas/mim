import 'dart:io' show sleep;

import 'package:drift/drift.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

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

  /// Tekrar kuralının kodu: `hafta/1/1`. Bu ve `seri` ile `seriTarih` ya
  /// birlikte doludur ya da birlikte boş.
  TextColumn get tekrar => text().map(const TekrarCevirici()).nullable()();

  /// Aynı serinin bütün seferlerinde aynı olan UUID v7.
  TextColumn get seri => text().nullable()();

  /// Bu seferin serideki günü; ertelenince değişmez.
  TextColumn get seriTarih => text().map(const GunCevirici()).nullable()();

  /// Serinin saati; ertelenince değişmez.
  TextColumn get seriSaat => text().map(const GunSaatiCevirici()).nullable()();

  /// Görevin listesi.
  TextColumn get liste => text().nullable().references(Listeler, #kimlik)();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};

  @override
  List<String> get customConstraints => [
    'CHECK (saat IS NULL OR tarih IS NOT NULL)',
  ];
}

/// Kullanıcının açtığı listeler.
@DataClassName('ListeKaydi')
class Listeler extends Table {
  @override
  String get tableName => 'liste';

  /// UUID v7.
  TextColumn get kimlik => text()();

  /// Yazıldığı gibi ad.
  TextColumn get ad => text()();

  /// Mobil Sistem'deki renk adı.
  TextColumn get renk => text().withDefault(const Constant('gri'))();

  /// Açılma sırası.
  IntColumn get sira => integer()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
}

/// Görevlerin tek düzeyli alt görevleri.
@DataClassName('AltGorevKaydi')
class AltGorevler extends Table {
  @override
  String get tableName => 'alt_gorev';

  /// UUID v7.
  TextColumn get kimlik => text()();

  /// Ana görevin kimliği.
  TextColumn get gorev => text().references(Gorevler, #kimlik)();

  /// Yapılacak adım.
  TextColumn get ad => text()();

  /// Görev içindeki sırası.
  IntColumn get sira => integer()();

  /// Tamamlandığı an. Ana görevle birlikte bittiyse onunkiyle aynıdır;
  /// yeniden açılınca yalnız bunlar açılır.
  DateTimeColumn get tamamlanma => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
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

  /// Kaydın tablosu: `gorev`, `alt_gorev`, `liste` veya `etiket`.
  TextColumn get tur => text()();

  /// Kaydın kimliği.
  TextColumn get kayit => text()();

  /// Değişen alan.
  TextColumn get alan => text()();

  /// Değiştiği an.
  DateTimeColumn get an => dateTime()();
}

/// Bu telefona kurulan görev hatırlatmaları. Anı geçen satır, hatırlatmanın
/// geldiğini söyler; görevin saati değiştiyse artık sayılmaz. Telefona
/// özeldir; `degisiklik` tablosuna yazılmaz.
@DataClassName('HatirlatmaKaydi')
class Hatirlatmalar extends Table {
  @override
  String get tableName => 'hatirlatma';

  /// Telefondaki bildirim numarası.
  IntColumn get bildirim => integer()();

  /// Görevin kimliği.
  TextColumn get gorev => text().references(Gorevler, #kimlik)();

  /// Kurulduğunda görevin saati.
  DateTimeColumn get gorevAni => dateTime()();

  /// Görevin kaçıncı hatırlatması: 0, 1 veya 2.
  IntColumn get sira => integer()();

  @override
  Set<Column<Object>> get primaryKey => {bildirim};
}

/// Bu telefonun ayarları, ada göre. `degisiklik` tablosuna yazılmaz.
@DataClassName('AyarKaydi')
class Ayarlar extends Table {
  @override
  String get tableName => 'ayar';

  /// Ayarın adı.
  TextColumn get ad => text()();

  /// Değeri.
  TextColumn get deger => text()();

  @override
  Set<Column<Object>> get primaryKey => {ad};
}

/// Bağlantı açılırken çalışır. Bildirim düğmesi ve telefon açılışı arka planda
/// ayrı bir bağlantı kullanır; biri yazarken öteki hata vermez, sıra bekler.
///
/// `PRAGMA busy_timeout` yerine saatle ölçülür: o, uyuduğunu varsaydığı süreyi
/// sayar; uykusu bölünürse erken vazgeçer. CI'da 5 saniye yerine 0,1 saniyede
/// vazgeçti.
void kilidiBekle(CommonDatabase vt) {
  final gecen = Stopwatch();
  vt.busyHandler = (kacinci) {
    if (kacinci == 0) {
      gecen
        ..reset()
        ..start();
    }
    if (gecen.elapsed >= const Duration(seconds: 5)) return false;
    sleep(const Duration(milliseconds: 10));
    return true;
  };
}

/// Telefondaki veritabanı.
@DriftDatabase(
  tables: [
    Listeler,
    Gorevler,
    AltGorevler,
    Etiketler,
    GorevEtiketleri,
    Degisiklikler,
    Hatirlatmalar,
    Ayarlar,
  ],
)
class Veritabani extends _$Veritabani {
  /// Verilen bağlantıyla açar; testler bellek içi bağlantı verir.
  new(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, eski, _) async {
      // 2: hatırlatmalar (0.2.0).
      if (eski < 2) {
        await m.createTable(hatirlatmalar);
        await m.createTable(ayarlar);
      }
      // 3: tekrar (0.3.0). Yalnız boş sütun eklenir, tablo yeniden kurulmaz.
      if (eski < 3) {
        await m.addColumn(gorevler, gorevler.tekrar);
        await m.addColumn(gorevler, gorevler.seri);
        await m.addColumn(gorevler, gorevler.seriTarih);
        await m.addColumn(gorevler, gorevler.seriSaat);
      }
      // 4: listeler ve alt görevler (0.4.0).
      if (eski < 4) {
        await m.createTable(listeler);
        await m.createTable(altGorevler);
        await m.addColumn(gorevler, gorevler.liste);
      }
    },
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

/// [Tekrar] ile kodu arasında çevirir.
class TekrarCevirici extends TypeConverter<Tekrar, String> {
  /// Sabit kurucu.
  const new();

  @override
  Tekrar fromSql(String fromDb) => Tekrar.coz(fromDb);

  @override
  String toSql(Tekrar value) => value.kod;
}
