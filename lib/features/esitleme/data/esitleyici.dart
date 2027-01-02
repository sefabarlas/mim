import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/bekleme.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Bir alana giden isteğin hatası.
class _AlanHatasi implements Exception {
  const new(this.yer, this.hata);

  final Yer yer;
  final SunucuHatasi hata;
}

/// Bir alanın süren eşitlemedeki hâli.
class _Alan {
  new(this.yer, {required this.yokla});

  final Yer yer;

  /// Bir istekte giden en çok değer; büyük gelirse küçülür.
  int enCok = Esitleyici.enCokDeger;

  /// Yer açılıp açılmadığı önce tek kayıtla denenecek.
  bool yokla;

  /// Dolu; önce yer açan silmeler gidecek.
  bool onceSilme = false;

  /// Bu eşitlemede bir daha okunmaz.
  bool okunmaz = false;

  /// Bu eşitlemede bir daha yazılmaz.
  bool yazilmaz = false;

  /// Sunucuda artık yok; sonraki okumada kayıtları kişisel olur.
  bool bitti = false;

  /// Alanı durduran hata; öbür alan bitince atılır.
  SunucuHatasi? hata;

  /// Yerine yenisi gelebilir; eskisinin hâli kalmaz.
  void sifirla() {
    onceSilme = false;
    okunmaz = false;
    yazilmaz = false;
    bitti = false;
    hata = null;
  }
}

/// Hesaptaki ve ortak alandaki kopya ile bu telefonu eşitler: önce okur ve
/// birleştirir, sonra bekleyenleri gönderir. Ulaşılamayınca hata atmaz;
/// [etkinlik] söyler ve değişiklikler sonraki denemeyi bekler.
///
/// Sıra ve 12–14. kurallar `dilim-09b-ortak-liste.md`, "İki alanın kuralları".
class Esitleyici {
  /// [_simdi] telefonun saatidir. `kilitle`, açık Mim ile arka planda uyanan
  /// Mim'in üst üste eşitlemesini önler. `kur`, hatırlatmaları kurar; karşı
  /// tarafa işin ulaştığı ondan sonra söylenir.
  new(
    this._sunucu,
    this._birlestirici, {
    required this._simdi,
    this._kilitle = _kilitsiz,
    this._kur,
  });

  static Future<T> _kilitsiz<T>(Future<T> Function() is_) => is_();

  /// Bir istekte giden en çok değer; sözleşmenin sınırı.
  static const enCokDeger = 500;

  /// Telefonlar art arda yazarken bir eşitleme en çok bu kadar yeniden okur.
  static const _enCokTur = 20;

  final Sunucu _sunucu;
  final Birlestirici _birlestirici;
  final DateTime Function() _simdi;
  final Future<T> Function<T>(Future<T> Function()) _kilitle;
  final Future<bool> Function()? _kur;

  /// Karşının nereye kadar aldığı; son okunan.
  Ulasti? _ulasan;

  final _etkinlik = ValueNotifier<Etkinlik>(const Duruyor());
  Future<EsitlemeSonu>? _suren;
  Future<EsitlemeSonu>? _sonraki;
  final _bekleme = Bekleme();

  /// Sunucu paketi geri çevirdi; aynısı hemen yeniden gönderilmez.
  final Map<Yer, Bekleme> _gonderme = {
    for (final y in Yer.values) y: Bekleme(),
  };

  /// Şu an ne yapıldığı.
  ValueListenable<Etkinlik> get etkinlik => _etkinlik;

  /// Son eşitlemeyi durduran hata; bittiyse `null`.
  SunucuHatasi? get hata => _hata;
  SunucuHatasi? _hata;

  /// Eşitler. Süren varsa o bitince bir kez daha çalışır: istek, süren
  /// eşitlemenin okuduğundan sonra yazılmış bir değişiklik için olabilir.
  Future<EsitlemeSonu> esitle() {
    final suren = _suren;
    if (suren == null) {
      return _suren = arada(_dene).whenComplete(() => _suren = null);
    }
    Future<EsitlemeSonu> basla([Object? _]) {
      _sonraki = null;
      return esitle();
    }

    return _sonraki ??= suren.then(basla, onError: basla);
  }

