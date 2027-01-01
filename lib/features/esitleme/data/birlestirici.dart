import 'dart:collection';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/birlestirme.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/esitleme/domain/tasima.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/ortak_kimlik.dart';

/// Tek istekte gidecek değişiklikler.
class Paket {
  const new _(this.canlandir, this.degerler, this._gidenler);

  /// Silindikten sonra geri gelen kayıtlar.
  final List<SunucuDegeri> canlandir;

  /// Değerler ve kalıcı silmeler.
  final List<SunucuDegeri> degerler;

  final List<_Giden> _gidenler;
}

/// Bir alandan baştan sona okunanlar. `tamKopya`, sıfırdan okunduğunu söyler;
/// `sira` okumanın bittiği yerdir.
typedef Okunan = ({List<SunucuDegeri> gelen, bool tamKopya, int sira});

/// Gönderme sırası. Her aşama iki alanda da bitince sonrakine geçilir: taşınan
/// iş eski yerinden, yenisine ulaştıktan sonra silinir.
enum Asama {
  /// Kayıtların değerleri.
  degerler,

  /// Kişiselde `tasindi`, sonra ortakta `son`. Listeyi çıkaran kişinin öbür
  /// telefonu `son`u gördüğünde işareti de görür; görmeyen karşı taraftır.
  isaretler,

  /// Kalıcı silmeler.
  silmeler;

  String get _kosul => switch (this) {
    degerler => "d.silindi IS NOT 1 AND d.tur <> 'tasindi' AND d.alan <> 'son'",
    isaretler => "d.silindi IS NOT 1 AND (d.tur = 'tasindi' OR d.alan = 'son')",
    silmeler => 'd.silindi = 1',
  };
}

typedef _Satir = ({Map<String, Object?> sutunlar, List<Object?> etiketler});

typedef _Defterler = ({Defter kisisel, Defter ortak});

typedef _Giden = ({String kayit, String alan, int zaman, bool? silindi});

/// Eşitleme sürerken hesaptan çıkıldı; okunan veya gönderilen artık bu
/// telefonun değildir.
class HesapDegisti implements Exception {
  /// Hata.
  const new();
}

/// Veritabanı ile sunucunun şifreli değerleri arasındaki çevirmen: geleni
/// işler, bekleyeni toplar. Ağa çıkmaz.
class Birlestirici {
  /// [_cihaz] bu telefonun hesaptaki kimliği, [_simdi] telefonun saatidir.
  new(this._vt, this.sifreleme, {required this._cihaz, required this._simdi});

  /// Sunucunun aldığı en uzun şifreli değer.
  static const int enUzunDeger = 64 << 10;

  final Veritabani _vt;

  /// Hesabın anahtarı.
  final Sifreleme sifreleme;

  /// Ortak alanın anahtarı; ortak alan yoksa veya açılamıyorsa boştur.
  Sifreleme? ortakSifreleme;
  final String _cihaz;
  final DateTime Function() _simdi;

  /// Kurallar denetlenmeyi bekliyor mu. Açılışta bir kez denetlenir: yarım
  /// kalan tur ve yeni sürümün artık tanıdığı değerler böyle toplanır.
  var _denetlenecek = true;

  /// Yeniden okuma bitene kadar, silinmesinden vazgeçilen kayıtlar.
  final Map<Yer, Set<String>> _vazgecilen = {for (final y in Yer.values) y: {}};

  /// Anahtarın parmak izi.
  Uint8List get iz => sifreleme.iz;

  /// Gönderilmeyi bekleyen kayıt sayısı; değiştikçe yenilenir.
  static Stream<int> bekleyenSayisi(Veritabani vt) =>
      _bekleyenSorgusu(vt).watchSingle().distinct();

  /// Şu an gönderilmeyi bekleyen kayıt sayısı.
  Future<int> bekleyenKac() => bekleyenlerinSayisi(_vt);

  /// [bekleyenKac], oturum olmadan.
  static Future<int> bekleyenlerinSayisi(Veritabani vt) =>
      _bekleyenSorgusu(vt).getSingle();

  /// Gönderilecek bir şey var mı; ayarlar ve telefonun adı da sayılır.
  /// Eşitleme sürerken de sorulabilir.
  Future<bool> gonderilecekVar() async {
    return await _islem(() async {
      await _ayarlariDenetle();
      return (await _vt
              .customSelect(
                'SELECT 1 FROM degisiklik d WHERE $_gidebilir LIMIT 1',
              )
              .get())
          .isNotEmpty;
    });
  }

  /// Bekleyen ve gönderilebilecek satırlar. Başka telefonda kalktığı için
  /// kararı bekleyen kaydın değişiklikleri gitmez; öbür alana taşınan kaydın
  /// silmesi, değerleri oraya ulaşana kadar bekler.
  static const _gidebilir =
      'd.bekliyor = 1 '
      'AND NOT EXISTS (SELECT 1 FROM degisiklik i WHERE i.ortak = d.ortak '
      "AND i.kayit = d.kayit AND i.alan = '$isaretAlani' "
      'AND i.silindi = 1 AND i.bekliyor = 0) '
      'AND (d.silindi IS NOT 1 OR NOT EXISTS (SELECT 1 FROM degisiklik o '
      'WHERE o.ortak <> d.ortak AND o.kayit = d.kayit AND o.bekliyor = 1 '
      'AND o.silindi IS NOT 1))';

