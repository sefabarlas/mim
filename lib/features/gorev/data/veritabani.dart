import 'dart:io' show sleep;

import 'package:drift/drift.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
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

  /// Ortak alanda mı. Açık iş listesine uyar; tamamlanmış veya çöpteki iş
  /// olduğu yerde kalır. Alt görevi de onunladır.
  BoolColumn get ortak => boolean().withDefault(const Constant(false))();

  /// Ortak işi kimin yapacağı; belli değilse ve kişisel işte boştur.
  TextColumn get yapacak => text().map(const YapacakCevirici()).nullable()();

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

  /// Birlikte kullanılıyor mu.
  BoolColumn get ortak => boolean().withDefault(const Constant(false))();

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

/// Hangi kaydın hangi alanı en son ne zaman değişti ve gönderilecek mi. Alan
/// başına tek satırdır; değer yazılmaz. Alanı boş satır kaydın kendisini
/// anlatır: kalıcı silindi veya geri geldi.
@DataClassName('DegisiklikKaydi')
class Degisiklikler extends Table {
  @override
  String get tableName => 'degisiklik';

  /// Ortak alanda mı, kişiselde mi. Aynı kimlik bir alanda silinmiş, öbüründe
  /// bekliyor olabilir.
  BoolColumn get ortak => boolean().withDefault(const Constant(false))();

  /// Kaydın türü; `alanlar.dart`.
  TextColumn get tur => text()();

  /// Kaydın kimliği.
  TextColumn get kayit => text()();

  /// Eşitlenen alan; `alanlar.dart`.
  TextColumn get alan => text()();

  /// Değiştiği an, UTC milisaniye.
  IntColumn get zaman => integer()();

  /// Sunucuya gönderilecek mi.
  BoolColumn get bekliyor => boolean().withDefault(const Constant(true))();

  /// Yalnız alanı boş satırda: silindi mi, canlandı mı.
  BoolColumn get silindi => boolean().nullable()();

  /// Gönderilmiş, yanıtı beklenen şifreli değer; yineleyince aynısı gider.
  BlobColumn get hazir => blob().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {ortak, kayit, alan};
}

/// Sunucuya ulaştığı bilinen kayıtlar.
@DataClassName('EsitlenenKaydi')
class Esitlenenler extends Table {
  @override
  String get tableName => 'esitlenen';

  /// Hangi alana ulaştığı.
  BoolColumn get ortak => boolean().withDefault(const Constant(false))();

  /// Kaydın kimliği.
  TextColumn get kayit => text()();

  @override
  Set<Column<Object>> get primaryKey => {ortak, kayit};
}

/// Bu sürümün tanımadığı veya henüz yazamadığı değerler; atılmaz, saklanır.
@DataClassName('YabanciKaydi')
class Yabancilar extends Table {
  @override
  String get tableName => 'yabanci';

  /// Hangi alandan geldiği.
  BoolColumn get ortak => boolean().withDefault(const Constant(false))();

  /// Kaydın sunucudaki kimliği.
  BlobColumn get kayit => blob()();

  /// Alanın sunucudaki etiketi.
  BlobColumn get etiket => blob()();

  /// Değiştiği an, UTC milisaniye.
  IntColumn get zaman => integer()();

  /// Şifreli değer.
  BlobColumn get veri => blob()();

  @override
  Set<Column<Object>> get primaryKey => {ortak, kayit, etiket};
}

/// Hesaptaki telefonların adları.
@DataClassName('CihazKaydi')
class Cihazlar extends Table {
  @override
  String get tableName => 'cihaz';

  /// Sunucunun verdiği kimlik.
  TextColumn get kimlik => text()();

  /// "Redmi Note 15".
  TextColumn get ad => text()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
}

/// Girilen hesap ve eşitlemenin kaldığı yer; girilmediyse satır yoktur. Jeton
/// ve anahtar burada değil, telefonun kasasındadır.
@DataClassName('HesapKaydi')
class Hesaplar extends Table {
  @override
  String get tableName => 'hesap';

