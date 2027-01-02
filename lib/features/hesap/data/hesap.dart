import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:mim/features/ayarlar/data/ayar_deposu.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/esitleyici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/bekleme.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/degisiklik.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/kilit.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/bildirim_adresi.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/kasa.dart';
import 'package:mim/features/hesap/data/kimlik.dart';
import 'package:uuid/uuid.dart';

/// Kişinin Google hesabındaki dolap; izin yoksa pencere ancak `sor` ile açılır.
typedef DriveAc = Dolap Function(String hesap, {required bool sor});

/// Anahtarı da olan açık oturum.
typedef AcikHesap = ({
  Sunucu sunucu,
  Birlestirici birlestirici,
  Esitleyici esitleyici,
});

/// Bu telefonun hesabı: giriş, çıkış, telefonlar, anahtar ve eşitleme.
///
/// Oturum iki yerdedir: jeton ve anahtar [Kasa]da, eşitlemenin kaldığı yer
/// `hesap` satırında. İkisi aynı girişten değilse telefon girilmemiş sayılır.
/// Giriş ve çıkış dışında hiçbir işlem görevlere dokunmaz; girilmemişken ağa
/// yalnız [gir] çıkar.
class Hesap {
  /// `baglan` verilen jetonla konuşan sunucuyu açar. `icloud` yalnız
  /// iPhone'da vardır. `silindi`, görevler telefondan silinince çağrılır.
  /// `kur` hatırlatmaları kurar; karşı tarafa işin ulaştığı ondan sonra
  /// söylenir. `adres` yoksa bu telefona bildirim gelmez.
  new(
    this._vt, {
    required this._kasa,
    required this._kimlik,
    required this._baglan,
    required this._drive,
    required this._icloud,
    required this._telefonAdi,
    required this._simdi,
    required this._silindi,
    required this._kur,
    this._adres,
    this._okununca,
    this._arkada = false,
  });

  final Veritabani _vt;
  final Kasa _kasa;
  final Kimlik _kimlik;
  final Sunucu Function(String? jeton) _baglan;
  final DriveAc _drive;
  final Dolap? _icloud;
  final Future<String> Function() _telefonAdi;
  final DateTime Function() _simdi;
  final Future<void> Function() _silindi;
  final Future<bool> Function() _kur;
  final BildirimAdresi? _adres;

  /// Her şey okununca çalışır; gönderilecek yeni iş çıkardıysa `true`.
  final Future<bool> Function()? _okununca;

  /// Ekransız uyanan Mim: açık Mim'de süren girişi yarıda kalmış sanıp
  /// temizlemez.
  final bool _arkada;

  /// Aynı veritabanını açan öbür Mim'den ayırır: [kilitliyken].
  final String _sahip = const Uuid().v4();

  /// Açık oturum. [_bakildi] olana kadar bilinmez.
  _Oturum? _acik;
  var _bakildi = false;
  Future<void>? _acilis;

  /// Birleşme sorusunun yanıtını bekleyen giriş.
  _Giris? _soru;

  /// Bulunamayan anahtar kendiliğinden aranacak mı: Mim açılınca bir kez,
  /// ulaşılamadıysa yeniden.
  var _aranacak = true;

  /// Anahtar ararken sunucunun istediği bekleme.
  final _aramaBeklemesi = Bekleme();

  var _anahtarYerinde = true;

  /// Anahtar, son bakıldığında durması gereken yerlerde miydi; değilse
  /// [anahtariKoru] yeniden denenir.
  bool get anahtarYerinde => _anahtarYerinde;

  Etkinlik _etkinlik = const Duruyor();
  final _haber = StreamController<void>.broadcast();
  final _acilan = StreamController<void>.broadcast();

  /// Hesaptaki telefonlar; sunucudan son öğrenildiği gibi.
  var _cihazlar = const <String, CihazOzeti>{};

  Future<void> _sira = Future.value();

  // --- Eşitleme ---

  /// Girilince ve yeni anahtara geçilince haber verir: eşitlenecek her şey
  /// vardır.
  Stream<void> get oturumAcildi => _acilan.stream;

  /// Bu telefonda hesaba gitmemiş bir şey var mı; girilmediyse yoktur.
  Future<bool> gonderilecekVar() async {
    try {
      return await (await _oturumVarsa())?.birlestirici?.gonderilecekVar() ??
          false;
    } on HesapDegisti {
      return false;
    }
  }

  /// Eşitler; girilmediyse bir şey yapmaz. Anahtarın değiştiği bu sırada
  /// öğrenilirse yenisi bir kez, pencere açmadan aranır. O an ulaşılamadıysa
  /// sonraki eşitlemede yeniden denenir.
  Future<EsitlemeSonu> esitle() async {
    var son = await _esitle();
    if (son is Bitti && (await _okununca?.call() ?? false)) {
      son = await _esitle();
    }
    if (son is Bitti) {
      await adresiBildir();
    } else if (await _durum() == HesapDurumu.cikarildi) {
      if (_acik case final o? when !o.birakildi) {
        o.birakildi = true;
        await _adresiBirak();
      }
    }
    return son;
  }

