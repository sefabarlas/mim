import 'dart:math';
import 'dart:typed_data';

import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:uuid/uuid.dart';
import 'package:webcrypto/webcrypto.dart';

typedef _Satir = ({Uint8List? veri, int zaman, bool silindi, int sira});

/// Sözleşmeyi bellekte uygulayan sunucu; kurallar `Yazma.cs` ve `Okuma.cs`
/// ile aynıdır. Aynı rastgele deneme `test_sunucu/` içinde gerçeğine karşı da
/// çalışır.
class SahteSunucu {
  /// [saat] sunucunun saatidir; [parca] bir yanıttaki en çok değer.
  new(this.saat, {this.parca = 500});

  /// Sunucunun saati.
  DateTime Function() saat;

  /// Bir okumada en çok kaç değer döner.
  int parca;

  /// Yeni hesap açılabilir mi.
  bool kayitAcik = true;

  /// Alanın en çok baytı; aşılınca `alan_dolu`.
  int enCokBayt = 50 << 20;

  final _sayilar = <String>{};
  final _hesaplar = <SahteHesap>[];
  final _jetonlar = <String, (SahteHesap, String)>{};

  /// Açılmış hesaplar.
  List<SahteHesap> get hesaplar => _hesaplar;

  /// [jeton]lu telefonun gördüğü sunucu; girişten önce `null`.
  SahteBaglanti baglan([String? jeton]) => SahteBaglanti._(this, jeton);

  final _ortaklar = <String, _OrtakAlan>{};
  final _davetler = <String, _Davet>{};

  _OrtakAlan? _ortagi(SahteHesap h) =>
      _ortaklar.values.where((o) => o.uyeler.contains(h)).firstOrNull;

  void _ortagiSil(_OrtakAlan o) {
    _ortaklar.remove(o._id);
    _davetler.removeWhere((_, d) => d.alan == o);
  }

  /// Sunucu yedekten döndü: bütün alanlar boş ve yeni nesildedir.
  void yedektenDon() {
    for (final a in [..._hesaplar, ..._ortaklar.values]) {
      a.basaDon();
    }
  }

  /// Açık ortak alanlar.
  Iterable<String> get ortakAlanlar => _ortaklar.keys;

  /// Silinmiş [id] alanı yedekte duruyormuş; iki üyesiyle geri gelir.
  void ortakAlaniDirilt(String id) =>
      _ortaklar[id] = _OrtakAlan(id, [..._hesaplar.take(2)]);

  /// Kimliği [id] olan ortak alan.
  SahteAlan ortakAlan(String id) => _ortaklar[id]!;

  /// 90 günü dolan silindi bilgilerini ve süresi dolan davetleri kaldırır.
  void bakim() {
    for (final d in _davetler.values) {
      if (!saat().isBefore(d.bitis)) d.sarili = null;
    }
    final sinir = saat().toUtc().subtract(const Duration(days: 90));
    for (final h in [..._hesaplar, ..._ortaklar.values]) {
      for (final MapEntry(key: k, value: an)
          in h._silinmeAni.entries.toList()) {
        if (!an.isBefore(sinir)) continue;
        h._temizlenen = max(h._temizlenen, h._isaretler.remove(k)!.sira);
        h._silinmeAni.remove(k);
      }
    }
  }
}

/// Bir kişinin hesabı ve kişisel alanı.
class SahteHesap extends SahteAlan {
  /// Yeni hesap.
  new() : super(const Uuid().v4());

  final Map<Saglayici, String> _girisler = {};
  final Map<String, ({String platform, DateTime? son})> _cihazlar = {};

  /// Hesaptaki telefonlar.
  Iterable<String> get cihazlar => _cihazlar.keys;
}

class _OrtakAlan extends SahteAlan {
  new(super._id, this.uyeler);

  final List<SahteHesap> uyeler;

  /// Telefonların aldığını söylediği sıralar.
  final ulasanlar = <String, int>{};
  final tekUlasanlar = <String, Map<String, int>>{};

