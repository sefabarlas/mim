import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yedek/data/yedek_klasoru.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/features/yedek/domain/yedek_durumu.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:mim/shared/zaman/gun.dart';

/// Klasörde duran günlük yedek sayısı.
const saklananYedek = 14;

/// Klasördeki yedek.
typedef YedekKaydi = ({String kimlik, YedekOzeti ozet});

/// Okunmuş ve denetlenmiş, yüklenmeyi bekleyen yedek. Yalnız [Yedekci] kurar;
/// denetlenmemiş dosya yüklenemez.
class YuklenecekYedek {
  new _(this.ozet, this._veri);

  /// Ne zaman alındığı ve içindekilerin sayısı.
  final YedekOzeti ozet;

  final YedekVerisi _veri;
}

/// Yedek alınamadı.
final class YedekAlinamadi implements Exception {
  /// Nedeniyle.
  const new(this.ariza);

  /// Neden.
  final YedekAriza ariza;

  @override
  String toString() => 'YedekAlinamadi(${ariza.name})';
}

/// Yedek alır, eskileri siler, yedek yükler. İşleri sıraya koyar; ikisi aynı
/// anda çalışmaz.
class Yedekci {
  /// `simdi` şu anki yerel zamanı verir, `surum` yedeğe yazılır. `onceEsitle`
  /// yüklemeden önce çalışır; girilmiş ama eşitlenememişse `false` verir.
  /// `yuklendi` yeni veri yerine geçince çalışır.
  new(
    this._vt,
    this._klasor, {
    required this._simdi,
    required this._surum,
    required this._onceEsitle,
    required this._yuklendi,
  });

  final Veritabani _vt;
  final YedekKlasoru _klasor;
  final DateTime Function() _simdi;
  final String _surum;
  final Future<bool> Function() _onceEsitle;
  final Future<void> Function() _yuklendi;

  Future<void> _sira = Future.value();

  // Yalnız bu telefonda anlamlı satırlar; yedeğe girmezler.
  static const _adres = 'yedekKlasoru';
  static const _ad = 'yedekKlasorAdi';
  static const _son = 'yedekSon';
  static const _sonGunluk = 'yedekSonGunluk';
  static const _ariza = 'yedekAriza';

  /// Yedeklerin durumu; değiştikçe yenilenir.
  Stream<YedekDurumu> durum() =>
      _vt.select(_vt.ayarlar).watch().map((k) => _durum(_sozluk(k)));

  /// Bugünkü yedek alınmadıysa alır. Kapalıysa veya klasör seçilmediyse bir şey
  /// yapmaz. Alınamazsa nedeni [durum]a yazılır, sonraki açılışta yeniden
  /// denenir.
  Future<void> gunlukAl() => _sirada(() async {
    final d = await _oku();
    final an = _simdi();
    final son = DateTime.tryParse(d[_sonGunluk] ?? '')?.toLocal();
    if (son != null && Gun.an(son) == Gun.an(an)) return;
    final durum = _durum(d);
    if (!durum.yeriVar || !durum.gunluk) return;
    try {
      await _al(YedekTuru.gunluk);
    } on YedekAlinamadi {
      // Durumda yazıyor.
    }
  });

  /// Şimdi bir yedek alır; alınamazsa [YedekAlinamadi] atar. Temizlik ona
  /// dokunmaz.
  Future<void> elleAl() => _sirada(() => _al(YedekTuru.elle));

  /// Klasör seçtirir ve günlük yedeği hemen oraya alır; vazgeçilirse `false`.
  Future<bool> klasorSec() async {
    final secilen = await _klasor.sec();
    if (secilen == null) return false;
    await _sirada(
      () => _yaz({
        _adres: secilen.adres,
        _ad: secilen.ad,
        _sonGunluk: null,
        _ariza: null,
      }),
    );
    await gunlukAl();
    return true;
  }

  /// Klasördeki yedekler, yeniden eskiye. Klasör okunamazsa [KlasorHatasi]
  /// atar.
  Future<List<YedekKaydi>> yedekler() async {
    final d = await _oku();
    if (!_durum(d).yeriVar) return const [];
    final bulunan = <YedekKaydi>[];
    for (final (:kimlik, :ad) in await _klasor.dosyalar(d[_adres])) {
      if (!yedekAdiMi(ad)) continue;
      if (await _ozet(kimlik) case final ozet?) {
        bulunan.add((kimlik: kimlik, ozet: ozet));
      }
    }
    return bulunan..sort((a, b) => b.ozet.an.compareTo(a.ozet.an));
  }

  /// Klasördeki yedeği okur ve denetler; veriye dokunmaz. Yüklenemeyecekse
  /// [YedekHatasi], okunamıyorsa [KlasorHatasi] atar.
  Future<YuklenecekYedek> ac(String kimlik) async =>
      await _denetle(await _klasor.oku(kimlik));

  /// Dosya seçtirir, okur ve denetler; vazgeçilirse `null`. Hataları [ac]
  /// gibidir.
  Future<YuklenecekYedek?> dosyadanAc() async {
    final dosya = await _klasor.dosyaSec();
    return dosya == null ? null : await _denetle(dosya);
  }