  Future<void> _kilit = Future.value();

  /// [is_]i hiçbir eşitlemeyle üst üste binmeden yapar; süren varsa bekler.
  /// İçinden [esitle] beklenmez.
  Future<T> arada<T>(Future<T> Function() is_) {
    final sonuc = _kilit.then((_) => _kilitle(is_));
    _kilit = sonuc.then((_) {}, onError: (_) {});
    return sonuc;
  }

  Future<EsitlemeSonu> _dene() async {
    final h = await _birlestirici.hesap();
    if (h == null || (HesapDurumu.oku(h.durum)?.bekler ?? false)) {
      _etkinlik.value = const Duruyor();
      return const Durdu();
    }
    if (_bekleme.kalan(_simdi()) case final kalan?) {
      return Olmadi(bekle: kalan);
    }
    _hata = null;
    try {
      _etkinlik.value = const Aliyor();
      await _esitle(dolu: HesapDurumu.oku(h.durum) == HesapDurumu.dolu);
      await _ulastir();
      await _birlestirici.hesabaYaz(
        HesaplarCompanion(
          durum: const Value(null),
          sonEsitleme: Value(_simdi().toUtc()),
        ),
      );
      _etkinlik.value = const Duruyor();
      return const Bitti();
    } on GirisGerekli {
      return await _dur(HesapDurumu.cikarildi);
    } on AnahtarFarkli {
      return await _dur(HesapDurumu.acilamadi);
    } on Guncelle catch (h) {
      _hata = h;
      return await _dur(HesapDurumu.guncelle);
    } on AlanDolu catch (h) {
      _hata = h;
      return await _dur(HesapDurumu.dolu);
    } on SunucuHatasi catch (h) {
      _hata = h;
      if (h case Yavasla(:final sure)) _bekleme.baslat(_simdi(), sure);
      _etkinlik.value = Ulasamadi(
        internetYok: h is Ulasilamadi && h.internetYok,
      );
      return Olmadi(bekle: _bekleme.kalan(_simdi()));
    } on HesapDegisti {
      _etkinlik.value = const Duruyor();
      return const Durdu();
    } on Object {
      _etkinlik.value = const Duruyor();
      rethrow;
    }
  }

  /// Alınanlar yazıldı ve hatırlatmaları kuruldu; karşı taraf "henüz ulaşmadı"
  /// yazısını bununla kaldırır. Söylenemezse sonraki eşitlemede söylenir.
  Future<void> _ulastir() async {
    final sira = await _birlestirici.ulastirilacak();
    if (sira == null) return;
    final (alan, nesil, _, _) = await _yeri(Yer.ortak);
    try {
      // Kurulamayan olduysa iş ulaşmış sayılmaz; sonra yeniden denenir.
      if (!(await _kur?.call() ?? true)) return;
      await _sunucu.ulasti(alan, nesil: nesil, sira: sira);
    } on HesapDegisti {
      rethrow;
    } on Exception {
      return;
    }
    await _birlestirici.ulastirildi(alan, sira);
  }

  Future<EsitlemeSonu> _dur(HesapDurumu durum) async {
    await _birlestirici.hesabaYaz(HesaplarCompanion(durum: Value(durum.name)));
    _etkinlik.value = const Duruyor();
    return const Durdu();
  }

