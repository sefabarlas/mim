import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/ayar_deposu.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';

/// Telefonda kurulu bildirimleri görevlerle eşitler. Her şeyi yeniden hesaplar,
/// ama yalnız farkı kurar.
class HatirlatmaKurucu {
  /// `simdi` şu anki yerel zamanı verir.
  new(this._vt, this._depo, this._bildirimler, {required this._simdi})
    : _ayarlar = AyarDeposu(_vt);

  final Veritabani _vt;
  final GorevDeposu _depo;
  final Bildirimler _bildirimler;
  final DateTime Function() _simdi;
  final AyarDeposu _ayarlar;

  Future<void>? _calisan;
  var _yeniden = false;
  var _tazele = false;

  /// Kaçan hatırlatma bu süreden sonra artık gösterilmez.
  static const _eski = Duration(hours: 24);

  /// Hatırlatmaları eşitler. Çalışırken gelen istekler birleşir ve bir kez daha
  /// çalıştırır; dönen gelecek o tur da bitince tamamlanır.
  ///
  /// [tazele], kurulu alarmları telefona yeniden verir; uygulama veya telefon
  /// yeni açıldığında gerekir.
  Future<void> kur({bool tazele = false}) {
    _tazele |= tazele;
    if (_calisan case final c?) {
      _yeniden = true;
      return c;
    }
    return _calisan = _dongu().whenComplete(() => _calisan = null);
  }

  Future<void> _dongu() async {
    do {
      _yeniden = false;
      final tazele = _tazele;
      _tazele = false;
      await _esitle(tazele: tazele);
    } while (_yeniden);
  }

  Future<void> _esitle({required bool tazele}) async {
    final simdi = _simdi();
    final izin = await _bildirimler.izinVar();
    final kesin = await _bildirimler.kesinOlur();
    final odakta = await _ayarlar.acik(Ayar.odaktaGoster);
    final isler = await _depo.hatirlatilacaklar();
    final kayitlar = {
      for (final k in await _vt.select(_vt.hatirlatmalar).get()) k.bildirim: k,
    };

    final plan = izin
        ? planla(isler, simdi: simdi, kapasite: _bildirimler.kapasite)
        : (kurulacak: const <Hatirlatma>[], uygulamayiAc: null);
    final istenen = {
      for (final h in plan.kurulacak)
        h.bildirim: Bildirim.gorevden(h, kesin: kesin, odakta: odakta),
      if (plan.uygulamayiAc case final an?)
        uygulamayiAcBildirimi: Bildirim.uygulamayiAc(an, kesin: kesin),
    };
    final gelenler = _gecerliGelenler(isler, kayitlar.values, simdi);

    // Önce boşaltılır: iPhone 64'ten fazlasını tutmaz.
    final bekleyen = {...await _bildirimler.bekleyenler()};
    for (final no in bekleyen.keys) {
      final kalsin =
          istenen.containsKey(no) ||
          no == denemeBildirimi ||
          izin && gelenler.contains(no);
      if (!kalsin) await _dene(() => _bildirimler.kaldir(no));
    }
    for (final no in await _bildirimler.gorunenler()) {
      if (no >= ayrilmisBildirim && !gelenler.contains(no)) {
        await _dene(() => _bildirimler.kaldir(no));
      }
      // Hatırlatmalar şimdi kuruluyor. Aynı numarayla kurulu olan da kalkar,
      // aşağıda yeniden kurulur.
      if (no == uygulamayiAcBildirimi) {
        await _dene(() => _bildirimler.kaldir(no));
        bekleyen.remove(no);
      }
    }

    final kurulan = <int>{};
    for (final b in istenen.values) {
      if (bekleyen[b.no] == b.imza || await _dene(() => _bildirimler.kur(b))) {
        kurulan.add(b.no);
      }
    }
    await _kaydet(
      eski: kayitlar,
      yeni: [
        for (final h in plan.kurulacak)
          if (kurulan.contains(h.bildirim)) h,
      ],
      simdi: simdi,
    );
    if (tazele) await _dene(_bildirimler.tazele);
  }

