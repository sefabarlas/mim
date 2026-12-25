import Foundation

/// Uygulamanın yazdığı, widget'ın okuduğu dosya.
enum OzetDosyasi {
  static let grup = "group.com.sefabarlas.mim"

  /// App Group kaydı yoksa `nil`; o zaman yazılmaz ve widget boş hâlinde kalır.
  static var klasor: URL? {
    FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: grup)
  }

  static func yaz(_ ozet: String, klasor: URL?) throws {
    guard let klasor else { return }
    var widget = klasor.appendingPathComponent("widget", isDirectory: true)
    try FileManager.default.createDirectory(at: widget, withIntermediateDirectories: true)
    // Görevlerden yeniden çıkar; adlar telefonun yedeğine bir de buradan girmesin.
    var degerler = URLResourceValues()
    degerler.isExcludedFromBackup = true
    try widget.setResourceValues(degerler)
    try Data(ozet.utf8).write(to: widget.appendingPathComponent("ozet.json"), options: .atomic)
  }

  static func oku(klasor: URL?) -> WidgetOzeti? {
    guard let klasor else { return nil }
    return WidgetOzeti.coz(try? Data(contentsOf: klasor.appendingPathComponent("widget/ozet.json")))
  }
}
