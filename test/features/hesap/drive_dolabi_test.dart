import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/drive_dolabi.dart';
import 'package:mim/features/hesap/data/kimlik.dart';

/// Drive'ın gizli uygulama alanı; belgedeki istekleri tanır.
class _Drive {
  new(this._sunucu) {
    _sunucu.listen(_yanitla);
  }

  final HttpServer _sunucu;
  final dosyalar = <String, (String, List<int>)>{};
  final istekler = <String>[];
  final gecerli = {'j1'};
  (int, Object?)? hata;
  int sayfa = 100;
  bool cevapsiz = false;

  Uri get adres => Uri.parse('http://localhost:${_sunucu.port}');

  Future<void> _yanitla(HttpRequest r) async {
    final govde = [for (final p in await r.toList()) ...p];
    istekler.add('${r.method} ${r.uri.path}');
    if (cevapsiz) return;
    Future<void> don(int durum, Object? yanit) async {
      r.response.statusCode = durum;
      r.response.add(
        yanit is List<int> ? yanit : utf8.encode(jsonEncode(yanit)),
      );
      await r.response.close();
    }

    final jeton = r.headers.value('authorization')?.split(' ').last;
    if (!gecerli.contains(jeton)) return await don(401, _hata('authError'));
    if (hata case (final durum, final yanit)) return await don(durum, yanit);
    final yol = r.uri.pathSegments;
    switch (r.method) {
      case 'GET' when yol.last == 'files':
        expect(r.uri.queryParameters['spaces'], 'appDataFolder');
        final bas = int.parse(r.uri.queryParameters['pageToken'] ?? '0');
        final hepsi = dosyalar.entries.toList();
        await don(200, {
          if (bas + sayfa < hepsi.length) 'nextPageToken': '${bas + sayfa}',
          'files': [
            for (final e in hepsi.skip(bas).take(sayfa))
              {
                'id': e.key,
                'name': e.value.$1,
                'createdTime': '2026-12-28T09:00:00.000Z',
              },
          ],
        });
      case 'GET':
        expect(r.uri.queryParameters['alt'], 'media');
        final d = dosyalar[yol.last];
        await (d == null ? don(404, _hata('notFound')) : don(200, d.$2));
      case 'POST':
        expect(r.uri.path, '/upload/drive/v3/files');
        expect(r.uri.queryParameters['uploadType'], 'multipart');
        final sinir = r.headers.contentType!.parameters['boundary']!;
        expect(r.headers.contentType!.mimeType, 'multipart/related');
        final parcalar = utf8.decode(govde).split('--$sinir');
        expect(parcalar, hasLength(4));
        expect(parcalar.last, startsWith('--'));
        String icerik(String p) =>
            p.substring(p.indexOf('\r\n\r\n') + 4, p.length - 2);
        final bilgi = jsonDecode(icerik(parcalar[1])) as Map<String, Object?>;
        expect(bilgi['parents'], ['appDataFolder']);
        final id = 'f${dosyalar.length + 1}';
        dosyalar[id] = (
          bilgi['name']! as String,
          utf8.encode(icerik(parcalar[2])),
        );
        await don(200, {'id': id});
      case 'DELETE':
        final vardi = dosyalar.remove(yol.last) != null;
        await (vardi ? don(204, const <int>[]) : don(404, _hata('notFound')));
    }
  }
}

Map<String, Object?> _hata(String neden, {String? ayrinti}) => {
  'error': {
    'errors': [
      {'reason': neden},
    ],
    if (ayrinti != null)
      'details': [
        {'reason': ayrinti},
      ],
  },
};

