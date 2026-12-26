import 'dart:async';

import 'package:mim/features/ses/data/ses_dinleyici.dart';

/// Bellekteki dinleyici: söz, testin verdiği anda gelir.
class SahteSes implements SesDinleyici {
  /// Dinleyiciyi [hal] ile kurar.
  new([this.hal = SesDurumu.hazir]);

  /// Telefonun Türkçe desteği.
  SesDurumu hal;

  /// Kaç kez dinlendi.
  int baslayan = 0;

  /// Kaç kez yarıda bırakıldı.
  int birakilan = 0;

  /// Dinlemeyi bitir'e basıldı mı.
  bool bitirildi = false;

  /// Ayarlar açıldı mı.
  bool ayarlarAcildi = false;

  /// İzin penceresi açık mı; dinleme [hazirOl] denene kadar başlamaz.
  bool izinSoruluyor = false;

  /// Süren indirme.
  Completer<bool>? inen;

  StreamController<SesOlayi>? _akis;

  /// Şu an dinliyor mu.
  bool get dinliyor => _akis != null;

  /// Mikrofon açılır.
  void hazirOl() => _akis?.add(const SesHazir());

  /// O ana kadar duyulan.
  void soyle(String metin) => _akis?.add(SesMetni(metin));

  /// Dinleme biter; [metin] verilirse son sonuç odur.
  void bit(SesSonu sonu, {String? metin}) {
    if (metin != null) soyle(metin);
    _akis?.add(SesBitti(sonu));
    unawaited(_akis?.close());
    _akis = null;
  }

  @override
  Future<SesDurumu> durum() async => hal;

  @override
  Stream<SesOlayi> dinle() {
    baslayan++;
    final akis = StreamController<SesOlayi>(sync: true);
    akis.onCancel = () {
      if (identical(_akis, akis)) {
        _akis = null;
        birakilan++;
      }
    };
    if (!izinSoruluyor) scheduleMicrotask(hazirOl);
    return (_akis = akis).stream;
  }

  @override
  Future<void> bitir() async => bitirildi = true;

  @override
  Future<bool> paketIndir() => (inen = Completer<bool>()).future;

  @override
  Future<void> ayarlariAc() async => ayarlarAcildi = true;
}
