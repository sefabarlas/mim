import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    if let kisayol = connectionOptions.shortcutItem {
      HizliErisim.ortak.iste(kisayol.type)
    }
    karsila(connectionOptions.urlContexts.map(\.url) + connectionOptions.userActivities.compactMap(\.webpageURL))
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  override func scene(_ scene: UIScene, openURLContexts adresler: Set<UIOpenURLContext>) {
    karsila(adresler.map(\.url))
    super.scene(scene, openURLContexts: adresler)
  }

  override func scene(_ scene: UIScene, continue etkinlik: NSUserActivity) {
    karsila([etkinlik.webpageURL].compactMap { $0 })
    super.scene(scene, continue: etkinlik)
  }

  override func windowScene(
    _ windowScene: UIWindowScene, performActionFor kisayol: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    HizliErisim.ortak.iste(kisayol.type)
    completionHandler(true)
  }

  private func karsila(_ adresler: [URL]) {
    if let istek = adresler.lazy.compactMap(Istek.coz).first {
      HizliErisim.ortak.iste(istek)
    }
  }
}
