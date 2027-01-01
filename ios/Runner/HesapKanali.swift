import AuthenticationServices
import Flutter
import UIKit

/// Hesabın telefonda duran yanı: kasa, Apple girişi ve iCloud'daki anahtar. Dart tarafı
/// `hesap_kanali.dart`. Hata yalnız kod taşır.
final class HesapKanali: NSObject {
  static let ortak = HesapKanali()

  private let arka = DispatchQueue(label: "mim.kasa", qos: .userInitiated)
  private var kanal: FlutterMethodChannel?

  /// Apple penceresini bekleyen.
  private var bekleyen: FlutterResult?

  func bagla(_ haberci: FlutterBinaryMessenger) {
    let kanal = FlutterMethodChannel(name: "mim/hesap", binaryMessenger: haberci)
    kanal.setMethodCallHandler { [weak self] cagri, sonuc in self?.yap(cagri, sonuc) }
    self.kanal = kanal
  }

  private func yap(_ cagri: FlutterMethodCall, _ sonuc: @escaping FlutterResult) {
    let bilgi = cagri.arguments as? [String: Any]
    let ad = bilgi?["ad"] as? String ?? ""
    let dolap = IcloudDolabi()
    switch cagri.method {
    case "kasaOku":
      kasa(sonuc) { try Kasa.ortak.oku().map { FlutterStandardTypedData(bytes: $0) } }
    case "kasaYaz":
      guard let icerik = (cagri.arguments as? FlutterStandardTypedData)?.data else {
        return sonuc(Self.hata("kasa"))
      }
      kasa(sonuc) {
        try Kasa.ortak.yaz(icerik)
        return nil
      }
    case "kasaSil":
      kasa(sonuc) {
        try Kasa.ortak.sil()
        return nil
      }
    case "appleGiris":
      guard let sayi = cagri.arguments as? String else { return sonuc(Self.hata("kimlik")) }
      apple(sayi, sonuc)
    case "icloudListele": icloud(sonuc) { try await dolap.listele() }
    case "icloudOku":
      icloud(sonuc) { try await dolap.oku(ad).map { FlutterStandardTypedData(bytes: $0) } }
    case "icloudKoy":
      guard let icerik = (bilgi?["icerik"] as? FlutterStandardTypedData)?.data else {
        return sonuc(Self.hata("ulasilamadi"))
      }
      icloud(sonuc) {
        try await dolap.koy(ad, icerik)
        return nil
      }
    case "icloudSil":
      icloud(sonuc) {
        try await dolap.sil(ad)
        return nil
      }
    case "telefonAdi": sonuc(UIDevice.current.name)
    default: sonuc(FlutterMethodNotImplemented)
    }
  }

  private func kasa(_ sonuc: @escaping FlutterResult, _ is_: @escaping () throws -> Any?) {
    arka.async {
      let yanit = Result(catching: is_)
      DispatchQueue.main.async { sonuc((try? yanit.get()) ?? Self.kasaHatasi(yanit)) }
    }
  }

  private static func kasaHatasi(_ yanit: Result<Any?, Error>) -> Any? {
    if case .failure = yanit { return hata("kasa") }
    return nil
  }

  private func icloud(_ sonuc: @escaping FlutterResult, _ is_: @escaping () async throws -> Any?) {
    Task { @MainActor in
      do {
        sonuc(try await is_())
      } catch {
        sonuc(Self.hata(IcloudDolabi.kod(error)))
      }
    }
  }

  /// Ad ve e-posta istenmez; belge yalnız Apple'ın numarasını taşır.
  private func apple(_ sayi: String, _ sonuc: @escaping FlutterResult) {
    guard bekleyen == nil else { return sonuc(Self.hata("kimlik")) }
    bekleyen = sonuc
    let istek = ASAuthorizationAppleIDProvider().createRequest()
    istek.nonce = sayi
    let pencere = ASAuthorizationController(authorizationRequests: [istek])
    pencere.delegate = self
    pencere.presentationContextProvider = self
    pencere.performRequests()
  }

  private func bitir(_ sonuc: Any?) {
    bekleyen?(sonuc)
    bekleyen = nil
  }

  private static func hata(_ kod: String) -> FlutterError {
    FlutterError(code: kod, message: nil, details: nil)
  }
}

extension HesapKanali: ASAuthorizationControllerDelegate,
  ASAuthorizationControllerPresentationContextProviding
{
  func authorizationController(
    controller: ASAuthorizationController,
    didCompleteWithAuthorization authorization: ASAuthorization
  ) {
    let kimlik = authorization.credential as? ASAuthorizationAppleIDCredential
    bitir(
      kimlik?.identityToken.flatMap { String(data: $0, encoding: .utf8) } ?? Self.hata("kimlik"))
  }

  func authorizationController(
    controller: ASAuthorizationController, didCompleteWithError error: Error
  ) {
    bitir((error as? ASAuthorizationError)?.code == .canceled ? nil : Self.hata("kimlik"))
  }

  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.keyWindow }
      .first ?? ASPresentationAnchor()
  }
}
