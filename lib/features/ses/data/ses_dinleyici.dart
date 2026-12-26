import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Telefon Türkçeyi kendi içinde yazıya çevirebiliyor mu.
enum SesDurumu {
  /// Çeviremez; mikrofon hiç görünmez.
  yok,

  /// Çevirir.
  hazir,

  /// Çevirir, ama Türkçe paketi daha inmemiş.
  paketYok,

  /// Telefon şu an söyleyemedi; son bilinen geçerlidir.
  bilinmiyor,
}

/// Dinlemenin nasıl bittiği.
enum SesSonu {
  /// Konuşma bitti; son metin geçerlidir.
  tamam,

  /// Söz gelmedi veya anlaşılmadı.
  duyulmadi,

  /// Mikrofon veya konuşma tanıma izni kapalı.
  izinYok,

  /// Türkçe paketi yok.
  paketYok,

  /// Mikrofon meşgul veya tanıma çalışmadı.
  hata,
}

/// Dinlerken telefondan gelen haber.
sealed class SesOlayi {
  const new();
}

/// Mikrofon açıldı; izin sorulduysa verildi.
final class SesHazir extends SesOlayi {
  /// Haberi kurar.
  const new();
}

/// O ana kadar söylenenlerin tamamı; önceki metnin yerine geçer.
final class SesMetni extends SesOlayi {
  /// Haberi kurar.
  const new(this.metin);

  /// Metin.
  final String metin;
}

/// Sesin yüksekliği, 0–1.
final class SesDuzeyi extends SesOlayi {
  /// Haberi kurar.
  const new(this.duzey);

  /// Yükseklik.
  final double duzey;
}

/// Her dinlemede bir kez ve en son gelir.
final class SesBitti extends SesOlayi {
  /// Haberi kurar.
  const new(this.sonu);

  /// Nasıl bittiği.
  final SesSonu sonu;
}

/// Telefonun cihaz içi Türkçe tanıması: `SesKanali.kt`, `SesKanali.swift`.
/// Ses telefondan çıkmaz. Testler sahtesini verir.
abstract interface class SesDinleyici {
  /// Türkçe tanıma var mı.
  Future<SesDurumu> durum();

  /// Dinlemeye başlar; izin gerekiyorsa o anda sorulur. Abonelik bitince
  /// dinleme de biter. Aynı anda tek dinleme olur.
  Stream<SesOlayi> dinle();

  /// Dinlemeyi bitirir; o ana kadar gelenin sonucu yine akıştan gelir.
  Future<void> bitir();

  /// Türkçe paketini telefona indirtir. İnince `true` döner.
  Future<bool> paketIndir();

  /// Mim'in telefon ayarlarındaki sayfasını açar.
  Future<void> ayarlariAc();
}

/// Telefonun kendisi.
class TelefonSesDinleyicisi implements SesDinleyici {
  /// Telefonla konuşur.
  new();

  static const _kanal = MethodChannel('mim/ses');

  /// Durum bundan geç gelirse beklenmez; kullanıcı mikrofona basmıştır.
  static const _enGec = Duration(seconds: 2);

  int _no = 0;

  @override
  Future<SesDurumu> durum() async {
    try {
      final ad = await _kanal.invokeMethod<String>('durum').timeout(_enGec);
      return SesDurumu.values.asNameMap()[ad] ?? SesDurumu.yok;
    } on PlatformException {
      return SesDurumu.bilinmiyor;
    } on TimeoutException {
      return SesDurumu.bilinmiyor;
    } on MissingPluginException {
      return SesDurumu.yok;
    }
  }

  @override
  Stream<SesOlayi> dinle() {
    final no = ++_no;
    late final StreamController<SesOlayi> akis;

    void bitti(SesSonu sonu) {
      if (akis.isClosed) return;
      akis.add(SesBitti(sonu));
      unawaited(akis.close());
    }

    Future<void> gelen(MethodCall c) async {
      final veri = c.arguments;
      // Bırakılmış dinlemenin son sözü geç gelebilir.
      if (veri is! Map || veri['no'] != no || akis.isClosed) return;
      switch (c.method) {
        case 'hazir':
          akis.add(const SesHazir());
        case 'metin':
          akis.add(SesMetni(veri['metin'] as String? ?? ''));
        case 'duzey':
          akis.add(SesDuzeyi((veri['duzey'] as num? ?? 0).toDouble()));
        case 'bitti':
          bitti(SesSonu.values.asNameMap()[veri['sonu']] ?? SesSonu.hata);
      }
    }

    akis = StreamController<SesOlayi>(
      onListen: () async {
        _kanal.setMethodCallHandler(gelen);
        try {
          await _kanal.invokeMethod<void>('dinle', no);
        } on PlatformException {
          bitti(SesSonu.hata);
        } on MissingPluginException {
          bitti(SesSonu.hata);
        }
      },
      onCancel: () async {
        if (akis.isClosed) return;
        await _kanal.invokeMethod<void>('birak', no);
      },
    );
    return akis.stream;
  }

  @override
  Future<void> bitir() => _kanal.invokeMethod<void>('bitir');

  @override
  Future<bool> paketIndir() async {
    try {
      return await _kanal.invokeMethod<bool>('paketIndir') ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> ayarlariAc() => _kanal.invokeMethod<void>('ayarlariAc');
}

/// Telefonun dinleyicisi; testler sahtesini verir.
final sesDinleyiciSaglayici = Provider<SesDinleyici>(
  (ref) => TelefonSesDinleyicisi(),
);
