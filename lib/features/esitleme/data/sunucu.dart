import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

/// Hesaba nasıl girildiği.
enum Saglayici {
  /// Google hesabı.
  google,

  /// Apple hesabı.
  apple,
}

/// Kişisel veya ortak alan. `iz`, alanda veri yoksa boştur.
typedef Alan = ({String id, String nesil, Uint8List? iz, int son});

/// Girişin sonucu.
typedef Oturum = ({String jeton, String cihaz, bool yeni, Alan alan});

/// Hesaptaki bir telefon.
typedef CihazOzeti = ({
  String cihaz,
  String platform,
  DateTime? sonEsitleme,
  bool bu,
});

/// Kişinin ortak alanı ve içindeki kişi sayısı.
typedef OrtakAlan = ({Alan alan, int uye});

/// Hesabın kendisi. `ortaklar` en çok bir alandır.
typedef Ben = ({
  Set<Saglayici> girisler,
  List<CihazOzeti> cihazlar,
  Alan alan,
  List<OrtakAlan> ortaklar,
});

/// Telefonun hazırladığı davet; sarılı değerleri yalnız bağlantıyı alan açar.
typedef DavetIstegi = ({
  String no,
  Uint8List kanitOzeti,
  Uint8List sarili,
  Uint8List onizleme,
});

/// Katılmadan önce alınan sarılı değerler ve davetin bittiği an.
typedef DavetYaniti = ({Uint8List sarili, Uint8List onizleme, DateTime bitis});

/// Karşı tarafın telefonuna nereye kadar ulaştığı: her şey için `sira`, tek
/// başına ulaşanlar için `kayitlar`; anahtarı kaydın kimliğidir.
typedef Ulasti = ({int sira, Map<String, int> kayitlar});

/// Okunan parça. `kalan` 0 olana kadar `son`dan sürülür; `ulasti` yalnız ortak
/// alandadır.
typedef Okuma = ({
  List<SunucuDegeri> degerler,
  int son,
  int kalan,
  int tam,
  Ulasti? ulasti,
});

/// Yazılan kaydın karşı telefonlara nasıl bildirileceği.
enum BildirimTuru {
  /// Sesli.
  is_('is'),

  /// Ses çıkarmadan görünür; alan kişi kapatmış olabilir.
  haber('haber'),

  /// Görünmez, hemen uyandırır.
  sessiz('sessiz');

  new(this.ad);

  /// Sözleşmedeki adı.
  final String ad;
}

/// Yazmayla giden bildirim; `veri` şifreli içeriktir.
typedef GidenBildirim = ({Uint8List kayit, BildirimTuru tur, Uint8List? veri});

/// Yazmanın sonucu; `gecersiz`, sunucuda gönderilenden farklı kalanlardır.
typedef Yazma = ({int onceki, int son, List<SunucuDegeri> gecersiz});

/// Sunucunun gördüğü tek değer: bir kaydın bir alanı veya kaydın işareti.
final class SunucuDegeri {
  /// Şifreli değer.
  const new({
    required this.kayit,
    required Uint8List this.etiket,
    required this.zaman,
    required Uint8List this.veri,
  }) : silindi = false,
       canlandi = false;

  /// Kayıt kalıcı silindi.
  const new silindi({required this.kayit, required this.zaman})
    : etiket = null,
      veri = null,
      silindi = true,
      canlandi = false;

  /// Silinmiş kayıt geri geldi.
  const new canlandi({required this.kayit, required this.zaman})
    : etiket = null,
      veri = null,
      silindi = false,
      canlandi = true;

  factory _coz(Object? json) {
    final j = json! as Map<String, Object?>;
    final kayit = _bayt(j['kayit']);
    final zaman = j['zaman']! as int;
    if (j['silindi'] == true) {
      return SunucuDegeri.silindi(kayit: kayit, zaman: zaman);
    }
    if (j['canlandi'] == true) {
      return SunucuDegeri.canlandi(kayit: kayit, zaman: zaman);
    }
    return SunucuDegeri(
      kayit: kayit,
      etiket: _bayt(j['etiket']),
      zaman: zaman,
      veri: _bayt(j['veri']),
    );
  }