  /// Okuyup gönderir; sunucuda görülmemiş bir şey kaldıysa yeniden başlar.
  /// Hesap [dolu]ysa yer açılıp açılmadığı önce tek kayıtla denenir. Ortak
  /// alanın hatası kişiseli durdurmaz, o bitince atılır.
  Future<void> _esitle({required bool dolu}) async {
    try {
      await yarimiTamamla();
    } on SunucuHatasi catch (h) {
      if (_telefonun(h)) rethrow;
      // Sonraki eşitlemede yeniden denenir.
    }
    final kisisel = _Alan(Yer.kisisel, yokla: dolu);
    final ortak = _Alan(Yer.ortak, yokla: dolu);
    for (var tur = 0; tur < _enCokTur; tur++) {
      try {
        await _al(ortak);
        if (_gonderme[Yer.kisisel]!.kalan(_simdi()) != null) {
          throw const GecersizIstek();
        }
        if (_gonderme[Yer.ortak]!.kalan(_simdi()) != null) {
          _durdur(ortak, const GecersizIstek(), yalnizYazma: true);
        }
        if (await _gonder(kisisel, ortak)) continue;
        if (await _birakilaniSil(ortak)) continue;
        if (ortak.hata case final hata?) throw hata;
        return;
      } on _AlanHatasi catch (h) {
        await _coz(h.yer == Yer.ortak ? ortak : kisisel, h.hata);
      }
    }
    throw const Ulasilamadi();
  }

  /// Bir alanın değil, telefonun hâli olan hatalar.
  static bool _telefonun(SunucuHatasi h) =>
      h is GirisGerekli || h is Guncelle || h is Yavasla;

  /// Yanıtı gelmeden kesilmiş açmayı siler, katılmayı tamamlar; katılmaktan
  /// vazgeçilmişse onu geri alır. Yalnız [arada] içinden çağrılır. Davet artık
  /// geçmiyorsa iz bırakmaz; hatayı yine atar.
  Future<void> yarimiTamamla() async {
    switch (await _birlestirici.yarimKalan()) {
      case null:
        return;
      case YarimAcilis(:final alan):
        await _sunucu.alanSil(alan);
        await _birlestirici.yarimiBirak();
      case final YarimKatilma k:
        final gizli = await DavetGizlisi.kur(k.gizli);
        if (k.vazgecildi) return await _katilmayiGeriAl(k.davet, gizli.kanit);
        try {
          final alan = await _sunucu.davetKatil(k.davet, kanit: gizli.kanit);
          await _birlestirici.ortakligiKur(
            alan,
            k.anahtar,
            ad: k.ad,
            katilinan: k.davet,
          );
        } on SunucuHatasi catch (h) {
          if (h is DavetYok ||
              h is KendiDavetin ||
              h is ZatenBirlikte ||
              h is GecersizIstek) {
            await _birlestirici.yarimiBirak();
          }
          rethrow;
        }
    }
  }

  /// Davet hâlâ açıksa katılma sunucuya ulaşmamıştır. Açık değilse ya bu kişi
  /// katılmıştır, ki sunucu ona ortak alanı yine verir, ya da davet bitmiştir.
  Future<void> _katilmayiGeriAl(String davet, Uint8List kanit) async {
    try {
      await _sunucu.davetBak(davet, kanit: kanit);
    } on DavetYok {
      try {
        final alan = await _sunucu.davetKatil(davet, kanit: kanit);
        await _sunucu.alanSil(alan.id);
      } on DavetYok {
        // Katılınmamış.
      }
    } on KendiDavetin {
      // Katılınmamış.
    } on ZatenBirlikte {
      // Kişi başka telefonunda başkasıyla birlikte.
    }
    await _birlestirici.yarimiBirak();
  }

  /// Kişi bırakmaya karar verdiyse ortak alanı siler; karar hesaba ve son
  /// değişiklikler karşıya gittikten sonra. Ortak alana artık yazılamıyorsa
  /// beklenmez: gönderilemeyen kişide kalır. Silindiyse `true`.
  Future<bool> _birakilaniSil(_Alan ortak) async {
    if (ortak.hata case final h? when !yazilamadi(h)) return false;
    final alan = await _birlestirici.birakilanAlan();
    if (alan == null) return false;
    await _sunucu.alanSil(alan);
    return ortak.bitti = true;
  }