  /// Her açık görevin gelmiş son hatırlatması. Ötekiler ekranda durmaz; telefon
  /// kapalıyken kaçanlardan da yalnız bu gelir.
  Set<int> _gecerliGelenler(
    List<Hatirlatilacak> isler,
    Iterable<HatirlatmaKaydi> kayitlar,
    DateTime simdi,
  ) {
    final acik = {for (final i in isler) (i.kimlik, i.an.toUtc())};
    final son = <String, HatirlatmaKaydi>{};
    for (final k in kayitlar) {
      final an = k.an;
      if (an.isAfter(simdi) || an.isBefore(simdi.subtract(_eski))) continue;
      if (!acik.contains((k.gorev, k.gorevAni.toUtc()))) continue;
      final onceki = son[k.gorev];
      if (onceki == null || onceki.an.isBefore(an)) son[k.gorev] = k;
    }
    return {for (final k in son.values) k.bildirim};
  }

  /// Kurulanları yazar. Gelmiş olanlar bir gün durur ki ekran "15:00’te
  /// hatırlattı" diyebilsin. Fark yoksa ekranlar boşuna yenilenmez.
  Future<void> _kaydet({
    required Map<int, HatirlatmaKaydi> eski,
    required List<Hatirlatma> yeni,
    required DateTime simdi,
  }) async {
    final kalan = {for (final h in yeni) h.bildirim};
    final silinecek = [
      for (final k in eski.values)
        if (!kalan.contains(k.bildirim) &&
            (k.an.isAfter(simdi) || k.an.isBefore(simdi.subtract(_eski))))
          k.bildirim,
    ];
    final eklenecek = [
      for (final h in yeni)
        if (!eski.containsKey(h.bildirim))
          HatirlatmaKaydi(
            bildirim: h.bildirim,
            gorev: h.kimlik,
            gorevAni: h.gorevAni.toUtc(),
            sira: h.sira,
          ),
    ];
    if (silinecek.isEmpty && eklenecek.isEmpty) return;
    await _vt.transaction(() async {
      // Kurulurken "Geri al" ile kaldırılan sefer yazılmaz; sıradaki tur
      // bildirimini de kaldırır.
      final gorevler = _vt.selectOnly(_vt.gorevler)
        ..addColumns([_vt.gorevler.kimlik]);
      final duran = {
        for (final g in await gorevler.get()) g.read(_vt.gorevler.kimlik),
      };
      await _vt.batch((b) {
        for (final no in silinecek) {
          b.deleteWhere(_vt.hatirlatmalar, (h) => h.bildirim.equals(no));
        }
        b.insertAllOnConflictUpdate(_vt.hatirlatmalar, [
          for (final k in eklenecek)
            if (duran.contains(k.gorev)) k,
        ]);
      });
    });
  }

  /// Bir bildirimin hatası ötekileri durdurmaz.
  Future<bool> _dene(Future<void> Function() yap) async {
    try {
      await yap();
      return true;
    } on Object catch (e, iz) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: BildirimHatasi(e),
          stack: iz,
          library: 'mim',
        ),
      );
      return false;
    }
  }
}

/// Bildirim kurulamadı veya kaldırılamadı. Paketin hata metni görevin adını
/// taşıyabilir; yalnız hatanın türü ve kodu tutulur.
final class BildirimHatasi implements Exception {
  /// Asıl hatadan.
  new(Object neden)
    : tur = '${neden.runtimeType}',
      kod = neden is PlatformException ? neden.code : null;

  /// Asıl hatanın türü.
  final String tur;

  /// Telefonun hata kodu.
  final String? kod;

  @override
  String toString() => 'BildirimHatasi($tur, ${kod ?? 'kodsuz'})';
}

extension on HatirlatmaKaydi {
  DateTime get an => gorevAni.add(hatirlatmaAraliklari[sira]);
}
