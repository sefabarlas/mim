import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mim/features/hesap/data/anahtar_yeri.dart';

/// Google Drive'ın gizli uygulama alanı. Kişi dosyaları Drive'da görmez,
/// yalnız Mim okur.
class DriveDolabi implements Dolap {
  /// `jetonAl` izin yoksa `null` verir; `jetonBirak` süresi dolmuş jetonu
  /// telefonun belleğinden siler. [adres] yalnız denemede değişir.
  new({
    required this._jetonAl,
    required this._jetonBirak,
    Uri? adres,
    this._zamanAsimi = const Duration(seconds: 20),
  }) : _adres = adres ?? Uri.parse('https://www.googleapis.com') {
    final yerel = _adres.isScheme('http') && _adres.host == 'localhost';
    if (!yerel && !_adres.isScheme('https')) {
      throw ArgumentError('Drive adresi https değil');
    }
  }

  final Future<String?> Function() _jetonAl;
  final Future<void> Function(String jeton) _jetonBirak;
  final Uri _adres;
  final Duration _zamanAsimi;

  late final HttpClient _istemci = HttpClient()
    ..connectionTimeout = _zamanAsimi;

  /// Açık bağlantıları bırakır.
  void kapat() => _istemci.close(force: true);

  @override
  Future<List<DolapDosyasi>> listele() async {
    final hepsi = <DolapDosyasi>[];
    String? sayfa;
    do {
      final (yeni, sonraki) = await _iste(
        'GET',
        '/drive/v3/files',
        sorgu: {
          'spaces': 'appDataFolder',
          'fields': 'nextPageToken,files(id,name,createdTime)',
          'pageSize': '1000',
          'pageToken': ?sayfa,
        },
        coz: (_, bayt) {
          final j = jsonDecode(utf8.decode(bayt)) as Map<String, Object?>;
          return (
            [
              for (final d
                  in (j['files']! as List).cast<Map<String, Object?>>())
                (
                  kimlik: d['id']! as String,
                  ad: d['name']! as String,
                  olusma: DateTime.parse(d['createdTime']! as String),
                ),
            ],
            j['nextPageToken'] as String?,
          );
        },
      );
      hepsi.addAll(yeni);
      sayfa = sonraki;
    } while (sayfa != null);
    return hepsi;
  }

  @override
  Future<List<int>?> oku(DolapDosyasi dosya) => _iste(
    'GET',
    '/drive/v3/files/${dosya.kimlik}',
    sorgu: {'alt': 'media'},
    yoksaBos: true,
    coz: (durum, bayt) => durum == HttpStatus.notFound ? null : bayt,
  );

  @override
  Future<void> koy(String ad, List<int> icerik) {
    final sinir =
        'mim-${List.generate(4, (_) => _rastgele.nextInt(1 << 32)).join('-')}';
    return _iste(
      'POST',
      '/upload/drive/v3/files',
      sorgu: {'uploadType': 'multipart', 'fields': 'id'},
      tur: ContentType('multipart', 'related', parameters: {'boundary': sinir}),
      govde: [
        ...utf8.encode(
          '--$sinir\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode({
            'name': ad,
            'parents': ['appDataFolder'],
          })}\r\n'
          '--$sinir\r\n'
          'Content-Type: application/json\r\n\r\n',
        ),
        ...icerik,
        ...utf8.encode('\r\n--$sinir--\r\n'),
      ],
      coz: (_, _) {},
    );
  }

  @override
  Future<void> sil(DolapDosyasi dosya) => _iste(
    'DELETE',
    '/drive/v3/files/${dosya.kimlik}',
    yoksaBos: true,
    coz: (_, _) {},
  );

  static final _rastgele = Random.secure();

  Future<T> _iste<T>(
    String yontem,
    String yol, {
    required T Function(int durum, List<int> bayt) coz,
    Map<String, String>? sorgu,
    ContentType? tur,
    List<int>? govde,
    bool yoksaBos = false,
  }) async {
    HttpClientRequest? acik;
    try {
      for (var deneme = 0; ; deneme++) {
        // Bu çağrı izin penceresini açabilir; süreye bağlanmaz.
        final jeton = await _jetonAl();
        if (jeton == null) throw const IzinYok();
        final (durum, bayt) = await Future(() async {
          final istek = await _istemci.openUrl(
            yontem,
            _adres.replace(path: yol, queryParameters: sorgu),
          );
          acik = istek;
          istek
            ..followRedirects = false
            ..headers.set(HttpHeaders.authorizationHeader, 'Bearer $jeton');
          if (govde != null) {
            istek
              ..headers.contentType = tur
              ..contentLength = govde.length
              ..add(govde);
          }
          final yanit = await istek.close();
          return (
            yanit.statusCode,
            [for (final parca in await yanit.toList()) ...parca],
          );
        }).timeout(_zamanAsimi);
        if (durum == HttpStatus.unauthorized) {
          if (deneme > 0) throw const IzinYok();
          await _jetonBirak(jeton);
          continue;
        }
        if (durum == HttpStatus.ok ||
            durum == HttpStatus.noContent ||
            (yoksaBos && durum == HttpStatus.notFound)) {
          return coz(durum, bayt);
        }
        throw _hata(bayt);
      }
    } on AnahtarYeriHatasi {
      rethrow;
    } on Object {
      // Asıl hata hesabı veya gövdeyi taşıyabilir.
      acik?.abort();
      throw const AnahtarYerineUlasilamadi();
    }
  }

  static AnahtarYeriHatasi _hata(List<int> bayt) {
    final hata =
        (jsonDecode(utf8.decode(bayt)) as Map<String, Object?>)['error']!
            as Map<String, Object?>;
    final nedenler = {
      for (final alan in const ['errors', 'details'])
        for (final n in hata[alan] as List? ?? const <Object?>[])
          if (n is Map) n['reason'],
    };
    if (nedenler.contains('insufficientPermissions') ||
        nedenler.contains('insufficientScopes') ||
        nedenler.contains('ACCESS_TOKEN_SCOPE_INSUFFICIENT')) {
      return const IzinYok();
    }
    if (nedenler.contains('storageQuotaExceeded')) return const YerDolu();
    return const AnahtarYerineUlasilamadi();
  }
}
