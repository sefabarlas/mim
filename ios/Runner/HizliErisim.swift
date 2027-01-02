import AppIntents
import Flutter
import UIKit
import WidgetKit

/// Widget, simge kısayolu ve Siri'nin ortak açma yolu; Dart tarafı `hizli_erisim.dart`.
final class HizliErisim {
  static let ortak = HizliErisim()

  /// Dart'ın daha almadığı istek.
  private var istek: String?
  private var kanal: FlutterMethodChannel?

  /// Uygulamanın kendi motoru: istekleri de o alır.
  func bagla(_ haberci: FlutterBinaryMessenger) {
    let kanal = Self.ozetKanali(haberci) { [weak self] in
      defer { self?.istek = nil }
      return self?.istek
    }
    self.kanal = kanal
  }

  /// Bildirim düğmesinin arka plandaki motoru: yalnız özeti yazar, isteklere dokunmaz.
  static func arkaPlaniBagla(_ haberci: FlutterBinaryMessenger) {
    _ = ozetKanali(haberci) { nil }
  }

  func iste(_ istek: String) {
    self.istek = istek
    kanal?.invokeMethod("geldi", arguments: nil)
  }

  /// Simge menüsünde, `Info.plist`'ten gelen "Görev ekle"nin altına "Sesle ekle" koyar.
  static func kisayolKur(ses: Bool) {
    UIApplication.shared.shortcutItems =
      ses
      ? [
        UIApplicationShortcutItem(
          type: Istek.sesle, localizedTitle: Metin.sesleEkle, localizedSubtitle: nil,
          icon: UIApplicationShortcutIcon(systemImageName: "mic"))
      ] : []
  }

  private static func ozetKanali(
    _ haberci: FlutterBinaryMessenger, istekAl: @escaping () -> String?
  ) -> FlutterMethodChannel {
    let kanal = FlutterMethodChannel(name: "mim/hizli", binaryMessenger: haberci)
    kanal.setMethodCallHandler { cagri, sonuc in
      switch cagri.method {
      case "istekAl":
        sonuc(istekAl())
      case "ozetYaz":
        do {
          try OzetDosyasi.yaz(cagri.arguments as? String ?? "", klasor: OzetDosyasi.klasor)
          WidgetCenter.shared.reloadAllTimelines()
          sonuc(nil)
        } catch {
          sonuc(FlutterError(code: "ozet", message: nil, details: nil))
        }
      case "gonder":
        ArkaMotor.gonder()
        sonuc(nil)
      case "widgetVar":
        WidgetCenter.shared.getCurrentConfigurations { yanit in
          // Bilinemiyorsa önerilmez. Kilit ekranındakiler sayılmaz.
          let var_ = (try? yanit.get())?.contains {
            [.systemSmall, .systemMedium].contains($0.family)
          }
          DispatchQueue.main.async { sonuc(var_ ?? true) }
        }
      default:
        sonuc(FlutterMethodNotImplemented)
      }
    }
    return kanal
  }
}

/// Kısayollar'da ve Siri'de "Görev ekle": yazma alanını açar, kendisi kaydetmez.
struct GorevEkle: AppIntent {
  static let title: LocalizedStringResource = "Görev ekle"
  static let description = IntentDescription("Mim’in yazma alanını açar.")
  static let openAppWhenRun = true

  @MainActor
  func perform() async throws -> some IntentResult {
    HizliErisim.ortak.iste(Istek.yaz)
    return .result()
  }
}

/// Kısayollar'da ve Siri'de "Sesle ekle": yazma alanını dinleyerek açar, kendisi kaydetmez.
struct SesleEkle: AppIntent {
  static let title: LocalizedStringResource = "Sesle ekle"
  static let description = IntentDescription("Mim’i dinleyerek açar; görevini söylersin.")
  static let openAppWhenRun = true

  @MainActor
  func perform() async throws -> some IntentResult {
    HizliErisim.ortak.iste(Istek.sesle)
    return .result()
  }
}

struct MimKisayollari: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: GorevEkle(),
      phrases: [
        "\(.applicationName)’de görev ekle",
        "\(.applicationName)'de görev ekle",
        "\(.applicationName) görev ekle",
      ],
      shortTitle: "Görev ekle",
      systemImageName: "plus")
    AppShortcut(
      intent: SesleEkle(),
      phrases: [
        "\(.applicationName)’de sesle ekle",
        "\(.applicationName)'de sesle ekle",
        "\(.applicationName) sesle ekle",
      ],
      shortTitle: "Sesle ekle",
      systemImageName: "mic")
  }
}
