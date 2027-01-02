import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/esitleyici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';

import 'sahte_sunucu.dart';
import 'uygulama.dart';

/// Testlerin ortak anahtarı.
final denemeAnahtari = Uint8List.fromList(
  List.generate(32, (i) => i * 7 % 251),
);

/// Aynı anda ilk kez giren öbür telefonun ürettiği anahtar.
final baskaAnahtar = Uint8List.fromList(List.generate(32, (i) => i));

/// [dosya]yı uygulamanın açtığı gibi, arka planda açar.
Veritabani dosyaVeritabani(File dosya) =>
    Veritabani(NativeDatabase.createInBackground(dosya, setup: kilidiBekle));

/// [ms] anında üretilmiş gibi UUID v7; aynı [zar] aynı kimlikleri verir.
String denemeKimligi(int ms, Random zar) {
  String hex(int n, int uzunluk) => n.toRadixString(16).padLeft(uzunluk, '0');
  final an = hex(ms, 12);
  return '${an.substring(0, 8)}-${an.substring(8)}-'
      '7${hex(zar.nextInt(1 << 12), 3)}-'
      '8${hex(zar.nextInt(1 << 12), 3)}-'
      '${hex(zar.nextInt(1 << 24), 6)}${hex(zar.nextInt(1 << 24), 6)}';
}

/// Hesaba girmiş telefon: gerçek veritabanı ve depolar, sahte sunucu.
class DenemeTelefonu {
  new _(
    this.vt,
    this.sunucu,
    this._cihaz,
    this._saat,
    this._zar,
    this._sifreleme,
  );

  /// [sunucu]daki [kisi]nin hesabına giren boş telefon.
  static Future<DenemeTelefonu> gir(
    SahteSunucu sunucu,
    DateTime Function() saat, {
    int tohum = 1,
    String kisi = 'kisi',
    Veritabani? vt,
    Uint8List? anahtar,
  }) async {
    final kapi = sunucu.baglan();
    final o = await kapi.gir(
      Saglayici.google,
      belge: kisi,
      sayi: await kapi.girisBasla(),
      platform: 'android',
    );
    return await kur(
      o,
      sunucu.baglan(o.jeton),
      saat,
      tohum: tohum,
      vt: vt,
      anahtar: anahtar,
    );
  }

