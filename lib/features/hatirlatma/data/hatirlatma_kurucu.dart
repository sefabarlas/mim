import 'dart:async';

import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/ayarlar/domain/tercihler.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hatirlatma/data/bildirimler.dart';
import 'package:mim/features/hatirlatma/domain/bildirim.dart';
import 'package:mim/features/hatirlatma/domain/haber_bildirimi.dart';
import 'package:mim/features/hatirlatma/domain/planlayici.dart';
import 'package:mim/features/hatirlatma/domain/ritim.dart';
import 'package:mim/shared/telefon_hatasi.dart';
import 'package:mim/shared/zaman/gun.dart';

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
  DateTime? _deneme;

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

  /// Hatırlatma kontrolünün denemesini kurar. Sınır aşılmasın diye beklediği
  /// sürece görevlerden bir yer alır.
  Future<void> denemeKur(DateTime an) {
    _deneme = an;
    return kur();
  }

  /// Denemeyi kaldırır; yeri görevlere döner.
  Future<void> denemeyiKaldir() async {
    await _bildirimler.kaldir(denemeBildirimi);
    await kur();
  }

  /// Mim açıldı: ekrandaki sabah özetinin ve "Mim’i bir kez aç"ın işi bitti.
  /// Aynı numara yeniden kurulabildiği için kurmadan önce çalışır.
  Future<void> acildi() async {
    final simdi = _simdi();
    final gorunen = await _bildirimler.gorunenler();
    final bekleyen = await _bildirimler.bekleyenler();
    for (final no in [uygulamayiAcBildirimi, ...ozetBildirimleri]) {
      // Kaçan özet de artık gelmesin.
      if (gorunen.contains(no) || _gecmis(bekleyen[no], simdi)) {
        await _bildirimler.kaldir(no);
      }
    }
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
    final tercihler = await _ayarlar.oku();
    final isler = await _depo.hatirlatilacaklar();
    final kayitlar = {
      for (final k in await _vt.select(_vt.hatirlatmalar).get()) k.bildirim: k,
    };

    final gorunen = await _bildirimler.gorunenler();
    final benimsenen = _kaydiOlmayan(isler, kayitlar, gorunen, simdi);
    kayitlar.addAll({for (final k in benimsenen) k.bildirim: k});

    final bekleyen = {...await _bildirimler.bekleyenler()};
    final deneme = _deneme;
    _deneme = null;
    final denemeVar = deneme != null || bekleyen.containsKey(denemeBildirimi);

    final ritim = izin
        ? ritimPlanla(
            await _depo.acikIsler(),
            simdi: simdi,
            tercihler: tercihler,
          )
        : _ritimYok;
    // Telefon kapalıyken kaçan bugünkü özet birazdan gelecek; numarası aynı
    // olan gelecek haftanınki onu ezmesin.
    final kacan = _kacanOzet(bekleyen, ritim, tercihler, simdi);
    final ozetler = [
      for (final o in ritim.ozetler)
        if (kacan == null || o.an.weekday != kacan.weekday) o,
    ];
    final plan = izin
        ? planla(
            isler,
            simdi: simdi,
            kapasite: _bildirimler.kapasite - (denemeVar ? 1 : 0),
            kurulmayanOzet: ozetler.length == ritim.ozetler.length
                ? ritim.kurulmayanOzet
                : ritim.ozetler.last.an,
          )
        : (kurulacak: const <Hatirlatma>[], uygulamayiAc: null);
    final gizli = tercihler.adiGizle;
    final istenen = {
      for (final b in [
        if (deneme != null)
          Bildirim.deneme(deneme, kesin: kesin, odakta: odakta),
        for (final h in plan.kurulacak)
          Bildirim.gorevden(h, kesin: kesin, odakta: odakta, gizli: gizli),
        if (plan.uygulamayiAc case final an?)
          Bildirim.uygulamayiAc(an, kesin: kesin),
        for (final o in ozetler)
          Bildirim.sabahOzeti(o, kesin: kesin, gizli: gizli),
        if (ritim.aksam case final an?) Bildirim.aksamSorusu(an, kesin: kesin),
        if (ritim.haftalik case final h?)
          Bildirim.haftalikBakis(h, kesin: kesin),
      ])
        b.no: b,
    };
    final gelenler = _gecerliGelenler(isler, kayitlar.values, simdi);

    // Önce boşaltılır: iPhone 64'ten fazlasını tutmaz.
    for (final no in [...bekleyen.keys]) {
      final kalsin =
          istenen.containsKey(no) ||
          no == denemeBildirimi ||
          kacan != null && no == ozetBildirimleri[kacan.weekday - 1] ||
          izin && gelenler.contains(no);
      if (!kalsin) await _dene(() => _bildirimler.kaldir(no));
    }
    // Kaçan akşam sorusu ertesi gün sorulmaz; sıradaki akşama kurulur.
    if (tazele) bekleyen.remove(aksamBildirimi);
    for (final no in gorunen) {
      final eski = switch (no) {
        // Hatırlatmalar ve özetler şimdi kuruluyor.
        uygulamayiAcBildirimi => true,
        aksamBildirimi || haftalikBildirimi => !istenen.containsKey(no),
        _ when ozetBildirimleri.contains(no) => !_bugunGeldi(
          no,
          tercihler,
          simdi,
        ),
        _ when haberMi(no) => false,
        _ => no >= ayrilmisBildirim && !gelenler.contains(no),
      };
      // Aynı numarayla kurulu olan da kalkar, aşağıda yeniden kurulur.
      if (eski) {
        await _dene(() => _bildirimler.kaldir(no));
        bekleyen.remove(no);
      }
    }

    await _eskiHaberler();

    final kurulan = <int>{};
    for (final b in istenen.values) {
      if (bekleyen[b.no] == b.imza || await _dene(() => _bildirimler.kur(b))) {
        kurulan.add(b.no);
      }
    }
    await _kaydet(
      eski: kayitlar,
      benimsenen: benimsenen,
      yeni: [
        for (final h in plan.kurulacak)
          if (kurulan.contains(h.bildirim)) h,
      ],
      simdi: simdi,
    );
    if (tazele) await _dene(_bildirimler.tazele);
  }

  /// "Sana iş verdi" diyen bildirim, iş başka telefonda alınınca, bitince veya
  /// geri alınınca kalkar. Bu telefonun daha okumadığı değişikliğin haberi
  /// durur. Birlikte kullanma bitince hepsi kalkar.
  Future<void> _eskiHaberler() async {
    final haberler = await _bildirimler.haberler();
    if (haberler.isEmpty) return;
    final o = await _vt.select(_vt.ortakliklar).getSingleOrNull();
    final verilen = {
      for (final g in await _depo.banaVerilenler()) haberNo(g, verildi: true),
    };
    for (final MapEntry(key: no, value: sira) in haberler.entries) {
      if (o?.alan == null ||
          verildiMi(no) && sira <= o!.sira && !verilen.contains(no)) {
        await _dene(() => _bildirimler.kaldir(no));
      }
    }
  }

  static const RitimPlani _ritimYok = (
    ozetler: [],
    kurulmayanOzet: null,
    aksam: null,
    haftalik: null,
  );

  /// Kurulu bildirimin anı geçti mi; yinelenenin anı yoktur.
  static bool _gecmis(String? imza, DateTime simdi) {
    final an = bildirimAni(imza);
    return an != null && !an.isAfter(simdi);
  }

  /// Bu sabah gelmesi gerekirken hâlâ kurulu duran özetin anı.
  DateTime? _kacanOzet(
    Map<int, String> bekleyen,
    RitimPlani ritim,
    Tercihler tercihler,
    DateTime simdi,
  ) {
    if (ritim.ozetler.isEmpty) return null;
    final an = bildirimAni(bekleyen[ozetBildirimleri[simdi.weekday - 1]]);
    if (an == null || an.isAfter(simdi)) return null;
    return Gun.an(an) == Gun.an(simdi) ? an : null;
  }

  /// Ekrandaki özet bu sabahınki mi.
  bool _bugunGeldi(int no, Tercihler tercihler, DateTime simdi) =>
      tercihler.sabahOzeti.acik &&
      no == ozetBildirimleri[simdi.weekday - 1] &&
      !Gun.an(simdi).saatte(tercihler.sabahOzeti.saat).isAfter(simdi);

  /// Ekranda duran ama kaydı olmayan hatırlatmalar: kapalı iPhone'da bildirim
  /// eklentisi kurmuş, Mim uyanmadan gelmişlerdir.
  static List<HatirlatmaKaydi> _kaydiOlmayan(
    List<Hatirlatilacak> isler,
    Map<int, HatirlatmaKaydi> kayitlar,
    Set<int> gorunen,
    DateTime simdi,
  ) => [
    for (final i in isler)
      for (final (sira, aralik) in hatirlatmaAraliklari.indexed)
        if (hatirlatmaNo(i, sira) case final no
            when gorunen.contains(no) &&
                !kayitlar.containsKey(no) &&
                !i.an.add(aralik).isAfter(simdi))
          HatirlatmaKaydi(
            bildirim: no,
            gorev: i.kimlik,
            gorevAni: i.an.toUtc(),
            sira: sira,
          ),
  ];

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
    required List<HatirlatmaKaydi> benimsenen,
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
      ...benimsenen,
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
      TelefonHatasi.bildir(e, iz);
      return false;
    }
  }
}

extension on HatirlatmaKaydi {
  DateTime get an => gorevAni.add(hatirlatmaAraliklari[sira]);
}
