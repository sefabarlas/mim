import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mim/features/ses/data/ses_dinleyici.dart';
import 'package:mim/features/yazma/presentation/yazma_saglayicisi.dart';

/// Yazma alanının sesle ilgili hâli.
enum DinlemeHali {
  /// Sesle ilgili bir şey yok.
  bos,

  /// Mikrofon açık.
  dinliyor,

  /// Sözler geldi, dinleme bitti; metin elle değişene kadar sürer.
  bitti,

  /// Söz gelmedi veya anlaşılmadı.
  duyulmadi,

  /// Mikrofon izni kapalı.
  izinYok,

  /// Türkçe paketi yok.
  paketYok,

  /// Türkçe paketi iniyor.
  paketIniyor,

  /// Türkçe paketi inmedi.
  paketInmedi,

  /// Mikrofon meşgul veya tanıma çalışmadı.
  hata,

  /// Dinleyerek açılacaktı, ama yarım kalan metin var.
  taslakVar,
}

/// Telefonun Türkçe tanıması var mı; mikrofon ve metinler buna göre görünür.
/// Telefon bir kez yanıt vermedi diye bilinen durum değişmez.
final sesDurumuSaglayici = AsyncNotifierProvider<SesDurumuTutan, SesDurumu>(
  SesDurumuTutan.new,
);

/// Telefonun son bilinen durumunu tutar.
class SesDurumuTutan extends AsyncNotifier<SesDurumu> {
  SesDurumu? _bilinen;

  @override
  Future<SesDurumu> build() async {
    final durum = await ref.watch(sesDinleyiciSaglayici).durum();
    if (durum == SesDurumu.bilinmiyor) return _bilinen ?? durum;
    return _bilinen = durum;
  }
}

/// Mikrofon görünsün mü. Paketi inmemiş ve durumunu söyleyememiş telefonda da
/// görünür; basınca ne olduğu anlaşılır.
final mikrofonVarSaglayici = Provider<bool>(
  (ref) =>
      (ref.watch(sesDurumuSaglayici).value ?? SesDurumu.yok) != SesDurumu.yok,
);

/// Dinlemenin hâli. Sözleri taslağa o yazar.
final dinlemeSaglayici = NotifierProvider<DinlemeDenetimi, DinlemeHali>(
  DinlemeDenetimi.new,
);

/// Dinlemeyi başlatır ve bitirir. Hiçbir görevi kendisi kaydetmez.
class DinlemeDenetimi extends Notifier<DinlemeHali> {
  static const _enUzun = Duration(seconds: 60);

  /// Bitir denen telefonun son sonucu için beklenen süre.
  static const _sonSonuc = Duration(seconds: 3);

  /// Sesin yüksekliği, 0–1; saniyede çok kez değiştiği için ayrı durur.
  final ValueNotifier<double> duzey = ValueNotifier(0);

  StreamSubscription<SesOlayi>? _abonelik;
  Timer? _sayac;
  bool _iniyor = false;

  /// Süren dinlemede mikrofon açıldı mı.
  bool _acildi = false;

  /// Her başlatmada artar; beklerken bırakılan başlatma sürmez.
  int _sira = 0;

  @override
  DinlemeHali build() {
    ref.onDispose(() {
      _birak();
      duzey.dispose();
    });
    return DinlemeHali.bos;
  }

  SesDinleyici get _telefon => ref.read(sesDinleyiciSaglayici);
  TaslakDenetimi get _taslak => ref.read(taslakSaglayici.notifier);
  bool get _metinVar => ref.read(taslakSaglayici).metin.trim().isNotEmpty;
  DinlemeHali get _bosHal =>
      _iniyor ? DinlemeHali.paketIniyor : DinlemeHali.bos;

  /// Yazma alanı dinleyerek açıldı. Yarım kalan metin varsa dinlemez. Telefon
  /// Türkçe tanımıyorsa `false` döner; alan klavyeyle açılmalıdır.
  Future<bool> sesleAc() async {
    if (ref.read(taslakSaglayici).ornek) _taslak.metinYaz('');
    if (_metinVar) {
      taslakDuruyor();
      return true;
    }
    return await basla();
  }

  /// Üstüne yazılmayan yarım metni söyler.
  void taslakDuruyor() => state = DinlemeHali.taslakVar;