  /// [a]nın hatasını giderir ki yeniden denensin; gideremiyorsa kişisel alanda
  /// atar, ortak alanı bu eşitlemenin dışında bırakır.
  Future<void> _coz(_Alan a, SunucuHatasi hata) async {
    final ortakta = a.yer == Yer.ortak;
    switch (hata) {
      case _ when _telefonun(hata):
        throw hata;
      case Bastan(:final alan):
        final iz = alan.iz;
        final bizimki = ortakta
            ? _birlestirici.ortakSifreleme!.iz
            : _birlestirici.iz;
        if (iz != null && !listEquals(iz, bizimki)) {
          final farkli = AnahtarFarkli(alan);
          return ortakta ? _durdur(a, farkli) : throw farkli;
        }
        if (!ortakta) {
          await _bitmisleriSil();
          // Ortak alan da yedekten dönmüştür; hiç okunamadan bitmiş olabilir.
          await _birlestirici.hepsiBeklesin(Yer.ortak);
        }
        await _birlestirici.bastan(a.yer, alan.nesil);
      case Geride():
        await _birlestirici.sifirdanOku(a.yer);
      case SaatIleri(:final enIleri):
        await _birlestirici.saatiDuzelt(a.yer, enIleri);
      case CokBuyuk() when a.enCok > 1:
        a.enCok = max(1, a.enCok ~/ 4);
      case AlanDolu() when await _silmeVar(a.yer):
        a.onceSilme = true;
      case Yok() when ortakta:
        await _ortaklikSoruldu(a);
      case _ when ortakta:
        _durdur(a, hata, yalnizYazma: yazilamadi(hata));
      case _:
        throw hata;
    }
  }

  /// Alan okunuyor ama yazılanı almıyor.
  static bool yazilamadi(SunucuHatasi h) =>
      h is CokBuyuk || h is AlanDolu || h is GecersizIstek;

  void _durdur(_Alan a, SunucuHatasi hata, {bool yalnizYazma = false}) => a
    ..okunmaz = a.okunmaz || !yalnizYazma
    ..yazilmaz = true
    // Ortak anahtarın tutmaması hesabı durdurmaz; ekran ayrıca söyler.
    ..hata = hata is AnahtarFarkli ? null : hata;

  Future<bool> _silmeVar(Yer yer) async =>
      await _birlestirici.bekleyenler(yer, asama: Asama.silmeler) != null;

  /// 12: ortak alan "yok" dedi. Hesap da onu tanımıyorsa ortaklık bitmiştir.
  Future<void> _ortaklikSoruldu(_Alan a) async {
    final o = await _birlestirici.ortaklik();
    if (o == null) return;
    final ben = await _sunucu.ben();
    if (ben.ortaklar.any((b) => b.alan.id == o.alan)) {
      return _durdur(a, const Ulasilamadi());
    }
    a.bitti = true;
  }

  /// 13: kişinin bitirdiği ortak alan yedekten geri gelmiş olabilir.
  Future<void> _bitmisleriSil() async {
    for (final (:alan, uye: _) in (await _sunucu.ben()).ortaklar) {
      if (await _birlestirici.ortaklikBittiMi(alan.id)) {
        await _sunucu.alanSil(alan.id);
      }
    }
  }

  Future<HesapKaydi> _hesap() async =>
      await _birlestirici.hesap() ?? (throw const HesapDegisti());

  /// [yer]in sunucudaki kimliği, nesli, okunan sırası ve anahtarının izi.
  Future<(String, String, int, Uint8List)> _yeri(Yer yer) async {
    final h = await _hesap();
    if (yer == Yer.kisisel) return (h.alan, h.nesil, h.sira, _birlestirici.iz);
    final o = (await _birlestirici.ortaklik())!;
    return (o.alan!, o.nesil!, o.sira, _birlestirici.ortakSifreleme!.iz);
  }

  Future<T> _iste<T>(Yer yer, Future<T> Function() iste) async {
    try {
      return await iste();
    } on SunucuHatasi catch (h) {
      throw _AlanHatasi(yer, h);
    }
  }

