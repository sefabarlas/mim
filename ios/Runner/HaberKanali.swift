import FirebaseCore
import FirebaseMessaging
import Flutter
import UIKit
import UserNotifications

/// Bildirim adresi ve eklentiye bırakılanlar; Dart tarafı `bildirim_adresi.dart`. Hata yalnız kod
/// taşır.
///
/// Firebase elle kurulur: hesaba girip adres istenene kadar hiç çalışmaz. Kendiliğinden başlayan
/// parçaları `Info.plist` içinde kapalıdır. Derlemede ayarı yoksa hiç kurulmaz.
enum HaberKanali {
  /// Apple'ın bu açılışta verdiği adres ve onu bekleyenler.
  private static var apple: Data?
  private static var bekleyenler: [(Bool) -> Void] = []

  static func bagla(_ haberci: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mim/haber", binaryMessenger: haberci)
      .setMethodCallHandler { cagri, sonuc in
        switch cagri.method {
        // Haberi eklenti gösterdi; uyanan Mim yalnız eşitler.
        case "gelen": sonuc(nil)
        case "adres": adres(sonuc)
        case "birak": birak(sonuc)
        case "eklenti": eklenti(cagri.arguments as? String, sonuc)
        case "kaldir": kaldir(cagri.arguments as? Int, sonuc)
        default: sonuc(FlutterMethodNotImplemented)
        }
      }
  }

  /// Apple'dan yanıt geldi; alınamadıysa boştur.
  static func kaydoldu(_ adres: Data?) {
    apple = adres ?? apple
    let hepsi = bekleyenler
    bekleyenler = []
    hepsi.forEach { $0(adres != nil) }
  }

  private static func adres(_ sonuc: @escaping FlutterResult) {
    guard firebaseKur() else { return sonuc(nil) }
    appleAdresi { oldu in
      guard oldu, let apple else { return sonuc(hata("adres")) }
      let m = Messaging.messaging()
      m.apnsToken = apple
      m.token { adres, _ in
        DispatchQueue.main.async { sonuc(adres ?? hata("adres")) }
      }
    }
  }

  private static func appleAdresi(_ bitince: @escaping (Bool) -> Void) {
    if apple != nil { return bitince(true) }
    bekleyenler.append(bitince)
    UIApplication.shared.registerForRemoteNotifications()
    // İnternet yoksa Apple hiç yanıt vermeyebilir.
    DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
      if apple == nil { kaydoldu(nil) }
    }
  }

  private static func birak(_ sonuc: @escaping FlutterResult) {
    try? Kasa.eklenti.sil()
    UIApplication.shared.unregisterForRemoteNotifications()
    apple = nil
    guard firebaseKur() else { return sonuc(nil) }
    // Silinemezse zararı yok: sunucu bu telefonu unuttu.
    Messaging.messaging().deleteToken { _ in DispatchQueue.main.async { sonuc(nil) } }
  }

  private static func eklenti(_ ayar: String?, _ sonuc: FlutterResult) {
    do {
      if let ayar { try Kasa.eklenti.yaz(Data(ayar.utf8)) } else { try Kasa.eklenti.sil() }
      sonuc(nil)
    } catch {
      sonuc(hata("kasa"))
    }
  }

  /// Sunucudan gelen bildirimin telefondaki adı rastgeledir; numarası verisindedir.
  private static func kaldir(_ no: Int?, _ sonuc: @escaping FlutterResult) {
    let merkez = UNUserNotificationCenter.current()
    merkez.getDeliveredNotifications { duranlar in
      merkez.removeDeliveredNotifications(
        withIdentifiers: duranlar.map(\.request).filter {
          $0.content.userInfo[PaketAlani.no] as? Int == no
        }.map(\.identifier))
      DispatchQueue.main.async { sonuc(nil) }
    }
  }

  private static func firebaseKur() -> Bool {
    if FirebaseApp.app() != nil { return true }
    guard let a = Bundle.main.object(forInfoDictionaryKey: "MimFirebase") as? [String: String],
      let uygulama = a["uygulama"], !uygulama.isEmpty
    else { return false }
    let ayar = FirebaseOptions(googleAppID: uygulama, gcmSenderID: a["gonderen"] ?? "")
    ayar.projectID = a["proje"]
    ayar.apiKey = a["anahtar"]
    FirebaseApp.configure(options: ayar)
    return true
  }

  private static func hata(_ kod: String) -> FlutterError {
    FlutterError(code: kod, message: nil, details: nil)
  }
}
