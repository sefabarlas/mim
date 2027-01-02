import 'package:flutter/services.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/features/hesap/data/kasa.dart';
import 'package:mim/features/hesap/data/kimlik.dart';

/// Bellekte duran kasa.
class SahteKasa implements Kasa {
  /// İçindeki.
  KasaIcerigi? icerik;

  /// Telefon kasayı açamıyor mu.
  bool kapali = false;

  @override
  Future<KasaIcerigi?> oku() async {
    _denetle();
    return icerik;
  }

  @override
  Future<void> yaz(KasaIcerigi yeni) async {
    _denetle();
    icerik = yeni;
  }

  @override
  Future<void> sil() async {
    _denetle();
    icerik = null;
  }

  void _denetle() {
    if (kapali) throw const KasaHatasi();
  }
}

/// Telefonun bildirim adresi.
class SahteAdres implements BildirimAdresi {
  String? adres = 'adres-1';
  bool bozuk = false;

  /// Kaç kez istendiği ve bırakıldığı.
  int alindi = 0;
  int birakildi = 0;

  @override
  Future<String?> al() async {
    alindi++;
    if (bozuk) throw PlatformException(code: 'firebase');
    return adres;
  }

  /// Eklentiye bırakılanlar, sırasıyla.
  final List<EklentiBilgisi?> eklenti = [];

  @override
  Future<void> eklentiyeBirak(EklentiBilgisi? bilgi) async {
    if (bozuk) throw PlatformException(code: 'kasa');
    eklenti.add(bilgi);
  }

  @override
  Future<void> birak() async => birakildi++;
}

/// Bir Google veya iCloud hesabının Mim'e ayrılmış yeri. Birden çok telefon
/// aynısını kullanabilir.
class SahteDolap implements Dolap {
  /// İçindekiler, konma sırasıyla.
  final dosyalar = <(DolapDosyasi, List<int>)>[];

  /// Doluysa her istek bunu atar.
  AnahtarYeriHatasi? hata;

  /// Bir sonraki yazmadan hemen önce çalışır.
  Future<void> Function()? yazmadanOnce;

  /// Bir sonraki silmeden hemen önce çalışır.
  Future<void> Function()? silmedenOnce;

  /// Açıkken yazılan hiçbir yere gitmez.
  bool yazilaniYut = false;

  var _no = 0;

  /// [ad]la bir dosya koyar; [olusma] verilmezse öncekilerden yenidir.
  void ekle(String ad, List<int> icerik, {DateTime? olusma}) {
    _no++;
    dosyalar.add((
      (
        kimlik: 'd$_no',
        ad: ad,
        olusma: olusma ?? DateTime.utc(2026, 12, 28, 9, _no),
      ),
      icerik,
    ));
  }

  @override
  Future<List<DolapDosyasi>> listele() async {
    _denetle();
    // Sıra söz verilmemiştir.
    return [for (final (d, _) in dosyalar.reversed) d];
  }

  @override
  Future<List<int>?> oku(DolapDosyasi dosya) async {
    _denetle();
    for (final (d, icerik) in dosyalar) {
      if (d.kimlik == dosya.kimlik) return icerik;
    }
    return null;
  }

  @override
  Future<void> koy(String ad, List<int> icerik) async {
    final once = yazmadanOnce;
    yazmadanOnce = null;
    await once?.call();
    _denetle();
    if (!yazilaniYut) ekle(ad, icerik);
  }

  @override
  Future<void> sil(DolapDosyasi dosya) async {
    final once = silmedenOnce;
    silmedenOnce = null;
    await once?.call();
    _denetle();
    dosyalar.removeWhere((d) => d.$1.kimlik == dosya.kimlik);
  }

  void _denetle() {
    if (hata case final h?) throw h;
  }
}

/// Google ve Apple pencereleri yerine.
class SahteKimlik implements Kimlik {
  /// Pencerede seçilecek Google hesabı; boşsa kişi vazgeçer.
  String? googleHesabi = 'kisi@ornek.test';

  /// Apple penceresi onaylanacak mı.
  bool appleOnayi = true;

  /// Drive penceresinde izin verilecek mi.
  bool driveOnayi = true;

  /// Drive izni duran hesaplar.
  final izinliler = <String>{};

  /// Drive izni istenen her sefer pencere açılabilir miydi.
  final sorulanlar = <bool>[];

  /// Google oturumu kaç kez kapatıldı.
  int cikislar = 0;

  /// Doluysa her istek bunu atar.
  KimlikHatasi? hata;

  @override
  Future<GoogleGirisi?> google(String sayi) async {
    if (hata case final h?) throw h;
    return switch (googleHesabi) {
      final h? => GoogleGirisi(belge: 'google:$h:$sayi', hesap: h),
      null => null,
    };
  }

  @override
  Future<String?> apple(String sayi) async {
    if (hata case final h?) throw h;
    return appleOnayi ? 'apple:kisi:$sayi' : null;
  }

  @override
  Future<String?> driveJetonu(String hesap, {required bool sor}) async {
    sorulanlar.add(sor);
    if (hata case final h?) throw h;
    if (sor && driveOnayi) izinliler.add(hesap);
    return izinliler.contains(hesap) ? 'jeton' : null;
  }

  @override
  Future<void> driveJetonuBirak(String jeton) async {}

  @override
  Future<void> googledanCik() async => cikislar++;
}

/// Testlerin sabit anahtarı; [n] değişince başka anahtardır.
Uint8List ornekAnahtar([int n = 0]) =>
    Uint8List.fromList([for (var i = 0; i < 32; i++) (i * 7 + n) % 256]);