void main() {
  late _Drive drive;
  late DriveDolabi dolap;
  late List<String?> jetonlar;
  late List<String> birakilan;

  setUpAll(() => HttpOverrides.global = null);
  setUp(() async {
    final sunucu = await HttpServer.bind('localhost', 0);
    drive = _Drive(sunucu);
    jetonlar = ['j1'];
    birakilan = [];
    dolap = DriveDolabi(
      jetonAl: () async =>
          jetonlar.length > 1 ? jetonlar.removeAt(0) : jetonlar.single,
      jetonBirak: (j) async => birakilan.add(j),
      adres: drive.adres,
      zamanAsimi: const Duration(milliseconds: 400),
    );
    addTearDown(() async {
      dolap.kapat();
      await sunucu.close(force: true);
    });
  });

  test('koyar, listeler, okur, siler', () async {
    await dolap.koy('anahtar-1', utf8.encode('{"ş":1}'));
    await dolap.koy('anahtar-2', utf8.encode('iki'));
    final hepsi = await dolap.listele();
    expect([for (final d in hepsi) d.ad], ['anahtar-1', 'anahtar-2']);
    expect(hepsi.first.olusma, DateTime.utc(2026, 12, 28, 9));
    expect(utf8.decode((await dolap.oku(hepsi.first))!), '{"ş":1}');
    await dolap.sil(hepsi.first);
    // Arada silinmiş dosya hata değildir.
    await dolap.sil(hepsi.first);
    expect(await dolap.oku(hepsi.first), isNull);
    expect(await dolap.listele(), hasLength(1));
  });

  test('bütün sayfalar okunur', () async {
    for (var i = 0; i < 5; i++) {
      await dolap.koy('a$i', [48]);
    }
    drive.sayfa = 2;
    expect(await dolap.listele(), hasLength(5));
  });

  test('süresi dolmuş jeton bırakılır, bir kez yenisi denenir', () async {
    jetonlar = ['eski', 'j1'];
    expect(await dolap.listele(), isEmpty);
    expect(birakilan, ['eski']);

    jetonlar = ['eski', 'eski'];
    drive.istekler.clear();
    await expectLater(dolap.listele(), throwsA(isA<IzinYok>()));
    expect(drive.istekler, hasLength(2));
  });

  test('izin yoksa istek gitmez', () async {
    jetonlar = [null];
    await expectLater(dolap.listele(), throwsA(isA<IzinYok>()));
    expect(drive.istekler, isEmpty);
  });

  test('izin yok, yer dolu ve ulaşılamadı karışmaz', () async {
    for (final (durum, yanit, beklenen) in [
      (403, _hata('insufficientPermissions'), isA<IzinYok>()),
      (403, _hata('insufficientScopes'), isA<IzinYok>()),
      (
        403,
        _hata('forbidden', ayrinti: 'ACCESS_TOKEN_SCOPE_INSUFFICIENT'),
        isA<IzinYok>(),
      ),
      (403, _hata('storageQuotaExceeded'), isA<YerDolu>()),
      (403, _hata('userRateLimitExceeded'), isA<AnahtarYerineUlasilamadi>()),
      (403, _hata('accessNotConfigured'), isA<AnahtarYerineUlasilamadi>()),
      (429, _hata('rateLimitExceeded'), isA<AnahtarYerineUlasilamadi>()),
      (500, 'x', isA<AnahtarYerineUlasilamadi>()),
      (403, <int>[0xff], isA<AnahtarYerineUlasilamadi>()),
      (200, 'liste değil', isA<AnahtarYerineUlasilamadi>()),
      (302, null, isA<AnahtarYerineUlasilamadi>()),
    ]) {
      drive.hata = (durum, yanit);
      await expectLater(dolap.listele(), throwsA(beklenen), reason: '$yanit');
    }
  });

  test('yanıt gelmezse ve ağ yoksa ulaşılamadı', () async {
    drive.cevapsiz = true;
    await expectLater(
      dolap.listele(),
      throwsA(isA<AnahtarYerineUlasilamadi>()),
    );
    final olmayan = DriveDolabi(
      jetonAl: () async => 'j1',
      jetonBirak: (_) async {},
      adres: Uri.parse('http://localhost:1'),
    );
    addTearDown(olmayan.kapat);
    await expectLater(
      olmayan.listele(),
      throwsA(
        isA<AnahtarYerineUlasilamadi>().having(
          (h) => '$h',
          'metin',
          'AnahtarYerineUlasilamadi',
        ),
      ),
    );
  });

  test('jeton alınamazsa izin yok denmez', () async {
    final kopuk = DriveDolabi(
      jetonAl: () async => throw const KimlikHatasi(),
      jetonBirak: (_) async {},
      adres: drive.adres,
    );
    addTearDown(kopuk.kapat);
    await expectLater(
      kopuk.listele(),
      throwsA(isA<AnahtarYerineUlasilamadi>()),
    );
  });

  test('https olmayan adrese gidilmez', () {
    expect(
      () => DriveDolabi(
        jetonAl: () async => 'j1',
        jetonBirak: (_) async {},
        adres: Uri.parse('http://ornek.test'),
      ),
      throwsArgumentError,
    );
  });
}
