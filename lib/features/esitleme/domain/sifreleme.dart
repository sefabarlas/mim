import 'dart:convert';
import 'dart:typed_data';

import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:uuid/uuid.dart';
import 'package:webcrypto/webcrypto.dart';

/// Şifreli değerin yeri. Dördü de doğrulanır: değer başka işe, başka alana
/// veya başka zamana taşınırsa açılmaz.
typedef DegerYeri = ({
  Uint8List alan,
  Uint8List kayit,
  Uint8List etiket,
  int zaman,
});

/// [kimlik] UUID'sinin 16 baytı.
Uint8List kimlikBaytlari(String kimlik) => Uuid.parseAsByteList(kimlik);

/// Hesabın anahtarıyla şifreler ve açar; AES-256-GCM.
///
/// Şifreli değer: biçim baytı, 12 bayt rastgele başlangıç, şifreli JSON ve 16
/// bayt doğrulama. `sifreleme.json` örnekleri bu biçimi sabitler.
class Sifreleme {
  const new _(
    this._veri,
    this._bildirim,
    this._etiketler,
    this._ayar,
    this.iz,
    this.bildirimAnahtari,
  );

  /// [anahtar] 32 bayttır; ondan dört ayrı anahtar türetilir. [yer], hangi
  /// türlerin tanınacağını söyler.
  static Future<Sifreleme> kur(
    Uint8List anahtar, {
    Yer yer = Yer.kisisel,
  }) async {
    if (anahtar.length != 32) throw ArgumentError('Anahtar 32 bayt değil');
    final ana = await HkdfSecretKey.importRawKey(anahtar);
    Future<Uint8List> turet(String ne) =>
        ana.deriveBits(256, Hash.sha256, const [], utf8.encode('mim/1/$ne'));
    final hmac = await HmacSecretKey.importRawKey(
      await turet('etiket'),
      Hash.sha256,
    );
    Future<Uint8List> ozet(String metin) async =>
        (await hmac.signBytes(utf8.encode(metin))).sublist(0, 16);
    final bildirim = await turet('bildirim');
    return Sifreleme._(
      await AesGcmSecretKey.importRawKey(await turet('veri')),
      await AesGcmSecretKey.importRawKey(bildirim),
      {
        for (final tur in yer.turler)
          for (final alan in yer.alanlar(tur).values.toSet())
            (tur, alan): await ozet('$tur/$alan'),
      },
      await ozet('kayit/$ayarKaydi'),
      await turet('iz'),
      bildirim,
    );
  }

  /// Yeni bir hesabın anahtarı.
  static Uint8List yeniAnahtar() => _rastgele(32);

  static const _bicim = 1;
  static const _ivBoyu = 12;
  static const _dogrulamaBoyu = 16;

  final AesGcmSecretKey _veri;
  final AesGcmSecretKey _bildirim;
  final Map<(String, String), Uint8List> _etiketler;
  final Uint8List _ayar;

  /// Anahtarın parmak izi; anahtar bundan bulunamaz.
  final Uint8List iz;

  /// Yalnız haber veren bildirimleri açan anahtar; iPhone eklentisine bu
  /// verilir, ondan asıl anahtar bulunamaz.
  final Uint8List bildirimAnahtari;

  /// [tur] kaydının [alan]ı için sunucuya giden etiket.
  Uint8List etiket(String tur, String alan) => _etiketler[(tur, alan)]!;

  /// Etiketin türü ve alanı; bu sürüm tanımıyorsa `null`.
  (String, String)? tani(Uint8List etiket) {
    for (final MapEntry(:key, :value) in _etiketler.entries) {
      if (_ayni(value, etiket)) return key;
    }
    return null;
  }

  /// Kaydın sunucudaki kimliği.
  Uint8List kayit(String tur, String kimlik) =>
      tur == 'ayar' ? _ayar : kimlikBaytlari(kimlik);

  /// Sunucudaki kimliği [kayit] olan kaydın telefondaki kimliği.
  String kimlik(Uint8List kayit) =>
      _ayni(kayit, _ayar) ? ayarKaydi : Uuid.unparse(kayit);

  /// [deger]i şifreler; JSON'a çevrilebilir olmalıdır. [iv] yalnız testte
  /// verilir: aynı başlangıçla iki değer şifrelemek ikisini de açığa çıkarır.
  Future<Uint8List> sifrele(DegerYeri yer, Object? deger, {Uint8List? iv}) =>
      _kapat(_veri, _baglam(yer), deger, iv);

  /// [veri]yi açar; açılamazsa [AcilamadiHatasi] atar.
  Future<Object?> coz(DegerYeri yer, Uint8List veri) =>
      _ac(_veri, _baglam(yer), veri);

  /// [alan]daki [kayit] için gidecek bildirimin içeriğini şifreler.
  Future<Uint8List> bildirimSifrele(
    String alan,
    Uint8List kayit,
    Object? icerik, {
    Uint8List? iv,
  }) => _kapat(_bildirim, _bildirimBaglami(alan, kayit), icerik, iv);

  /// Gelen bildirimin içeriğini açar; açılamazsa [AcilamadiHatasi] atar.
  Future<Object?> bildirimCoz(String alan, Uint8List kayit, Uint8List veri) =>
      _ac(_bildirim, _bildirimBaglami(alan, kayit), veri);

  static Uint8List _bildirimBaglami(String alan, Uint8List kayit) =>
      Uint8List.fromList([...kimlikBaytlari(alan), ...kayit]);

  static Future<Uint8List> _kapat(
    AesGcmSecretKey anahtar,
    Uint8List baglam,
    Object? deger,
    Uint8List? iv,
  ) async {
    final bas = iv ?? _rastgele(_ivBoyu);
    final govde = await anahtar.encryptBytes(
      utf8.encode(jsonEncode(deger)),
      bas,
      additionalData: baglam,
    );
    return (BytesBuilder(copy: false)
          ..addByte(_bicim)
          ..add(bas)
          ..add(govde))
        .takeBytes();
  }

  static Future<Object?> _ac(
    AesGcmSecretKey anahtar,
    Uint8List baglam,
    Uint8List veri,
  ) async {
    if (veri.length <= 1 + _ivBoyu + _dogrulamaBoyu || veri[0] != _bicim) {
      throw const AcilamadiHatasi();
    }
    try {
      final acik = await anahtar.decryptBytes(
        Uint8List.sublistView(veri, 1 + _ivBoyu),
        Uint8List.sublistView(veri, 1, 1 + _ivBoyu),
        additionalData: baglam,
      );
      return jsonDecode(utf8.decode(acik));
    } on Object {
      // Asıl hata açılan metni taşıyabilir.
      throw const AcilamadiHatasi();
    }
  }

  static Uint8List _baglam(DegerYeri yer) =>
      (BytesBuilder(copy: false)
            ..add(yer.alan)
            ..add(yer.kayit)
            ..add(yer.etiket)
            ..add(Uint8List(8)..buffer.asByteData().setInt64(0, yer.zaman)))
          .takeBytes();

  static Uint8List _rastgele(int boy) {
    final b = Uint8List(boy);
    fillRandomBytes(b);
    return b;
  }

  static bool _ayni(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Değer bu anahtarla açılmıyor veya bozuk. Nedenini taşımaz.
final class AcilamadiHatasi implements Exception {
  /// Hata.
  const new();

  @override
  String toString() => 'AcilamadiHatasi';
}
