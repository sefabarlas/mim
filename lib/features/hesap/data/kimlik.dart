import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:mim/features/hesap/data/hesap_kanali.dart';

/// Google penceresinden dönen: sunucunun denetleyeceği belge ve anahtarın
/// duracağı Drive'ın e-postası.
class GoogleGirisi {
  /// Giriş.
  const new({required this.belge, required this.hesap});

  /// Google'ın imzaladığı kimlik belgesi.
  final String belge;

  /// Seçilen hesap; yalnız kasada durur.
  final String hesap;
}

/// Google Cloud'daki istemci kimlikleri. Derlemede verilir, gizli değildir.
typedef GoogleIstemcileri = ({String sunucu, String? iphone});

/// Google ve Apple ile giriş. Pencere kapatılırsa `null` döner; olmayan giriş
/// [KimlikHatasi] atar.
abstract interface class Kimlik {
  /// Google penceresini açar. [sayi] sunucunun verdiği tek kullanımlık sayıdır.
  Future<GoogleGirisi?> google(String sayi);

  /// Apple penceresini açar ve kimlik belgesini verir. Yalnız iPhone'da.
  Future<String?> apple(String sayi);

  /// [hesap]ın gizli uygulama alanı için jeton; izin yoksa `null`. [sor] ise
  /// gerekirse izin penceresi açılır.
  Future<String?> driveJetonu(String hesap, {required bool sor});

  /// Süresi dolmuş jetonu telefonun belleğinden siler.
  Future<void> driveJetonuBirak(String jeton);

  /// Telefondaki Google oturumunu kapatır.
  Future<void> googledanCik();
}

/// Giriş olmadı. Paketin metni hesabı taşıyabildiği için yazılmaz.
class KimlikHatasi implements Exception {
  /// Hata.
  const new();

  @override
  String toString() => 'KimlikHatasi';
}

/// Telefonun Google ve Apple pencereleri.
///
/// Google paketinin üst katmanı sayıyı uygulama ömründe bir kez aldığı için
/// platform arayüzü doğrudan kullanılır; her giriş kendi sayısıyla kurulur.
class TelefonKimligi implements Kimlik {
  /// [_istemciler] ile; [google] yalnız denemede verilir.
  new(this._istemciler, {GoogleSignInPlatform? google}) : _verilen = google;

  static const _drive = 'https://www.googleapis.com/auth/drive.appdata';

  /// Google hesabından geri alınmış iznin iPhone'daki kodu (`invalid_grant`).
  static const _geriAlinmis = 'org.openid.appauth.oauth_token: -10';

  final GoogleIstemcileri _istemciler;
  final GoogleSignInPlatform? _verilen;

  Future<void> _sira = Future.value();

  GoogleSignInPlatform get _google => _verilen ?? GoogleSignInPlatform.instance;

  @override
  Future<GoogleGirisi?> google(String sayi) => _sirada(() async {
    await _kur(sayi);
    // iPhone, Drive iznini aynı pencerede sorar; Android ayrıca sorar.
    final sonuc = await _google.authenticate(
      const AuthenticateParameters(scopeHint: [_drive]),
    );
    return GoogleGirisi(
      belge: sonuc.authenticationTokens.idToken!,
      hesap: sonuc.user.email,
    );
  });

  @override
  Future<String?> apple(String sayi) =>
      _dene(() => hesapKanali.invokeMethod<String>('appleGiris', sayi));

  @override
  Future<String?> driveJetonu(String hesap, {required bool sor}) =>
      _sirada(() async {
        await _kur(null);
        final duran = await _jeton(hesap);
        if (duran != null || !sor) return duran;
        try {
          await _izinSor(hesap);
        } on GoogleSignInException catch (h) {
          if (h.code != GoogleSignInExceptionCode.canceled) rethrow;
        }
        // Kutu işaretlenmese de iPhone jeton verir; gerçek izne bakılır.
        return await _jeton(hesap);
      });