  /// Dinlemeye başlar; sürüyorsa bir şey yapmaz. Telefon Türkçe tanımıyorsa
  /// `false` döner.
  Future<bool> basla() async {
    if (state == DinlemeHali.dinliyor) return true;
    final sira = ++_sira;
    state = DinlemeHali.dinliyor;
    duzey.value = 0;
    // Paket bu arada inmiş veya silinmiş olabilir; her seferinde bakılır.
    final durum = await _telefon.durum();
    if (sira != _sira) return true;
    switch (durum) {
      case SesDurumu.yok:
        state = _bosHal;
        ref.invalidate(sesDurumuSaglayici);
        return false;
      case SesDurumu.paketYok:
        state = _iniyor ? DinlemeHali.paketIniyor : DinlemeHali.paketYok;
        return true;
      case SesDurumu.hazir || SesDurumu.bilinmiyor:
    }
    _acildi = false;
    _abonelik = _telefon.dinle().listen(
      _geldi,
      onError: (Object _) => _bitti(SesSonu.hata),
      onDone: () => _bitti(SesSonu.hata),
    );
    return true;
  }

  /// Metni siler ve baştan dinler; elle seçilenler kalır.
  Future<void> yeniden() async {
    _taslak.metinYaz('');
    await basla();
  }

  /// Dinlemeyi bitirir; telefonun son sonucu yine yazılır.
  Future<void> bitir() async {
    if (_abonelik == null) return birak();
    _sayac?.cancel();
    _sayac = Timer(
      _sonSonuc,
      () => _metinVar ? birak() : _bitti(SesSonu.duyulmadi),
    );
    await _telefon.bitir();
  }

  /// Dinlemeyi hemen keser; o ana kadar gelen sözler alanda kalır.
  void birak() {
    if (state != DinlemeHali.dinliyor) return;
    _birak();
    state = _metinVar ? DinlemeHali.bitti : _bosHal;
  }

  /// Mim yeniden öne geldi; izin bu arada açılmış olabilir.
  void oneGelindi() {
    if (state == DinlemeHali.izinYok) state = _bosHal;
  }

  /// Yazma alanı kapandı.
  void kapandi() {
    _birak();
    state = _bosHal;
  }

  /// Metin elle değişti veya kaydedildi.
  void elleYazildi() {
    if (state != DinlemeHali.dinliyor) state = _bosHal;
  }

  /// Türkçe paketini telefona indirtir.
  Future<void> paketIndir() async {
    if (_iniyor) return;
    _iniyor = true;
    state = DinlemeHali.paketIniyor;
    final indi = await _telefon.paketIndir();
    if (!ref.mounted) return;
    _iniyor = false;
    ref.invalidate(sesDurumuSaglayici);
    if (state != DinlemeHali.paketIniyor) return;
    state = indi ? DinlemeHali.bos : DinlemeHali.paketInmedi;
  }

  /// Mikrofon izninin durduğu sayfayı açar.
  void ayarlariAc() => unawaited(_telefon.ayarlariAc());

  void _geldi(SesOlayi olay) {
    switch (olay) {
      case SesHazir():
        _mikrofonAcildi();
      case SesMetni(:final metin):
        _mikrofonAcildi();
        _taslak.sozYaz(metin);
      case SesDuzeyi(duzey: final d):
        duzey.value = d;
      case SesBitti(:final sonu):
        _bitti(sonu);
    }
  }

  /// İzin sorulurken geçen süre sayılmaz, titreşim de konuşulabilince gelir.
  void _mikrofonAcildi() {
    if (_acildi) return;
    _acildi = true;
    unawaited(HapticFeedback.mediumImpact());
    _sayac ??= Timer(_enUzun, () => unawaited(bitir()));
  }

  void _bitti(SesSonu sonu) {
    if (_abonelik == null) return;
    _birak();
    unawaited(HapticFeedback.mediumImpact());
    // Söz geldiyse nasıl bittiği önemli değildir; sözler durur.
    if (_metinVar) {
      state = DinlemeHali.bitti;
      return;
    }
    state = switch (sonu) {
      SesSonu.tamam || SesSonu.duyulmadi => DinlemeHali.duyulmadi,
      SesSonu.izinYok => DinlemeHali.izinYok,
      SesSonu.paketYok =>
        _iniyor ? DinlemeHali.paketIniyor : DinlemeHali.paketYok,
      SesSonu.hata => DinlemeHali.hata,
    };
  }

  void _birak() {
    _sira++;
    _sayac?.cancel();
    _sayac = null;
    unawaited(_abonelik?.cancel());
    _abonelik = null;
  }
}
