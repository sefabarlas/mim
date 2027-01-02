import Flutter
import UIKit
import UserNotifications
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Bildirim düğmesi, uygulama kapalıyken kendi motorunda çalışır; eklentiler ona da gerekir.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
      if let haberci = registry.registrar(forPlugin: "HizliErisim")?.messenger() {
        HizliErisim.arkaPlaniBagla(haberci)
        HaberKanali.bagla(haberci)
      }
    }
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let haberci = engineBridge.applicationRegistrar.messenger()
    HizliErisim.ortak.bagla(haberci)
    YedekDosyasi.ortak.bagla(haberci)
    SesKanali.ortak.bagla(haberci)
    HesapKanali.ortak.bagla(haberci)
    HaberKanali.bagla(haberci)
    PaylasimKanali.bagla(haberci)
  }

  override func application(
    _ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken adres: Data
  ) {
    HaberKanali.kaydoldu(adres)
  }

  override func application(
    _ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    HaberKanali.kaydoldu(nil)
  }

  /// Bildirim geldi: haberi eklenti gösterir, işi ekransız Mim yazar. Mim açıkken de öyledir; açık
  /// olan, veritabanı değişince duyar.
  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    ArkaMotor.uyandir { completionHandler($0 == true ? .newData : .failed) }
  }

  /// Flutter yukarıdaki yöntemi yalnız bir eklenti istiyorsa var sayar; iPhone var sayılmayanı
  /// çağırmaz.
  override func responds(to yontem: Selector!) -> Bool {
    yontem
      == #selector(
        UIApplicationDelegate.application(_:didReceiveRemoteNotification:fetchCompletionHandler:))
      || super.responds(to: yontem)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    // Eklentinin açamadığı bildirimi paket tanımaz ve yanıtsız bırakır.
    guard Self.paketin(notification) else { return completionHandler([.banner, .list, .sound]) }
    super.userNotificationCenter(
      center, willPresent: notification, withCompletionHandler: completionHandler)
  }

  private static func paketin(_ bildirim: UNNotification) -> Bool {
    bildirim.request.content.userInfo[PaketAlani.no] != nil
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    guard Self.paketin(response.notification) else { return completionHandler() }
    // Paket işin bitmesini beklemeden tamamlandı der; görev yazılıp hatırlatmalar yeniden
    // kurulana kadar iPhone uygulamayı durdurmasın.
    var is_ = UIBackgroundTaskIdentifier.invalid
    let bitir = {
      guard is_ != .invalid else { return }
      UIApplication.shared.endBackgroundTask(is_)
      is_ = .invalid
    }
    is_ = UIApplication.shared.beginBackgroundTask(withName: "bildirim", expirationHandler: bitir)
    DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: bitir)
    super.userNotificationCenter(
      center, didReceive: response, withCompletionHandler: completionHandler)
  }
}