  static Selectable<int> _bekleyenSorgusu(Veritabani vt) => vt
      .customSelect(
        'SELECT count(DISTINCT kayit) AS kac FROM degisiklik '
        "WHERE bekliyor = 1 AND tur NOT IN ('ayar', 'cihaz', 'tasindi')",
        readsFrom: {vt.degisiklikler},
      )
      .map((s) => s.read<int>('kac'));

  /// Girilmiş hesap; çıkıldıysa veya başka hesaba girildiyse `null`.
  Future<HesapKaydi?> hesap() => (_vt.select(
    _vt.hesaplar,
  )..where((h) => h.cihaz.equals(_cihaz))).getSingleOrNull();

  /// Sunucudaki ortak alan; yoksa `null`.
  Future<OrtaklikKaydi?> ortaklik() async {
    final o = await _ortaklik();
    return o?.alan == null ? null : o;
  }

  /// [alan] bu kişi için bitmiş bir ortaklık mı.
  Future<bool> ortaklikBittiMi(String alan) async =>
      (await _vt
              .customSelect(
                'SELECT 1 FROM degisiklik WHERE ortak = 0 AND kayit = ? '
                "AND alan = 'an'",
                variables: [Variable(tasindiKimligi(alan))],
              )
              .get())
          .isNotEmpty;

  /// [yer] bir daha baştan okunur; eldekiler yerinde kalır.
  Future<void> sifirdanOku(Yer yer) => _siraYaz(yer, 0);

  Future<OrtaklikKaydi?> _ortaklik() =>
      _vt.select(_vt.ortakliklar).getSingleOrNull();

  /// [yer]in sunucudaki kimliği ve anahtarı.
  Future<(String, Sifreleme)> _alan(Yer yer) async {
    if (yer == Yer.kisisel) return ((await _hesap()).alan, sifreleme);
    final alan = (await _ortaklik())?.alan;
    final anahtar = ortakSifreleme;
    if (alan == null || anahtar == null) throw StateError('Ortak alan yok');
    return (alan, anahtar);
  }

  Future<HesapKaydi> _hesap() async =>
      await hesap() ?? (throw const HesapDegisti());

  /// Hesabın eşitleme bilgilerini değiştirir; çıkıldıysa bir şey yapmaz.
  Future<void> hesabaYaz(HesaplarCompanion h) =>
      (_vt.update(_vt.hesaplar)..where((s) => s.cihaz.equals(_cihaz))).write(h);

  /// Çıkışla arasına girilmesin diye hesap işlemin içinde de denetlenir.
  Future<T> _islem<T>(Future<T> Function() yap) async {
    var cikildi = false;
    try {
      return await kayitIslemi(_vt, () async {
        if (await hesap() == null) {
          cikildi = true;
          throw const HesapDegisti();
        }
        return await yap();
      });
    } on KayitHatasi {
      if (cikildi) throw const HesapDegisti();
      rethrow;
    }
  }

  /// Okunan değişiklikleri tek işlemde yazar. Ortak alan varken [ortak] boşsa
  /// orası okunamamıştır; [ortakBitti] ise artık yoktur ve telefondaki ortak
  /// kayıtlar kişisel olur. Her şeyin sıfırdan okunması gerekiyorsa `true`
  /// döner; hangi alanın, sırasının sıfırlanmasından bellidir.
  Future<bool> isle({
    required Okunan kisisel,
    Okunan? ortak,
    bool ortakBitti = false,
  }) async {
    final h = await _hesap();
    final o = await _ortaklik();
    final bosMu = [
      kisisel,
      ?ortak,
    ].every((a) => a.gelen.isEmpty && !a.tamKopya);
    if (bosMu && !_denetlenecek && !ortakBitti) {
      if (h.sira != kisisel.sira) {
        await _siraYaz(Yer.kisisel, kisisel.sira);
      }
      if (ortak != null && o?.sira != ortak.sira) {
        await _siraYaz(Yer.ortak, ortak.sira);
      }
      return false;
    }
    final gelenler = {
      Yer.kisisel: await _gelenler(Yer.kisisel, kisisel),
      if (ortak != null) Yer.ortak: await _gelenler(Yer.ortak, ortak),
    };
    final okunmadi = o?.alan != null && ortak == null && !ortakBitti;
    final eksik = await _islem(() async {
      final once = await _oku();
      final sonra = _kopya(once);
      final simdi = _simdi().millisecondsSinceEpoch;
      final kb = Birlestirme(
        sonra.kisisel,
        simdi: simdi,
        butun: true,
        tamKopya: kisisel.tamKopya,
        ayarAl: h.ilk,
        vazgecilen: _vazgecilen[Yer.kisisel],
        oteki: sonra.ortak,
        otekiBelirsiz: okunmadi,
      )..al(gelenler[Yer.kisisel]!);
      final ob = Birlestirme(
        sonra.ortak,
        simdi: simdi,
        butun: true,
        tamKopya: ortak?.tamKopya ?? false,
        vazgecilen: _vazgecilen[Yer.ortak],
      );
      if (!okunmadi) {
        ob
          ..al(gelenler[Yer.ortak] ?? const [])
          ..adlariBirlestir();
        final tasima = Tasima(
          kb,
          ob,
          kisiselAlan: o?.kisisel ?? h.alan,
          simdi: simdi,
          bitti: ortak == null,
          simdiBitti: ortakBitti,
        )..uygula();
        kb
          ..adlariBirlestir()
          ..baglariDuzelt()
          ..serileriDuzelt();
        ob
          ..baglariDuzelt()
          ..serileriDuzelt();
        tasima.bitir();
        if (ortakBitti) {
          <String>{
            ...sonra.ortak.izler.keys,
            ...sonra.ortak.esitlenen,
            for (final (k, _) in sonra.ortak.yabancilar.keys) k,
          }.forEach(sonra.ortak.unut);
          if (o?.alan case final alan?) {
            await _ortakligiBitir(sonra.kisisel, alan, simdi);
          }
        }
      } else {
        kb
          ..adlariBirlestir()
          ..baglariDuzelt()
          ..serileriDuzelt();
      }
      await _yaz(once, sonra);
      if (h.ilk && gelenler[Yer.kisisel]!.any((g) => g.kimlik == ayarKaydi)) {
        await hesabaYaz(
          HesaplarCompanion(ayarlar: Value(_ayarMetni(sonra.kisisel))),
        );
      }
      await _siraYaz(Yer.kisisel, kb.eksik ? 0 : kisisel.sira, ilk: false);
      if (ortak != null) {
        await _siraYaz(Yer.ortak, ob.eksik ? 0 : ortak.sira, ilk: false);
      }
      return kb.eksik || ob.eksik;
    });
    if (ortakBitti) ortakSifreleme = null;
    _denetlenecek = eksik || okunmadi;
    if (!eksik) {
      for (final v in _vazgecilen.values) {
        v.clear();
      }
    }
    return eksik;
  }