  @override
  Future<void> driveJetonuBirak(String jeton) => _sirada(
    () => _iphone
        // iPhone jetonu süresi dolana kadar saklar, tek başına silmez; oturum
        // kapanmazsa hep aynısı gelir ve izin yeniden sorulamaz.
        ? _google.signOut(const SignOutParams())
        : _google.clearAuthorizationToken(
            ClearAuthorizationTokenParams(accessToken: jeton),
          ),
  );

  @override
  Future<void> googledanCik() =>
      _sirada(() => _google.signOut(const SignOutParams()));

  Future<void> _kur(String? sayi) {
    // Google'ın iPhone kitaplığı kimliksiz açılınca uygulamayı kapatır.
    if (_iphone && _istemciler.iphone == null) throw const KimlikHatasi();
    return _google.init(
      InitParameters(
        clientId: _istemciler.iphone,
        serverClientId: _istemciler.sunucu,
        nonce: sayi,
      ),
    );
  }

  /// Duran izinle jeton. Pencere açılmaz; yanıt vermeyen Google eşitlemeyi
  /// bekletmesin diye süresi vardır.
  Future<String?> _jeton(String hesap) =>
      _duranJeton(hesap).timeout(const Duration(seconds: 20));

  Future<String?> _duranJeton(String hesap) async {
    String? kisi;
    if (_iphone) {
      // iPhone hesabı ada göre seçmez, açık olanı kullanır; ağ yokken de izin
      // yokmuş gibi yanıt verir. İkisi de burada ayrılır.
      final acik = await _acikOturum();
      if (acik?.email != hesap) return null;
      kisi = acik!.id;
    }
    return await _iste(hesap, kisi, sor: false);
  }

  Future<void> _izinSor(String hesap) async {
    String? kisi;
    if (_iphone) {
      final acik = await _acikOturum();
      if (acik != null && acik.email != hesap) {
        await _google.signOut(const SignOutParams());
      } else {
        kisi = acik?.id;
      }
    }
    try {
      await _iste(hesap, kisi, sor: true);
    } on GoogleSignInException catch (h) {
      if (_iphone) rethrow;
      // Android'de paket vazgeçmeyi öbür hatalardan ayırmaz; kararı, ardından
      // bakılan duran izin verir. "canceled" ise pencerenin açılamadığıdır.
      if (h.code != GoogleSignInExceptionCode.unknownError) {
        throw const KimlikHatasi();
      }
    }
  }

  Future<GoogleSignInUserData?> _acikOturum() async {
    try {
      final acik = await _google.attemptLightweightAuthentication(
        const AttemptLightweightAuthenticationParameters(),
      );
      return acik?.user;
    } on PlatformException catch (h) {
      if (h.code != _geriAlinmis) rethrow;
      // Oturum bir daha açılmaz; bırakılmazsa izin yeniden sorulamaz.
      await _google.signOut(const SignOutParams());
      return null;
    }
  }

  Future<String?> _iste(String hesap, String? kisi, {required bool sor}) async {
    final jeton = await _google.clientAuthorizationTokensForScopes(
      ClientAuthorizationTokensForScopesParameters(
        request: AuthorizationRequestDetails(
          scopes: const [_drive],
          userId: kisi,
          email: hesap,
          promptIfUnauthorized: sor,
        ),
      ),
    );
    return jeton?.accessToken;
  }

  static bool get _iphone => defaultTargetPlatform == TargetPlatform.iOS;

  /// Google paketi aynı anda tek istek kaldırır: üst üste gelirse ilki hiç
  /// bitmez veya açık pencerenin sayısı silinir.
  Future<T?> _sirada<T>(Future<T?> Function() is_) {
    final sonuc = _sira.then((_) => _dene(is_));
    _sira = sonuc.then((_) {}, onError: (_) {});
    return sonuc;
  }

  static Future<T?> _dene<T>(Future<T?> Function() is_) async {
    try {
      return await is_();
    } on GoogleSignInException catch (h) {
      if (h.code == GoogleSignInExceptionCode.canceled) return null;
      throw const KimlikHatasi();
    } on Object {
      throw const KimlikHatasi();
    }
  }
}
