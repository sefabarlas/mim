import AVFoundation
import Flutter
import Speech
import UIKit

/// Cihaz içi Türkçe tanıma; Dart tarafı `ses_dinleyici.dart`. İnternetli tanımaya geçilmez,
/// ses saklanmaz, söylenen metin günlüğe yazılmaz.
final class SesKanali {
  static let ortak = SesKanali()

  /// Hiç söz gelmezse, konuştuktan sonra susunca ve bitirince beklenen süreler.
  private static let sozsuz = 8.0
  private static let susma = 2.0
  private static let sonSonuc = 0.5

  private let tanici = SFSpeechRecognizer(locale: Locale(identifier: "tr-TR"))
  private let motor = AVAudioEngine()
  private var kanal: FlutterMethodChannel?
  private var istek: SFSpeechAudioBufferRecognitionRequest?
  private var gorev: SFSpeechRecognitionTask?
  private var sayac: Timer?
  private var metin = ""

  /// Süren dinlemenin numarası; geç gelen olaylar bununla ayıklanır.
  private var no = 0
  private var bitiyor = false

  /// Türkçe cihazda tanınabiliyor mu.
  private var hazir: Bool { tanici?.supportsOnDeviceRecognition ?? false }

  func bagla(_ haberci: FlutterBinaryMessenger) {
    let kanal = FlutterMethodChannel(name: "mim/ses", binaryMessenger: haberci)
    kanal.setMethodCallHandler { [weak self] cagri, sonuc in
      guard let self else { return sonuc(nil) }
      switch cagri.method {
      case "durum":
        // Mim her açılışta ve öne gelişte sorar; simge menüsü de o zaman yetişir.
        HizliErisim.kisayolKur(ses: self.hazir)
        sonuc(self.hazir ? "hazir" : "yok")
      case "dinle":
        self.dinle(cagri.arguments as? Int ?? 0)
        sonuc(nil)
      case "bitir":
        if self.no != 0 { self.bitir() }
        sonuc(nil)
      case "birak":
        if cagri.arguments as? Int == self.no { self.birak() }
        sonuc(nil)
      case "ayarlariAc":
        if let adres = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(adres)
        }
        sonuc(nil)
      default: sonuc(FlutterMethodNotImplemented)
      }
    }
    self.kanal = kanal
    // Arama gelince veya mikrofon değişince o ana kadar gelen söz sonuç olur.
    for ad in [AVAudioSession.interruptionNotification, .AVAudioEngineConfigurationChange] {
      NotificationCenter.default.addObserver(forName: ad, object: nil, queue: .main) {
        [weak self] _ in
        guard let self, self.istek != nil else { return }
        if ad == AVAudioSession.interruptionNotification || !self.motor.isRunning { self.bitir() }
      }
    }
  }

  private func dinle(_ yeni: Int) {
    birak()
    no = yeni
    SFSpeechRecognizer.requestAuthorization { tanima in
      guard tanima == .authorized else { return self.sonra(yeni) { self.bitti("izinYok") } }
      AVAudioApplication.requestRecordPermission { mikrofon in
        self.sonra(yeni) {
          guard mikrofon else { return self.bitti("izinYok") }
          do { try self.baslat() } catch { self.bitti("hata") }
        }
      }
    }
  }

  /// Ana iş parçacığında, dinleme hâlâ [bu] ise çalışır.
  private func sonra(_ bu: Int, _ is_: @escaping () -> Void) {
    DispatchQueue.main.async { if self.no == bu { is_() } }
  }

  private func baslat() throws {
    guard let tanici, tanici.supportsOnDeviceRecognition else { return bitti("hata") }
    let bu = no
    let oturum = AVAudioSession.sharedInstance()
    try oturum.setCategory(.record, mode: .measurement, options: .duckOthers)
    // Dinleme sürerken de titreşebilsin.
    try? oturum.setAllowHapticsAndSystemSoundsDuringRecording(true)
    try oturum.setActive(true, options: .notifyOthersOnDeactivation)

    let istek = SFSpeechAudioBufferRecognitionRequest()
    istek.requiresOnDeviceRecognition = true
    istek.shouldReportPartialResults = true
    istek.taskHint = .dictation
    self.istek = istek

    let giris = motor.inputNode
    let bicim = giris.outputFormat(forBus: 0)
    guard bicim.sampleRate > 0, bicim.channelCount > 0 else { return bitti("hata") }
    giris.installTap(onBus: 0, bufferSize: 1024, format: bicim) { [weak self] ses, _ in
      istek.append(ses)
      let duzey = Self.duzey(ses)
      self?.sonra(bu) { self?.gonder("duzey", ["duzey": duzey]) }
    }
    motor.prepare()
    try motor.start()
    gonder("hazir", [:])
    kur(Self.sozsuz) { self.bitir() }

    gorev = tanici.recognitionTask(with: istek) { [weak self] sonuc, hata in
      self?.sonra(bu) { self?.geldi(sonuc, hata) }
    }
  }

  private func geldi(_ sonuc: SFSpeechRecognitionResult?, _ hata: Error?) {
    if let sonuc {
      let yeni = sonuc.bestTranscription.formattedString
      if !yeni.isEmpty {
        if yeni != metin { gonder("metin", ["metin": yeni]) }
        metin = yeni
        if !bitiyor { kur(Self.susma) { self.bitir() } }
      }
      if sonuc.isFinal { sonuclandir() }
    } else if let hata {
      // 1110: söz yok.
      if metin.isEmpty && !bitiyor && (hata as NSError).code != 1110 { return bitti("hata") }
      sonuclandir()
    }
  }

  /// Mikrofonu kapatır; son sonuç yarım saniyede gelmezse son metin geçerlidir.
  private func bitir() {
    guard !bitiyor else { return }
    bitiyor = true
    mikrofonuKapat()
    istek?.endAudio()
    kur(Self.sonSonuc) { self.sonuclandir() }
  }

  private func sonuclandir() { bitti(metin.isEmpty ? "duyulmadi" : "tamam") }

  private func bitti(_ sonu: String) {
    gonder("bitti", ["sonu": sonu])
    birak()
  }

  /// Dinlemeyi sessizce keser.
  private func birak() {
    let suruyordu = istek != nil
    no = 0
    bitiyor = false
    metin = ""
    sayac?.invalidate()
    mikrofonuKapat()
    gorev?.cancel()
    gorev = nil
    istek = nil
    if suruyordu {
      try? AVAudioSession.sharedInstance().setActive(
        false, options: .notifyOthersOnDeactivation)
    }
  }

  private func mikrofonuKapat() {
    guard istek != nil else { return }
    motor.stop()
    motor.inputNode.removeTap(onBus: 0)
  }

  private func kur(_ sure: Double, _ is_: @escaping () -> Void) {
    sayac?.invalidate()
    let bu = no
    sayac = Timer.scheduledTimer(withTimeInterval: sure, repeats: false) { [weak self] _ in
      if self?.no == bu { is_() }
    }
  }

  private func gonder(_ ad: String, _ veri: [String: Any]) {
    kanal?.invokeMethod(ad, arguments: veri.merging(["no": no]) { eski, _ in eski })
  }

  /// Sesin yüksekliği, 0–1.
  private static func duzey(_ ses: AVAudioPCMBuffer) -> Double {
    guard let ornekler = ses.floatChannelData?[0], ses.frameLength > 0 else { return 0 }
    var toplam: Float = 0
    for i in 0..<Int(ses.frameLength) { toplam += ornekler[i] * ornekler[i] }
    let db = 10 * log10(Double(toplam / Float(ses.frameLength)) + 1e-9)
    return min(max((db + 50) / 40, 0), 1)
  }
}
