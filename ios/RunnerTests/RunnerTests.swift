import CloudKit
import Foundation
import Security
import Testing
import UIKit

@testable import Runner

/// Flutter bu yöntemi yalnız bir eklenti istiyorsa var sayar; o zaman iPhone sessiz bildirimi
/// Mim'e vermez ve kapalı Mim eşitlenmez.
@MainActor
@Test func uzakBildirimDuyulur() {
  #expect(
    AppDelegate().responds(
      to: #selector(
        UIApplicationDelegate.application(
          _:didReceiveRemoteNotification:fetchCompletionHandler:))))
}

/// Simülatörün gerçek Keychain'inde, uygulamanınkinden ayrı bir adla.
@Suite(.serialized)
struct KasaTests {
  private let ad = "mim-kasa-deneme"
  private var kasa: Kasa { Kasa(ad: ad, grup: nil) }

  @Test func yazilanOkunurSilinenGider() throws {
    defer { try? kasa.sil() }
    try kasa.sil()
    #expect(try kasa.oku() == nil)
    try kasa.yaz(Data("eski".utf8))
    try kasa.yaz(Data("yeni".utf8))
    #expect(try kasa.oku() == Data("yeni".utf8))
    try kasa.sil()
    #expect(try kasa.oku() == nil)
    try kasa.sil()
  }

  @Test func telefondanCikmazYedegeGirmez() throws {
    defer { try? kasa.sil() }
    try kasa.yaz(Data("icerik".utf8))
    // Güncellenen kayıt da aynı kuralla durur.
    try kasa.yaz(Data("icerik 2".utf8))
    var sonuc: CFTypeRef?
    let sorgu: [CFString: Any] = [
      kSecClass: kSecClassGenericPassword, kSecAttrService: ad, kSecReturnAttributes: true,
      kSecAttrSynchronizable: kSecAttrSynchronizableAny,
    ]
    #expect(SecItemCopyMatching(sorgu as CFDictionary, &sonuc) == errSecSuccess)
    let kayit = try #require(sonuc as? [CFString: Any])
    #expect(
      kayit[kSecAttrAccessible] as? String
        == kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String)
    #expect((kayit[kSecAttrSynchronizable] as? Bool ?? false) == false)
  }
}

struct IcloudHatasiTests {
  @Test func nedenlerAyrilir() {
    func kod(_ hata: CKError.Code) -> String { IcloudDolabi.kod(CKError(hata)) }
    #expect(kod(.notAuthenticated) == "kapali")
    #expect(kod(.managedAccountRestricted) == "kapali")
    #expect(kod(.quotaExceeded) == "dolu")
    for hata: CKError.Code in [
      .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited,
      .accountTemporarilyUnavailable, .zoneBusy, .permissionFailure, .internalError,
    ] {
      #expect(kod(hata) == "ulasilamadi")
    }
    #expect(IcloudDolabi.kod(URLError(.notConnectedToInternet)) == "ulasilamadi")
  }

  @Test func yalnizAcikHesapKullanilir() {
    #expect(IcloudDolabi.kod(.available) == nil)
    #expect(IcloudDolabi.kod(.noAccount) == "kapali")
    #expect(IcloudDolabi.kod(.restricted) == "kapali")
    #expect(IcloudDolabi.kod(.couldNotDetermine) == "ulasilamadi")
    #expect(IcloudDolabi.kod(.temporarilyUnavailable) == "ulasilamadi")
  }
}
