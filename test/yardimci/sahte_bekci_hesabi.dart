import 'dart:async';

import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/hesap/data/hesap.dart';

/// Ne zaman eşitlendiğini sayan hesap; ağa ve kasaya dokunmaz.
class SahteBekciHesabi implements Hesap {
  /// Kaç kez eşitlendi.
  int esitlemeler = 0;

  /// Anahtara kaç kez bakıldı.
  int bakislar = 0;

  /// Eşitlemenin sonu.
  EsitlemeSonu son = const Bitti();

  @override
  bool anahtarYerinde = true;

  /// Gönderilecek bir şey var mı.
  bool gonderilecek = false;

  /// Her eşitlemede, sonu dönmeden çalışır.
  Future<void> Function()? esitlerken;

  final _acilan = StreamController<void>.broadcast();

  /// Girilmiş veya anahtar bulunmuş gibi.
  void oturumAc() => _acilan.add(null);

  @override
  Stream<void> get oturumAcildi => _acilan.stream;

  @override
  Future<EsitlemeSonu> esitle() async {
    esitlemeler++;
    await esitlerken?.call();
    return son;
  }

  @override
  Future<bool> gonderilecekVar() async => gonderilecek;

  @override
  Future<void> anahtariKoru() async => bakislar++;

  @override
  Object? noSuchMethod(Invocation c) => super.noSuchMethod(c);
}
