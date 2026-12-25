import Flutter
import UIKit
import UniformTypeIdentifiers

/// "Dosyadan yükle"nin dosya seçicisi; Dart tarafı `telefon_yedek_klasoru.dart`. Yedekleri Dart
/// yazar: Mim'in Belgeler klasörü Dosyalar'da kendiliğinden görünür.
final class YedekDosyasi: NSObject, UIDocumentPickerDelegate {
  static let ortak = YedekDosyasi()

  /// Bundan büyük dosya Mim yedeği değildir; belleğe alınmaz.
  private static let enBuyuk = 64 * 1024 * 1024

  private var bekleyen: FlutterResult?
  private var kanal: FlutterMethodChannel?

  func bagla(_ haberci: FlutterBinaryMessenger) {
    let kanal = FlutterMethodChannel(name: "mim/yedek", binaryMessenger: haberci)
    kanal.setMethodCallHandler { [weak self] cagri, sonuc in
      if cagri.method == "dosyaSec" {
        self?.sec(sonuc)
      } else {
        sonuc(FlutterMethodNotImplemented)
      }
    }
    self.kanal = kanal
  }

  private func sec(_ sonuc: @escaping FlutterResult) {
    guard bekleyen == nil, let ekran = Self.ondeki else { return sonuc(Self.hata) }
    bekleyen = sonuc
    // Başka uygulamadan gelen dosyanın türü yanlış olabilir; Mim yedeği mi, Dart bakar.
    let secici = UIDocumentPickerViewController(forOpeningContentTypes: [.data], asCopy: true)
    secici.delegate = self
    ekran.present(secici, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    guard let adres = urls.first else { return bitir(nil) }
    DispatchQueue.global(qos: .userInitiated).async {
      let icerik = Self.oku(adres)
      DispatchQueue.main.async {
        self.bitir(icerik.map { FlutterStandardTypedData(bytes: $0) } ?? Self.hata)
      }
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    bitir(nil)
  }

  private func bitir(_ sonuc: Any?) {
    bekleyen?(sonuc)
    bekleyen = nil
  }

  /// Seçicinin verdiği kopyayı okur ve siler.
  private static func oku(_ adres: URL) -> Data? {
    defer { try? FileManager.default.removeItem(at: adres) }
    guard let boy = try? adres.resourceValues(forKeys: [.fileSizeKey]).fileSize, boy <= enBuyuk
    else { return nil }
    return try? Data(contentsOf: adres)
  }

  private static var hata: FlutterError {
    FlutterError(code: "dosya", message: nil, details: nil)
  }

  private static var ondeki: UIViewController? {
    let pencere = UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.keyWindow }
      .first
    var ekran = pencere?.rootViewController
    while let ust = ekran?.presentedViewController { ekran = ust }
    return ekran
  }
}
