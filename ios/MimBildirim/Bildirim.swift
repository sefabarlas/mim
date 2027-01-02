import UserNotifications

/// Ortak işin haberini, Mim kapalıyken ve telefon kilitliyken de açar: yazısını koyar, saatli işin
/// hatırlatmalarını kurar, karşı tarafa ulaştığını söyler. Mim ilk uyandığında aynı hesabı yeniden
/// yapar. Açamadığı bildirim, sunucunun adsız cümlesiyle görünür.
final class Bildirim: UNNotificationServiceExtension {
  private let kilit = NSLock()
  private var bitir: ((UNNotificationContent) -> Void)?
  private var icerik: UNNotificationContent?

  override func didReceive(
    _ istek: UNNotificationRequest,
    withContentHandler bitir: @escaping (UNNotificationContent) -> Void
  ) {
    self.bitir = bitir
    icerik = istek.content
    let ayar = EklentiAyari.coz((try? Kasa.eklenti.oku()) ?? nil)
    guard let ayar, let haber = GelenHaber(istek.content.userInfo, ayar: ayar) else {
      return tamamla()
    }
    icerik = yazili(istek.content, haber, ayar)
    Task {
      if await kur(haber, ayar), let istek = haber.ulastiIstegi(ayar) {
        let ayar = URLSessionConfiguration.ephemeral
        ayar.timeoutIntervalForRequest = 8
        _ = try? await URLSession(configuration: ayar).data(for: istek)
      }
      tamamla()
    }
  }

  override func serviceExtensionTimeWillExpire() { tamamla() }

  private func tamamla() {
    kilit.lock()
    defer { kilit.unlock() }
    if let icerik { bitir?(icerik) }
    bitir = nil
  }

  private func yazili(_ asil: UNNotificationContent, _ h: GelenHaber, _ ayar: EklentiAyari)
    -> UNNotificationContent
  {
    guard let yeni = asil.mutableCopy() as? UNMutableNotificationContent else { return asil }
    let simdi = Date()
    yeni.title = h.icerik.baslik(karsiAd: ayar.karsiAd)
    yeni.body = h.icerik.govde(simdi: simdi, takvim: .telefonun, gizli: ayar.gizli) ?? ""
    yeni.categoryIdentifier = h.icerik.tur == .verildi ? "verildi" : "haber"
    // Dart haberin sırasını grubundan okur.
    yeni.threadIdentifier = Self.grup + "\(h.sira)"
    yeni.userInfo = PaketAlani.bilgi(
      no: h.icerik.no, baslik: yeni.title, veri: h.icerik.veri(simdi: simdi, sira: h.sira),
      sesli: !h.icerik.tur.sessiz)
    return yeni
  }

  /// Hatırlatmaları kurar; kurulamayan olduysa `false`.
  private func kur(_ h: GelenHaber, _ ayar: EklentiAyari) async -> Bool {
    let merkez = UNUserNotificationCenter.current()
    let gelenler = await merkez.deliveredNotifications().map(\.request)
    let kurulu = await merkez.pendingNotificationRequests().map(Self.kurulu)
    // Eskisi yenisinden sonra da gelebilir; yenisinin kurduğuna dokunmaz.
    let duranlar = gelenler.map(Self.kurulu) + kurulu
    if yenisiVar(duranlar.map(\.veri), gorev: h.icerik.gorev, sira: h.sira) { return false }
    merkez.removeDeliveredNotifications(
      withIdentifiers: gelenler.filter {
        $0.content.userInfo[PaketAlani.no] as? Int == h.icerik.no
      }.map(\.identifier))
    guard h.icerik.tur.hatirlatir else { return true }

    merkez.removePendingNotificationRequests(
      withIdentifiers: eskiHatirlatmalar(kurulu, gorev: h.icerik.gorev))
    do {
      for y in h.icerik.hatirlatmalar(
        simdi: Date(), takvim: .telefonun, gizli: ayar.gizli, odakta: ayar.odakta,
        sira: h.sira)
      {
        try await merkez.add(y.istek(gorev: h.icerik.gorev, odakta: ayar.odakta))
      }
      return true
    } catch {
      return false
    }
  }

  private static func kurulu(_ b: UNNotificationRequest) -> KuruluBildirim {
    KuruluBildirim(kimlik: b.identifier, veri: b.content.userInfo["payload"] as? String)
  }

  private static let grup = "haber:"
}

extension Calendar {
  /// Görevin günü ve saati, telefonun bulunduğu yerindir.
  fileprivate static var telefonun: Calendar {
    var t = Calendar(identifier: .gregorian)
    t.timeZone = .current
    return t
  }
}