  /// Ortaklığın bittiğini öbür telefonlar ve sonradan geri gelen alan için
  /// işaretler. Kişisel alanın kimliği durur: dönen kayıtlarınki ondan türer.
  Future<void> _ortakligiBitir(Defter kisisel, String alan, int simdi) async {
    final isaret = tasindiKimligi(alan);
    if (!kisisel.kayitlar['tasindi']!.containsKey(isaret)) {
      kisisel.kayitlar['tasindi']![isaret] = {'an': simdi};
      kisisel.izler[isaret] = {'an': Birlestirme.bekleyen(simdi)};
    }
    await _vt
        .update(_vt.ortakliklar)
        .write(
          const OrtakliklarCompanion(
            alan: Value(null),
            nesil: Value(null),
            sira: Value(0),
            ilk: Value(true),
            anahtar: Value(null),
            durum: Value(null),
            davet: Value(null),
            davetGizlisi: Value(null),
            davetBitisi: Value(null),
            uye: Value(null),
            karsiUye: Value(null),
            karsiAd: Value(null),
          ),
        );
  }

  Future<List<Gelen>> _gelenler(Yer yer, Okunan o) async {
    final (alan, anahtar) = await _alan(yer);
    return [
      if (!o.tamKopya) ...await _saklananlar(yer, alan, anahtar),
      ...await _ac(alan, anahtar, o.gelen),
    ];
  }

  Future<void> _siraYaz(Yer yer, int sira, {bool? ilk}) async {
    final ilkDegeri = Value.absentIfNull(ilk);
    if (yer == Yer.kisisel) {
      await hesabaYaz(HesaplarCompanion(sira: Value(sira), ilk: ilkDegeri));
    } else {
      await _vt
          .update(_vt.ortakliklar)
          .write(OrtakliklarCompanion(sira: Value(sira), ilk: ilkDegeri));
    }
  }

  /// [yer]de sıradaki değişiklikler; gönderilecek bir şey yoksa `null`. Bir
  /// kaydın değerleri hep aynı pakettedir. [asama] verilirse yalnız onunkiler.
  Future<Paket?> bekleyenler(
    Yer yer, {
    Asama? asama,
    int enCok = 500,
    int enCokBayt = 200000,
    Set<String> atla = const {},
  }) async {
    final (hesapAlani, sifreleme) = await _alan(yer);
    final secilen = await _islem(() async {
      await _ayarlariDenetle();
      return await _sec(yer, enCok, asama: asama, atla: atla);
    });

    final canlandir = <SunucuDegeri>[];
    final degerler = <SunucuDegeri>[];
    final gidenler = <_Giden>[];
    final yeniHazir = <(_Giden, Uint8List)>[];
    var bayt = 0;
    for (final (:tur, :kimlik, :alanlar, :izler) in secilen) {
      final kayit = sifreleme.kayit(tur, kimlik);
      final hazirlar = <(_Giden, SunucuDegeri, bool)>[];
      for (final MapEntry(key: alan, value: i) in izler.entries) {
        final giden = (
          kayit: kimlik,
          alan: alan,
          zaman: i.zaman,
          silindi: i.silindi,
        );
        if (i.silindi case final silindi?) {
          hazirlar.add((
            giden,
            silindi
                ? SunucuDegeri.silindi(kayit: kayit, zaman: i.zaman)
                : SunucuDegeri.canlandi(kayit: kayit, zaman: i.zaman),
            false,
          ));
          continue;
        }
        final etiket = sifreleme.etiket(tur, alan);
        final veri =
            i.hazir ??
            await sifreleme.sifrele((
              alan: kimlikBaytlari(hesapAlani),
              kayit: kayit,
              etiket: etiket,
              zaman: i.zaman,
            ), alanDegeri(alanlar!, alan));
        // Sunucu almaz ve bütün isteği geri çevirir; bu değer burada kalır.
        if (veri.length > enUzunDeger) continue;
        hazirlar.add((
          giden,
          SunucuDegeri(
            kayit: kayit,
            etiket: etiket,
            zaman: i.zaman,
            veri: veri,
          ),
          i.hazir == null,
        ));
      }
      final boy = hazirlar.fold(
        0,
        (t, d) => t + 120 + (d.$2.veri?.length ?? 0) * 4 ~/ 3,
      );
      if (gidenler.isNotEmpty && bayt + boy > enCokBayt) break;
      bayt += boy;
      for (final (giden, deger, yeni) in hazirlar) {
        gidenler.add(giden);
        (deger.canlandi ? canlandir : degerler).add(deger);
        if (yeni) yeniHazir.add((giden, deger.veri!));
      }
    }
    if (gidenler.isEmpty) {
      // Seçilenlerin hepsi sığmayan değerlerse arkalarındakilere geçilir.
      if (secilen.isEmpty) return null;
      return await bekleyenler(
        yer,
        asama: asama,
        enCok: enCok,
        enCokBayt: enCokBayt,
        atla: {...atla, for (final s in secilen) s.kimlik},
      );
    }

    // Yanıt kaybolursa aynı baytlar yeniden gider.
    if (yeniHazir.isNotEmpty) {
      await _islem(
        () => _vt.batch((b) {
          for (final (g, veri) in yeniHazir) {
            b.customStatement(
              'UPDATE degisiklik SET hazir = ? '
              'WHERE ortak = ? AND kayit = ? AND alan = ? AND zaman = ?',
              [veri, yer.index, g.kayit, g.alan, g.zaman],
            );
          }
        }),
      );
    }
    return Paket._(canlandir, degerler, gidenler);
  }

