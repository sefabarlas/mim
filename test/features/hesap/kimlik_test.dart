import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';
import 'package:mim/features/hesap/data/kimlik.dart';

/// Google paketinin gördüğümüz davranışı.
class _Google extends GoogleSignInPlatform {
  final ayarlar = <InitParameters>[];
  final istekler = <String>[];
  GoogleSignInExceptionCode? hata;
  String? belge = 'belge';
  bool izinli = false;

  /// İzin isteği hiç yanıtlanmaz.
  bool asili = false;
  bool pencerede = true;

  /// iPhone'da açık duran oturumun e-postası.
  String? acik;
  Exception? acikHata;

  /// Yalnız izin penceresinin hatası.
  GoogleSignInExceptionCode? pencereHatasi;

  /// Doluysa giriş penceresi bu tamamlanana kadar açık kalır.
  Completer<void>? girisAcik;

  void _dusur() {
    if (hata case final h?) {
      throw GoogleSignInException(code: h, description: 'kisi@ornek.test');
    }
  }

  @override
  Future<void> init(InitParameters params) async {
    ayarlar.add(params);
    istekler.add('kur ${params.nonce}');
  }

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    istekler.add('giris ${params.scopeHint.single}');
    await girisAcik?.future;
    _dusur();
    return AuthenticationResults(
      user: const GoogleSignInUserData(email: 'kisi@ornek.test', id: '1'),
      authenticationTokens: AuthenticationTokenData(idToken: belge),
    );
  }

  @override
  Future<AuthenticationResults?> attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) async {
    if (acikHata case final h?) throw h;
    return switch (acik) {
      final a? => AuthenticationResults(
        user: GoogleSignInUserData(email: a, id: 'no-$a'),
        authenticationTokens: const AuthenticationTokenData(idToken: null),
      ),
      null => null,
    };
  }

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async {
    final r = params.request;
    istekler.add('izin ${r.email} ${r.promptIfUnauthorized}');
    if (asili) await Completer<void>().future;
    _dusur();
    if (r.promptIfUnauthorized) {
      if (pencereHatasi case final h?) throw GoogleSignInException(code: h);
      izinli = pencerede;
      acik ??= r.email;
      // iPhone'da kutu işaretlenmese de jeton döner.
      return const ClientAuthorizationTokenData(accessToken: 'yetkisiz');
    }
    return izinli
        ? const ClientAuthorizationTokenData(accessToken: 'jeton')
        : null;
  }

  @override
  Future<void> clearAuthorizationToken(
    ClearAuthorizationTokenParams params,
  ) async => istekler.add('birak ${params.accessToken}');

  @override
  Future<void> signOut(SignOutParams params) async {
    istekler.add('cik');
    acik = null;
    acikHata = null;
  }

  @override
  dynamic noSuchMethod(Invocation _) => throw UnimplementedError();
}