  /// Bu telefonun bildirim adresini ve haber isteyip istemediğini, son
  /// söylenenden farklıysa sunucuya söyler. Olmazsa sonraki eşitlemede yeniden
  /// denenir.
  Future<void> adresiBildir() async {
    final oturum = await _oturumVarsa();
    final adres = _adres;
    if (oturum == null || adres == null) return;
    try {
      // Açılamayacak bildirim istenmez.
      await _eklentiyeBirak(oturum, adres);
      final haber = await AyarDeposu(_vt).acik(Ayar.haberler);
      final yeni = (await adres.al(), haber);
      if (oturum.adres == yeni || _acik != oturum) return;
      await oturum.sunucu.bildirimAdresi(yeni.$1, haber: haber);
      oturum.adres = yeni;
    } on Exception {
      // Bildirimsiz de eşitlenir.
    }
  }

  /// Bildirimlerin nasıl görüneceğini söyleyen ayar değişti; internet
  /// gerekmez. Olmazsa sonraki eşitlemede yeniden denenir.
  Future<void> eklentiyiYenile() async {
    final oturum = await _oturumVarsa();
    final adres = _adres;
    if (oturum == null || adres == null) return;
    if (await _durum() == HesapDurumu.cikarildi) return;
    try {
      await _eklentiyeBirak(oturum, adres);
    } on Exception {
      // Haberler eski ayarla görünür.
    }
  }

  Future<void> _eklentiyeBirak(_Oturum oturum, BildirimAdresi adres) async {
    final b = oturum.birlestirici;
    final o = await b?.ortaklik();
    final acik = b != null && o?.alan != null && await b.ortagiAc();
    final ayarlar = AyarDeposu(_vt);
    final yeni = !acik
        ? null
        : (
            jeton: oturum.kasa.jeton,
            alan: o!.alan!,
            nesil: o.nesil!,
            anahtar: b.ortakSifreleme!.bildirimAnahtari,
            karsiAd: o.karsiAd,
            gizli: await ayarlar.acik(Ayar.adiGizle),
            odakta: await ayarlar.acik(Ayar.odaktaGoster),
          );
    if (oturum.eklenti case (final son,) when son == yeni) return;
    if (_acik != oturum) return;
    await adres.eklentiyeBirak(yeni);
    oturum.eklenti = (yeni,);
  }

  /// Sunucudan gelen bildirimi açar; girilmediyse veya açılamıyorsa `null`.
  Future<GelenHaber?> haberAc(Map<String, String> gelen) async =>
      await (await _oturumVarsa())?.birlestirici?.haberAc(gelen);

  Future<void> _adresiBirak() async {
    try {
      await _adres?.birak();
    } on Exception {
      // Sunucu bu telefonu zaten unuttu; kalan adrese bir şey gitmez.
    }
  }

  Future<EsitlemeSonu> _esitle() async {
    final oturum = await _oturumVarsa();
    if (oturum == null) return const Durdu();
    final once = await _satir();
    if (HesapDurumu.oku(once?.durum) != HesapDurumu.acilamadi) {
      final son = await oturum.esitleyici?.esitle() ?? const Durdu();
      final sonra = await _satir();
      if (sonra == null) return const Durdu();
      if (HesapDurumu.oku(sonra.durum) != HesapDurumu.acilamadi) {
        // Hesap başka telefonda sıfırlanmış, ilk yazan bu telefon olmuş
        // olabilir; o zaman öbürü bu anahtarı arar.
        if (sonra.nesil != once?.nesil) await anahtariKoru();
        return son;
      }
      _aranacak = true;
      try {
        // Hesaptaki kopya artık bu telefonun gönderdiği değildir.
        await oturum.birlestirici?.hepsiBeklesin();
      } on HesapDegisti {
        return const Durdu();
      }
    }
    if (!_aranacak) return const Durdu();
    if (_aramaBeklemesi.kalan(_simdi()) case final kalan?) {
      return Olmadi(bekle: kalan);
    }
    _aranacak = false;
    try {
      if (!await anahtariYenidenAra(sor: false)) return const Durdu();
    } on Object catch (h) {
      final neden = sorunu(h);
      if (neden == null) rethrow;
      if (h case Yavasla(:final sure)) _aramaBeklemesi.baslat(_simdi(), sure);
      _aranacak = const {
        GirisSorunu.baglanamadi,
        GirisSorunu.saglayici,
        GirisSorunu.telefon,
      }.contains(neden);
      return _aranacak
          ? Olmadi(bekle: _aramaBeklemesi.kalan(_simdi()))
          : const Durdu();
    }
    return await _acik?.esitleyici?.esitle() ?? const Durdu();
  }

