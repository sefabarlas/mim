import 'dart:collection';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/birlestirme.dart';
import 'package:mim/features/esitleme/domain/deger.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Tek istekte gidecek değişiklikler.
class Paket {
  const new _(this.canlandir, this.degerler, this._gidenler);

  /// Silindikten sonra geri gelen kayıtlar.
  final List<SunucuDegeri> canlandir;

  /// Değerler ve kalıcı silmeler.
  final List<SunucuDegeri> degerler;

  final List<_Giden> _gidenler;
}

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
  final String _cihaz;
  final DateTime Function() _simdi;

  /// Kurallar denetlenmeyi bekliyor mu. Açılışta bir kez denetlenir: yarım
  /// kalan tur ve yeni sürümün artık tanıdığı değerler böyle toplanır.
  var _denetlenecek = true;

  /// Yeniden okuma bitene kadar, silinmesinden vazgeçilen kayıtlar.
  final _vazgecilen = <String>{};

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
                'SELECT 1 FROM degisiklik WHERE bekliyor = 1 LIMIT 1',
              )
              .get())
          .isNotEmpty;
    });
  }

  static Selectable<int> _bekleyenSorgusu(Veritabani vt) => vt
      .customSelect(
        'SELECT count(DISTINCT kayit) AS kac FROM degisiklik '
        "WHERE bekliyor = 1 AND tur NOT IN ('ayar', 'cihaz')",
        readsFrom: {vt.degisiklikler},
      )
      .map((s) => s.read<int>('kac'));

  /// Girilmiş hesap; çıkıldıysa veya başka hesaba girildiyse `null`.
  Future<HesapKaydi?> hesap() => (_vt.select(
    _vt.hesaplar,
  )..where((h) => h.cihaz.equals(_cihaz))).getSingleOrNull();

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

  /// Baştan sona okunmuş değişiklikleri tek işlemde yazar. [tamKopya], sıfırdan
  /// okunduğunu söyler; [sira] okumanın bittiği yerdir. Her şeyin sıfırdan
  /// okunması gerekiyorsa `true` döner.
  Future<bool> isle(
    List<SunucuDegeri> gelen, {
    required bool tamKopya,
    required int sira,
  }) async {
    final h = await _hesap();
    if (gelen.isEmpty && !tamKopya && !_denetlenecek) {
      if (h.sira != sira) {
        await hesabaYaz(HesaplarCompanion(sira: Value(sira)));
      }
      return false;
    }
    final saklanan = tamKopya ? const <Gelen>[] : await _saklananlar(h.alan);
    final acilan = await _ac(h.alan, gelen);
    final eksik = await _islem(() async {
      final eksik = await _uygula(
        [...saklanan, ...acilan],
        butun: true,
        tamKopya: tamKopya,
        ayarAl: h.ilk,
      );
      await hesabaYaz(
        HesaplarCompanion(
          sira: Value(eksik ? 0 : sira),
          ilk: const Value(false),
        ),
      );
      return eksik;
    });
    _denetlenecek = eksik;
    if (!eksik) _vazgecilen.clear();
    return eksik;
  }

  /// Sıradaki değişiklikler; gönderilecek bir şey yoksa `null`. Bir kaydın
  /// değerleri hep aynı pakettedir. [yalnizSilme], hesabın yeri dolduğunda yer
  /// açan silmeleri tek başına verir.
  Future<Paket?> bekleyenler({
    int enCok = 500,
    int enCokBayt = 200000,
    bool yalnizSilme = false,
    Set<String> atla = const {},
  }) async {
    final h = await _hesap();
    final secilen = await _islem(() async {
      await _ayarlariDenetle();
      return await _sec(enCok, yalnizSilme: yalnizSilme, atla: atla);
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
              alan: kimlikBaytlari(h.alan),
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
        enCok: enCok,
        enCokBayt: enCokBayt,
        yalnizSilme: yalnizSilme,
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
              'WHERE kayit = ? AND alan = ? AND zaman = ?',
              [veri, g.kayit, g.alan, g.zaman],
            );
          }
        }),
      );
    }
    return Paket._(canlandir, degerler, gidenler);
  }

  /// [paket] sunucuya ulaştı. [gecersiz], sunucuda gönderilenden farklı
  /// kalanlardır ve yazılır. Arada yeniden değişen alan beklemeye devam eder.
  Future<void> gonderildi(
    Paket paket,
    List<SunucuDegeri> gecersiz, {
    int? sira,
  }) async {
    final h = await _hesap();
    final acilan = await _ac(h.alan, gecersiz);
    await _islem(() async {
      await _vt.batch((b) {
        final guncel = [TableUpdate.onTable(_vt.degisiklikler)];
        for (final g in paket._gidenler) {
          b.customStatement(
            'UPDATE degisiklik SET bekliyor = 0, hazir = NULL '
            'WHERE kayit = ? AND alan = ? AND zaman = ?',
            [g.kayit, g.alan, g.zaman],
            guncel,
          );
        }
        for (final (kayit, silindi) in {
          for (final g in paket._gidenler) (g.kayit, g.silindi ?? false),
        }) {
          b.customStatement(
            silindi
                ? 'DELETE FROM esitlenen WHERE kayit = ?'
                : 'INSERT OR IGNORE INTO esitlenen (kayit) VALUES (?)',
            [kayit],
          );
        }
      });
      if (acilan.isNotEmpty) await _uygula(acilan, butun: false);
      if (sira != null) {
        await hesabaYaz(HesaplarCompanion(sira: Value(sira)));
      }
    });
    if (acilan.isNotEmpty) _denetlenecek = true;
  }

  /// Telefondaki her şeyi gönderilecek yapar ve okumayı sıfırdan başlatır.
  /// Değişiklik anları korunur; bilinmiyorsa kaydın oluştuğu andır.
  Future<void> hepsiBeklesin() => _hepsiBeklesin();

  /// Sunucudaki kopya yenilenmiş: [hepsiBeklesin] ve yeni [nesil], birlikte.
  Future<void> bastan(String nesil) => _hepsiBeklesin(nesil: Value(nesil));

  Future<void> _hepsiBeklesin({Value<String> nesil = const Value.absent()}) =>
      _islem(() async {
        final d = await _oku();
        final sonra = _kopya(d);
        for (final MapEntry(key: tur, value: kayitlar) in d.kayitlar.entries) {
          if (tur == 'ayar') continue;
          for (final MapEntry(key: k, value: alanlar) in kayitlar.entries) {
            final izler = sonra.izler[k] ??= {};
            for (final alan in esitlenenAlanlar[tur]!.values.toSet()) {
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
        await _yaz(d, sonra);
        final h = await _hesap();
        await hesabaYaz(
          HesaplarCompanion(
            sira: const Value(0),
            nesil: nesil,
            // Daha hiç eşitlenmemişse hesabın ayarları da daha alınmamıştır:
            // ilk okunan, açılamayan bir kopya olabilir.
            ilk: h.sonEsitleme == null
                ? const Value(true)
                : const Value.absent(),
          ),
        );
        _denetlenecek = true;
      });

  /// Bekleyenlerden sunucunun kabul etmeyeceği kadar ileri olanları
  /// [enIleri]ye çeker. Sunucunun şimdisine çekilmez: saati biraz ileri bir
  /// telefonun görülmüş değişikliğinden geriye düşer, sonraki düzenleme
  /// kaybolurdu. Saklanır: yineleyince aynı zaman gider.
  Future<void> saatiDuzelt(int enIleri) => _islem(
    () => _vt.customUpdate(
      'UPDATE degisiklik SET zaman = ?1, hazir = NULL '
      'WHERE bekliyor = 1 AND zaman > ?1',
      variables: [Variable(enIleri)],
      updates: {_vt.degisiklikler},
    ),
  );

  // --- Gelen ---

  Future<List<Gelen>> _ac(String alan, List<SunucuDegeri> degerler) =>
      Future.wait([
        for (final d in degerler)
          if (d.silindi)
            Future.syncValue(GelenSilindi(sifreleme.kimlik(d.kayit), d.zaman))
          else if (d.canlandi)
            Future.syncValue(GelenCanlandi(sifreleme.kimlik(d.kayit), d.zaman))
          else
            _acAlan(alan, (
              kayit: d.kayit,
              etiket: d.etiket!,
              zaman: d.zaman,
              veri: d.veri!,
            )),
      ]);

  Future<Gelen> _acAlan(
    String hesapAlani,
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
  Future<List<Gelen>> _saklananlar(String alan) async => [
    for (final y in await _vt.select(_vt.yabancilar).get())
      if (await _acAlan(alan, (
            kayit: y.kayit,
            etiket: y.etiket,
            zaman: y.zaman,
            veri: y.veri,
          ), saklanan: true)
          case final GelenAlan g)
        g,
  ];

  Future<bool> _uygula(
    List<Gelen> gelen, {
    required bool butun,
    bool tamKopya = false,
    bool ayarAl = false,
  }) async {
    final once = await _oku();
    final sonra = _kopya(once);
    final birlestirme = Birlestirme(
      sonra,
      simdi: _simdi().millisecondsSinceEpoch,
      butun: butun,
      tamKopya: tamKopya,
      ayarAl: ayarAl,
      vazgecilen: _vazgecilen,
    )..isle(gelen);
    await _yaz(once, sonra);
    if (ayarAl && gelen.any((g) => g.kimlik == ayarKaydi)) {
      await hesabaYaz(HesaplarCompanion(ayarlar: Value(_ayarMetni(sonra))));
    }
    return birlestirme.eksik;
  }

  // --- Giden ---

  /// Ayarlar değiştikçe tek kayıt olarak gönderilir; değişiklik son gönderilen
  /// veya alınanla karşılaştırılarak bulunur.
  Future<void> _ayarlariDenetle() async {
    // Satır işlemin içinde okunur: o an gelen ayar değişmiş sanılmasın.
    final h = await _hesap();
    final d = Defter();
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
    int enCok, {
    required bool yalnizSilme,
    required Set<String> atla,
  }) async {
    final sira = [
      for (final (i, t) in esitlenenTurler.indexed) "WHEN '$t' THEN $i",
    ].join(' ');
    // Fazladan satır, son kaydın bütün alanlarının geldiğini gösterir.
    final satirlar = await _vt
        .customSelect(
          'SELECT * FROM degisiklik WHERE bekliyor = 1 '
          '${yalnizSilme ? 'AND silindi = 1 ' : ''}'
          'AND kayit NOT IN (SELECT value FROM json_each(?)) '
          'ORDER BY silindi IS 1, CASE tur $sira ELSE 9 END, kayit '
          'LIMIT ?',
          variables: [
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
    final d = await _oku(yalniz: {...secilen.keys});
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
  Future<Defter> _oku({Set<String>? yalniz}) async {
    final d = Defter();
    final kosul = yalniz == null
        ? ''
        : 'WHERE %s IN (${List.filled(yalniz.length, '?').join(', ')})';
    final degiskenler = [for (final k in yalniz ?? const {}) Variable(k)];
    Future<List<QueryRow>> sec(String tablo, String sutun, [String son = '']) =>
        _vt
            .customSelect(
              'SELECT * FROM $tablo ${kosul.replaceFirst('%s', sutun)} $son',
              variables: degiskenler,
            )
            .get();

    final etiketler = <String, List<String>>{};
    for (final s in await sec('gorev_etiket', 'gorev', 'ORDER BY sira')) {
      (etiketler[s.read<String>('gorev')] ??= []).add(s.read('etiket'));
    }
    for (final tur in esitlenenTurler) {
      if (tur == 'ayar') continue;
      for (final s in await sec(tur, 'kimlik')) {
        final k = s.read<String>('kimlik');
        d.kayitlar[tur]![k] = satirdanAlanlar(
          tur,
          s.data,
          etiketler[k] ?? const [],
        );
      }
    }
    await _ayarlariOku(d);
    if (yalniz != null) return d;

    for (final s in await sec('degisiklik', 'kayit')) {
      (d.izler[s.read<String>('kayit')] ??= {})[s.read<String>('alan')] =
          _izOku(s);
    }
    d.esitlenen.addAll([
      for (final s in await sec('esitlenen', 'kayit')) s.read('kayit'),
    ]);
    for (final y in await _vt.select(_vt.yabancilar).get()) {
      d.yabancilar[(sifreleme.kimlik(y.kayit), base64Encode(y.etiket))] = (
        kayit: y.kayit,
        etiket: y.etiket,
        zaman: y.zaman,
        veri: y.veri,
      );
    }
    return d;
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

  static Defter _kopya(Defter d) {
    final k = Defter();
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

  /// [once] ile [sonra] arasındaki farkı yazar.
  Future<void> _yaz(Defter once, Defter sonra) async {
    // Bağlar işlem bitince denetlenir; kayıtlar sırasız yazılabilir.
    await _vt.customStatement('PRAGMA defer_foreign_keys = ON');
    await _vt.batch((b) {
      for (final tur in esitlenenTurler) {
        final eski = once.kayitlar[tur]!;
        final yeni = sonra.kayitlar[tur]!;
        for (final MapEntry(key: k, value: a) in yeni.entries) {
          if (tur == 'ayar') {
            _ayarlariYaz(b, eski[k], a);
          } else {
            _kaydiYaz(b, tur, k, eski[k], a);
          }
        }
        for (final k in eski.keys) {
          if (!yeni.containsKey(k)) _kaydiSil(b, tur, k);
        }
      }
      _izleriYaz(b, once, sonra);
      for (final k in sonra.esitlenen.difference(once.esitlenen)) {
        b.customStatement('INSERT INTO esitlenen (kayit) VALUES (?)', [k]);
      }
      for (final k in once.esitlenen.difference(sonra.esitlenen)) {
        b.customStatement('DELETE FROM esitlenen WHERE kayit = ?', [k]);
      }
      for (final MapEntry(key: a, value: y) in once.yabancilar.entries) {
        if (sonra.yabancilar[a] != y) {
          b.customStatement(
            'DELETE FROM yabanci WHERE kayit = ? AND etiket = ?',
            [y.kayit, y.etiket],
          );
        }
      }
      for (final MapEntry(key: a, value: y) in sonra.yabancilar.entries) {
        if (once.yabancilar[a] != y) {
          b.customStatement(
            'INSERT INTO yabanci (kayit, etiket, zaman, veri) '
            'VALUES (?, ?, ?, ?)',
            [y.kayit, y.etiket, y.zaman, y.veri],
          );
        }
      }
    });
  }

  List<TableUpdate> _guncel(String tablo) => [TableUpdate(tablo)];

  void _kaydiYaz(Batch b, String tur, String k, Alanlar? eski, Alanlar yeni) {
    final sutunlar = {'kimlik': k, ...alanlardanSutunlar(tur, yeni)};
    if (eski == null ||
        jsonEncode(alanlardanSutunlar(tur, eski)) !=
            jsonEncode(alanlardanSutunlar(tur, yeni))) {
      final adlar = sutunlar.keys;
      b.customStatement(
        'INSERT INTO $tur (${adlar.join(', ')}) '
        'VALUES (${List.filled(adlar.length, '?').join(', ')}) '
        'ON CONFLICT (kimlik) DO UPDATE SET '
        '${adlar.skip(1).map((s) => '$s = excluded.$s').join(', ')}',
        [...sutunlar.values],
        _guncel(tur),
      );
    }
    if (tur != 'gorev') return;
    final etiketler = alanDegeri(yeni, 'etiketler')! as List;
    final eskiEtiketler = eski == null
        ? const <Object?>[]
        : alanDegeri(eski, 'etiketler')! as List;
    if (etiketler.join(' ') == eskiEtiketler.join(' ')) return;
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
    for (final MapEntry(key: k, value: izler) in sonra.izler.entries) {
      final eski = once.izler[k] ?? const {};
      for (final MapEntry(key: alan, value: i) in izler.entries) {
        if (eski[alan] == i) continue;
        b.customStatement(
          'INSERT OR REPLACE INTO degisiklik '
          '(tur, kayit, alan, zaman, bekliyor, silindi, hazir) '
          'VALUES (?, ?, ?, ?, ?, ?, ?)',
          [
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
          'DELETE FROM degisiklik WHERE kayit = ? AND alan = ?',
          [k, alan],
          guncel,
        );
      }
    }
  }
}
