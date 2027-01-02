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
    PaylasimKanali.bagla(haberci)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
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