  /// Kaydın 16 baytlık kimliği.
  final Uint8List kayit;

  /// Alanın 16 baytlık etiketi; işarette boş.
  final Uint8List? etiket;

  /// Değişiklik anı, UTC milisaniye.
  final int zaman;

  /// Şifreli değer; işarette boş.
  final Uint8List? veri;

  /// Kalıcı silme mi.
  final bool silindi;

  /// Canlandırma mı.
  final bool canlandi;

  Map<String, Object?> _json() => {
    'kayit': _metin(kayit),
    'zaman': zaman,
    if (etiket case final e?) 'etiket': _metin(e),
    if (veri case final v?) 'veri': _metin(v),
    if (silindi) 'silindi': true,
  };
}

/// Mim sunucusu; kurallar `dilim-09a-sunucu.md`, "Sözleşme" ve
/// `dilim-09b-ortak-liste.md`, "Sözleşmeye eklenenler". Başarısız her istek
/// [SunucuHatasi] atar.
abstract interface class Sunucu {
  /// Girişte belgenin içine konacak tek kullanımlık sayı.
  Future<String> girisBasla();

  /// Belgeyle girer; `platform` `android` veya `ios`.
  Future<Oturum> gir(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
    required String platform,
  });

  /// Hesap, girişleri ve telefonları.
  Future<Ben> ben();

  /// Hesaba ikinci girişi bağlar.
  Future<void> girisEkle(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
  });

  /// Telefonu hesaptan çıkarır.
  Future<void> cihazSil(String cihaz);

  /// Hesabı ve içindeki her şeyi siler.
  Future<void> hesapSil();

  /// Verilen sıradan sonraki değişikliklerin ilk parçası.
  Future<Okuma> oku(
    String alan, {
    required String nesil,
    required int sonra,
    int tam = 0,
  });

  /// Değişiklikleri yazar.
  Future<Yazma> yaz(
    String alan, {
    required String nesil,
    required Uint8List iz,
    required int sonra,
    required List<SunucuDegeri> canlandir,
    required List<SunucuDegeri> degerler,
    List<GidenBildirim> bildirimler = const [],
  });

  /// Ortak [alan] bu telefonda [sira]ya kadar yazıldı ve hatırlatmaları
  /// kuruldu.
  Future<void> ulasti(String alan, {required String nesil, required int sira});

  /// Bu telefonun bildirim adresi; boşsa bildirim gönderilmez. [haber],
  /// sessiz görünen haberler de gelsin mi.
  Future<void> bildirimAdresi(String? adres, {required bool haber});

  /// Alandaki her şeyi siler; yeni nesil başlar.
  Future<Alan> sifirla(String alan, {required String nesil});

  /// Kimliği telefonda üretilen ortak alanı ilk davetiyle açar. Aynı istek
  /// yinelenirse aynı alan döner.
  Future<Alan> alanAc(
    String alan, {
    required Uint8List iz,
    required DavetIstegi davet,
  });

  /// Ortak alanı iki kişi için de siler; alan yoksa da geçer.
  Future<void> alanSil(String alan);

  /// Önceki davetin yerine yenisini koyar.
  Future<void> davetYenile(String alan, DavetIstegi davet);

  /// Kimse katılmadıysa daveti ortak alanıyla siler.
  Future<void> davetIptal(String alan);

  /// Davetin sarılı değerleri; davet harcanmaz.
  Future<DavetYaniti> davetBak(String no, {required Uint8List kanit});

  /// Davete katılır. Aynı kişi yinelerse aynı alan döner.
  Future<Alan> davetKatil(String no, {required Uint8List kanit});
}

