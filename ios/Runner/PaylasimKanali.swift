import Flutter
import UIKit

/// Telefonun paylaşma penceresi; Dart tarafı `paylasim.dart`.
enum PaylasimKanali {
  static func bagla(_ haberci: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "mim/paylasim", binaryMessenger: haberci)
      .setMethodCallHandler { cagri, sonuc in
        guard cagri.method == "ac", let metin = cagri.arguments as? String else {
          return sonuc(FlutterMethodNotImplemented)
        }
        guard let ekran = ustEkran else {
          return sonuc(FlutterError(code: "paylasim", message: nil, details: nil))
        }
        let pencere = UIActivityViewController(activityItems: [metin], applicationActivities: nil)
        // iPad'de pencere bir yere bağlı durur.
        pencere.popoverPresentationController?.sourceView = ekran.view
        pencere.popoverPresentationController?.sourceRect = CGRect(
          x: ekran.view.bounds.midX, y: ekran.view.bounds.maxY, width: 0, height: 0)
        ekran.present(pencere, animated: true) { sonuc(nil) }
      }
  }

  private static var ustEkran: UIViewController? {
    let pencereler = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    var ekran = pencereler.first(where: \.isKeyWindow)?.rootViewController
    while let ust = ekran?.presentedViewController { ekran = ust }
    return ekran
  }
}
