import CloudKit

/// Şifreleme anahtarının kişinin kendi iCloud'undaki kopyası; Dart tarafı `icloud_dolabi.dart`.
/// İçerik CloudKit'in şifreli alanında durur, sunucuda açık görünmez.
struct IcloudDolabi {
  private static let kap = "iCloud.com.sefabarlas.mim"
  private static let tur = "Anahtar"
  private static let alan = "icerik"
  private static let bolge = CKRecordZone.ID(zoneName: "Mim")

  /// iCloud yetkisi olmayan derlemede kabı kurmak uygulamayı kapatır; bu yüzden ancak iş
  /// istenince kurulur.
  private var kap: CKContainer { CKContainer(identifier: Self.kap) }

  /// Adlar ve konma anları (UTC milisaniye).
  func listele() async throws -> [[Any]] {
    try await depoda { depo in
      var hepsi = [[Any]]()
      var belirtec: CKServerChangeToken?
      var dahaVar = true
      while dahaVar {
        do {
          let parca = try await depo.recordZoneChanges(
            inZoneWith: Self.bolge, since: belirtec, desiredKeys: [])
          for (kimlik, sonuc) in parca.modificationResultsByID {
            let konma = try sonuc.get().record.creationDate ?? .distantFuture
            hepsi.append([kimlik.recordName, Int64(konma.timeIntervalSince1970 * 1000)])
          }
          belirtec = parca.changeToken
          dahaVar = parca.moreComing
        } catch let hata as CKError where Self.bolgeYok(hata) {
          return []
        }
      }
      return hepsi
    }
  }

  func oku(_ ad: String) async throws -> Data? {
    try await depoda { depo in
      do {
        return try await depo.record(for: kimlik(ad)).encryptedValues[Self.alan] as? Data
      } catch let hata as CKError where hata.code == .unknownItem || Self.bolgeYok(hata) {
        return nil
      }
    }
  }

  func koy(_ ad: String, _ icerik: Data) async throws {
    try await depoda { depo in
      do {
        try await kaydet(ad, icerik, depo)
      } catch let hata as CKError where Self.bolgeYok(hata) {
        // Kişi şifreli iCloud verisini sıfırladıysa bölge silinip yeniden kurulmalıdır.
        if hata.userInfo[CKErrorUserDidResetEncryptedDataKey] != nil {
          _ = try? await depo.deleteRecordZone(withID: Self.bolge)
        }
        _ = try await depo.save(CKRecordZone(zoneID: Self.bolge))
        try await kaydet(ad, icerik, depo)
      }
    }
  }

  func sil(_ ad: String) async throws {
    try await depoda { depo in
      do {
        _ = try await depo.deleteRecord(withID: kimlik(ad))
      } catch let hata as CKError where hata.code == .unknownItem || Self.bolgeYok(hata) {
        return
      }
    }
  }

  private func kaydet(_ ad: String, _ icerik: Data, _ depo: CKDatabase) async throws {
    let kayit = CKRecord(recordType: Self.tur, recordID: kimlik(ad))
    kayit.encryptedValues[Self.alan] = icerik
    // Aynı adla duran bozuk kaydın yerine geçer.
    let sonuc = try await depo.modifyRecords(saving: [kayit], deleting: [], savePolicy: .allKeys)
    for kaydedilen in sonuc.saveResults.values { _ = try kaydedilen.get() }
  }

  /// CloudKit kendi hâline bırakılırsa yavaş ağda dakikalarca bekler; giriş ekranı o kadar durmaz.
  private func depoda<T>(_ yap: (CKDatabase) async throws -> T) async throws -> T {
    let kap = self.kap
    if let kod = Self.kod(try await kap.accountStatus()) { throw Kapali(kod: kod) }
    let sure = CKOperation.Configuration()
    sure.timeoutIntervalForRequest = 20
    sure.timeoutIntervalForResource = 20
    return try await kap.privateCloudDatabase.configuredWith(configuration: sure, body: yap)
  }

  private func kimlik(_ ad: String) -> CKRecord.ID {
    CKRecord.ID(recordName: ad, zoneID: Self.bolge)
  }

  private struct Kapali: Error { let kod: String }

  private static func bolgeYok(_ hata: CKError) -> Bool {
    if hata.code == .partialFailure, let ilk = hata.partialErrorsByItemID?.values.first as? CKError
    {
      return bolgeYok(ilk)
    }
    return hata.code == .zoneNotFound || hata.code == .userDeletedZone
  }

  /// Dart'a dönen kod. Hatanın metni kişinin kaydını taşıyabilir, dönmez.
  static func kod(_ hata: Error) -> String {
    if let kapali = hata as? Kapali { return kapali.kod }
    switch (hata as? CKError)?.code {
    case .notAuthenticated, .managedAccountRestricted: return "kapali"
    case .quotaExceeded: return "dolu"
    default: return "ulasilamadi"
    }
  }

  static func kod(_ durum: CKAccountStatus) -> String? {
    switch durum {
    case .available: return nil
    case .noAccount, .restricted: return "kapali"
    default: return "ulasilamadi"
    }
  }
}