void main() {
  final baglayici = TestWidgetsFlutterBinding.ensureInitialized();
  late _Google google;
  late Kimlik kimlik;
  setUp(() {
    google = _Google();
    kimlik = TelefonKimligi((
      sunucu: 'sunucu-istemcisi',
      iphone: 'iphone-istemcisi',
    ), google: google);
  });

  final kimlikHatasi = throwsA(
    isA<KimlikHatasi>().having((h) => '$h', 'metin', 'KimlikHatasi'),
  );

  group('Google', () {
    test('her giriş kendi sayısıyla yapılır', () async {
      for (final sayi in ['s1', 's2']) {
        final g = (await kimlik.google(sayi))!;
        expect((g.belge, g.hesap), ('belge', 'kisi@ornek.test'));
        final a = google.ayarlar.last;
        expect(
          (a.nonce, a.serverClientId, a.clientId),
          (sayi, 'sunucu-istemcisi', 'iphone-istemcisi'),
        );
      }
      // iPhone, Drive iznini aynı pencerede sorsun.
      expect(google.istekler.take(2), [
        'kur s1',
        'giris https://www.googleapis.com/auth/drive.appdata',
      ]);
    });

    test('pencereyi kapatmak hata değildir', () async {
      google.hata = GoogleSignInExceptionCode.canceled;
      expect(await kimlik.google('s'), isNull);
    });

    test('öbür hatalar metinsiz çıkar', () async {
      for (final h in GoogleSignInExceptionCode.values) {
        if (h == GoogleSignInExceptionCode.canceled) continue;
        google.hata = h;
        await expectLater(kimlik.google('s'), kimlikHatasi);
      }
      google
        ..hata = null
        ..belge = null;
      await expectLater(kimlik.google('s'), kimlikHatasi);
    });
  });

  group('Drive izni', () {
    const hesap = 'kisi@ornek.test';

    test('sorulmadan yalnız duran izin kullanılır', () async {
      expect(await kimlik.driveJetonu(hesap, sor: false), isNull);
      google.izinli = true;
      expect(await kimlik.driveJetonu(hesap, sor: false), 'jeton');
      expect(google.istekler.toSet(), {'kur null', 'izin $hesap false'});
      expect(google.ayarlar, isNotEmpty);
    });

    test('sorunca verilen izin denetlenir', () async {
      expect(await kimlik.driveJetonu(hesap, sor: true), 'jeton');
      google
        ..izinli = false
        ..pencerede = false;
      expect(await kimlik.driveJetonu(hesap, sor: true), isNull);
    });

    test('Android’de pencereyi kapatmak izin yok demektir', () async {
      // Paket vazgeçmeyi ayrı söylemez; kararı duran izin verir.
      google.pencereHatasi = GoogleSignInExceptionCode.unknownError;
      expect(await kimlik.driveJetonu(hesap, sor: true), isNull);
      google.izinli = true;
      expect(await kimlik.driveJetonu(hesap, sor: true), 'jeton');
    });

    test('Android’de pencere açılamadıysa izin yok denmez', () async {
      for (final h in [
        GoogleSignInExceptionCode.canceled,
        GoogleSignInExceptionCode.uiUnavailable,
      ]) {
        google.pencereHatasi = h;
        await expectLater(kimlik.driveJetonu(hesap, sor: true), kimlikHatasi);
      }
    });

    test('kopukluk izin yok sayılmaz', () async {
      google.hata = GoogleSignInExceptionCode.unknownError;
      await expectLater(kimlik.driveJetonu(hesap, sor: true), kimlikHatasi);
      await expectLater(kimlik.driveJetonu(hesap, sor: false), kimlikHatasi);
    });

    testWidgets('yanıt vermeyen Google sonsuza kadar beklenmez', (
      tester,
    ) async {
      google.asili = true;
      // Sırası bu testin saatiyle işlesin.
      final kimlik = TelefonKimligi((
        sunucu: 'sunucu-istemcisi',
        iphone: null,
      ), google: google);
      Object? hata;
      unawaited(
        kimlik
            .driveJetonu(hesap, sor: false)
            .then((_) {}, onError: (Object h) => hata = h),
      );
      await tester.pump(const Duration(seconds: 19));
      expect(hata, isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(hata, isA<KimlikHatasi>());
    });

    group('iPhone', () {
      setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
      tearDown(() => debugDefaultTargetPlatformOverride = null);

      test('başka hesabın Drive’ına bakılmaz', () async {
        google
          ..izinli = true
          ..acik = 'baska@ornek.test';
        expect(await kimlik.driveJetonu(hesap, sor: false), isNull);
        expect(google.istekler, ['kur null']);
        google.istekler.clear();
        expect(await kimlik.driveJetonu(hesap, sor: true), 'jeton');
        expect(google.istekler, [
          'kur null',
          'cik',
          'izin $hesap true',
          'izin $hesap false',
        ]);
      });

      test('pencereyi kapatmak izin yok, kopukluk ulaşılamadı', () async {
        google.pencereHatasi = GoogleSignInExceptionCode.canceled;
        expect(await kimlik.driveJetonu(hesap, sor: true), isNull);
        google.pencereHatasi = GoogleSignInExceptionCode.unknownError;
        await expectLater(kimlik.driveJetonu(hesap, sor: true), kimlikHatasi);
      });

      test('Drive’ın geri çevirdiği jeton bir daha verilmez', () async {
        // Telefon eski jetonu süresi dolana kadar saklar; oturum kapanmazsa
        // izin yeniden sorulamazdı.
        google
          ..acik = hesap
          ..izinli = true;
        final eski = await kimlik.driveJetonu(hesap, sor: false);
        await kimlik.driveJetonuBirak(eski!);
        expect(await kimlik.driveJetonu(hesap, sor: false), isNull);
        expect(await kimlik.driveJetonu(hesap, sor: true), 'jeton');
        expect(google.istekler, contains('izin $hesap true'));
      });

      test('istemci kimliği yoksa pencere açılmaz', () async {
        // Google'ın kitaplığı burada uygulamayı kapatır.
        final eksik = TelefonKimligi((
          sunucu: 'sunucu-istemcisi',
          iphone: null,
        ), google: google);
        await expectLater(eksik.google('s'), kimlikHatasi);
        expect(google.istekler, isEmpty);
      });

      test('ağ yokken izin yok denmez', () async {
        for (final hata in [
          const GoogleSignInException(
            code: GoogleSignInExceptionCode.unknownError,
          ),
          PlatformException(code: 'NSURLErrorDomain: -1009'),
        ]) {
          google.acikHata = hata;
          await expectLater(
            kimlik.driveJetonu(hesap, sor: false),
            kimlikHatasi,
          );
        }
      });

      test('Google hesabından geri alınan izin yeniden sorulur', () async {
        // Yenileme jetonu artık geçmiyor (invalid_grant).
        final geriAlindi = PlatformException(
          code: 'org.openid.appauth.oauth_token: -10',
        );
        google.acikHata = geriAlindi;
        expect(await kimlik.driveJetonu(hesap, sor: false), isNull);
        expect(google.istekler, ['kur null', 'cik']);
        google.istekler.clear();
        google.acikHata = geriAlindi;
        expect(await kimlik.driveJetonu(hesap, sor: true), 'jeton');
        expect(google.istekler, [
          'kur null',
          'cik',
          'izin $hesap true',
          'izin $hesap false',
        ]);
      });

      test('açık oturumun izni kullanılır', () async {
        google
          ..acik = hesap
          ..izinli = true;
        expect(await kimlik.driveJetonu(hesap, sor: false), 'jeton');
      });
    });

    test('eski jeton ve oturum bırakılır', () async {
      await kimlik.driveJetonuBirak('eski');
      await kimlik.googledanCik();
      expect(google.istekler, ['birak eski', 'cik']);
    });
  });

  test('istekler sıraya girer; açık pencerenin sayısı silinmez', () async {
    google.girisAcik = Completer();
    final giris = kimlik.google('s1');
    final jeton = kimlik.driveJetonu('kisi@ornek.test', sor: false);
    await pumpEventQueue();
    expect(google.ayarlar.single.nonce, 's1');
    google.girisAcik!.complete();
    expect((await giris)!.belge, 'belge');
    expect(await jeton, isNull);
    // Düşen istek sırayı durdurmaz.
    google.hata = GoogleSignInExceptionCode.unknownError;
    final dusen = expectLater(kimlik.google('s2'), kimlikHatasi);
    final cikis = kimlik.googledanCik();
    await dusen;
    await cikis;
    expect(google.istekler.last, 'cik');
  });

  test('Apple: belge, vazgeçme ve hata ayrılır', () async {
    Object? yanit = 'apple-belgesi';
    baglayici.defaultBinaryMessenger.setMockMethodCallHandler(hesapKanali, (
      c,
    ) async {
      expect((c.method, c.arguments), ('appleGiris', 's1'));
      if (yanit case final PlatformException h) throw h;
      return yanit;
    });
    expect(await kimlik.apple('s1'), 'apple-belgesi');
    yanit = null;
    expect(await kimlik.apple('s1'), isNull);
    yanit = PlatformException(code: 'kimlik', message: 'ayrıntı');
    await expectLater(kimlik.apple('s1'), kimlikHatasi);
  });
}