  /// Şimdiki veriyi yedekler, sonra yerine [yedek]i koyar. Yedek alınamazsa
  /// [YedekAlinamadi] atar ve yükleme başlamaz.
  ///
  /// Girilmişse önce eşitlenir: öbür telefonun yazdığı da alınan yedeğe girer
  /// ve dosyada yoksa orada da kalkar. Eşitlenemezse dosyanın bütünü yeni
  /// değişiklik sayılır: orada yapılmış, burada bilinmeyen silme ve düzenleme
  /// yüklenenin üstüne yazmaz.
  Future<void> yukle(YuklenecekYedek yedek) => _sirada(() async {
    final esit = await _onceEsitle();
    await _al(YedekTuru.yuklemeOncesi);
    await yedekVerisiYaz(_vt, yedek._veri, an: _simdi(), butun: !esit);
    await _yuklendi();
  });

  static Future<YuklenecekYedek> _denetle(List<int> dosya) async {
    final (:ozet, :veri) = yedekCoz(dosya);
    await yedekVerisiDenetle(veri);
    return YuklenecekYedek._(ozet, veri);
  }

  Future<void> _al(YedekTuru tur) async {
    final d = await _oku();
    try {
      if (!_durum(d).yeriVar) throw const KlasorHatasi(ulasilamiyor: true);
      final an = _simdi();
      final icerik = utf8.encode(
        yedekYaz(await yedekVerisiOku(_vt), tur: tur, an: an, surum: _surum),
      );
      final kimlik = await _klasor.yaz(d[_adres], yedekAdi(tur, an), icerik);
      await _dogrula(kimlik, icerik);
      final yazilan = an.toUtc().toIso8601String();
      await _yaz({
        _son: yazilan,
        if (tur == YedekTuru.gunluk) _sonGunluk: yazilan,
        _ariza: null,
      });
      if (tur == YedekTuru.gunluk) await _temizle(d[_adres], kimlik);
    } on KlasorHatasi catch (h, iz) {
      final ariza = h.ulasilamiyor ? YedekAriza.klasor : YedekAriza.yazma;
      // Klasör hiç seçilmediyse arıza yoktur.
      if (_durum(d).yeriVar) await _yaz({_ariza: ariza.name});
      Error.throwWithStackTrace(YedekAlinamadi(ariza), iz);
    }
  }

  /// Yazılanı geri okur; aynı değilse siler ve hata verir.
  Future<void> _dogrula(String kimlik, List<int> icerik) async {
    if (listEquals(await _klasor.oku(kimlik), icerik)) return;
    await _sil(kimlik);
    throw const KlasorHatasi(ulasilamiyor: false);
  }

  /// Son [saklananYedek] günlük yedeği bırakır, eskilerini siler. Hem adı hem
  /// özeti Mim'in günlük yedeği olmayan dosyaya dokunmaz.
  Future<void> _temizle(String? klasor, String yeni) async {
    try {
      final eskiler = <YedekKaydi>[];
      for (final (:kimlik, :ad) in await _klasor.dosyalar(klasor)) {
        if (kimlik == yeni || !gunlukYedekAdiMi(ad)) continue;
        final ozet = await _ozet(kimlik);
        if (ozet?.tur == YedekTuru.gunluk) {
          eskiler.add((kimlik: kimlik, ozet: ozet!));
        }
      }
      eskiler.sort((a, b) => b.ozet.an.compareTo(a.ozet.an));
      for (final e in eskiler.skip(saklananYedek - 1)) {
        await _sil(e.kimlik);
      }
    } on KlasorHatasi catch (h, iz) {
      // Yeni yedek alındı; eskiler sonraki temizlikte silinir.
      TelefonHatasi.bildir(h, iz);
    }
  }

  Future<void> _sil(String kimlik) async {
    try {
      await _klasor.sil(kimlik);
    } on KlasorHatasi catch (h, iz) {
      TelefonHatasi.bildir(h, iz);
    }
  }

  /// Okunamayan dosyanın özeti yoktur; ötekiler yine listelenir.
  Future<YedekOzeti?> _ozet(String kimlik) async {
    try {
      return yedekOzetiCoz(await _klasor.oku(kimlik, enCok: yedekOzetBoyu));
    } on KlasorHatasi {
      return null;
    }
  }

  YedekDurumu _durum(Map<String, String> d) => YedekDurumu(
    gunluk: AyarDeposu.acikMi(Ayar.gunlukYedek, d[Ayar.gunlukYedek.name]),
    secilir: _klasor.secilir,
    klasor: d[_adres],
    klasorAdi: d[_ad],
    son: DateTime.tryParse(d[_son] ?? '')?.toLocal(),
    ariza: YedekAriza.values.asNameMap()[d[_ariza]],
  );

  Future<Map<String, String>> _oku() async =>
      _sozluk(await _vt.select(_vt.ayarlar).get());

  static Map<String, String> _sozluk(List<AyarKaydi> kayitlar) => {
    for (final k in kayitlar) k.ad: k.deger,
  };

  /// `null` değer satırı kaldırır.
  Future<void> _yaz(Map<String, String?> degerler) => _vt.transaction(() async {
    for (final MapEntry(key: ad, value: deger) in degerler.entries) {
      if (deger == null) {
        await (_vt.delete(_vt.ayarlar)..where((a) => a.ad.equals(ad))).go();
      } else {
        await _vt
            .into(_vt.ayarlar)
            .insertOnConflictUpdate(AyarKaydi(ad: ad, deger: deger));
      }
    }
  });

  Future<void> _sirada(Future<void> Function() yap) {
    final sonuc = _sira.then((_) => yap());
    // Birinin hatası sıradakini durdurmaz.
    _sira = sonuc.then((_) {}, onError: (_) {});
    return sonuc;
  }
}
