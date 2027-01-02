import Foundation
import Security

/// Oturumun ve şifreleme anahtarının durduğu Keychain kaydı. Telefondan çıkmaz: iCloud Anahtar
/// Zinciri'ne ve başka telefona yüklenen yedeğe girmez. Telefon bir kez açıldıktan sonra kilitliyken
/// de okunur; bildirim düğmesi kilit ekranında çalışır.
///
/// Keychain uygulama silinince boşalmaz. Yeniden kurulan Mim'de kalan kaydı, veritabanındaki hesapla
/// tutmadığı için Dart temizler.
struct Kasa {
  struct Hata: Error {}

  static let ortak = Kasa(ad: "mim-kasa", grup: nil)

  /// Bildirim eklentisinin de okuduğu kayıt: `EklentiAyari`.
  static let eklenti = Kasa(ad: "mim-eklenti", grup: AppGrubu.ad)

  let ad: String
  let grup: String?

  /// Boşsa `nil`. Keychain o an açılamıyorsa hata atar.
  func oku() throws -> Data? {
    var sorgu = kayit
    sorgu[kSecReturnData] = true
    var sonuc: CFTypeRef?
    switch SecItemCopyMatching(sorgu as CFDictionary, &sonuc) {
    case errSecSuccess: return sonuc as? Data
    case errSecItemNotFound: return nil
    default: throw Hata()
    }
  }

  func yaz(_ icerik: Data) throws {
    let yeni: [CFString: Any] = [
      kSecValueData: icerik,
      kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
    ]
    var durum = SecItemUpdate(kayit as CFDictionary, yeni as CFDictionary)
    if durum == errSecItemNotFound {
      durum = SecItemAdd(kayit.merging(yeni) { $1 } as CFDictionary, nil)
    }
    guard durum == errSecSuccess else { throw Hata() }
  }

  func sil() throws {
    let durum = SecItemDelete(kayit as CFDictionary)
    guard durum == errSecSuccess || durum == errSecItemNotFound else { throw Hata() }
  }

  private var kayit: [CFString: Any] {
    var k: [CFString: Any] = [
      kSecClass: kSecClassGenericPassword, kSecAttrService: ad, kSecAttrAccount: "kasa",
    ]
    if let grup { k[kSecAttrAccessGroup] = grup }
    return k
  }
}