  @override
  String basaDon() {
    ulasanlar.clear();
    tekUlasanlar.clear();
    return super.basaDon();
  }

  Ulasti karsida(SahteHesap kisi) {
    final karsi = {
      for (final u in uyeler)
        if (u != kisi) ...u.cihazlar,
    };
    final kayitlar = <String, int>{};
    for (final c in karsi) {
      for (final MapEntry(key: k, value: s)
          in (tekUlasanlar[c] ?? const <String, int>{}).entries) {
        kayitlar[k] = max(kayitlar[k] ?? 0, s);
      }
    }
    return (
      sira: [for (final c in karsi) ulasanlar[c] ?? 0].fold(0, max),
      kayitlar: kayitlar,
    );
  }
}

class _Davet {
  new(this.alan, this.kanitOzeti, this.sarili, this.bitis);

  final _OrtakAlan alan;
  final String kanitOzeti;
  ({Uint8List sarili, Uint8List onizleme})? sarili;
  final DateTime bitis;
  SahteHesap? katilan;
}

/// Kişisel veya ortak bir alanın değerleri.
class SahteAlan {
  /// Boş alan.
  new(this._id);

  final String _id;

  /// Alanın nesli.
  String nesil = const Uuid().v4();
  Uint8List? _iz;
  var _son = 0;
  var _temizlenen = 0;
  final _isaretler = <String, _Satir>{};
  final _silinmeAni = <String, DateTime>{};
  final _degerler = <(String, String), _Satir>{};

  /// Alanın son sırası.
  int get son => _son;

  /// Şifreli değer sayısı.
  int get degerSayisi => _degerler.length;

  /// Kalıcı silindi bilgisi olan kayıtlar, onaltılık.
  Set<String> get silinenler => {..._silinmeAni.keys};

  /// Şifreli değerlerin kapladığı yer.
  int get bayt => _degerler.values.fold(0, (t, d) => t + d.veri!.length + 100);

  /// Alanın telefona giden özeti.
  Alan get alan => (id: _id, nesil: nesil, iz: _iz, son: _son);

  /// Sunucu yedekten döndü.
  void nesliYenile() => nesil = const Uuid().v4();

  /// Bütün değerleri bırakır; yeni nesli verir.
  String basaDon() {
    nesliYenile();
    _son = 0;
    _temizlenen = 0;
    _isaretler.clear();
    _silinmeAni.clear();
    _degerler.clear();
    return nesil;
  }

  /// [kayit] hiç yazılmamış gibi olur; silindi bilgisi de kalmaz.
  void kaydiUnut(Uint8List kayit) {
    final k = _hex(kayit);
    _degerler.removeWhere((a, _) => a.$1 == k);
    _isaretler.remove(k);
    _silinmeAni.remove(k);
  }
}

/// Bir telefonun [Sunucu]su. Bağlantısı koparılabilir, yanıtı kaybettirilir.
class SahteBaglanti implements Sunucu {
  new _(this._s, this._jeton);

  final SahteSunucu _s;
  final String? _jeton;

  /// Atılacak hata; boşalana kadar her istekte atılır.
  SunucuHatasi? hata;

  /// Bu telefondaki Mim'in sözleşme sürümü.
  int surum = 2;

  /// Bu kadar yazma, giriş ekleme veya ortak alan isteği sunucuya ulaşır ama
  /// yanıtı gelmez.
  int kaybolacakYanit = 0;

  /// Bir alana giden isteğin, işlenmeden geri çevrileceği hata.
  SunucuHatasi? Function(String ne, String alan)? alanHatasi;

  /// Hesap isteğinin geri çevrileceği hata.
  SunucuHatasi? benHatasi;

  /// Bu kadar istekten sonra internet kesilir; boşsa kesilmez.
  int? kalanIstek;

  /// Yazma isteğinin işlenmeden geri çevrileceği hata.
  SunucuHatasi? yazmaHatasi;