  /// Birlikte kullanmayı değiştiren iş; hesabı değiştirenlerle üst üste binmez.
  /// Girilmediyse [StateError], hesabın anahtarı yoksa [AcilamadiHatasi] atar.
  Future<T> ortaklikta<T>(Future<T> Function(AcikHesap) is_) =>
      _sirada(() async {
        final oturum = await _gerekenOturum();
        final (b, e) = (oturum.birlestirici, oturum.esitleyici);
        if (b == null || e == null) throw const AcilamadiHatasi();
        return await _sunucuda(
          oturum,
          (s) => is_((sunucu: s, birlestirici: b, esitleyici: e)),
        );
      });

  /// Ekranların gördüğü; değiştikçe yenilenir.
  Stream<HesapBilgisi> izle() => Stream.multi((dinleyen) {
    var calisiyor = false;
    var yeniden = false;
    Future<void> bak([Object? _]) async {
      yeniden = true;
      if (calisiyor) return;
      calisiyor = true;
      try {
        while (yeniden && !dinleyen.isClosed) {
          yeniden = false;
          dinleyen.add(await _bilgi());
        }
      } on Object catch (h, iz) {
        dinleyen.addError(h, iz);
      } finally {
        calisiyor = false;
      }
    }

    final dinlenenler = [
      _haber.stream.listen(bak),
      _vt
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              _vt.hesaplar,
              _vt.degisiklikler,
              _vt.cihazlar,
            ]),
          )
          .listen(bak),
    ];
    dinleyen.onCancel = () => [for (final d in dinlenenler) d.cancel()].wait;
    unawaited(bak());
  });

  Future<HesapBilgisi> _bilgi() async {
    await _oturumVarsa();
    final h = await _satir();
    if (h == null) return const Girilmemis();
    final adlar = {
      for (final c in await _vt.select(_vt.cihazlar).get()) c.kimlik: c.ad,
    };
    final bekleyen = await Birlestirici.bekleyenSayisi(_vt).first;
    return Girilmis(
      hal: esitlemeHali(
        durum: HesapDurumu.oku(h.durum),
        sonEsitleme: h.sonEsitleme,
        bekleyen: bekleyen,
        etkinlik: _etkinlik,
      ),
      bekleyen: bekleyen,
      kopuk: h.durum != null || _etkinlik is Ulasamadi ? h.sonEsitleme : null,
      girisler: _girisleri(h),
      telefonlar: [
        for (final c in {h.cihaz, ..._cihazlar.keys, ...adlar.keys})
          (
            cihaz: c,
            ad: adlar[c],
            platform: _cihazlar[c]?.platform,
            sonEsitleme: _cihazlar[c]?.sonEsitleme,
            bu: c == h.cihaz,
          ),
      ],
    );
  }

  // --- Giriş ---

  /// Girer. Drive izni ve iCloud, sunucuda hesap açılmadan denenir; yarıda
  /// kalan girişten geriye bir şey kalmaz.
  Future<GirisSonucu> gir(Saglayici saglayici) => _giris(() async {
    await _sorudanVazgec();
    final eski = await _oturum();
    if (eski != null && await _durum() != HesapDurumu.cikarildi) {
      throw StateError('Zaten girilmiş');
    }
    final kapi = _baglan(null);
    final sayi = await kapi.girisBasla();
    final (String? belge, String? google) = switch (saglayici) {
      Saglayici.google => await _googlePenceresi(sayi),
      Saglayici.apple => (await _kimlik.apple(sayi), null),
    };
    if (belge == null) return const Vazgecildi();
    final dolap = google == null ? _icloud! : _drive(google, sor: false);
    await dolap.listele();

    final o = await kapi.gir(
      saglayici,
      belge: belge,
      sayi: sayi,
      platform: _icloud == null ? 'android' : 'ios',
    );
    var kasa = KasaIcerigi(
      cihaz: o.cihaz,
      jeton: o.jeton,
      googleHesabi: google,
      icloud: google == null,
    );
    try {
      // Mim burada kapanırsa kasa hesapsız kalır, açılışta boşaltılır.
      await _kasa.yaz(kasa);
      if (await _anahtarBul(dolap, o.alan.iz) case final anahtar?) {
        kasa = kasa.anahtarla(anahtar);
        await _kasa.yaz(kasa);
      }
      final giris = _Giris(saglayici, o.alan, kasa, eski);
      final gorev = o.alan.iz == null ? 0 : await _acikGorev();
      if (gorev > 0) {
        _soru = giris;
        return Birlesecek(gorev);
      }
      await _yerles(giris);
      return const Girdi();
    } on Object {
      await _geriAl(kasa, eski);
      rethrow;
    }
  });

  /// [Birlesecek] sorusuna "Birleştir" dendi.
  Future<GirisSonucu> birlestir() => _giris(() async {
    final giris = _soru ?? (throw StateError('Bekleyen giriş yok'));
    _soru = null;
    try {
      await _yerles(giris);
      return const Girdi();
    } on Object {
      await _geriAl(giris.kasa, giris.eski);
      rethrow;
    }
  });

  /// [Birlesecek] sorusundan vazgeçildi; telefon hesaptan çıkar.
  Future<void> vazgec() => _sirada(_sorudanVazgec);

  Future<void> _sorudanVazgec() async {
    final giris = _soru;
    if (giris == null) return;
    _soru = null;
    await _geriAl(giris.kasa, giris.eski);
  }

  /// Apple ile girilmiş hesaba Google'ı da bağlar ve anahtarı oraya da koyar.
  /// Anahtar konamazsa [anahtariKoru] sonra yeniden dener. Telefon hesaptan
  /// çıkarılmışsa [GirisGerekli] atar.
  Future<GirisSonucu> googleEkle() => _giris(girilmis: true, () async {
    final oturum = await _gerekenOturum();
    final sayi = await oturum.sunucu.girisBasla();
    final (belge, google) = await _googlePenceresi(sayi);
    if (belge == null) return const Vazgecildi();
    // Adres önce yazılır: yanıt kaybolursa bağlandığı sonradan öğrenilir ve
    // anahtar yine konur. Bağlanana kadar Drive'a dokunulmaz.
    final eski = oturum.kasa;
    oturum.kasa = eski.googleIle(google!);
    await _kasa.yaz(oturum.kasa);
    try {
      await _sunucuda(
        oturum,
        (s) => s.girisEkle(Saglayici.google, belge: belge, sayi: sayi),
      );
    } on SunucuHatasi catch (h) {
      if (h is! Ulasilamadi) {
        oturum.kasa = eski;
        await _kasa.yaz(eski);
      }
      rethrow;
    }
    await _girisleriYaz({..._girisleri((await _satir())!), Saglayici.google});
    await anahtariKoru();
    return const Girdi();
  });

  Future<(String?, String?)> _googlePenceresi(String sayi) async {
    final giris = await _kimlik.google(sayi);
    if (giris == null) return (null, null);
    if (await _kimlik.driveJetonu(giris.hesap, sor: true) == null) {
      throw const IzinYok();
    }
    return (giris.belge, giris.hesap);
  }

  /// Telefonu hesaba yerleştirir; telefondaki her şey gönderilecek olur.
  Future<void> _yerles(_Giris g) async {
    final oturum = await _oturumKur(g.kasa);
    // İşaretlemek anahtar istemez; o gelene kadar her şey gönderilmemiştir.
    final isaretleyen =
        oturum.birlestirici ?? await _birlestirici(g.kasa.cihaz, Uint8List(32));
    final ad = await _telefonAdi();
    await kayitIslemi(_vt, () async {
      await _hesabiBosalt();
      await _vt
          .into(_vt.hesaplar)
          .insert(
            HesaplarCompanion.insert(
              cihaz: g.kasa.cihaz,
              alan: g.alan.id,
              nesil: g.alan.nesil,
              girisler: Value(g.saglayici.name),
              durum: Value(
                g.kasa.anahtar == null ? HesapDurumu.acilamadi.name : null,
              ),
            ),
          );
      await _adYaz(g.kasa.cihaz, ad);
      await isaretleyen.hesabaYerles();
      await isaretleyen.hepsiBeklesin();
    });
    await oturum.birlestirici?.ortagiAc();
    _acikYap(oturum);
    _acilan.add(null);
  }

  /// Sunucudaki telefon kaydını siler, kasayı girişten önceki hâline getirir.
  Future<void> _geriAl(KasaIcerigi kasa, _Oturum? eski) async {
    _sunucudanCik(kasa);
    try {
      if (eski == null) {
        await _kasa.sil();
      } else {
        await _kasa.yaz(eski.kasa);
      }
    } on KasaHatasi {
      // Hesap satırıyla tutmayan kasa sonraki açılışta boşaltılır.
    }
  }

  // --- Çıkış ve silme ---

  /// Bu telefonu hesaptan çıkarır; internet gerekmez. [sil] ise görevler
  /// telefondan da silinir. Bu bir silme değildir: hesaba bildirilmez, görevler
  /// orada ve öbür telefonlarda durur. Hesap bu telefonu artık tanımıyorsa
  /// buradaki son kopya olabilir: [GirisGerekli] atar ve silmez. [bekleyen],
  /// kişinin kaybolacağını bilerek kabul ettiği gönderilmemiş kayıt sayısıdır;
  /// silinirken daha çoğu varsa [GonderilmemisVar] atar ve silmez.
  Future<void> cik({required bool sil, int bekleyen = 0}) => _sirada(() async {
    final oturum = await _oturumVarsa();
    if (sil && oturum != null) await _hesapDuruyor(oturum);
    await _ayril(silinecek: sil ? bekleyen : null);
    if (oturum != null) _sunucudanCik(oturum.kasa);
    _googledanCik();
    if (sil) await _silindi();
  });

  /// Hesaptaki kopya bu arada yenilenmişse telefondakiler orada olmayabilir;
  /// hepsi gönderilmemiş sayılır. İnternet yoksa kişisel işlerde en son
  /// bilinene güvenilir. Ortak listelere güvenilmez: karşıdaki bıraktıysa
  /// sunucudaki kopya silinmiştir, kişininki yalnız burada kalmış olabilir.
  Future<void> _hesapDuruyor(_Oturum oturum) async {
    if (await _durum() == HesapDurumu.cikarildi) throw const GirisGerekli();
    final b = oturum.birlestirici;
    final o = await b?.ortaklik();
    try {
      final ben = await _sunucuda(oturum, (s) => s.ben());
      final h = await _satir();
      if (h != null && (ben.alan.nesil != h.nesil || ben.alan.son < h.sira)) {
        await b?.hepsiBeklesin();
      }
      if (o == null ||
          ben.ortaklar.any(
            (a) =>
                a.alan.id == o.alan &&
                a.alan.nesil == o.nesil &&
                a.alan.son >= o.sira,
          )) {
        return;
      }
      // Eşitlenince ortak listeler kişisel olup hesaba gider.
      if (await oturum.esitleyici!.esitle() is Bitti) return;
    } on GirisGerekli {
      rethrow;
    } on SunucuHatasi {
      // Sorulamadı.
    }
    if (o != null) await b!.hepsiBeklesin(Yer.ortak);
  }

  /// Hesabı ve sunucudaki kopyayı siler. Görevler telefonlarda kalır. Sunucu
  /// silmeden telefonda bir şey değişmez.
  Future<void> hesapSil() => _sirada(() async {
    final oturum = await _gerekenOturum();
    final ben = await _sunucuda(oturum, (s) async {
      final ben = await s.ben();
      await s.hesapSil();
      return ben;
    });
    // Sunucudaki ortak alan da silindi; buradaki kopya kişisel olarak kalır.
    await oturum.birlestirici?.ortakligiKapat();
    await _ayril();
    final iz = ben.alan.iz ?? oturum.birlestirici?.iz;
    for (final dolap in _dolaplar(oturum.kasa, ben.girisler, sor: false)) {
      try {
        if (iz != null) await AnahtarYeri(dolap).sil(iz);
      } on AnahtarYeriHatasi {
        // Açtığı bir şey kalmadı; durması görevleri göstermez.
      }
    }
    _googledanCik();
  });

  /// Oturumu telefondan kaldırır. [silinecek] verilirse görevleri de siler;
  /// ondan çok gönderilmemiş kayıt varsa hiçbir şeye dokunmaz.
  Future<void> _ayril({int? silinecek}) async {
    int? kalan;
    await kayitIslemi(_vt, () async {
      if (silinecek != null) {
        // Aynı işlemde sayılır ki arada yazılan iş gözden kaçmasın.
        final n = await Birlestirici.bekleyenlerinSayisi(_vt);
        if (n > silinecek) {
          kalan = n;
          return;
        }
      }
      await _hesabiBosalt();
      if (silinecek == null) return;
      for (final t in <TableInfo<Table, Object?>>[
        _vt.hatirlatmalar,
        _vt.gorevEtiketleri,
        _vt.altGorevler,
        _vt.gorevler,
        _vt.etiketler,
        _vt.listeler,
        _vt.degisiklikler,
        _vt.ortakliklar,
        _vt.ortaklikKayitlari,
        _vt.kapananListeler,
        _vt.gonderilenHaller,
        _vt.ulasmalar,
      ]) {
        await _vt.delete(t).go();
      }
    });
    if (kalan case final n?) throw GonderilmemisVar(n);
    _acikYap(null);
    unawaited(_adresiBirak());
    try {
      await _kasa.sil();
    } on KasaHatasi {
      // Hesap satırı olmayan kasa sonraki açılışta boşaltılır.
    }
  }

  /// Sonraki girişte hesap yeniden seçilebilsin diye.
  void _googledanCik() => unawaited(
    _kimlik.googledanCik().catchError((_) {}, test: (h) => h is KimlikHatasi),
  );

  /// Hesaba ait satırları kaldırır; görevler ve gönderilmemiş değişiklikler
  /// durur. Başka hesaba girilebileceği için o anahtarla şifreli hiçbir şey ve
  /// o hesabın telefonları kalmaz.
  Future<void> _hesabiBosalt() async {
    for (final t in <TableInfo<Table, Object?>>[
      _vt.hesaplar,
      _vt.cihazlar,
      _vt.esitlenenler,
      _vt.yabancilar,
    ]) {
      await _vt.delete(t).go();
    }
    await (_vt.delete(
      _vt.degisiklikler,
    )..where((d) => d.tur.equals('cihaz'))).go();
    await _hazirlariBirak();
  }

  Future<void> _hazirlariBirak() => _vt
      .update(_vt.degisiklikler)
      .write(const DegisikliklerCompanion(hazir: Value(null)));

  /// İnternet yoksa kayıt orada kalır; öbür telefondan çıkarılabilir.
  void _sunucudanCik(KasaIcerigi kasa) => unawaited(
    _baglan(kasa.jeton)
        .cihazSil(kasa.cihaz)
        .catchError((_) {}, test: (h) => h is SunucuHatasi),
  );

  // --- Telefonlar ---

  /// Girişleri ve telefonları sunucudan yeniler; hesaptan çıkmış telefonların
  /// adını kaldırır.
  Future<void> tazele() async {
    final oturum = await _oturumVarsa();
    if (oturum == null) return;
    // Yeni giren telefonun adı ancak sunucuda kaydı varken gelir; bu yüzden
    // önce adlara, sonra kayıtlara bakılır.
    final once = {
      for (final c in await _vt.select(_vt.cihazlar).get()) c.kimlik,
    };
    final ben = await _sunucuda(oturum, (s) => s.ben());
    final cihazlar = {for (final c in ben.cihazlar) c.cihaz: c};
    await kayitIslemi(_vt, () async {
      // Arada çıkılmışsa yazılacak hesap da yoktur.
      if ((await _satir())?.cihaz != oturum.kasa.cihaz) return;
      _cihazlar = cihazlar;
      await _girisleriYaz(ben.girisler);
      await _adlariKaldir(
        once.difference({oturum.kasa.cihaz, ...cihazlar.keys}),
      );
    });
    _haber.add(null);
  }

  /// Öbür telefonu hesaptan çıkarır. Orada eşitleme durur, görevler kalır.
  Future<void> telefonCikar(String cihaz) => _sirada(() async {
    final oturum = await _gerekenOturum();
    try {
      await _sunucuda(oturum, (s) => s.cihazSil(cihaz));
    } on Yok {
      // Zaten çıkmış.
    }
    _cihazlar = {..._cihazlar}..remove(cihaz);
    await _adlariKaldir({cihaz});
    _haber.add(null);
  });

  Future<void> _adYaz(String cihaz, String ad) async {
    await _vt
        .into(_vt.cihazlar)
        .insertOnConflictUpdate(
          CihazlarCompanion.insert(kimlik: cihaz, ad: ad),
        );
    await _vt.batch(
      (b) => b.degisti(Yer.kisisel, 'cihaz', cihaz, ['ad'], _simdi()),
    );
  }

  Future<void> _adlariKaldir(Set<String> cihazlar) async {
    if (cihazlar.isEmpty) return;
    await kayitIslemi(_vt, () async {
      await (_vt.delete(
        _vt.cihazlar,
      )..where((c) => c.kimlik.isIn(cihazlar))).go();
      await _vt.batch((b) {
        for (final c in cihazlar) {
          b.kaldirildi(Yer.kisisel, 'cihaz', c, _simdi());
        }
      });
    });
  }

  Future<void> _girisleriYaz(Set<Saglayici> girisler) => _vt
      .update(_vt.hesaplar)
      .write(
        HesaplarCompanion(
          girisler: Value([for (final g in girisler) g.name].join(',')),
        ),
      );

  static Set<Saglayici> _girisleri(HesapKaydi h) => {
    for (final ad in h.girisler.split(',')) ?Saglayici.values.asNameMap()[ad],
  };

  // --- Anahtar ---

  /// Hesaptaki görevleri açan anahtarı yeniden arar; bulursa `true`. Yeni
  /// anahtar yalnız hesapta veri yoksa üretilir.
  Future<bool> anahtariYenidenAra({bool sor = true}) => _sirada(() async {
    final oturum = await _oturum();
    if (oturum == null) return false;
    final ben = await _sunucuda(oturum, (s) => s.ben());
    AnahtarYeriHatasi? hata;
    for (final dolap in _dolaplar(oturum.kasa, ben.girisler, sor: sor)) {
      try {
        if (await _anahtarBul(dolap, ben.alan.iz) case final anahtar?) {
          await _anahtarla(oturum, anahtar, ben.alan.nesil);
          return true;
        }
      } on AnahtarYeriHatasi catch (h) {
        hata ??= h;
      }
    }
    if (hata != null) throw hata;
    return false;
  });

  /// Sunucudaki açılamayan kopyayı siler; telefondaki görevler yeni anahtarla
  /// gider. Yeni anahtar yerine konmadan hiçbir şey silinmez. Eski anahtar bu
  /// arada geri gelmişse de silinmez, kopya onunla açılır.
  Future<void> sifirla() => _sirada(() async {
    final oturum = await _gerekenOturum();
    final ben = await _sunucuda(oturum, (s) => s.ben());
    final dolaplar = _dolaplar(oturum.kasa, ben.girisler, sor: true);
    if (dolaplar.isEmpty) throw const AnahtarYerineUlasilamadi();
    if (ben.alan.iz case final iz?) {
      for (final dolap in dolaplar) {
        if (await AnahtarYeri(dolap).bul(iz) case final duran?) {
          await _anahtarla(oturum, duran, ben.alan.nesil);
          return;
        }
      }
    }
    final anahtar = await AnahtarYeri(dolaplar.first).bulVeyaKoy(_yeniAnahtar);
    final alan = await _sunucuda(
      oturum,
      (s) => s.sifirla(ben.alan.id, nesil: ben.alan.nesil),
    );
    await _anahtarla(oturum, anahtar, alan.nesil);
  });

  /// Anahtarın Drive'da ve iCloud'da durduğuna bakar, yoksa koyar. Sessizdir:
  /// pencere açmaz, olmazsa hata vermez; [anahtarYerinde] söyler.
  Future<void> anahtariKoru() async {
    final oturum = await _oturumVarsa();
    final h = await _satir();
    final anahtar = oturum?.kasa.anahtar;
    if (oturum == null || h == null || anahtar == null) return;
    if (HesapDurumu.oku(h.durum)?.bekler ?? false) return;
    var hepsi = true;
    for (final dolap in _dolaplar(oturum.kasa, _girisleri(h), sor: false)) {
      try {
        await AnahtarYeri(dolap).koy(anahtar);
      } on AnahtarYeriHatasi {
        hepsi = false;
      }
    }
    if (_acik == oturum) _anahtarYerinde = hepsi;
  }

  static Future<Uint8List?> _anahtarBul(Dolap dolap, Uint8List? iz) =>
      iz == null
      ? AnahtarYeri(dolap).bulVeyaKoy(_yeniAnahtar)
      : AnahtarYeri(dolap).bul(iz);

  static Uint8List _yeniAnahtar() {
    final zar = Random.secure();
    return Uint8List.fromList([for (var i = 0; i < 32; i++) zar.nextInt(256)]);
  }

  /// Oturumu [anahtar]la yeniden açar: her şey sıfırdan okunur ve gönderilir.
  Future<void> _anahtarla(
    _Oturum oturum,
    Uint8List anahtar,
    String nesil,
  ) async {
    final kasa = oturum.kasa.anahtarla(anahtar);
    final yeni = await _oturumKur(kasa);
    await _kasa.yaz(kasa);
    await kayitIslemi(_vt, () async {
      await _hazirlariBirak();
      await yeni.birlestirici!.bastan(Yer.kisisel, nesil);
      await yeni.birlestirici!.hesabaYaz(
        const HesaplarCompanion(durum: Value(null)),
      );
    });
    if (oturum.birlestirici case final eski?) {
      await yeni.birlestirici!.yenidenSar(eski.sifreleme);
    }
    await yeni.birlestirici!.ortagiAc();
    _acikYap(yeni);
    _acilan.add(null);
  }

  /// Bu telefonun ulaşabildiği anahtar yerleri.
  List<Dolap> _dolaplar(
    KasaIcerigi kasa,
    Set<Saglayici> girisler, {
    required bool sor,
  }) => [
    if (girisler.contains(Saglayici.google))
      if (kasa.googleHesabi case final h?) _drive(h, sor: sor),
    if (kasa.icloud) ?_icloud,
  ];

  // --- Oturum ---

  /// Açık oturum; girilmediyse `null`. İlk seferde kasa ile `hesap` satırını
  /// karşılaştırır: telefon yedeğinden dönen Mim'de kasa, silinip yeniden
  /// kurulan iPhone'da satır yoktur. Kasa açılamıyorsa [KasaHatasi] atar ve
  /// hiçbir şeyi temizlemez.
  Future<_Oturum?> _oturum() async {
    if (!_bakildi) {
      await (_acilis ??= _bak().whenComplete(() => _acilis = null));
    }
    return _acik;
  }

  Future<_Oturum?> _oturumVarsa() async {
    try {
      return await _oturum();
    } on KasaHatasi {
      return null;
    }
  }

  Future<_Oturum> _gerekenOturum() async =>
      await _oturum() ?? (throw StateError('Girilmemiş'));

  Future<void> _bak() async {
    final h = await _satir();
    final kasa = await _kasa.oku();
    if (h?.cihaz != kasa?.cihaz) {
      if (_arkada) return;
      if (h != null) await kayitIslemi(_vt, _hesabiBosalt);
      if (kasa != null) await _kasa.sil();
      try {
        // iPhone'da Keychain, Mim silinince boşalmaz.
        await _adres?.eklentiyeBirak(null);
      } on Exception {
        // Sonraki girişte üstüne yazılır.
      }
    } else if (h != null && kasa != null) {
      final oturum = await _oturumKur(kasa);
      final ad = await _telefonAdi();
      final duran = await (_vt.select(
        _vt.cihazlar,
      )..where((c) => c.kimlik.equals(kasa.cihaz))).getSingleOrNull();
      if (duran?.ad != ad) {
        await kayitIslemi(_vt, () => _adYaz(kasa.cihaz, ad));
      }
      _acikYap(oturum);
    }
    _bakildi = true;
  }

  Future<_Oturum> _oturumKur(KasaIcerigi kasa) async {
    final sunucu = _baglan(kasa.jeton);
    final anahtar = kasa.anahtar;
    if (anahtar == null) return _Oturum(sunucu, kasa);
    final birlestirici = await _birlestirici(kasa.cihaz, anahtar);
    return _Oturum(
      sunucu,
      kasa,
      birlestirici: birlestirici,
      esitleyici: Esitleyici(
        sunucu,
        birlestirici,
        simdi: _simdi,
        kilitle: _kilitle,
        kur: _kur,
      ),
    );
  }

  Future<T> _kilitle<T>(Future<T> Function() is_) =>
      kilitliyken(_vt, 'esitleme', sahip: _sahip, simdi: _simdi, is_: is_);

  Future<Birlestirici> _birlestirici(String cihaz, Uint8List anahtar) async =>
      Birlestirici(
        _vt,
        await Sifreleme.kur(anahtar),
        cihaz: cihaz,
        simdi: _simdi,
      );

  void _acikYap(_Oturum? yeni) {
    _acik = yeni;
    if (yeni == null) {
      _cihazlar = const {};
      _aranacak = true;
      _anahtarYerinde = true;
    }
    _etkinligeBak();
    yeni?.esitleyici?.etkinlik.addListener(() {
      if (_acik == yeni) _etkinligeBak();
    });
  }

  void _etkinligeBak() {
    _etkinlik = _acik?.esitleyici?.etkinlik.value ?? const Duruyor();
    _haber.add(null);
  }

  Future<HesapKaydi?> _satir() => _vt.select(_vt.hesaplar).getSingleOrNull();

  Future<HesapDurumu?> _durum() async =>
      HesapDurumu.oku((await _satir())?.durum);

  /// Yedek özetindeki gibi: bitmemiş ve çöpte olmayan görevler.
  Future<int> _acikGorev() => _vt.gorevler
      .count(where: (g) => g.tamamlanma.isNull() & g.silinme.isNull())
      .getSingle();

  /// Sunucu bu telefonu tanımıyorsa çıkarılmış demektir.
  Future<T> _sunucuda<T>(_Oturum oturum, Future<T> Function(Sunucu) is_) async {
    try {
      return await is_(oturum.sunucu);
    } on GirisGerekli {
      await (_vt.update(_vt.hesaplar)
            ..where((h) => h.cihaz.equals(oturum.kasa.cihaz)))
          .write(HesaplarCompanion(durum: Value(HesapDurumu.cikarildi.name)));
      rethrow;
    }
  }

  /// Oturumu değiştiren işler üst üste binmez.
  Future<T> _sirada<T>(Future<T> Function() is_) {
    final sonuc = _sira.then((_) => is_());
    _sira = sonuc.then((_) {}, onError: (_) {});
    return sonuc;
  }

  Future<GirisSonucu> _giris(
    Future<GirisSonucu> Function() is_, {
    bool girilmis = false,
  }) => _sirada(() async {
    try {
      return await is_();
    } on Object catch (h) {
      if (girilmis && h is GirisGerekli) rethrow;
      if (sorunu(h) case final neden?) return Girilemedi(neden);
      rethrow;
    }
  });

  /// Beklenen hataların kişiye söylenecek karşılığı; öbürleri `null`.
  static GirisSorunu? sorunu(Object hata) => switch (hata) {
    KayitKapali() => GirisSorunu.kayitKapali,
    GirisKullaniliyor() => GirisSorunu.kullaniliyor,
    Guncelle() => GirisSorunu.guncelle,
    IzinYok() => GirisSorunu.izinYok,
    IcloudKapali() => GirisSorunu.icloudKapali,
    YerDolu() => GirisSorunu.yerDolu,
    KasaHatasi() => GirisSorunu.telefon,
    SunucuHatasi() => GirisSorunu.baglanamadi,
    KimlikHatasi() || AnahtarYerineUlasilamadi() => GirisSorunu.saglayici,
    _ => null,
  };
}

/// Açık oturum; anahtar yoksa eşitleyicisi de yoktur.
class _Oturum {
  new(this.sunucu, this.kasa, {this.birlestirici, this.esitleyici});

  final Sunucu sunucu;
  KasaIcerigi kasa;
  final Birlestirici? birlestirici;
  final Esitleyici? esitleyici;

  /// Sunucuya en son söylenen bildirim adresi ve haber isteği.
  (String?, bool)? adres;

  /// iPhone eklentisine en son bırakılan.
  (EklentiBilgisi?,)? eklenti;

  /// Hesaptan çıkarıldığı görülüp adresi bırakıldı.
  bool birakildi = false;
}

/// Sunucudan alınmış, telefona daha yerleşmemiş giriş. [eski], çıkarılmış
/// telefonun önceki oturumudur.
class _Giris {
  const new(this.saglayici, this.alan, this.kasa, this.eski);

  final Saglayici saglayici;
  final Alan alan;
  final KasaIcerigi kasa;
  final _Oturum? eski;
}
