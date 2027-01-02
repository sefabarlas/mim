import 'package:drift/drift.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/gun_bolumleri.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

/// Açık/kapalı ayarlar; adı veritabanına yazılır. [yedeklenir] olmayan yalnız
/// bu telefonda anlamlıdır.
enum Ayar {
  /// Hatırlatma kontrolü kendiliğinden bir kez açıldı.
  kontrolGoruldu,

  /// Bildirim izni bir kez soruldu.
  bildirimSoruldu,

  /// Xiaomi'nin otomatik başlatma ayarı açıldı.
  otomatikBaslatmaAcildi,

  /// Rahatsız Etmeyin veya Odak açıkken de göster.
  odaktaGoster,

  /// Her gün yedek alınsın.
  gunlukYedek(varsayilan: true),

  /// Bugün'deki yedek klasörü uyarısı kapatıldı.
  yedekUyarisiKapandi,

  /// Bugün'deki widget ipucu kapatıldı veya widget eklendi.
  widgetIpucuKapandi,

  /// Telefon Türkçeyi cihaz içinde tanıyor. Bildirim düğmesinin motoru bunu
  /// soramaz; widget'ın mikrofonu son bilinene göre çizilir.
  mikrofonVar,

  /// Bildirimde ve kilit ekranı widget'ında görevin adı yazmasın.
  adiGizle(yedeklenir: true),

  /// Sabah özeti gelsin.
  sabahOzeti(varsayilan: true, yedeklenir: true),

  /// Akşam sorusu gelsin.
  aksamSorusu(varsayilan: true, yedeklenir: true),

  /// Haftalık bakış gelsin.
  haftalikBakis(varsayilan: true, yedeklenir: true),

  /// Verilen işin alındığı ve bittiği, sessiz bir bildirimle görünsün.
  haberler(varsayilan: true, yedeklenir: true);

  new({this.varsayilan = false, this.yedeklenir = false});

  /// Yazılmadıysa.
  final bool varsayilan;

  /// Yedekle başka telefona geçer mi.
  final bool yedeklenir;
}

/// Saat tutan ayarlar; veritabanındaki adı [anahtar]dır.
enum SaatAyari {
  /// Sabah özeti.
  sabahOzeti,

  /// Akşam sorusu.
  aksamSorusu,

  /// Haftalık bakış.
  haftalikBakis,

  /// "sabah" yazılınca.
  sabah,

  /// "öğlen" yazılınca.
  oglen,

  /// "akşam" yazılınca.
  aksam,

  /// "gece" yazılınca.
  gece;

  /// Gün bölümünün ayarı.
  factory bolum(GunBolumu b) => switch (b) {
    GunBolumu.sabah => sabah,
    GunBolumu.oglen => oglen,
    GunBolumu.aksam => aksam,
    GunBolumu.gece => gece,
  };

  /// "sabahSaati".
  String get anahtar => '${name}Saati';
}

/// `ayar` tablosunu okur ve yazar.
class AyarDeposu {
  /// Verilen veritabanını kullanır.
  const new(this._vt);

  final Veritabani _vt;

  /// [ayar] açık mı; yazılmadıysa varsayılanı.
  Future<bool> acik(Ayar ayar) async =>
      acikMi(ayar, (await _sorgu(ayar).getSingleOrNull())?.deger);

  /// [ayar] değiştikçe yenilenir.
  Stream<bool> izle(Ayar ayar) =>
      _sorgu(ayar).watchSingleOrNull().map((k) => acikMi(ayar, k?.deger));

  /// Bütün tercihler.
  Future<Tercihler> oku() async =>
      _tercihler(await _vt.select(_vt.ayarlar).get());

  /// Bütün tercihler; bir ayar değiştikçe yenilenir.
  Stream<Tercihler> tercihler() =>
      _vt.select(_vt.ayarlar).watch().map(_tercihler);

  /// [ayar]'ı yazar.
  Future<void> yaz(Ayar ayar, {required bool acik}) =>
      _yaz(ayar.name, acik ? _evet : _hayir);

  /// [ayar]'ın saatini yazar.
  Future<void> saatYaz(SaatAyari ayar, GunSaati saat) =>
      _yaz(ayar.anahtar, saat.metin);

  /// Haftalık bakışın gününü ve saatini yazar.
  Future<void> haftalikYaz(int gun, GunSaati saat) => _vt.transaction(() async {
    await _yaz(_haftalikGun, '$gun');
    await saatYaz(SaatAyari.haftalikBakis, saat);
  });

  /// Temayı yazar.
  Future<void> temaYaz(TemaSecimi tema) => _yaz(_tema, tema.name);

  Future<void> _yaz(String ad, String deger) => _vt
      .into(_vt.ayarlar)
      .insertOnConflictUpdate(AyarKaydi(ad: ad, deger: deger));

  SimpleSelectStatement<$AyarlarTable, AyarKaydi> _sorgu(Ayar ayar) =>
      _vt.select(_vt.ayarlar)..where((a) => a.ad.equals(ayar.name));

  static const _evet = 'evet';
  static const _hayir = 'hayir';
  static const _haftalikGun = 'haftalikGun';
  static const _tema = 'tema';

  /// Yedeğe giren ayarların veritabanındaki adları.
  static final Set<String> yedeklenenler = {
    for (final a in Ayar.values)
      if (a.yedeklenir) a.name,
    for (final s in SaatAyari.values) s.anahtar,
    _haftalikGun,
    _tema,
  };

  /// [ayar]'ın veritabanındaki [deger]ine göre açık mı.
  static bool acikMi(Ayar ayar, String? deger) => switch (deger) {
    _evet => true,
    _hayir => false,
    _ => ayar.varsayilan,
  };

  /// Tanınmayan değer yazılmamış sayılır.
  static Tercihler _tercihler(List<AyarKaydi> kayitlar) {
    final d = {for (final k in kayitlar) k.ad: k.deger};
    const v = Tercihler();
    GunSaati saat(SaatAyari a, GunSaati varsayilan) =>
        GunSaati.dene(d[a.anahtar] ?? '') ?? varsayilan;
    GunlukBildirim bildirim(Ayar a, SaatAyari s, GunlukBildirim varsayilan) =>
        (acik: acikMi(a, d[a.name]), saat: saat(s, varsayilan.saat));
    final gun = int.tryParse(d[_haftalikGun] ?? '');
    return Tercihler(
      sabahOzeti: bildirim(Ayar.sabahOzeti, SaatAyari.sabahOzeti, v.sabahOzeti),
      aksamSorusu: bildirim(
        Ayar.aksamSorusu,
        SaatAyari.aksamSorusu,
        v.aksamSorusu,
      ),
      haftalikBakis: bildirim(
        Ayar.haftalikBakis,
        SaatAyari.haftalikBakis,
        v.haftalikBakis,
      ),
      haftalikGun: gun != null && gun >= 1 && gun <= 7 ? gun : v.haftalikGun,
      bolumler: GunBolumleri(
        sabah: saat(SaatAyari.sabah, v.bolumler.sabah),
        oglen: saat(SaatAyari.oglen, v.bolumler.oglen),
        aksam: saat(SaatAyari.aksam, v.bolumler.aksam),
        gece: saat(SaatAyari.gece, v.bolumler.gece),
      ),
      adiGizle: acikMi(Ayar.adiGizle, d[Ayar.adiGizle.name]),
      haberler: acikMi(Ayar.haberler, d[Ayar.haberler.name]),
      tema: TemaSecimi.values.asNameMap()[d[_tema]] ?? v.tema,
    );
  }
}