  /// [paket] [yer]e ulaştı. [gecersiz], sunucuda gönderilenden farklı
  /// kalanlardır ve yazılır. Arada yeniden değişen alan beklemeye devam eder.
  /// [sira] boşsa arada başka telefon da yazmıştır; yeniden okunmalıdır.
  Future<void> gonderildi(
    Yer yer,
    Paket paket,
    List<SunucuDegeri> gecersiz, {
    int? sira,
  }) async {
    final (alan, anahtar) = await _alan(yer);
    final ortakVar = (await _ortaklik())?.alan != null;
    // Sunucuda silinmiş iş öbür alana taşınmış olabilir: okunana kadar durur,
    // değişikliği de bekler.
    final okunacak = {
      if (ortakVar && sira == null)
        for (final d in gecersiz)
          if (d.silindi) anahtar.kimlik(d.kayit),
    };
    final acilan = await _ac(alan, anahtar, [
      for (final d in gecersiz)
        if (!okunacak.contains(anahtar.kimlik(d.kayit))) d,
    ]);
    final gidenler = [
      for (final g in paket._gidenler)
        if (!okunacak.contains(g.kayit)) g,
    ];
    await _islem(() async {
      await _vt.batch((b) {
        final guncel = [TableUpdate.onTable(_vt.degisiklikler)];
        for (final g in gidenler) {
          b.customStatement(
            'UPDATE degisiklik SET bekliyor = 0, hazir = NULL '
            'WHERE ortak = ? AND kayit = ? AND alan = ? AND zaman = ?',
            [yer.index, g.kayit, g.alan, g.zaman],
            guncel,
          );
        }
        for (final (kayit, silindi) in {
          for (final g in gidenler) (g.kayit, g.silindi ?? false),
        }) {
          b.customStatement(
            silindi
                ? 'DELETE FROM esitlenen WHERE ortak = ? AND kayit = ?'
                : 'INSERT OR IGNORE INTO esitlenen (ortak, kayit) '
                      'VALUES (?, ?)',
            [yer.index, kayit],
          );
        }
      });
      if (acilan.isNotEmpty) await _gecersizleriYaz(yer, acilan, ortakVar);
      if (sira != null) await _siraYaz(yer, sira);
    });
    if (gecersiz.isNotEmpty) _denetlenecek = true;
  }

  Future<void> _gecersizleriYaz(
    Yer yer,
    List<Gelen> gelen,
    bool ortakVar,
  ) async {
    final once = await _oku();
    final sonra = _kopya(once);
    final kisiselde = yer == Yer.kisisel;
    Birlestirme(
      kisiselde ? sonra.kisisel : sonra.ortak,
      simdi: _simdi().millisecondsSinceEpoch,
      butun: false,
      vazgecilen: _vazgecilen[yer],
      oteki: kisiselde ? sonra.ortak : null,
      otekiBelirsiz: kisiselde && ortakVar,
    ).isle(gelen);
    await _yaz(once, sonra);
  }

  /// [yer]deki her şeyi gönderilecek yapar ve okumayı sıfırdan başlatır.
  /// Değişiklik anları korunur; bilinmiyorsa kaydın oluştuğu andır.
  Future<void> hepsiBeklesin([Yer yer = Yer.kisisel]) => _hepsiBeklesin(yer);

  /// Sunucudaki kopya yenilenmiş: [hepsiBeklesin] ve yeni [nesil], birlikte.
  Future<void> bastan(Yer yer, String nesil) =>
      _hepsiBeklesin(yer, nesil: Value(nesil));

