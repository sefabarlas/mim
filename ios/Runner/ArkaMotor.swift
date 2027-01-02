import Flutter
import UIKit

/// Mim'i ekransız çalıştırır: `arka_plan.dart` içindeki `arkadaUyan`. İş bitince veya süre dolunca
/// motor kapanır. Aynı anda tek motor çalışır; bu sırada gelen istekler bir sonrakinde birleşir.
/// Ana iş parçacığından kullanılır.
final class ArkaMotor {
  private static var calisan: ArkaMotor?
  private static var siradakiler: [(gelis: TimeInterval, bitince: (Bool?) -> Void)] = []

  private static let sure: TimeInterval = 20

  /// iPhone, bildirimle uyanan uygulamaya da arkadaki işe de 30 saniye verir; sırada beklenen de
  /// bundan gider.
  private static let enCok: TimeInterval = 27

  private static var simdi: TimeInterval { ProcessInfo.processInfo.systemUptime }

  /// Bitince eşitlenip eşitlenemediğini söyler; Dart'ın yanıtı yoksa `nil`.
  static func uyandir(_ bitince: @escaping (Bool?) -> Void) {
    siradakiler.append((simdi, bitince))
    if calisan == nil { basla() }
  }

  /// Bildirim düğmesiyle yapılan iş hemen gider. İnternet yoksa Mim bir daha uyanınca gider.
  static func gonder() {
    var is_ = UIBackgroundTaskIdentifier.invalid
    let bitir = {
      guard is_ != .invalid else { return }
      UIApplication.shared.endBackgroundTask(is_)
      is_ = .invalid
    }
    is_ = UIApplication.shared.beginBackgroundTask(withName: "gonder", expirationHandler: bitir)
    uyandir { _ in bitir() }
  }

  private static func basla() {
    let bekleyenler = siradakiler
    siradakiler = []
    let kalan = enCok - (simdi - (bekleyenler.first?.gelis ?? simdi))
    calisan = ArkaMotor(sure: max(1, min(sure, kalan))) { oldu in
      calisan = nil
      bekleyenler.forEach { $0.bitince(oldu) }
      if calisan == nil, !siradakiler.isEmpty { basla() }
    }
  }

  private let motor = FlutterEngine(
    name: "mim.arka", project: nil, allowHeadlessExecution: true)
  private let hesap = HesapKanali()
  private var sonuc: ((Bool?) -> Void)?

  private init(sure: TimeInterval, _ sonuc: @escaping (Bool?) -> Void) {
    self.sonuc = sonuc
    motor.run(
      withEntrypoint: "arkadaUyan",
      libraryURI: "package:mim/features/hatirlatma/data/arka_plan.dart")
    GeneratedPluginRegistrant.register(with: EkransizKayit(motor))
    let haberci = motor.binaryMessenger
    HizliErisim.arkaPlaniBagla(haberci)
    HaberKanali.bagla(haberci)
    hesap.bagla(haberci)
    FlutterMethodChannel(name: "mim/telefon", binaryMessenger: haberci)
      .setMethodCallHandler { [weak self] cagri, sonuc in
        guard cagri.method == "bitti" else { return sonuc(FlutterMethodNotImplemented) }
        sonuc(nil)
        self?.bitir(cagri.arguments as? Bool)
      }
    DispatchQueue.main.asyncAfter(deadline: .now() + sure) { [weak self] in
      self?.bitir(nil)
    }
  }

  private func bitir(_ oldu: Bool?) {
    guard let sonuc else { return }
    self.sonuc = nil
    // Kanalın yanıtı gitsin diye motor bir sonraki turda kapanır.
    DispatchQueue.main.async { [self] in
      motor.destroyContext()
      sonuc(oldu)
    }
  }
}

/// Eklentileri ekransız motora, uygulamanın olaylarını duymadan bağlar: dokunulan bildirimi yalnız
/// ekranı olan Mim karşılar, yoksa düğmesi iki kez çalışırdı.
private final class EkransizKayit: NSObject, FlutterPluginRegistry {
  private let asil: FlutterPluginRegistry

  init(_ asil: FlutterPluginRegistry) { self.asil = asil }

  func registrar(forPlugin ad: String) -> FlutterPluginRegistrar? {
    asil.registrar(forPlugin: ad).map(Kayitci.init)
  }

  func hasPlugin(_ ad: String) -> Bool { asil.hasPlugin(ad) }

  func valuePublished(byPlugin ad: String) -> NSObject? { asil.valuePublished(byPlugin: ad) }

  private final class Kayitci: NSObject, FlutterPluginRegistrar {
    private let asil: FlutterPluginRegistrar

    init(_ asil: FlutterPluginRegistrar) { self.asil = asil }

    func addApplicationDelegate(_ delegate: FlutterPlugin) {}
    func addSceneDelegate(_ delegate: FlutterSceneLifeCycleDelegate) {}

    var engineIdentifier: Int64 { asil.engineIdentifier }
    var viewController: UIViewController? { nil }
    func messenger() -> FlutterBinaryMessenger { asil.messenger() }
    func textures() -> FlutterTextureRegistry { asil.textures() }
    func publish(_ value: NSObject) { asil.publish(value) }
    func valuePublished(byPlugin ad: String) -> NSObject? { asil.valuePublished(byPlugin: ad) }
    func lookupKey(forAsset ad: String) -> String { asil.lookupKey(forAsset: ad) }
    func lookupKey(forAsset ad: String, fromPackage paket: String) -> String {
      asil.lookupKey(forAsset: ad, fromPackage: paket)
    }
    func addMethodCallDelegate(_ delegate: FlutterPlugin, channel: FlutterMethodChannel) {
      asil.addMethodCallDelegate(delegate, channel: channel)
    }
    func register(_ factory: FlutterPlatformViewFactory, withId ad: String) {
      asil.register(factory, withId: ad)
    }
    func register(
      _ factory: FlutterPlatformViewFactory, withId ad: String,
      gestureRecognizersBlockingPolicy kural: FlutterPlatformViewGestureRecognizersBlockingPolicy
    ) {
      asil.register(factory, withId: ad, gestureRecognizersBlockingPolicy: kural)
    }
  }
}