  /// Hep 1; tek satır olsun diye.
  IntColumn get tek => integer().withDefault(const Constant(1))();

  /// Bu telefonun sunucudaki kimliği; kasadakiyle aynı olmalıdır.
  TextColumn get cihaz => text()();

  /// Kişisel alanın kimliği.
  TextColumn get alan => text()();

  /// Alanın nesli.
  TextColumn get nesil => text()();

  /// Son okunan sıra.
  IntColumn get sira => integer().withDefault(const Constant(0))();

  /// Girişten sonraki ilk okuma bitmedi mi.
  BoolColumn get ilk => boolean().withDefault(const Constant(true))();

  /// Eşitlemeyi durduran durum; `HesapDurumu` adı.
  TextColumn get durum => text().nullable()();

  /// Son başarılı eşitleme.
  DateTimeColumn get sonEsitleme => dateTime().nullable()();

  /// Bağlı girişler, virgülle: `google,apple`.
  TextColumn get girisler => text().withDefault(const Constant(''))();

  /// Hesaba son gönderilen veya oradan alınan ayarlar.
  TextColumn get ayarlar => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tek};

  @override
  List<String> get customConstraints => ['CHECK (tek = 1)'];
}

/// Birlikte kullanılan alan; yoksa satır yoktur. Ortak anahtar ve davetin
/// gizlisi burada yalnız kişisel anahtarla sarılı durur.
@DataClassName('OrtaklikKaydi')
class Ortakliklar extends Table {
  @override
  String get tableName => 'ortaklik';

  /// Hep 1; tek satır olsun diye.
  IntColumn get tek => integer().withDefault(const Constant(1))();

  /// Bunu kuran hesabın kişisel alanı. Hesaptan çıkınca da durur: ortaktan
  /// dönen kayıtların kimliği ondan türer.
  TextColumn get kisisel => text()();

  /// Ortak alanın kimliği; katılma yanıtı gelene kadar boştur.
  TextColumn get alan => text().nullable()();

  /// Alanın nesli.
  TextColumn get nesil => text().nullable()();

  /// Son okunan sıra.
  IntColumn get sira => integer().withDefault(const Constant(0))();

  /// İlk okuma bitmedi mi.
  BoolColumn get ilk => boolean().withDefault(const Constant(true))();

  /// Katılırken sarılı ortak anahtar; sonra `ortaklik_kaydi` içindedir.
  BlobColumn get anahtar => blob().nullable()();

  /// Yarıda kalan iş: `aciliyor` veya `katiliyor`.
  TextColumn get durum => text().nullable()();

  /// Katılınan davetin numarası, yanıt gelene kadar.
  TextColumn get davet => text().nullable()();

  /// O davetin sarılı gizlisi.
  BlobColumn get davetGizlisi => blob().nullable()();

  /// Kişinin yazdığı ad; ortaklık bitince de durur.
  TextColumn get ad => text().nullable()();

  /// Kişinin ortak alandaki üye kimliği.
  TextColumn get uye => text().nullable()();

  /// Karşıdakinin üye kimliği; katılana kadar boştur.
  TextColumn get karsiUye => text().nullable()();

  /// Karşıdakinin adı; [biten] haberi kapanana kadar durur.
  TextColumn get karsiAd => text().nullable()();

  /// Karşı tarafın bıraktığı, haberi daha kapatılmamış ortak alan.
  TextColumn get biten => text().nullable()();

  /// Karşıya "aldım" denmiş son sıra; hatırlatmalar kurulduktan sonra
  /// söylenir.
  IntColumn get ulastirilan => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {tek};

  @override
  List<String> get customConstraints => ['CHECK (tek = 1)'];
}

