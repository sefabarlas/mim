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
    karsila(connectionOptions.urlContexts)
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  override func scene(_ scene: UIScene, openURLContexts adresler: Set<UIOpenURLContext>) {
    karsila(adresler)
    super.scene(scene, openURLContexts: adresler)
  }

  override func windowScene(
    _ windowScene: UIWindowScene, performActionFor kisayol: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    HizliErisim.ortak.iste(kisayol.type)
    completionHandler(true)
  }

  private func karsila(_ adresler: Set<UIOpenURLContext>) {
    if let istek = adresler.lazy.compactMap({ Istek.coz($0.url) }).first {
      HizliErisim.ortak.iste(istek)
    }
  }
}