  /// 1: iki alan, ikisinde de yeni bir şey kalmayana kadar sırayla okunur ve
  /// birlikte işlenir; taşınan işin iki yeri de görülmüş olur.
  Future<void> _al(_Alan ortak) async {
    var k = await _oku(Yer.kisisel);
    var adaylar = const <OrtaklikAdayi>[];
    var satir = await _birlestirici.ortaklik();
    if (satir == null || ortak.bitti) {
      adaylar = await _birlestirici.ortaklikAdaylari(k);
      adaylar = [
        for (final a in adaylar)
          if (a.alan != satir?.alan) a,
      ];
    }
    if (ortak.bitti) {
      ortak.sifirla();
      _gonderme[Yer.ortak] = Bekleme();
      // Yenisi varsa oraya geçen işler ancak o okununca bilinir.
      await _birlestirici.isle(
        kisisel: adaylar.isEmpty ? k : await _birlestirici.okunmus(),
        ortakBitti: true,
      );
      return await _al(ortak);
    }
    if (adaylar.isNotEmpty) {
      await _ogren(adaylar);
      satir = await _birlestirici.ortaklik();
    }
    final okunur =
        !ortak.okunmaz && satir != null && await _birlestirici.ortagiAc();
    Okunan? o;
    if (okunur) {
      var ortaktan = await _oku(Yer.ortak);
      var yeni = ortaktan;
      for (var i = 0; yeni.gelen.isNotEmpty; i++) {
        if (i == _enCokTur) throw const Ulasilamadi();
        yeni = await _oku(Yer.kisisel, k);
        k = _ekle(k, yeni);
        if (yeni.gelen.isEmpty) break;
        yeni = await _oku(Yer.ortak, ortaktan);
        ortaktan = _ekle(ortaktan, yeni);
      }
      o = ortaktan;
    }
    final eksik = await _birlestirici.isle(kisisel: k, ortak: o);
    if (_ulasan case final u? when okunur) await _birlestirici.ulastiYaz(u);
    _ulasan = null;
    // Anahtarı, hesabın yeni anahtarıyla başka telefon sarmış olabilir.
    final acildi =
        !okunur &&
        !ortak.okunmaz &&
        satir != null &&
        await _birlestirici.ortagiAc();
    if (satir == null && k.tamKopya) await _anahtarsizaBak();
    if (eksik || acildi) await _al(ortak);
  }

  /// Hesap sıfırdan başladıysa ortaklığı yalnız sunucu bilir. Anahtarı bilen
  /// telefon yazana kadar açılamaz; kişi isterse bırakır.
  Future<void> _anahtarsizaBak() async {
    for (final (:alan, :uye) in (await _sunucu.ben()).ortaklar) {
      if (uye < 2 || await _birlestirici.ortaklikBittiMi(alan.id)) continue;
      return await _birlestirici.ortakligiOgren((
        alan: alan.id,
        uye: null,
        anahtar: null,
      ), alan.nesil);
    }
  }

  /// Kişinin başka telefonunda kurulan ortaklığa bu telefonu da katar.
  Future<void> _ogren(List<OrtaklikAdayi> adaylar) async {
    final nesiller = {
      for (final o in (await _sunucu.ben()).ortaklar) o.alan.id: o.alan.nesil,
    };
    for (final a in adaylar) {
      if (nesiller[a.alan] case final nesil?) {
        return await _birlestirici.ortakligiOgren(a, nesil);
      }
    }
  }

  static Okunan _ekle(Okunan a, Okunan b) =>
      (gelen: [...a.gelen, ...b.gelen], tamKopya: a.tamKopya, sira: b.sira);

  /// [yer]deki yenileri sonuna kadar okur; [once] verilirse onun kaldığı
  /// yerden. Yarım okuma işlenmez: bağlanılan kayıt sonraki parçada olabilir.
  Future<Okunan> _oku(Yer yer, [Okunan? once]) async {
    final (alan, nesil, sira, _) = await _yeri(yer);
    final gelen = <SunucuDegeri>[];
    var (sonra, tam) = (once?.sira ?? sira, 0);
    final bastan = sonra == 0;
    while (true) {
      final o = await _iste(
        yer,
        () => _sunucu.oku(alan, nesil: nesil, sonra: sonra, tam: tam),
      );
      if (o.kalan > 0 && o.son <= sonra) {
        throw _AlanHatasi(yer, const Ulasilamadi());
      }
      gelen.addAll(o.degerler);
      (sonra, tam) = (o.son, o.tam);
      if (yer == Yer.ortak) _ulasan = o.ulasti;
      if (o.kalan == 0) break;
      if (bastan && yer == Yer.kisisel) {
        _etkinlik.value = Aliyor(gelen.length / (gelen.length + o.kalan));
      }
    }
    return (gelen: gelen, tamKopya: bastan, sira: sonra);
  }