/// Ortaklığın eşitlenen kayıtları: kişiselde ortak alanın anahtarı ve durumu,
/// ortakta iki kişinin adı. Yedeğe girmez.
@DataClassName('OrtaklikBilgisiKaydi')
class OrtaklikKayitlari extends Table {
  @override
  String get tableName => 'ortaklik_kaydi';

  /// Kaydın kimliği.
  TextColumn get kimlik => text()();

  /// `ortaklik` veya `uye`.
  TextColumn get tur => text()();

  /// Hangi alanda.
  BoolColumn get ortak => boolean()();

  /// Alanları, JSON.
  TextColumn get alanlar => text()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
}

/// Ortaklıktan çıkarılan listeler. Karşı taraf kendi kopyasını alıp ortak
/// alandan silene kadar durur; ekranlar göstermez.
@DataClassName('KapananListeKaydi')
class KapananListeler extends Table {
  @override
  String get tableName => 'kapanan_liste';

  /// Listenin ortak alandaki kimliği.
  TextColumn get kimlik => text()();

  /// `kisisel`: liste herkeste kişisel olur; `listesiz`: liste silindi.
  TextColumn get son => text()();

  @override
  Set<Column<Object>> get primaryKey => {kimlik};
}

/// Gönderilmemiş değişikliği olan ortak işin, karşı tarafın bildiği hâli.
/// Gönderirken bugünkü hâliyle karşılaştırılır; aradaki farktan haber çıkar.
@DataClassName('GonderilenHalKaydi')
class GonderilenHaller extends Table {
  @override
  String get tableName => 'gonderilen_hal';

  /// Görevin kimliği; görev artık durmuyor olabilir.
  TextColumn get gorev => text()();

  /// Kimin yapacağı.
  TextColumn get yapacak => text().map(const YapacakCevirici()).nullable()();

  /// Günü ve saati; `isZamani`.
  TextColumn get zaman => text().nullable()();

  /// `IsDurumu` adı; iş karşıya hiç gitmediyse boştur.
  TextColumn get durum => textEnum<IsDurumu>().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {gorev};
}

/// Karşıdakine verilmiş, daha ona ulaştığı bilinmeyen işler.
@DataClassName('UlasmaKaydi')
class Ulasmalar extends Table {
  @override
  String get tableName => 'ulasma';

  /// Görevin kimliği.
  TextColumn get gorev => text()();

  /// Karşıdakinin buraya kadar alması gerekir.
  IntColumn get sira => integer()();

  @override
  Set<Column<Object>> get primaryKey => {gorev};
}

/// Açık Mim ile arka planda uyanan Mim aynı anda yapmasın diye alınan
/// kilitler. Yarıda ölen kilitli kalmasın diye süresi dolar.
@DataClassName('KilitKaydi')
class Kilitler extends Table {
  @override
  String get tableName => 'kilit';

  /// Kilitlenen iş.
  TextColumn get ad => text()();

  /// Alan.
  TextColumn get sahip => text()();

  /// Yenilenmezse bittiği an, UTC milisaniye.
  IntColumn get bitis => integer()();

