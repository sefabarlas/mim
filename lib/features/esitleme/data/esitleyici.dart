import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/bekleme.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/veritabani.dart';

/// Hesaptaki kopya ile bu telefonu eşitler: önce okur ve birleştirir, sonra
/// bekleyenleri gönderir. Ulaşılamayınca hata atmaz; [etkinlik] söyler ve
/// değişiklikler sonraki denemeyi bekler.
class Esitleyici {
  /// [_simdi] telefonun saatidir.
  new(this._sunucu, this._birlestirici, {required this._simdi});

  /// Bir istekte giden en çok değer; sözleşmenin sınırı.
  static const enCokDeger = 500;

  /// Telefonlar art arda yazarken bir eşitleme en çok bu kadar yeniden okur.
  static const _enCokTur = 20;

  final Sunucu _sunucu;
  final Birlestirici _birlestirici;
  final DateTime Function() _simdi;

  final _etkinlik = ValueNotifier<Etkinlik>(const Duruyor());
  Future<EsitlemeSonu>? _suren;
  Future<EsitlemeSonu>? _sonraki;
  final _bekleme = Bekleme();

  /// Sunucu paketi geri çevirdi; aynısı hemen yeniden gönderilmez.
  final _gonderme = Bekleme();

  /// Şu an ne yapıldığı.
  ValueListenable<Etkinlik> get etkinlik => _etkinlik;

  /// Eşitler. Süren varsa o bitince bir kez daha çalışır: istek, süren
  /// eşitlemenin okuduğundan sonra yazılmış bir değişiklik için olabilir.
  Future<EsitlemeSonu> esitle() {
    final suren = _suren;
    if (suren == null) {
      return _suren = _dene().whenComplete(() => _suren = null);
    }
    Future<EsitlemeSonu> basla([Object? _]) {
      _sonraki = null;
      return esitle();
    }

    return _sonraki ??= suren.then(basla, onError: basla);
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
    try {
      _etkinlik.value = const Aliyor();
      await _esitle(dolu: HesapDurumu.oku(h.durum) == HesapDurumu.dolu);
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
    } on Guncelle {
      return await _dur(HesapDurumu.guncelle);
    } on AlanDolu {
      return await _dur(HesapDurumu.dolu);
    } on SunucuHatasi catch (h) {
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

  Future<EsitlemeSonu> _dur(HesapDurumu durum) async {
    await _birlestirici.hesabaYaz(HesaplarCompanion(durum: Value(durum.name)));
    _etkinlik.value = const Duruyor();
    return const Durdu();
  }

  /// Okuyup gönderir; sunucuda görülmemiş bir şey kaldıysa yeniden başlar.
  /// Hesap [dolu]ysa yer açılıp açılmadığı önce tek kayıtla denenir.
  Future<void> _esitle({required bool dolu}) async {
    var enCok = enCokDeger;
    var yokla = dolu;
    var yalnizSilme = false;
    for (var tur = 0; tur < _enCokTur; tur++) {
      try {
        await _al();
        if (_gonderme.kalan(_simdi()) != null) throw const GecersizIstek();
        // Yer açan istek her zaman geçer.
        if (yalnizSilme) await _gonder(enCok: enCok, yalnizSilme: true);
        yalnizSilme = false;
        if (yokla) await _gonder(enCok: 1, tek: true);
        yokla = false;
        if (!await _gonder(enCok: enCok)) return;
      } on Bastan catch (h) {
        final iz = h.alan.iz;
        if (iz != null && !listEquals(iz, _birlestirici.iz)) {
          throw AnahtarFarkli(h.alan);
        }
        await _birlestirici.bastan(Yer.kisisel, h.alan.nesil);
      } on Geride {
        await _birlestirici.hesabaYaz(const HesaplarCompanion(sira: Value(0)));
      } on SaatIleri catch (h) {
        await _birlestirici.saatiDuzelt(Yer.kisisel, h.enIleri);
      } on CokBuyuk {
        if (enCok == 1) rethrow;
        enCok = max(1, enCok ~/ 4);
      } on AlanDolu {
        final silme = await _birlestirici.bekleyenler(
          Yer.kisisel,
          asama: Asama.silmeler,
        );
        if (silme == null) rethrow;
        yalnizSilme = true;
      }
    }
    throw const Ulasilamadi();
  }

  Future<HesapKaydi> _hesap() async =>
      await _birlestirici.hesap() ?? (throw const HesapDegisti());

  /// Yarım okuma işlenmez: bağlanılan kayıt sonraki parçada olabilir.
  Future<void> _al() async {
    final h = await _hesap();
    final gelen = <SunucuDegeri>[];
    var (sonra, tam) = (h.sira, 0);
    while (true) {
      final o = await _sunucu.oku(
        h.alan,
        nesil: h.nesil,
        sonra: sonra,
        tam: tam,
      );
      if (o.kalan > 0 && o.son <= sonra) throw const Ulasilamadi();
      gelen.addAll(o.degerler);
      (sonra, tam) = (o.son, o.tam);
      if (o.kalan == 0) break;
      if (h.sira == 0) {
        _etkinlik.value = Aliyor(gelen.length / (gelen.length + o.kalan));
      }
    }
    final eksik = await _birlestirici.isle(
      kisisel: (gelen: gelen, tamKopya: h.sira == 0, sira: sonra),
    );
    if (eksik) await _al();
  }

  /// Bekleyenleri bitene kadar gönderir. Yeniden okumak gerekiyorsa `true`.
  /// [tek] ise yalnız ilk paket gider.
  Future<bool> _gonder({
    required int enCok,
    bool yalnizSilme = false,
    bool tek = false,
  }) async {
    var yeniden = false;
    while (true) {
      final p = await _birlestirici.bekleyenler(
        Yer.kisisel,
        enCok: enCok,
        asama: yalnizSilme ? Asama.silmeler : null,
      );
      if (p == null) return yeniden;
      if (_etkinlik.value is! Gonderiyor) {
        _etkinlik.value = Gonderiyor(await _birlestirici.bekleyenKac());
      }
      final h = await _hesap();
      final Yazma y;
      try {
        y = await _sunucu.yaz(
          h.alan,
          nesil: h.nesil,
          iz: _birlestirici.iz,
          sonra: h.sira,
          canlandir: p.canlandir,
          degerler: p.degerler,
        );
      } on GecersizIstek {
        _gonderme.baslat(_simdi(), Bekleme.enCok);
        rethrow;
      }
      // Arada başka telefon yazdıysa sıra ilerlemez; onun yazdığı da okunur.
      final arada = y.onceki != h.sira;
      await _birlestirici.gonderildi(
        Yer.kisisel,
        p,
        y.gecersiz,
        sira: arada ? null : y.son,
      );
      yeniden = yeniden || arada || y.gecersiz.isNotEmpty;
      if (tek) return yeniden;
    }
  }
}