  Future<void> _hepsiBeklesin(
    Yer yer, {
    Value<String> nesil = const Value.absent(),
  }) => _islem(() async {
    final once = await _oku();
    final hepsi = _kopya(once);
    final sonra = yer == Yer.kisisel ? hepsi.kisisel : hepsi.ortak;
    for (final MapEntry(key: tur, value: kayitlar) in sonra.kayitlar.entries) {
      if (tur == 'ayar') continue;
      for (final MapEntry(key: k, value: alanlar) in kayitlar.entries) {
        final izler = sonra.izler[k] ??= {};
        for (final alan in yer.alanlar(tur).values.toSet()) {
          final eski = izler[alan];
          final bos =
              jsonEncode(alanDegeri(alanlar, alan)) ==
              jsonEncode(varsayilan(alan));
          if (eski == null && bos) continue;
          izler[alan] = (
            zaman: eski?.zaman ?? olusmaAni(k),
            bekliyor: true,
            silindi: null,
            hazir: null,
          );
        }
      }
    }
    sonra.esitlenen.clear();
    await _yaz(once, hepsi);
    _denetlenecek = true;
    if (yer == Yer.ortak) {
      await _vt
          .update(_vt.ortakliklar)
          .write(OrtakliklarCompanion(sira: const Value(0), nesil: nesil));
      return;
    }
    final h = await _hesap();
    await hesabaYaz(
      HesaplarCompanion(
        sira: const Value(0),
        nesil: nesil,
        // Daha hiç eşitlenmemişse hesabın ayarları da daha alınmamıştır:
        // ilk okunan, açılamayan bir kopya olabilir.
        ilk: h.sonEsitleme == null ? const Value(true) : const Value.absent(),
      ),
    );
  });

  /// Bekleyenlerden sunucunun kabul etmeyeceği kadar ileri olanları
  /// [enIleri]ye çeker. Sunucunun şimdisine çekilmez: saati biraz ileri bir
  /// telefonun görülmüş değişikliğinden geriye düşer, sonraki düzenleme
  /// kaybolurdu. Saklanır: yineleyince aynı zaman gider.
  Future<void> saatiDuzelt(Yer yer, int enIleri) => _islem(
    () => _vt.customUpdate(
      'UPDATE degisiklik SET zaman = ?1, hazir = NULL '
      'WHERE ortak = ?2 AND bekliyor = 1 AND zaman > ?1',
      variables: [Variable(enIleri), Variable(yer.index)],
      updates: {_vt.degisiklikler},
    ),
  );

  // --- Gelen ---

  Future<List<Gelen>> _ac(
    String alan,
    Sifreleme sifreleme,
    List<SunucuDegeri> degerler,
  ) => Future.wait([
    for (final d in degerler)
      if (d.silindi)
        Future.syncValue(GelenSilindi(sifreleme.kimlik(d.kayit), d.zaman))
      else if (d.canlandi)
        Future.syncValue(GelenCanlandi(sifreleme.kimlik(d.kayit), d.zaman))
      else
        _acAlan(alan, sifreleme, (
          kayit: d.kayit,
          etiket: d.etiket!,
          zaman: d.zaman,
          veri: d.veri!,
        )),
  ]);

  Future<Gelen> _acAlan(
    String hesapAlani,
    Sifreleme sifreleme,
    Yabanci ham, {
    bool saklanan = false,
  }) async {
    final kimlik = sifreleme.kimlik(ham.kayit);
    final yer = sifreleme.tani(ham.etiket);
    if (yer == null) return GelenYabanci(kimlik, ham);
    final (tur, alan) = yer;
    try {
      final deger = await sifreleme.coz((
        alan: kimlikBaytlari(hesapAlani),
        kayit: ham.kayit,
        etiket: ham.etiket,
        zaman: ham.zaman,
      ), ham.veri);
      if (degerGecerli(alan, deger)) {
        return GelenAlan(
          kimlik,
          ham.zaman,
          tur: tur,
          alan: alan,
          deger: tur == 'ayar' ? _taninanAyarlar(deger! as Map) : deger,
          ham: ham,
          saklanan: saklanan,
        );
      }
    } on AcilamadiHatasi {
      // Değer saklanır; ötekiler durmaz.
    }
    return GelenYabanci(kimlik, ham);
  }

  static Map<String, Object?> _taninanAyarlar(Map<Object?, Object?> gelen) => {
    for (final MapEntry(:key, :value) in gelen.entries)
      if (AyarDeposu.yedeklenenler.contains(key)) key! as String: value,
  };

  /// Eskiden yazılamamış, şimdi yazılabilen değerler.
  Future<List<Gelen>> _saklananlar(
    Yer yer,
    String alan,
    Sifreleme sifreleme,
  ) async => [
    for (final y in await (_vt.select(
      _vt.yabancilar,
    )..where((y) => y.ortak.equals(yer == Yer.ortak))).get())
      if (await _acAlan(alan, sifreleme, (
            kayit: y.kayit,
            etiket: y.etiket,
            zaman: y.zaman,
            veri: y.veri,
          ), saklanan: true)
          case final GelenAlan g)
        g,
  ];

  // --- Giden ---

  /// Ayarlar değiştikçe tek kayıt olarak gönderilir; değişiklik son gönderilen
  /// veya alınanla karşılaştırılarak bulunur.
  Future<void> _ayarlariDenetle() async {
    // Satır işlemin içinde okunur: o an gelen ayar değişmiş sanılmasın.
    final h = await _hesap();
    final d = Defter(Yer.kisisel);
    await _ayarlariOku(d);
    final simdiki = _ayarMetni(d);
    if (simdiki == null || simdiki == h.ayarlar) return;
    await _vt.batch(
      (b) => b.degisti(Yer.kisisel, 'ayar', ayarKaydi, const [
        'tercihler',
      ], _simdi()),
    );
    await hesabaYaz(HesaplarCompanion(ayarlar: Value(simdiki)));
  }

  static String? _ayarMetni(Defter d) =>
      switch (d.kayitlar['ayar']![ayarKaydi]?['tercihler']) {
        final Map<String, Object?> t => jsonEncode(SplayTreeMap.of(t)),
        _ => null,
      };