  /// Yazma yanıtından hemen önce çalışır.
  Future<void> Function()? yazarken;

  /// Okuma yanıtından hemen önce çalışır.
  Future<void> Function()? okurken;

  /// Hesap yanıtından hemen önce çalışır.
  Future<void> Function()? benden;

  /// Bozuk sunucu: okuma hep "devamı var" der, sıra ilerlemez.
  bool takilanOkuma = false;

  /// Bundan çok değer taşıyan istek `cok_buyuk` olur.
  int enCokDeger = 500;

  /// Yapılan istekler: "oku", "yaz"…
  final List<String> istekler = [];

  /// Giden yazma isteklerinin alanları.
  final List<String> yazilanAlanlar = [];

  /// Giden yazma istekleri.
  final List<({List<SunucuDegeri> canlandir, List<SunucuDegeri> degerler})>
  yazilanlar = [];

  /// Giden yazmalarla sunucuya varan bildirimler.
  final List<GidenBildirim> bildirimler = [];

  /// Söylenen bildirim adresi ve ayarı.
  (String?, bool)? adres;
  SunucuHatasi? adresHatasi;

  void _kaybet() {
    if (kaybolacakYanit == 0) return;
    kaybolacakYanit--;
    throw const Ulasilamadi();
  }

  /// Belgenin sahibi. İçinde sayı taşıyan belge yalnız o sayıyla geçer.
  static String _kisi(String belge, String sayi) {
    if (!belge.contains(':')) return belge;
    if (!belge.endsWith(':$sayi')) throw const BelgeGecersiz();
    return belge.substring(0, belge.length - sayi.length - 1);
  }

  (SahteHesap, String) _oturum(String ne) {
    istekler.add(ne);
    if (hata case final h?) throw h;
    if (kalanIstek case final k?) {
      if (k == 0) throw const Ulasilamadi(internetYok: true);
      kalanIstek = k - 1;
    }
    return _s._jetonlar[_jeton] ?? (throw const GirisGerekli());
  }

  @override
  Future<String> girisBasla() async {
    istekler.add('basla');
    if (hata case final h?) throw h;
    final sayi = const Uuid().v4();
    _s._sayilar.add(sayi);
    return sayi;
  }