  /// [oturum]u açılmış boş telefon; [sunucu] onun jetonuyla konuşur.
  static Future<DenemeTelefonu> kur(
    Oturum oturum,
    Sunucu sunucu,
    DateTime Function() saat, {
    required int tohum,
    Veritabani? vt,
    Uint8List? anahtar,
  }) async {
    // Her telefon ayrı bir veritabanıdır.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final t = DenemeTelefonu._(
      vt ?? bellekVeritabani(),
      sunucu,
      oturum.cihaz,
      saat,
      Random(tohum),
      await Sifreleme.kur(anahtar ?? denemeAnahtari),
    );
    await t.vt
        .into(t.vt.hesaplar)
        .insert(
          HesaplarCompanion.insert(
            cihaz: oturum.cihaz,
            alan: oturum.alan.id,
            nesil: oturum.alan.nesil,
          ),
        );
    return t;
  }

  /// Telefonun veritabanı.
  final Veritabani vt;

  /// Sunucuya bağlantısı.
  final Sunucu sunucu;

  /// Sahte sunucunun kopma ve kayıp ayarları.
  SahteBaglanti get baglanti => sunucu as SahteBaglanti;

  final String _cihaz;
  final DateTime Function() _saat;
  final Random _zar;
  final Sifreleme _sifreleme;
  Sifreleme? _ortakSifreleme;

  /// Telefonun saatinin sunucununkinden farkı.
  Duration saatFarki = Duration.zero;

  /// Telefonun saati.
  DateTime simdi() => _saat().add(saatFarki);

  String _kimlik() => denemeKimligi(simdi().millisecondsSinceEpoch, _zar);

  late final GorevDeposu gorevler = depo(vt);
  late final ListeDeposu listeler = ListeDeposu(
    vt,
    simdi: simdi,
    kimlikUret: _kimlik,
  );
  late final AltGorevDeposu altlar = AltGorevDeposu(
    vt,
    simdi: simdi,
    kimlikUret: _kimlik,
  );
  late final CopDeposu cop = CopDeposu(vt, simdi: simdi, kimlikUret: _kimlik);
  late final AyarDeposu ayarlar = AyarDeposu(vt);
  late final Birlestirici birlestirici = yeniBirlestirici();
  late final Birlestirici _esitleyen = yeniBirlestirici();
  late final Esitleyici esitleyici = Esitleyici(
    sunucu,
    _esitleyen,
    simdi: simdi,
    kur: () async {
      kurulma++;
      return kurulur;
    },
  );

  /// Eşitleme hatırlatmaları kaç kez kurdurdu.
  int kurulma = 0;

  /// Hatırlatmalar kurulabiliyor mu.
  bool kurulur = true;

  /// Bu telefondaki ortak anahtar; açılamıyorsa boştur.
  Sifreleme? get ortakSifreleme => _ortakSifreleme;
  set ortakSifreleme(Sifreleme? s) => _ortakSifreleme =
      birlestirici.ortakSifreleme = _esitleyen.ortakSifreleme = s;

  /// Mim yeniden açılmış gibi.
  Birlestirici yeniBirlestirici() =>
      Birlestirici(vt, _sifreleme, cihaz: _cihaz, simdi: simdi)
        ..ortakSifreleme = _ortakSifreleme;

  /// Mim yeniden açılmış gibi.
  Esitleyici yeniEsitleyici() =>
      Esitleyici(sunucu, yeniBirlestirici(), simdi: simdi);

  /// Bildirim düğmesininki gibi, aynı dosyaya ikinci bağlantı.
  GorevDeposu depo(Veritabani vt) =>
      GorevDeposu(vt, simdi: simdi, kimlikUret: _kimlik);

  Future<HesapKaydi> hesap() => vt.select(vt.hesaplar).getSingle();

  /// Sunucudaki her şeyi okur ve işler.
  Future<void> al() async {
    final h = await hesap();
    final eksik = await birlestirici.isle(
      kisisel: await _oku(h.alan, h.nesil, h.sira),
    );
    if (eksik) await al();
  }

  Future<Okunan> _oku(String alan, String nesil, int sira) async {
    final gelen = <SunucuDegeri>[];
    var (sonra, tam) = (sira, 0);
    while (true) {
      final o = await baglanti.oku(alan, nesil: nesil, sonra: sonra, tam: tam);
      gelen.addAll(o.degerler);
      (sonra, tam) = (o.son, o.tam);
      if (o.kalan == 0) break;
    }
    return (gelen: gelen, tamKopya: sira == 0, sira: sonra);
  }

  // --- Ortak alan ---

  /// Bu telefon [alan]ın anahtarını aldı; [karsiUye] daha katılmadıysa boştur.
  Future<void> ortakOl(
    Alan alan,
    Uint8List anahtar, {
    String uye = 'ben',
    String? karsiUye = 'o',
    String? ad,
  }) async {
    await vt
        .into(vt.ortakliklar)
        .insertOnConflictUpdate(
          OrtakliklarCompanion.insert(
            tek: const Value(1),
            kisisel: (await hesap()).alan,
            alan: Value(alan.id),
            nesil: Value(alan.nesil),
            uye: Value(uye),
            ad: Value(ad),
            karsiUye: Value(karsiUye),
          ),
        );
    ortakSifreleme = await Sifreleme.kur(anahtar, yer: Yer.ortak);
  }

  /// Silindi bilgileri kalkmışsa sıfırdan okur.
  Future<Okunan> _okuVeyaBastan(String alan, String nesil, int sira) async {
    try {
      return await _oku(alan, nesil, sira);
    } on Geride {
      return await _oku(alan, nesil, 0);
    }
  }

  Future<OrtaklikKaydi> ortaklik() => vt.select(vt.ortakliklar).getSingle();

  /// İki alanı birlikte okur: biri okunurken öbürü değişmişse yeniden bakar.
  Future<void> ikisiniAl() async {
    final h = await hesap();
    final ok = await ortaklik();
    Okunan ekle(Okunan a, Okunan b) =>
        (gelen: [...a.gelen, ...b.gelen], tamKopya: a.tamKopya, sira: b.sira);
    var k = await _okuVeyaBastan(h.alan, h.nesil, h.sira);
    var o = await _okuVeyaBastan(ok.alan!, ok.nesil!, ok.sira);
    var degisti = o.gelen.isNotEmpty;
    while (degisti) {
      final k2 = await _oku(h.alan, h.nesil, k.sira);
      k = ekle(k, k2);
      if (k2.gelen.isEmpty) break;
      final o2 = await _oku(ok.alan!, ok.nesil!, o.sira);
      o = ekle(o, o2);
      degisti = o2.gelen.isNotEmpty;
    }
    if (await birlestirici.isle(kisisel: k, ortak: o)) await ikisiniAl();
  }

  /// Bekleyenleri kurallardaki sırayla gönderir; [enCok] yazmadan sonra
  /// bağlantı kopar. Yeniden okumak gerekiyorsa `true`.
  Future<bool> ikisiniGonder({int enCok = 1000}) async {
    var kalan = enCok;
    for (final asama in Asama.values) {
      for (final yer in Yer.values) {
        while (true) {
          final p = await birlestirici.bekleyenler(yer, asama: asama);
          if (p == null) break;
          if (kalan-- == 0) return false;
          final h = await hesap();
          final ok = await ortaklik();
          final ortakta = yer == Yer.ortak;
          final sira = ortakta ? ok.sira : h.sira;
          final y = await baglanti.yaz(
            ortakta ? ok.alan! : h.alan,
            nesil: ortakta ? ok.nesil! : h.nesil,
            iz: (ortakta ? _ortakSifreleme! : _sifreleme).iz,
            sonra: sira,
            canlandir: p.canlandir,
            degerler: p.degerler,
            bildirimler: p.bildirimler,
          );
          final arada = y.onceki != sira;
          await birlestirici.gonderildi(
            yer,
            p,
            y.gecersiz,
            sira: arada ? null : y.son,
            son: y.son,
          );
          if (arada || y.gecersiz.isNotEmpty) return true;
        }
      }
    }
    return false;
  }

  /// İki alanı da eşitler.
  Future<void> ikisiniEsitle() async {
    for (var i = 0; i < 20; i++) {
      await ikisiniAl();
      if (!await ikisiniGonder()) return;
    }
    throw StateError('Durulmadı');
  }

  /// Yalnız ortak kayıtlar, kişiye özel sütunlar olmadan.
  Future<List<String>> ortakVeri() async => [
    for (final s
        in await vt
            .customSelect(
              'SELECT kimlik, ad, renk FROM liste WHERE ortak = 1 '
              'ORDER BY kimlik',
            )
            .get())
      jsonEncode(s.data),
    for (final s
        in await vt
            .customSelect('SELECT * FROM gorev WHERE ortak = 1 ORDER BY kimlik')
            .get())
      jsonEncode(s.data),
    for (final s
        in await vt
            .customSelect(
              'SELECT a.* FROM alt_gorev a JOIN gorev g ON g.kimlik = a.gorev '
              'WHERE g.ortak = 1 ORDER BY a.kimlik',
            )
            .get())
      jsonEncode(s.data),
  ];

  /// Bekleyenleri bitene kadar gönderir.
  Future<void> gonder() async {
    while (true) {
      final p = await birlestirici.bekleyenler(Yer.kisisel);
      if (p == null) return;
      final h = await hesap();
      final y = await baglanti.yaz(
        h.alan,
        nesil: h.nesil,
        iz: birlestirici.iz,
        sonra: h.sira,
        canlandir: p.canlandir,
        degerler: p.degerler,
      );
      await birlestirici.gonderildi(
        Yer.kisisel,
        p,
        y.gecersiz,
        sira: y.onceki == h.sira ? y.son : null,
      );
    }
  }

  /// Uygulamanın eşitleyicisiyle eşitler; bitmediyse düşer.
  Future<void> esitle() async {
    await esitleyici.esitle();
    if (esitleyici.etkinlik.value is! Duruyor) throw StateError('Bitmedi');
  }

  /// Gönderilmeyi bekleyen kayıt sayısı.
  Future<int> bekleyen() => Birlestirici.bekleyenSayisi(vt).first;

  /// Karşılaştırmak için bütün veri. Etiket sırası sayıyla değil, dizilişle
  /// karşılaştırılır; ayarlar her telefonun kendisinindir.
  Future<Map<String, List<String>>> veri() async {
    final v = await yedekVerisiOku(vt);
    final etiketler = <Object, List<(int, Object)>>{};
    for (final b in v['gorev_etiket']!) {
      (etiketler[b['gorev']!] ??= []).add((b['sira']! as int, b['etiket']!));
    }
    return {
      for (final t in ['liste', 'etiket', 'gorev', 'alt_gorev'])
        t: [for (final s in v[t]!) jsonEncode(s)],
      'gorev_etiket': [
        for (final MapEntry(:key, :value) in etiketler.entries)
          jsonEncode([
            key,
            for (final (_, e) in value..sort((a, b) => a.$1 - b.$1)) e,
          ]),
      ]..sort(),
    };
  }

  Future<void> kapat() => vt.close();
}