  Future<
    List<({String tur, String kimlik, Alanlar? alanlar, Map<String, Iz> izler})>
  >
  _sec(
    Yer yer,
    int enCok, {
    required Asama? asama,
    required Set<String> atla,
  }) async {
    final sira = [for (final (i, t) in yer.turler.indexed) "WHEN '$t' THEN $i"]
        .join(' ');
    // Fazladan satır, son kaydın bütün alanlarının geldiğini gösterir.
    final satirlar = await _vt
        .customSelect(
          'SELECT * FROM degisiklik d WHERE d.ortak = ? AND $_gidebilir '
          '${asama == null ? '' : 'AND ${asama._kosul} '}'
          'AND d.kayit NOT IN (SELECT value FROM json_each(?)) '
          'ORDER BY d.silindi IS 1, CASE d.tur $sira ELSE 9 END, d.kayit '
          'LIMIT ?',
          variables: [
            Variable(yer.index),
            Variable(jsonEncode([...atla])),
            Variable(enCok + 30),
          ],
        )
        .get();
    final gruplar = <String, ({String tur, Map<String, Iz> izler})>{};
    for (final s in satirlar) {
      final grup = gruplar[s.read<String>('kayit')] ??= (
        tur: s.read('tur'),
        izler: {},
      );
      grup.izler[s.read<String>('alan')] = _izOku(s);
    }
    if (satirlar.length == enCok + 30) gruplar.remove(gruplar.keys.last);

    final secilen = <String, ({String tur, Map<String, Iz> izler})>{};
    var kac = 0;
    for (final MapEntry(key: k, value: g) in gruplar.entries) {
      if (k != ayarKaydi && !kimlikGecerli(k)) continue;
      // Tek kaydı sığmayan sınır onu durdurmaz; bölünemez.
      if (secilen.isNotEmpty && kac + g.izler.length > enCok) break;
      kac += g.izler.length;
      secilen[k] = g;
    }
    final iki = await _oku(yalniz: {...secilen.keys});
    final d = yer == Yer.kisisel ? iki.kisisel : iki.ortak;
    for (final MapEntry(key: k, value: g) in secilen.entries) {
      if (g.izler['an'] case final an?) {
        d.kayitlar['tasindi']![k] = {'an': an.zaman};
      }
    }
    return [
      for (final MapEntry(key: k, value: g) in secilen.entries)
        if (d.kayitlar[g.tur]?[k] case final alanlar
            when alanlar != null ||
                g.izler.values.every((i) => i.silindi != null))
          (tur: g.tur, kimlik: k, alanlar: alanlar, izler: g.izler),
    ];
  }

  // --- Defter ---

  static Iz _izOku(QueryRow s) => (
    zaman: s.read('zaman'),
    bekliyor: s.read('bekliyor'),
    silindi: s.readNullable('silindi'),
    hazir: s.readNullable('hazir'),
  );

  /// Veritabanındaki her şey; [yalniz] verilirse yalnız o kayıtlar, durumları
  /// olmadan.
  Future<_Defterler> _oku({Set<String>? yalniz}) async {
    final iki = (kisisel: Defter(Yer.kisisel), ortak: Defter(Yer.ortak));
    Defter defter(QueryRow s) =>
        s.read<bool>('ortak') ? iki.ortak : iki.kisisel;
    Future<List<QueryRow>> sec(
      String tablo,
      String sutun, {
      String sutunlar = '*',
      String son = '',
    }) => _vt
        .customSelect(
          'SELECT $sutunlar FROM $tablo '
          '${yalniz == null ? '' : 'WHERE $sutun IN '
                    '(SELECT value FROM json_each(?))'} $son',
          variables: [
            if (yalniz != null) Variable(jsonEncode([...yalniz])),
          ],
        )
        .get();

    if (yalniz == null) {
      for (final s in await sec('degisiklik', 'kayit')) {
        final izler = defter(s).izler[s.read<String>('kayit')] ??= {};
        izler[s.read<String>('alan')] = _izOku(s);
        if (s.read<String>('tur') == 'tasindi' &&
            s.read<String>('alan') == 'an') {
          iki.kisisel.kayitlar['tasindi']![s.read<String>('kayit')] = {
            'an': s.read<int>('zaman'),
          };
        }
      }
      for (final s in await sec('esitlenen', 'kayit')) {
        defter(s).esitlenen.add(s.read('kayit'));
      }
      for (final y in await _vt.select(_vt.yabancilar).get()) {
        final d = y.ortak ? iki.ortak : iki.kisisel;
        d.yabancilar[(sifreleme.kimlik(y.kayit), base64Encode(y.etiket))] = (
          kayit: y.kayit,
          etiket: y.etiket,
          zaman: y.zaman,
          veri: y.veri,
        );
      }
    }