/// Ağdan konuşan [Sunucu].
class HttpSunucu implements Sunucu {
  /// Adres https olmalıdır; yalnız denemede `localhost` için http geçer.
  new(
    this._adres, {
    this.jeton,
    this.zamanAsimi = const Duration(seconds: 20),
  }) {
    if (!guvenli(_adres)) throw ArgumentError('Sunucu adresi https değil');
  }

  /// [adres]e istek gidebilir mi.
  static bool guvenli(Uri adres) =>
      (adres.isScheme('https') && adres.host.isNotEmpty) ||
      (adres.isScheme('http') && adres.host == 'localhost');

  /// Telefonun konuştuğu sözleşme sürümü.
  static const surum = 2;

  final Uri _adres;

  /// Girişte verilen anahtar.
  final String? jeton;

  /// Bir isteğin baştan sona en uzun süresi.
  final Duration zamanAsimi;

  late final HttpClient _istemci = HttpClient()..connectionTimeout = zamanAsimi;

  /// Açık bağlantıları bırakır.
  void kapat() => _istemci.close(force: true);

  @override
  Future<String> girisBasla() =>
      _iste('POST', '/v1/giris/basla', coz: (j) => j['sayi']! as String);

  @override
  Future<Oturum> gir(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
    required String platform,
  }) => _iste(
    'POST',
    '/v1/giris',
    govde: {
      'saglayici': saglayici.name,
      'belge': belge,
      'sayi': sayi,
      'platform': platform,
    },
    coz: (j) => (
      jeton: j['jeton']! as String,
      cihaz: j['cihaz']! as String,
      yeni: j['yeni']! as bool,
      alan: _alan(j['alan']),
    ),
  );

  @override
  Future<Ben> ben() => _iste(
    'GET',
    '/v1/ben',
    coz: (j) => (
      girisler: {
        for (final g in j['girisler']! as List)
          ?Saglayici.values.asNameMap()[g],
      },
      cihazlar: [
        for (final c in (j['cihazlar']! as List).cast<Map<String, Object?>>())
          (
            cihaz: c['cihaz']! as String,
            platform: c['platform']! as String,
            sonEsitleme: switch (c['sonEsitleme']) {
              final int ms => DateTime.fromMillisecondsSinceEpoch(
                ms,
                isUtc: true,
              ),
              _ => null,
            },
            bu: c['bu']! as bool,
          ),
      ],
      alan: _alan(j['alan']),
      ortaklar: [
        // Eski sunucu bunu yazmaz.
        for (final o
            in (j['ortaklar'] as List? ?? const [])
                .cast<Map<String, Object?>>())
          (alan: _alan(o['alan']), uye: o['uye']! as int),
      ],
    ),
  );

  @override
  Future<void> girisEkle(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
  }) => _iste(
    'POST',
    '/v1/ben/giris',
    govde: {'saglayici': saglayici.name, 'belge': belge, 'sayi': sayi},
    coz: _bos,
  );

  @override
  Future<void> cihazSil(String cihaz) =>
      _iste('DELETE', '/v1/ben/cihaz/$cihaz', coz: _bos);

  @override
  Future<void> hesapSil() => _iste('DELETE', '/v1/ben', coz: _bos);

  @override
  Future<Okuma> oku(
    String alan, {
    required String nesil,
    required int sonra,
    int tam = 0,
  }) => _iste(
    'GET',
    '/v1/alan/$alan/degisiklik?nesil=$nesil&sonra=$sonra&tam=$tam',
    coz: (j) => (
      degerler: _degerler(j['degerler']),
      son: j['son']! as int,
      kalan: j['kalan']! as int,
      tam: j['tam']! as int,
      ulasti: switch (j['ulasti']) {
        {'sira': final int sira, 'kayitlar': final List<Object?> k} => (
          sira: sira,
          kayitlar: {
            for (final o in k.cast<Map<String, Object?>>())
              Uuid.unparse(_bayt(o['kayit'])): o['sira']! as int,
          },
        ),
        _ => null,
      },
    ),
  );

  @override
  Future<Yazma> yaz(
    String alan, {
    required String nesil,
    required Uint8List iz,
    required int sonra,
    required List<SunucuDegeri> canlandir,
    required List<SunucuDegeri> degerler,
    List<GidenBildirim> bildirimler = const [],
  }) => _iste(
    'POST',
    '/v1/alan/$alan/degisiklik',
    govde: {
      'nesil': nesil,
      'iz': _metin(iz),
      'sonra': sonra,
      'canlandir': [for (final c in canlandir) c._json()],
      'degerler': [for (final d in degerler) d._json()],
      if (bildirimler.isNotEmpty)
        'bildirimler': [
          for (final b in bildirimler)
            {
              'kayit': _metin(b.kayit),
              'tur': b.tur.ad,
              if (b.veri case final v?) 'veri': _metin(v),
            },
        ],
    },
    coz: (j) => (
      onceki: j['onceki']! as int,
      son: j['son']! as int,
      gecersiz: _degerler(j['gecersiz']),
    ),
  );

  @override
  Future<void> ulasti(
    String alan, {
    required String nesil,
    required int sira,
  }) => _iste(
    'PUT',
    '/v1/alan/$alan/ulasti',
    govde: {'nesil': nesil, 'sira': sira},
    coz: _bos,
  );

  @override
  Future<void> bildirimAdresi(String? adres, {required bool haber}) => _iste(
    'PUT',
    '/v1/cihaz/bildirim',
    govde: {'adres': adres, 'haber': haber},
    coz: _bos,
  );

  @override
  Future<Alan> sifirla(String alan, {required String nesil}) => _iste(
    'POST',
    '/v1/alan/$alan/sifirla',
    govde: {'nesil': nesil},
    coz: _alan,
  );

  @override
  Future<Alan> alanAc(
    String alan, {
    required Uint8List iz,
    required DavetIstegi davet,
  }) => _iste(
    'POST',
    '/v1/alan',
    govde: {'alan': alan, 'iz': _metin(iz), 'davet': _davet(davet)},
    coz: (j) => _alan(j['alan']),
  );

  @override
  Future<void> alanSil(String alan) =>
      _iste('DELETE', '/v1/alan/$alan', coz: _bos);

  @override
  Future<void> davetYenile(String alan, DavetIstegi davet) =>
      _iste('POST', '/v1/alan/$alan/davet', govde: _davet(davet), coz: _bos);

  @override
  Future<void> davetIptal(String alan) =>
      _iste('DELETE', '/v1/alan/$alan/davet', coz: _bos);

  @override
  Future<DavetYaniti> davetBak(String no, {required Uint8List kanit}) => _iste(
    'POST',
    '/v1/davet/$no/bak',
    govde: {'kanit': _metin(kanit)},
    coz: (j) => (
      sarili: _bayt(j['sarili']),
      onizleme: _bayt(j['onizleme']),
      bitis: DateTime.fromMillisecondsSinceEpoch(
        j['bitis']! as int,
        isUtc: true,
      ),
    ),
  );

  @override
  Future<Alan> davetKatil(String no, {required Uint8List kanit}) => _iste(
    'POST',
    '/v1/davet/$no/katil',
    govde: {'kanit': _metin(kanit)},
    coz: (j) => _alan(j['alan']),
  );

  static Map<String, Object?> _davet(DavetIstegi d) => {
    'no': d.no,
    'kanitOzeti': _metin(d.kanitOzeti),
    'sarili': _metin(d.sarili),
    'onizleme': _metin(d.onizleme),
  };

  Future<T> _iste<T>(
    String yontem,
    String yol, {
    required T Function(Map<String, Object?>) coz,
    Object? govde,
  }) async {
    HttpClientRequest? acik;
    try {
      final (durum, metin, bekle) = await Future(() async {
        final istek = await _istemci.openUrl(yontem, _adres.resolve(yol));
        acik = istek;
        istek
          ..followRedirects = false
          ..headers.set('X-Mim-Surum', '$surum');
        if (jeton case final j?) {
          istek.headers.set(HttpHeaders.authorizationHeader, 'Bearer $j');
        }
        if (govde != null) {
          final bayt = utf8.encode(jsonEncode(govde));
          istek
            ..headers.contentType = ContentType.json
            ..contentLength = bayt.length
            ..add(bayt);
        }
        final yanit = await istek.close();
        return (
          yanit.statusCode,
          await utf8.decodeStream(yanit),
          yanit.headers.value(HttpHeaders.retryAfterHeader),
        );
      }).timeout(zamanAsimi);
      final j = metin.isEmpty
          ? const <String, Object?>{}
          : jsonDecode(metin) as Map<String, Object?>;
      if (durum == 200 || durum == 204) return coz(j);
      throw _hata(j, bekle);
    } on SunucuHatasi {
      rethrow;
    } on SocketException catch (e) {
      throw Ulasilamadi(internetYok: _internetYok(e));
    } on Object {
      // Asıl hata adresi veya gövdeyi taşıyabilir.
      acik?.abort();
      throw const Ulasilamadi();
    }
  }

  static SunucuHatasi _hata(Map<String, Object?> j, String? bekle) =>
      switch (j['kod']) {
        'gecersiz_istek' => const GecersizIstek(),
        'giris_gerekli' => const GirisGerekli(),
        'belge_gecersiz' => const BelgeGecersiz(),
        'kayit_kapali' => const KayitKapali(),
        'yok' => const Yok(),
        'giris_kullaniliyor' => const GirisKullaniliyor(),
        'bastan' => Bastan(_alan(j['alan'])),
        'geride' => const Geride(),
        'anahtar_farkli' => AnahtarFarkli(_alan(j['alan'])),
        'saat_ileri' => SaatIleri(j['simdi']! as int),
        'cok_buyuk' => const CokBuyuk(),
        'alan_dolu' => const AlanDolu(),
        'guncelle' => const Guncelle(),
        'davet_yok' => const DavetYok(),
        'kendi_davetin' => const KendiDavetin(),
        'zaten_birlikte' => const ZatenBirlikte(),
        'katildi' => const Katildi(),
        'yavasla' => Yavasla(
          Duration(seconds: int.tryParse(bekle ?? '') ?? 60),
        ),
        _ => const Ulasilamadi(),
      };

  /// Ad çözülemedi veya telefonun ağı yok. Yanıt vermeyen sunucu bu değildir.
  static bool _internetYok(SocketException e) =>
      e.message.startsWith('Failed host lookup') ||
      const {50, 51, 65, 100, 101, 113}.contains(e.osError?.errorCode);

  static void _bos(Map<String, Object?> _) {}
}

