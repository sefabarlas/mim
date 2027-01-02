import Foundation

/// Ekran dışından gelen istek; Dart tarafı `hizli_erisim.dart`.
enum Istek {
  static let yaz = "yaz"
  static let sesle = "sesle"
  static let bugun = "bugun"
  static func gorev(_ kimlik: String) -> String { "gorev/\(kimlik)" }

  private static let on = "mim:"

  /// Widget'ın Mim'e verdiği adres. Başka uygulamalar açamaz: adres türü kayıtlı değildir.
  static func adres(_ istek: String) -> URL? { URL(string: on + istek) }

  /// Widget'ın adresi isteğin kendisini taşır. Davetin isteği bağlantının kendisidir, `#` sonrasıyla
  /// birlikte; doğruluğuna Dart bakar.
  static func coz(_ adres: URL) -> String? {
    let metin = adres.absoluteString
    if metin.hasPrefix(on) { return String(metin.dropFirst(on.count)) }
    let davet =
      switch adres.scheme {
      case "https": adres.path.hasPrefix("/davet/")
      case "com.sefabarlas.mim": adres.host == "davet"
      default: false
      }
    return davet ? metin : nil
  }
}
