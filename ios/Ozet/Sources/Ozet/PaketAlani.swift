import UserNotifications

/// `flutter_local_notifications` paketinin bildirime yazdıkları. Eklentinin kurduğu bildirimi paket
/// bunlarla kendisininki sayar: dokunma, düğme ve kaldırma Dart'ta çalışır.
enum PaketAlani {
  static let no = "NotificationId"

  static func bilgi(no: Int, baslik: String, veri: String, sesli: Bool) -> [String: Any] {
    [
      Self.no: no, "title": baslik, "payload": veri,
      "presentAlert": true, "presentBanner": true, "presentList": true,
      "presentSound": sesli, "presentBadge": false,
    ]
  }
}

extension Hatirlatma {
  /// `telefon_bildirimleri.dart` içindeki `kur` ile aynı bildirim.
  func istek(gorev: String, odakta: Bool) -> UNNotificationRequest {
    let icerik = UNMutableNotificationContent()
    icerik.title = baslik
    icerik.sound = .default
    icerik.categoryIdentifier = "gorev"
    icerik.threadIdentifier = gorev
    icerik.interruptionLevel = odakta ? .timeSensitive : .active
    icerik.userInfo = PaketAlani.bilgi(no: no, baslik: baslik, veri: veri, sesli: true)
    var takvim = Calendar(identifier: .gregorian)
    takvim.timeZone = .gmt
    let an = takvim.dateComponents(
      [.calendar, .timeZone, .year, .month, .day, .hour, .minute, .second], from: an)
    return UNNotificationRequest(
      identifier: "\(no)", content: icerik,
      trigger: UNCalendarNotificationTrigger(dateMatching: an, repeats: false))
  }
}