    final etiketler = <String, List<String>>{};
    for (final s in await sec('gorev_etiket', 'gorev', son: 'ORDER BY sira')) {
      (etiketler[s.read<String>('gorev')] ??= []).add(s.read('etiket'));
    }
    for (final (tur, tablo, sutunlar) in const [
      ('liste', 'liste k', '*'),
      ('etiket', 'etiket k', '*, 0 AS ortak'),
      ('gorev', 'gorev k', '*'),
      (
        'alt_gorev',
        'alt_gorev k JOIN gorev g ON g.kimlik = k.gorev',
        'k.*, g.ortak',
      ),
      ('cihaz', 'cihaz k', '*, 0 AS ortak'),
    ]) {
      for (final s in await sec(tablo, 'k.kimlik', sutunlar: sutunlar)) {
        final k = s.read<String>('kimlik');
        final d = defter(s);
        d.kayitlar[tur]![k] = satirdanAlanlar(
          d.yer,
          tur,
          s.data,
          etiketler[k] ?? const [],
        );
      }
    }
    for (final s in await sec('kapanan_liste', 'kimlik')) {
      iki.ortak.kayitlar['liste']![s.read<String>('kimlik')] = {
        'son': s.read<String>('son'),
      };
    }
    await _ekleriOku(iki.kisisel, yalniz);
    await _ayarlariOku(iki.kisisel);
    return iki;
  }

  /// Ekin tablosu yoktur: değerleri ortak işin etiketleri ve ortak listenin
  /// sırasıdır, açıldığı izinden bellidir.
  Future<void> _ekleriOku(Defter d, Set<String>? yalniz) async {
    final ekler = d.kayitlar['ek']!;
    bool var_(String e) =>
        yalniz?.contains(e) ?? (d.izler[e]?.containsKey('kayit') ?? false);
    for (final s
        in await _vt
            .customSelect('SELECT kimlik, sira FROM liste WHERE ortak = 1')
            .get()) {
      final k = s.read<String>('kimlik');
      if (!var_(ekKimligi(k))) continue;
      ekler[ekKimligi(k)] = {'kayit': k, 'sira': s.read<int>('sira')};
    }
    final gorevler = <String, List<String>>{};
    for (final s
        in await _vt
            .customSelect(
              'SELECT g.kimlik, e.etiket FROM gorev g '
              'LEFT JOIN gorev_etiket e ON e.gorev = g.kimlik '
              'WHERE g.ortak = 1 ORDER BY e.sira',
            )
            .get()) {
      final adlar = gorevler[s.read<String>('kimlik')] ??= [];
      if (s.readNullable<String>('etiket') case final e?) adlar.add(e);
    }
    for (final MapEntry(key: k, value: etiketler) in gorevler.entries) {
      if (!var_(ekKimligi(k))) continue;
      ekler[ekKimligi(k)] = {'kayit': k, 'etiketler': etiketler};
    }
  }

  Future<void> _ayarlariOku(Defter d) async {
    final ayarlar = {
      for (final a in await _vt.select(_vt.ayarlar).get())
        if (AyarDeposu.yedeklenenler.contains(a.ad)) a.ad: a.deger,
    };
    if (ayarlar.isNotEmpty) {
      d.kayitlar['ayar']![ayarKaydi] = {'tercihler': ayarlar};
    }
  }

  static _Defterler _kopya(_Defterler d) =>
      (kisisel: _defterKopyasi(d.kisisel), ortak: _defterKopyasi(d.ortak));

  static Defter _defterKopyasi(Defter d) {
    final k = Defter(d.yer);
    for (final MapEntry(key: tur, value: kayitlar) in d.kayitlar.entries) {
      k.kayitlar[tur]!.addAll({
        for (final MapEntry(:key, :value) in kayitlar.entries) key: {...value},
      });
    }
    k.izler.addAll({
      for (final MapEntry(:key, :value) in d.izler.entries) key: {...value},
    });
    k.esitlenen.addAll(d.esitlenen);
    k.yabancilar.addAll(d.yabancilar);
    return k;
  }

  /// Tabloların satırları. Ortak işin etiketleri ve ortak listenin sırası
  /// kişinin ekinden gelir.
  static Map<String, Map<String, _Satir>> _satirlar(_Defterler d) {
    final ekler = d.kisisel.kayitlar['ek']!;
    Object? ek(String k, String alan) =>
        alanDegeri(ekler[ekKimligi(k)] ?? const {}, alan);
    final tablolar = <String, Map<String, _Satir>>{
      'kapanan_liste': {},
      for (final t in const ['liste', 'etiket', 'gorev', 'alt_gorev', 'cihaz'])
        t: {},
    };
    for (final (yer, defter) in [
      (Yer.kisisel, d.kisisel),
      (Yer.ortak, d.ortak),
    ]) {
      for (final MapEntry(key: tur, value: kayitlar)
          in defter.kayitlar.entries) {
        final tablo = tablolar[tur];
        if (tablo == null) continue;
        for (final MapEntry(key: k, value: a) in kayitlar.entries) {
          if (a['son'] case final son?) {
            tablolar['kapanan_liste']![k] = (
              sutunlar: {'son': son},
              etiketler: const [],
            );
            continue;
          }
          final ortakta = yer == Yer.ortak;
          tablo[k] = (
            sutunlar: {
              ...alanlardanSutunlar(yer, tur, a),
              if (tur == 'liste' && ortakta) 'sira': ek(k, 'sira'),
              if (tur == 'liste' || tur == 'gorev') 'ortak': yer.index,
            },
            etiketler: tur != 'gorev'
                ? const []
                : (ortakta ? ek(k, 'etiketler') : alanDegeri(a, 'etiketler'))!
                      as List,
          );
        }
      }
    }
    return tablolar;
  }

  /// [once] ile [sonra] arasındaki farkı yazar.
  Future<void> _yaz(_Defterler once, _Defterler sonra) async {
    final eskiler = _satirlar(once);
    final yeniler = _satirlar(sonra);
    // Bağlar işlem bitince denetlenir; kayıtlar sırasız yazılabilir.
    await _vt.customStatement('PRAGMA defer_foreign_keys = ON');
    await _vt.batch((b) {
      for (final MapEntry(key: tablo, value: yeni) in yeniler.entries) {
        final eski = eskiler[tablo]!;
        for (final MapEntry(key: k, value: s) in yeni.entries) {
          _kaydiYaz(b, tablo, k, eski[k], s);
        }
        for (final k in eski.keys) {
          if (!yeni.containsKey(k)) _kaydiSil(b, tablo, k);
        }
      }
      if (sonra.kisisel.kayitlar['ayar']![ayarKaydi] case final ayar?) {
        _ayarlariYaz(b, once.kisisel.kayitlar['ayar']![ayarKaydi], ayar);
      }
      _izleriYaz(b, once.kisisel, sonra.kisisel);
      _izleriYaz(b, once.ortak, sonra.ortak);
    });
  }

  List<TableUpdate> _guncel(String tablo) => [TableUpdate(tablo)];

  void _kaydiYaz(Batch b, String tablo, String k, _Satir? eski, _Satir yeni) {
    if (jsonEncode(eski?.sutunlar) != jsonEncode(yeni.sutunlar)) {
      final sutunlar = {'kimlik': k, ...yeni.sutunlar};
      final adlar = sutunlar.keys;
      b.customStatement(
        'INSERT INTO $tablo (${adlar.join(', ')}) '
        'VALUES (${List.filled(adlar.length, '?').join(', ')}) '
        'ON CONFLICT (kimlik) DO UPDATE SET '
        '${adlar.skip(1).map((s) => '$s = excluded.$s').join(', ')}',
        [...sutunlar.values],
        _guncel(tablo),
      );
    }
    final etiketler = yeni.etiketler;
    if (etiketler.join(' ') == (eski?.etiketler ?? const []).join(' ')) return;
    b.customStatement('DELETE FROM gorev_etiket WHERE gorev = ?', [
      k,
    ], _guncel('gorev_etiket'));
    for (final (i, e) in etiketler.indexed) {
      b.customStatement(
        'INSERT INTO gorev_etiket (gorev, etiket, sira) VALUES (?, ?, ?)',
        [k, e, i],
      );
    }
  }

  void _kaydiSil(Batch b, String tur, String k) {
    if (tur == 'gorev') {
      for (final t in ['hatirlatma', 'gorev_etiket']) {
        b.customStatement('DELETE FROM $t WHERE gorev = ?', [k], _guncel(t));
      }
    }
    b.customStatement('DELETE FROM $tur WHERE kimlik = ?', [k], _guncel(tur));
  }

  /// Yalnız telefonda hiç yazılmamış ayarlar eklenir.
  void _ayarlariYaz(Batch b, Alanlar? eski, Alanlar yeni) {
    final duran = eski?['tercihler'] as Map<String, Object?>?;
    for (final MapEntry(key: ad, value: deger)
        in (yeni['tercihler']! as Map<String, Object?>).entries) {
      if (duran?.containsKey(ad) ?? false) continue;
      b.customStatement('INSERT INTO ayar (ad, deger) VALUES (?, ?)', [
        ad,
        deger,
      ], _guncel('ayar'));
    }
  }

  void _izleriYaz(Batch b, Defter once, Defter sonra) {
    final guncel = _guncel('degisiklik');
    final ortak = sonra.yer.index;
    for (final MapEntry(key: k, value: izler) in sonra.izler.entries) {
      final eski = once.izler[k] ?? const {};
      for (final MapEntry(key: alan, value: i) in izler.entries) {
        if (eski[alan] == i) continue;
        b.customStatement(
          'INSERT OR REPLACE INTO degisiklik '
          '(ortak, tur, kayit, alan, zaman, bekliyor, silindi, hazir) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [
            ortak,
            sonra.turu(k) ?? once.turu(k) ?? (k == ayarKaydi ? 'ayar' : ''),
            k,
            alan,
            i.zaman,
            if (i.bekliyor) 1 else 0,
            switch (i.silindi) {
              null => null,
              true => 1,
              false => 0,
            },
            i.hazir,
          ],
          guncel,
        );
      }
    }
    for (final MapEntry(key: k, value: izler) in once.izler.entries) {
      for (final alan in izler.keys) {
        if (sonra.izler[k]?.containsKey(alan) ?? false) continue;
        b.customStatement(
          'DELETE FROM degisiklik WHERE ortak = ? AND kayit = ? AND alan = ?',
          [ortak, k, alan],
          guncel,
        );
      }
    }
    for (final k in sonra.esitlenen.difference(once.esitlenen)) {
      b.customStatement('INSERT INTO esitlenen (ortak, kayit) VALUES (?, ?)', [
        ortak,
        k,
      ]);
    }
    for (final k in once.esitlenen.difference(sonra.esitlenen)) {
      b.customStatement('DELETE FROM esitlenen WHERE ortak = ? AND kayit = ?', [
        ortak,
        k,
      ]);
    }
    for (final MapEntry(key: a, value: y) in once.yabancilar.entries) {
      if (sonra.yabancilar[a] != y) {
        b.customStatement(
          'DELETE FROM yabanci WHERE ortak = ? AND kayit = ? AND etiket = ?',
          [ortak, y.kayit, y.etiket],
        );
      }
    }
    for (final MapEntry(key: a, value: y) in sonra.yabancilar.entries) {
      if (once.yabancilar[a] != y) {
        b.customStatement(
          'INSERT INTO yabanci (ortak, kayit, etiket, zaman, veri) '
          'VALUES (?, ?, ?, ?, ?)',
          [ortak, y.kayit, y.etiket, y.zaman, y.veri],
        );
      }
    }
  }
}