  @override
  Set<Column<Object>> get primaryKey => {ad};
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
    Esitlenenler,
    Yabancilar,
    Cihazlar,
    Hesaplar,
    Ortakliklar,
    OrtaklikKayitlari,
    KapananListeler,
    GonderilenHaller,
    Ulasmalar,
    Kilitler,
  ],
)
class Veritabani extends _$Veritabani {
  /// Verilen bağlantıyla açar; testler bellek içi bağlantı verir.
  new(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Tek işlemdir: yarıda kalırsa hiçbir şey değişmez. Güncellemeden hemen
    // sonra arka plan da veritabanını açabilir; geçişi ikincisi yinelemesin
    // diye sürüm, yazma sırası alındıktan sonra yeniden okunur.
    onUpgrade: (m, _, yeni) => transaction(() async {
      final eski = (await customSelect(
        'PRAGMA user_version',
      ).getSingle()).read<int>('user_version');
      if (eski >= yeni) return;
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
      // 5: hesap ve eşitleme (0.9.0).
      if (eski < 5) {
        await _degisiklikleriTopla(m);
        await m.createTable(esitlenenler);
        await m.createTable(yabancilar);
        await m.createTable(cihazlar);
        await m.createTable(hesaplar);
      }
      // 6: ortak liste (0.10.0). Var olan her kayıt kişiseldir. Anahtarı
      // değişen tablolar yeniden kurulur; yeni açılanlar zaten böyledir.
      if (eski < 6) {
        if (eski >= 4) await m.addColumn(listeler, listeler.ortak);
        await m.addColumn(gorevler, gorevler.ortak);
        if (eski >= 5) {
          for (final (tablo, ortak)
              in <(TableInfo<Table, Object?>, GeneratedColumn<Object>)>[
                (degisiklikler, degisiklikler.ortak),
                (esitlenenler, esitlenenler.ortak),
                (yabancilar, yabancilar.ortak),
              ]) {
            await m.alterTable(TableMigration(tablo, newColumns: [ortak]));
          }
        }
        await m.createTable(ortakliklar);
        await m.createTable(ortaklikKayitlari);
        await m.createTable(kapananListeler);
      }
      // 7: ortak işi kimin yapacağı (0.11.0).
      if (eski < 7) {
        await m.addColumn(gorevler, gorevler.yapacak);
        if (eski >= 6) {
          await m.addColumn(ortakliklar, ortakliklar.ulastirilan);
        }
        await m.createTable(gonderilenHaller);
        await m.createTable(ulasmalar);
        await m.createTable(kilitler);
      }
      await customStatement('PRAGMA user_version = $yeni');
    }),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// 0.8'e kadar her değişiklik yeni bir satırdı; alan başına en yenisi kalır.
  Future<void> _degisiklikleriTopla(Migrator m) async {
    final gunluk = await customSelect(
      'SELECT tur, kayit, alan, an FROM degisiklik ORDER BY no',
    ).get();
    final duran = {
      for (final t in ['gorev', 'alt_gorev', 'liste', 'etiket'])
        for (final s in await customSelect('SELECT kimlik FROM $t').get())
          (t, s.read<String>('kimlik')),
    };
    final son = <(String, String, String), int>{};
    for (final s in gunluk) {
      final tur = s.read<String>('tur');
      final kayit = s.read<String>('kayit');
      final eskiAlan = s.read<String>('alan');
      final String alan;
      if (!duran.contains((tur, kayit))) {
        if (eskiAlan != 'silinme') continue;
        alan = isaretAlani;
      } else {
        // Geri alınmış silme hiçbir yere gitmedi; yalnız görevin çöpü alandır.
        final adi =
            esitlenenAlanlar[tur]![eskiAlan == 'not' ? 'not_metni' : eskiAlan];
        if (adi == null) continue;
        alan = adi;
      }
      final an = DateTime.parse(s.read<String>('an')).millisecondsSinceEpoch;
      final eski = son[(tur, kayit, alan)];
      if (eski == null || an > eski) son[(tur, kayit, alan)] = an;
    }
    await m.deleteTable('degisiklik');
    await m.createTable(degisiklikler);
    await batch(
      (b) => b.insertAll(degisiklikler, [
        for (final MapEntry(key: (tur, kayit, alan), value: zaman)
            in son.entries)
          DegisiklikKaydi(
            ortak: false,
            tur: tur,
            kayit: kayit,
            alan: alan,
            zaman: zaman,
            bekliyor: true,
            silindi: alan == isaretAlani ? true : null,
          ),
      ]),
    );
  }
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

/// [Yapacak] ile kodu arasında çevirir.
class YapacakCevirici extends TypeConverter<Yapacak, String> {
  /// Sabit kurucu.
  const new();

  @override
  Yapacak fromSql(String fromDb) => Yapacak.coz(fromDb);

  @override
  String toSql(Yapacak value) => value.kod;
}