  /// 2: bekleyenleri sırasıyla gönderir. Yeniden okumak gerekiyorsa `true`.
  Future<bool> _gonder(_Alan kisisel, _Alan ortak) async {
    // Yer açan istek her zaman geçer.
    if (kisisel.onceSilme) {
      await _paketle(kisisel, asama: Asama.silmeler);
      kisisel.onceSilme = false;
    }
    if (kisisel.yokla) await _paketle(kisisel, tek: true);
    kisisel.yokla = false;
    final o = await _birlestirici.ortaklik();
    if (o == null) return await _paketle(kisisel);

    final yazilir = !ortak.yazilmaz && _birlestirici.ortakSifreleme != null;
    if (yazilir && ortak.onceSilme) {
      // Ortaktan çıkan, kişisel kopyası gitmeden silinmez.
      for (final asama in [Asama.degerler, Asama.isaretler]) {
        if (await _paketle(kisisel, asama: asama)) return true;
      }
      await _paketle(ortak, asama: Asama.silmeler);
      ortak.onceSilme = false;
    }
    if (yazilir && ortak.yokla) {
      await _paketle(ortak, asama: Asama.degerler, tek: true);
      ortak.yokla = false;
    }
    for (final asama in Asama.values) {
      var yeniden = false;
      for (final a in [kisisel, if (yazilir) ortak]) {
        // `son` gidemiyorsa işareti de gitmez: öbür telefon ikisini birlikte
        // görmelidir.
        if (asama == Asama.isaretler && !yazilir) continue;
        yeniden = await _paketle(a, asama: asama) || yeniden;
      }
      if (yeniden) return true;
    }
    return false;
  }

  /// [a]nın bekleyenlerini bitene kadar gönderir; [tek] ise yalnız ilk paketi.
  /// Yeniden okumak gerekiyorsa `true`.
  Future<bool> _paketle(_Alan a, {Asama? asama, bool tek = false}) async {
    var yeniden = false;
    while (true) {
      final p = await _birlestirici.bekleyenler(
        a.yer,
        enCok: tek ? 1 : a.enCok,
        asama: asama,
      );
      if (p == null) return yeniden;
      if (_etkinlik.value is! Gonderiyor) {
        _etkinlik.value = Gonderiyor(await _birlestirici.bekleyenKac());
      }
      final (alan, nesil, sira, iz) = await _yeri(a.yer);
      final Yazma y;
      try {
        y = await _iste(
          a.yer,
          () => _sunucu.yaz(
            alan,
            nesil: nesil,
            iz: iz,
            sonra: sira,
            canlandir: p.canlandir,
            degerler: p.degerler,
            bildirimler: p.bildirimler,
          ),
        );
      } on _AlanHatasi catch (h) {
        if (h.hata is GecersizIstek) {
          _gonderme[a.yer]!.baslat(_simdi(), Bekleme.enCok);
        }
        rethrow;
      }
      // Arada başka telefon yazdıysa sıra ilerlemez; onun yazdığı da okunur.
      final arada = y.onceki != sira;
      await _birlestirici.gonderildi(
        a.yer,
        p,
        y.gecersiz,
        sira: arada ? null : y.son,
        son: y.son,
      );
      yeniden = yeniden || arada || y.gecersiz.isNotEmpty;
      // Silinmiş görünen iş taşınmış olabilir; nereye gittiği önce okunur.
      if (tek || y.gecersiz.any((d) => d.silindi)) return yeniden;
    }
  }
}