/// Sunucunun veya ağın verdiği hata. Adres, jeton ve gövde taşımaz; günlüğe
/// yalnız türü düşer.
sealed class SunucuHatasi implements Exception {
  const new(this._ad);

  final String _ad;

  @override
  String toString() => _ad;
}

/// İstek sözleşmeye uymuyor; yinelenmez.
final class GecersizIstek extends SunucuHatasi {
  /// Hata.
  const new() : super('GecersizIstek');
}

/// Telefon hesaptan çıkarılmış.
final class GirisGerekli extends SunucuHatasi {
  /// Hata.
  const new() : super('GirisGerekli');
}

/// Google veya Apple belgesi geçmedi; giriş yeniden başlar.
final class BelgeGecersiz extends SunucuHatasi {
  /// Hata.
  const new() : super('BelgeGecersiz');
}

/// Sunucu yeni hesap açmıyor.
final class KayitKapali extends SunucuHatasi {
  /// Hata.
  const new() : super('KayitKapali');
}

/// Alan veya cihaz yok.
final class Yok extends SunucuHatasi {
  /// Hata.
  const new() : super('Yok');
}

/// Giriş başka bir Mim hesabında.
final class GirisKullaniliyor extends SunucuHatasi {
  /// Hata.
  const new() : super('GirisKullaniliyor');
}

