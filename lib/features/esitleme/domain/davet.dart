import 'dart:convert';
import 'dart:typed_data';

import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:webcrypto/webcrypto.dart';

/// Katılmadan önce görünen bilgi: davet edenin adı, listenin adı ve rengi,
/// içindeki görev sayısı.
typedef DavetOnizlemesi = ({String ad, String liste, String renk, int sayi});

/// Davetin yalnız bağlantıda duran 32 baytlık gizlisi.
///
/// Ortak anahtar ve önizleme bundan türeyen anahtarla sarılır. Sunucu yalnız
/// [kanitOzeti]ni saklar; `davet.json` örnekleri biçimi sabitler.
class DavetGizlisi {
  const new _(this.baytlar, this._sar, this.kanit, this.kanitOzeti);

  /// Bağlantıdan okunan gizli.
  static Future<DavetGizlisi> kur(Uint8List baytlar) async {
    if (baytlar.length != boy) throw ArgumentError('Gizli 32 bayt değil');
    final ana = await HkdfSecretKey.importRawKey(baytlar);
    Future<Uint8List> turet(String ne) =>
        ana.deriveBits(256, Hash.sha256, const [], utf8.encode('$_ad/$ne'));
    final kanit = await turet('kanit');
    return DavetGizlisi._(
      baytlar,
      await AesGcmSecretKey.importRawKey(await turet('sar')),
      kanit,
      await Hash.sha256.digestBytes(kanit),
    );
  }

  /// Yeni bir davetin gizlisi.
  static Future<DavetGizlisi> yeni() => kur(_rastgele(boy));

  /// Gizlinin ve ortak anahtarın boyu.
  static const boy = 32;

  static const _ad = 'mim/davet/1';
  static const _bicim = 1;
  static const _ivBoyu = 12;
  static const _dogrulamaBoyu = 16;

  /// Sunucu sarılı değeri 4096 baytla sınırlar; bu kadar harf hep sığar.
  static const _enCokHarf = 200;

  /// Gizlinin kendisi; yalnız bağlantıya yazılır.
  final Uint8List baytlar;

  final AesGcmSecretKey _sar;

  /// Gizliyi bilenin sunucuya gösterdiği kanıt; gizli bundan bulunamaz.
  final Uint8List kanit;

  /// Davet açılırken sunucuya verilen özet.
  final Uint8List kanitOzeti;

  /// Ortak [anahtar]ı ve önizlemeyi [no] daveti için sarar. [ivler] yalnız
  /// testte verilir.
  Future<({Uint8List sarili, Uint8List onizleme})> sar(
    String no,
    Uint8List anahtar,
    DavetOnizlemesi onizleme, {
    (Uint8List, Uint8List)? ivler,
  }) async {
    if (anahtar.length != boy) throw ArgumentError('Anahtar 32 bayt değil');
    final bilgi = {
      'ad': _kisalt(onizleme.ad),
      'liste': _kisalt(onizleme.liste),
      'renk': onizleme.renk,
      'sayi': onizleme.sayi,
    };
    return (
      sarili: await _kapat('anahtar', no, anahtar, ivler?.$1),
      onizleme: await _kapat(
        'onizleme',
        no,
        utf8.encode(jsonEncode(bilgi)),
        ivler?.$2,
      ),
    );
  }

  /// Sunucudan gelen değerleri açar; açılamazsa [AcilamadiHatasi] atar.
  Future<({Uint8List anahtar, DavetOnizlemesi onizleme})> coz(
    String no, {
    required Uint8List sarili,
    required Uint8List onizleme,
  }) async {
    try {
      final anahtar = await _ac('anahtar', no, sarili);
      if (anahtar.length != boy) throw const AcilamadiHatasi();
      final j = jsonDecode(
        utf8.decode(await _ac('onizleme', no, onizleme)),
      ) as Map<String, Object?>;
      return (
        anahtar: anahtar,
        onizleme: (
          ad: j['ad']! as String,
          liste: j['liste']! as String,
          renk: j['renk']! as String,
          sayi: j['sayi']! as int,
        ),
      );
    } on Object {
      // Asıl hata açılan metni taşıyabilir.
      throw const AcilamadiHatasi();
    }
  }

  Future<Uint8List> _kapat(
    String ne,
    String no,
    Uint8List acik,
    Uint8List? iv,
  ) async {
    final bas = iv ?? _rastgele(_ivBoyu);
    final govde = await _sar.encryptBytes(
      acik,
      bas,
      additionalData: _baglam(ne, no),
    );
    return (BytesBuilder(copy: false)
          ..addByte(_bicim)
          ..add(bas)
          ..add(govde))
        .takeBytes();
  }

  Future<Uint8List> _ac(String ne, String no, Uint8List veri) async {
    if (veri.length <= 1 + _ivBoyu + _dogrulamaBoyu || veri[0] != _bicim) {
      throw const AcilamadiHatasi();
    }
    return await _sar.decryptBytes(
      Uint8List.sublistView(veri, 1 + _ivBoyu),
      Uint8List.sublistView(veri, 1, 1 + _ivBoyu),
      additionalData: _baglam(ne, no),
    );
  }

  /// Değer yalnız kendi davetinde ve kendi yerinde açılır.
  static Uint8List _baglam(String ne, String no) =>
      Uint8List.fromList([...utf8.encode('$_ad/$ne'), ...kimlikBaytlari(no)]);

  static String _kisalt(String metin) =>
      String.fromCharCodes(metin.runes.take(_enCokHarf));

  static Uint8List _rastgele(int boy) {
    final b = Uint8List(boy);
    fillRandomBytes(b);
    return b;
  }
}

/// Davet bağlantısı. Gizli `#` sonrasında durur: tarayıcı onu sunucuya
/// göndermez.
class DavetBaglantisi {
  /// [no] davetinin bağlantısı.
  const new({required this.no, required this.gizli});

  /// [adres] bu Mim'in sunucusunda veya Mim'in kendi şemasında bir davetse
  /// okunur; eksik veya bozuksa `null`.
  static DavetBaglantisi? oku(Uri adres, {required Uri sunucu}) {
    final parcalar = adres.pathSegments;
    final (String no, String gizli) = switch (adres.scheme) {
      _sema when adres.authority == _yol && parcalar.length == 2 => (
        parcalar[0],
        parcalar[1],
      ),
      final s
          when s == sunucu.scheme &&
              adres.host == sunucu.host &&
              adres.port == sunucu.port &&
              adres.userInfo.isEmpty &&
              parcalar.length == 2 &&
              parcalar[0] == _yol =>
        (parcalar[1], adres.fragment),
      _ => ('', ''),
    };
    if (!_no.hasMatch(no) || !_gizli.hasMatch(gizli)) return null;
    try {
      return DavetBaglantisi(
        no: no.toLowerCase(),
        gizli: base64Url.decode(base64Url.normalize(gizli)),
      );
    } on FormatException {
      return null;
    }
  }

  static const _sema = 'com.sefabarlas.mim';
  static const _yol = 'davet';
  static final _no = RegExp(
    r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static final _gizli = RegExp(r'^[A-Za-z0-9_-]{43}$');

  /// Davetin numarası.
  final String no;

  /// [DavetGizlisi.baytlar].
  final Uint8List gizli;

  /// Paylaşılan adres.
  Uri yaz(Uri sunucu) => sunucu
      .resolve('/$_yol/$no')
      .replace(fragment: base64Url.encode(gizli).replaceAll('=', ''));
}