  @override
  Future<Oturum> gir(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
    required String platform,
  }) async {
    istekler.add('gir');
    if (hata case final h?) throw h;
    if (!_s._sayilar.remove(sayi)) throw const BelgeGecersiz();
    final kisi = _kisi(belge, sayi);
    var h = _s._hesaplar
        .where((h) => h._girisler[saglayici] == kisi)
        .firstOrNull;
    final yeni = h == null;
    if (h == null) {
      if (!_s.kayitAcik) throw const KayitKapali();
      h = SahteHesap().._girisler[saglayici] = kisi;
      _s._hesaplar.add(h);
    }
    final cihaz = const Uuid().v4();
    final jeton = const Uuid().v4();
    h._cihazlar[cihaz] = (platform: platform, son: null);
    _s._jetonlar[jeton] = (h, cihaz);
    return (jeton: jeton, cihaz: cihaz, yeni: yeni, alan: h.alan);
  }

  @override
  Future<Ben> ben() async {
    final (h, bu) = _oturum('ben');
    if (benHatasi case final h?) throw h;
    final yanit = (
      girisler: {...h._girisler.keys},
      cihazlar: [
        for (final MapEntry(key: c, value: b) in h._cihazlar.entries)
          (cihaz: c, platform: b.platform, sonEsitleme: b.son, bu: c == bu),
      ],
      alan: h.alan,
      ortaklar: [
        if (_s._ortagi(h) case final o?) (alan: o.alan, uye: o.uyeler.length),
      ],
    );
    await benden?.call();
    return yanit;
  }

  @override
  Future<void> girisEkle(
    Saglayici saglayici, {
    required String belge,
    required String sayi,
  }) async {
    final (h, _) = _oturum('girisEkle');
    if (!_s._sayilar.remove(sayi)) throw const BelgeGecersiz();
    final kisi = _kisi(belge, sayi);
    for (final o in _s._hesaplar) {
      if (o != h && o._girisler[saglayici] == kisi) {
        throw const GirisKullaniliyor();
      }
    }
    h._girisler[saglayici] = kisi;
    _kaybet();
  }

  @override
  Future<void> cihazSil(String cihaz) async {
    final (h, _) = _oturum('cihazSil');
    if (h._cihazlar.remove(cihaz) == null) throw const Yok();
    _s._jetonlar.removeWhere((_, o) => o.$2 == cihaz);
  }

  @override
  Future<void> hesapSil() async {
    final (h, _) = _oturum('hesapSil');
    _s._hesaplar.remove(h);
    if (_s._ortagi(h) case final o?) _s._ortagiSil(o);
    _s._jetonlar.removeWhere((_, o) => o.$1 == h);
  }

  /// Alan isteklerinde eski Mim'in durması.
  void _surumDenetle(SahteHesap h) {
    if (surum < 2 && _s._ortagi(h) != null) throw const Guncelle();
  }

  @override
  Future<Alan> alanAc(
    String alan, {
    required Uint8List iz,
    required DavetIstegi davet,
  }) async {
    final (h, _) = _oturum('alanAc');
    _davetGecerli(davet);
    if (iz.length != 32) throw const GecersizIstek();
    var o = _s._ortagi(h);
    if (o != null) {
      final d = _s._davetler[davet.no];
      if (o._id != alan || d?.kanitOzeti != _hex(davet.kanitOzeti)) {
        throw const ZatenBirlikte();
      }
    } else {
      if (_s._ortaklar.containsKey(alan) ||
          _s._hesaplar.any((h) => h._id == alan) ||
          _s._davetler.containsKey(davet.no)) {
        throw const GecersizIstek();
      }
      o = _OrtakAlan(alan, [h]).._iz = iz;
      _s._ortaklar[alan] = o;
      _davetYaz(o, davet);
    }
    _kaybet();
    return o.alan;
  }

  @override
  Future<void> alanSil(String alan) async {
    final (h, _) = _oturum('alanSil');
    if (alanHatasi?.call('alanSil', alan) case final h?) throw h;
    if (alan == h._id) throw const GecersizIstek();
    final o = _s._ortaklar[alan];
    if (o != null && o.uyeler.contains(h)) _s._ortagiSil(o);
    _kaybet();
  }

  @override
  Future<void> davetYenile(String alan, DavetIstegi davet) async {
    final (h, _) = _oturum('davetYenile');
    _davetGecerli(davet);
    if (alan == h._id) throw const GecersizIstek();
    final o = _s._ortaklar[alan];
    if (o == null || !o.uyeler.contains(h)) throw const Yok();
    if (o.uyeler.length > 1) throw const Katildi();
    if (_s._davetler[davet.no] case final d? when d.alan != o) {
      throw const GecersizIstek();
    }
    _s._davetler.removeWhere((_, d) => d.alan == o);
    _davetYaz(o, davet);
    _kaybet();
  }

  @override
  Future<void> davetIptal(String alan) async {
    final (h, _) = _oturum('davetIptal');
    if (alan == h._id) throw const GecersizIstek();
    final o = _s._ortaklar[alan];
    if (o != null && o.uyeler.contains(h)) {
      if (o.uyeler.length > 1) throw const Katildi();
      _s._ortagiSil(o);
    }
    _kaybet();
  }

  @override
  Future<DavetYaniti> davetBak(String no, {required Uint8List kanit}) async {
    final ozet = _hex(await Hash.sha256.digestBytes(kanit));
    final (h, _) = _oturum('davetBak');
    final d = _davetBul(no, ozet);
    final s = _acik(d);
    _engel(h, d.alan);
    return (sarili: s.sarili, onizleme: s.onizleme, bitis: d.bitis);
  }

  @override
  Future<Alan> davetKatil(String no, {required Uint8List kanit}) async {
    final ozet = _hex(await Hash.sha256.digestBytes(kanit));
    final (h, _) = _oturum('davetKatil');
    final d = _davetBul(no, ozet);
    if (d.katilan != h) {
      _acik(d);
      _engel(h, d.alan);
      d.alan.uyeler.add(h);
      d
        ..katilan = h
        ..sarili = null;
    }
    _kaybet();
    return d.alan.alan;
  }

  void _davetYaz(_OrtakAlan o, DavetIstegi d) => _s._davetler[d.no] = _Davet(
    o,
    _hex(d.kanitOzeti),
    (sarili: d.sarili, onizleme: d.onizleme),
    _s.saat().toUtc().add(const Duration(hours: 24)),
  );

  _Davet _davetBul(String no, String ozet) {
    final d = _s._davetler[no];
    if (d == null || d.kanitOzeti != ozet) throw const DavetYok();
    return d;
  }

  ({Uint8List sarili, Uint8List onizleme}) _acik(_Davet d) {
    final s = d.sarili;
    if (s == null || !_s.saat().isBefore(d.bitis)) throw const DavetYok();
    return s;
  }

  void _engel(SahteHesap h, _OrtakAlan alan) {
    final o = _s._ortagi(h);
    if (o == alan) throw const KendiDavetin();
    if (o != null) throw const ZatenBirlikte();
  }

  static void _davetGecerli(DavetIstegi d) {
    bool sigar(Uint8List b) => b.isNotEmpty && b.length <= 4096;
    if (d.kanitOzeti.length != 32 || !sigar(d.sarili) || !sigar(d.onizleme)) {
      throw const GecersizIstek();
    }
  }

  SahteAlan _alan(
    String ne,
    String alan,
    String nesil,
    int sonra, {
    required bool yazma,
    int tam = 0,
  }) {
    final (kisi, bu) = _oturum(ne);
    if (alanHatasi?.call(ne, alan) case final h?) throw h;
    _surumDenetle(kisi);
    final ortak = _s._ortagi(kisi);
    final SahteAlan h;
    if (alan == kisi._id) {
      h = kisi;
    } else if (ortak != null && alan == ortak._id) {
      h = ortak;
    } else {
      throw const Yok();
    }
    final n = max(sonra, tam);
    if (nesil != h.nesil || n > h._son) throw Bastan(h.alan);
    if (n < h._temizlenen && (yazma || sonra > 0)) throw const Geride();
    kisi._cihazlar[bu] = (
      platform: kisi._cihazlar[bu]!.platform,
      son: _s.saat(),
    );
    return h;
  }

  @override
  Future<Okuma> oku(
    String alan, {
    required String nesil,
    required int sonra,
    int tam = 0,
  }) async {
    final h = _alan('oku', alan, nesil, sonra, yazma: false, tam: tam);
    final hepsi = [
      for (final MapEntry(key: k, value: d) in h._isaretler.entries)
        if (d.sira > sonra)
          (
            d.sira,
            d.silindi
                ? SunucuDegeri.silindi(kayit: _coz(k), zaman: d.zaman)
                : SunucuDegeri.canlandi(kayit: _coz(k), zaman: d.zaman),
          ),
      for (final MapEntry(key: (k, e), value: d) in h._degerler.entries)
        if (d.sira > sonra) (d.sira, _deger(k, e, d)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final giden = hepsi.take(_s.parca).toList();
    final kalan = hepsi.length - giden.length;
    final yanit = (
      degerler: [for (final (_, d) in giden) d],
      son: kalan == 0 ? h._son : giden.last.$1,
      kalan: kalan,
      tam: sonra == 0 ? h._son : tam,
      ulasti: h is _OrtakAlan ? h.karsida(_s._jetonlar[_jeton]!.$1) : null,
    );
    await okurken?.call();
    if (takilanOkuma) {
      // Sınırsız dönen testi durdurur.
      if (istekler.length > 50) throw const Yok();
      return (
        degerler: <SunucuDegeri>[],
        son: sonra,
        kalan: 1,
        tam: tam,
        ulasti: null,
      );
    }
    return yanit;
  }

  @override
  Future<Yazma> yaz(
    String alan, {
    required String nesil,
    required Uint8List iz,
    required int sonra,
    required List<SunucuDegeri> canlandir,
    required List<SunucuDegeri> degerler,
    List<GidenBildirim> bildirimler = const [],
  }) async {
    final h = _alan('yaz', alan, nesil, sonra, yazma: true);
    yazilanlar.add((canlandir: canlandir, degerler: degerler));
    yazilanAlanlar.add(alan);
    if (yazmaHatasi case final h?) throw h;
    if (canlandir.length + degerler.length > enCokDeger) throw const CokBuyuk();
    _gecerli(iz, canlandir, degerler);
    if (h._iz case final v? when _hex(v) != _hex(iz)) {
      throw AnahtarFarkli(h.alan);
    }
    final simdi = _s.saat().millisecondsSinceEpoch;
    final enIleri = simdi + const Duration(minutes: 5).inMilliseconds;
    if ([...canlandir, ...degerler].any((d) => d.zaman > enIleri)) {
      throw SaatIleri(simdi);
    }

    final onceki = h._son;
    final yedek = (
      {...h._isaretler},
      {...h._silinmeAni},
      {...h._degerler},
      h.bayt,
    );
    final kayitlar = {for (final (k, _) in h._degerler.keys) k};
    for (final c in canlandir) {
      final k = _hex(c.kayit);
      final eski = h._isaretler[k];
      final yaz = eski == null
          ? !kayitlar.contains(k)
          : eski.silindi && c.zaman > eski.zaman;
      if (!yaz) continue;
      h._isaretler[k] = _satir(h, null, c.zaman);
      h._silinmeAni.remove(k);
    }
    final silindi = <String>{};
    final gecmeyen = <String>{};
    for (final d in degerler.where((d) => d.silindi)) {
      final k = _hex(d.kayit);
      final eski = h._isaretler[k];
      if (eski != null && eski.zaman > d.zaman) {
        (eski.silindi ? silindi : gecmeyen).add(k);
      } else if (eski == null || !eski.silindi || eski.zaman < d.zaman) {
        h._isaretler[k] = _satir(h, null, d.zaman, silindi: true);
        h._silinmeAni[k] ??= _s.saat().toUtc();
        h._degerler.removeWhere((a, _) => a.$1 == k);
      }
    }
    final donecek = <(String, String)>{};
    for (final d in degerler.where((d) => !d.silindi)) {
      final k = _hex(d.kayit);
      if (h._isaretler[k]?.silindi ?? false) {
        silindi.add(k);
        continue;
      }
      final a = (k, _hex(d.etiket!));
      final eski = h._degerler[a];
      final ayni = eski != null && _hex(eski.veri!) == _hex(d.veri!);
      final kazandi =
          eski == null ||
          !ayni &&
              (d.zaman > eski.zaman ||
                  d.zaman == eski.zaman &&
                      _hex(d.veri!).compareTo(_hex(eski.veri!)) > 0);
      if (kazandi) {
        h._degerler[a] = _satir(h, d.veri, d.zaman);
      } else if (!ayni || d.zaman != eski.zaman) {
        donecek.add(a);
      }
    }
    if (h.bayt > _s.enCokBayt && h.bayt > yedek.$4) {
      h._isaretler
        ..clear()
        ..addAll(yedek.$1);
      h._silinmeAni
        ..clear()
        ..addAll(yedek.$2);
      h._degerler
        ..clear()
        ..addAll(yedek.$3);
      h._son = onceki;
      throw const AlanDolu();
    }
    h._iz = iz;
    final bu = _s._jetonlar[_jeton]!.$2;
    if (h is _OrtakAlan && h.ulasanlar[bu] == onceki) h.ulasanlar[bu] = h._son;
    // Yalnız bu istekte gerçekten yazılan kaydın haberi gider.
    final yazilan = {
      for (final MapEntry(key: (k, _), value: d) in h._degerler.entries)
        if (d.sira > onceki) k,
      for (final MapEntry(key: k, value: d) in h._isaretler.entries)
        if (d.sira > onceki) k,
    };
    this.bildirimler.addAll([
      for (final b in bildirimler)
        if (yazilan.contains(_hex(b.kayit))) b,
    ]);
    final yanit = (
      onceki: onceki,
      son: h._son,
      gecersiz: [
        for (final k in silindi)
          SunucuDegeri.silindi(kayit: _coz(k), zaman: h._isaretler[k]!.zaman),
        for (final MapEntry(key: (k, e), value: d) in h._degerler.entries)
          if (donecek.contains((k, e)) || gecmeyen.contains(k)) _deger(k, e, d),
      ],
    );
    await yazarken?.call();
    _kaybet();
    return yanit;
  }

  @override
  Future<void> ulasti(
    String alan, {
    required String nesil,
    required int sira,
  }) async {
    final h = _alan('ulasti', alan, nesil, 0, yazma: false);
    if (h is! _OrtakAlan || sira > h._son) throw const GecersizIstek();
    final bu = _s._jetonlar[_jeton]!.$2;
    h.ulasanlar[bu] = max(h.ulasanlar[bu] ?? 0, sira);
  }

  @override
  Future<void> bildirimAdresi(String? adres, {required bool haber}) async {
    _oturum('bildirimAdresi');
    if (adresHatasi case final h?) throw h;
    this.adres = (adres, haber);
  }

  @override
  Future<Alan> sifirla(String alan, {required String nesil}) async {
    final (h, _) = _oturum('sifirla');
    _surumDenetle(h);
    if (alan == _s._ortagi(h)?._id) throw const GecersizIstek();
    if (alan != h._id) throw const Yok();
    if (nesil != h.nesil) throw Bastan(h.alan);
    h
      .._iz = null
      ..basaDon();
    return h.alan;
  }

  static void _gecerli(
    Uint8List iz,
    List<SunucuDegeri> canlandir,
    List<SunucuDegeri> degerler,
  ) {
    final gorulen = <Object>{};
    final gecer =
        iz.length == 32 &&
        canlandir.length + degerler.length <= 500 &&
        canlandir.every(
          (c) => c.canlandi && gorulen.add(('c', _hex(c.kayit))),
        ) &&
        degerler.every((d) {
          if (d.kayit.length != 16 || d.zaman < 0 || d.canlandi) return false;
          if (d.silindi) return gorulen.add(('s', _hex(d.kayit)));
          return d.etiket!.length == 16 &&
              d.veri!.isNotEmpty &&
              d.veri!.length <= 64 << 10 &&
              gorulen.add((_hex(d.kayit), _hex(d.etiket!)));
        });
    if (!gecer) throw const GecersizIstek();
    final govde = degerler.fold(
      0,
      (t, d) => t + 120 + (d.veri?.length ?? 0) * 4 ~/ 3,
    );
    if (govde > 256 << 10) throw const CokBuyuk();
  }

  static _Satir _satir(
    SahteAlan h,
    Uint8List? veri,
    int zaman, {
    bool silindi = false,
  }) => (veri: veri, zaman: zaman, silindi: silindi, sira: ++h._son);

  static SunucuDegeri _deger(String k, String e, _Satir d) => SunucuDegeri(
    kayit: _coz(k),
    etiket: _coz(e),
    zaman: d.zaman,
    veri: d.veri!,
  );
}

String _hex(Uint8List b) =>
    [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();

Uint8List _coz(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);