/// Sunucudaki kopya yenilenmiş: sıfırdan okunur, eldeki her şey gönderilir.
final class Bastan extends SunucuHatasi {
  /// Hata.
  const new(this.alan) : super('Bastan');

  /// Alanın yeni hâli.
  final Alan alan;
}

/// Telefon çok uzun kapalı kalmış: önce sıfırdan okunur.
final class Geride extends SunucuHatasi {
  /// Hata.
  const new() : super('Geride');
}

/// Alandaki veri başka anahtarla şifreli.
final class AnahtarFarkli extends SunucuHatasi {
  /// Hata.
  const new(this.alan) : super('AnahtarFarkli');

  /// Alan; izi aranacak anahtarındır.
  final Alan alan;
}

/// Telefonun saati ileri; hiçbir şey yazılmadı.
final class SaatIleri extends SunucuHatasi {
  /// Hata.
  const new(this.simdi) : super('SaatIleri');

  /// Sunucunun saati, UTC milisaniye.
  final int simdi;

  /// Sunucunun kabul edeceği en ileri zaman.
  int get enIleri => simdi + const Duration(minutes: 5).inMilliseconds;
}

/// İstek veya yanıtı çok büyük; bölünür.
final class CokBuyuk extends SunucuHatasi {
  /// Hata.
  const new() : super('CokBuyuk');
}

