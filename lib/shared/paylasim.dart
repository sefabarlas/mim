import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Telefonun paylaşma penceresi: `PaylasimKanali.kt`, `PaylasimKanali.swift`.
/// Testler sahtesini verir.
abstract interface class Paylasim {
  /// Pencereyi [metin] ile açar; kime gideceğini kişi seçer.
  Future<void> ac(String metin);
}

/// Telefonun kendisi.
class TelefonPaylasimi implements Paylasim {
  /// Telefonla konuşur.
  const new();

  static const _kanal = MethodChannel('mim/paylasim');

  @override
  Future<void> ac(String metin) => _kanal.invokeMethod<void>('ac', metin);
}

/// Paylaşma penceresi.
final paylasimSaglayici = Provider<Paylasim>((ref) => const TelefonPaylasimi());