/// Hesabın yeri doldu.
final class AlanDolu extends SunucuHatasi {
  /// Hata.
  const new() : super('AlanDolu');
}

/// Bu Mim artık eşitlenemiyor.
final class Guncelle extends SunucuHatasi {
  /// Hata.
  const new() : super('Guncelle');
}

/// Davet geçmiyor: bağlantı yanlış, süresi dolmuş, kullanılmış veya iptal
/// edilmiş. Sunucu hangisi olduğunu söylemez.
final class DavetYok extends SunucuHatasi {
  /// Hata.
  const new() : super('DavetYok');
}

/// Kişi kendi davetini açtı.
final class KendiDavetin extends SunucuHatasi {
  /// Hata.
  const new() : super('KendiDavetin');
}

/// Kişi zaten biriyle birlikte kullanıyor.
final class ZatenBirlikte extends SunucuHatasi {
  /// Hata.
  const new() : super('ZatenBirlikte');
}

/// Davete bu arada katılınmış; iptal edilmez, yenilenmez.
final class Katildi extends SunucuHatasi {
  /// Hata.
  const new() : super('Katildi');
}

/// Çok sık istek; [sure] kadar beklenir.
final class Yavasla extends SunucuHatasi {
  /// Hata.
  const new(this.sure) : super('Yavasla');

  /// Ne kadar beklenecek.
  final Duration sure;
}

/// Yanıt alınamadı; sonra yeniden denenir.
final class Ulasilamadi extends SunucuHatasi {
  /// Hata.
  const new({this.internetYok = false}) : super('Ulasilamadi');

  /// Telefonun interneti mi yok; değilse sunucu yanıt vermiyor.
  final bool internetYok;
}

Alan _alan(Object? json) {
  final j = json! as Map<String, Object?>;
  return (
    id: j['id']! as String,
    nesil: j['nesil']! as String,
    iz: j['iz'] == null ? null : _bayt(j['iz']),
    son: j['son']! as int,
  );
}

List<SunucuDegeri> _degerler(Object? json) => [
  for (final d in json! as List) SunucuDegeri._coz(d),
];

Uint8List _bayt(Object? metin) =>
    base64Url.decode(base64Url.normalize(metin! as String));

String _metin(Uint8List bayt) => base64Url.encode(bayt).replaceAll('=', '');
