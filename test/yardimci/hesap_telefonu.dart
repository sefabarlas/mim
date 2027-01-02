import 'dart:math';

import 'package:mim/features/birlikte/data/birlikte_hizmeti.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/anahtar_yeri.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/kimlik.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

import 'deneme_telefonu.dart';
import 'sahte_hesap.dart';
import 'sahte_sunucu.dart';
import 'uygulama.dart';

/// Hesabı olan veya olmayan telefon: gerçek veritabanı ve `Hesap`; sunucu,
/// kasa, pencereler ve anahtarın yeri sahte.
class HesapTelefonu {
  /// `drive`, verilen Google hesabının dolabıdır; telefonlar paylaşır.
  /// [icloud] verilirse telefon iPhone'dur.
  new(
    this._sunucu,
    this._drive,
    this._saat, {
    required int tohum,
    this.icloud,
    this.ad = 'Redmi Note 15',
  }) : _zar = Random(tohum);

  final SahteSunucu _sunucu;
  final SahteDolap Function(String hesap) _drive;
  final DateTime Function() _saat;
  final Random _zar;

  /// iCloud; Android'de yoktur.
  final SahteDolap? icloud;

  /// Telefonun adı.
  String ad;

  final Veritabani vt = bellekVeritabani();
  final SahteKasa kasa = SahteKasa();
  final SahteKimlik kimlik = SahteKimlik();
  final SahteAdres adres = SahteAdres();

  /// Eşitleme hatırlatmaları kaç kez kurdurdu.
  int kurulma = 0;

  /// Hatırlatmalar kurulabiliyor mu.
  bool kurulur = true;

  /// "Bu telefondan sil" kaç kez haber verdi.
  int silindi = 0;

  /// Açılan bütün bağlantılar.
  final List<SahteBaglanti> baglantilar = [];
  SunucuHatasi? _hata;

  /// Sunucuya giden bütün istekler, sırasıyla değil.
  List<String> get istekler => [for (final b in baglantilar) ...b.istekler];

  /// Sunucunun her isteğe vereceği hata.
  void sunucuBozuk(SunucuHatasi? h) {
    _hata = h;
    for (final b in baglantilar) {
      b.hata = h;
    }
  }

  /// Telefonun interneti.
  void internet({required bool var_}) =>
      sunucuBozuk(var_ ? null : const Ulasilamadi(internetYok: true));

  /// Uygulamanın hesabı; `yenidenAc` yenisini açar.
  late Hesap hesap = _ac();

  /// Birlikte kullanma; `yenidenAc`tan sonra yenisi.
  BirlikteHizmeti get birlikte =>
      BirlikteHizmeti(vt, hesap, listeler, adres: davetAdresi, simdi: _saat);

  /// Davet bağlantısının açıldığı sunucu.
  static final Uri davetAdresi = Uri.parse('https://mim.ornek.test');

  /// Birlikte ekranlarının gördüğü.
  Future<BirlikteBilgisi> birlikteBilgisi() => birlikte.izle().first;

  /// Mim kapanıp açılmış gibi.
  Hesap yenidenAc({bool arkada = false}) => hesap = _ac(arkada: arkada);

  Hesap _ac({bool arkada = false}) => Hesap(
    vt,
    kasa: kasa,
    kimlik: kimlik,
    baglan: (jeton) {
      final b = _sunucu.baglan(jeton)..hata = _hata;
      baglantilar.add(b);
      return b;
    },
    drive: (hesap, {required sor}) =>
        _IzinliDolap(_drive(hesap), () => kimlik.driveJetonu(hesap, sor: sor)),
    icloud: icloud,
    telefonAdi: () async => ad,
    simdi: _saat,
    silindi: () async => silindi++,
    kur: () async {
      kurulma++;
      return kurulur;
    },
    adres: adres,
    okununca: () => gorevler.bekleyenleriAl(),
    arkada: arkada,
  );

  String _kimlikUret() => denemeKimligi(_saat().millisecondsSinceEpoch, _zar);

  late final GorevDeposu gorevler = GorevDeposu(
    vt,
    simdi: _saat,
    kimlikUret: _kimlikUret,
  );
  late final ListeDeposu listeler = ListeDeposu(
    vt,
    simdi: _saat,
    kimlikUret: _kimlikUret,
  );
  late final CopDeposu cop = CopDeposu(
    vt,
    simdi: _saat,
    kimlikUret: _kimlikUret,
  );

  /// [ad]lı görev ekler, kimliğini verir.
  Future<String> ekle(String ad) async =>
      (await gorevler.ekle(Cozum(ad: ad))).kimlik;

  /// Görevi çöpten de siler.
  Future<void> kaliciSil(String kimlik) async {
    await gorevler.sil(kimlik);
    await cop.bosalt([kimlik]);
  }

  /// Ad, ortak mı; [adlar]dan farkı listeleri de söylemesi.
  Future<List<(String, bool)>> listeAdlari() async => [
    for (final l in await listeler.listeler().first)
      (l.liste.ad, l.liste.ortak),
  ];

  /// Ad, ortak mı, listesinin adı.
  Future<List<(String, bool, String?)>> isler() async => [
    for (final s
        in await vt
            .customSelect(
              'SELECT g.ad, g.ortak, l.ad AS liste FROM gorev g '
              'LEFT JOIN liste l ON l.kimlik = g.liste ORDER BY g.ad, g.ortak',
            )
            .get())
      (s.read('ad'), s.read('ortak'), s.readNullable('liste')),
  ];

  /// Çöptekiler dışında bütün görevlerin adları.
  Future<List<String>> adlar() async =>
      [for (final g in await gorevler.hepsi().first) g.ad]..sort();

  /// Ekranın gördüğü.
  Future<HesapBilgisi> bilgi() => hesap.izle().first;

  /// `hesap` satırı.
  Future<HesapKaydi?> satir() => vt.select(vt.hesaplar).getSingleOrNull();

  Future<void> kapat() => vt.close();
}

/// Drive'daki gibi, izin yoksa açılmayan dolap.
class _IzinliDolap implements Dolap {
  new(this._ic, this._jeton);

  final SahteDolap _ic;
  final Future<String?> Function() _jeton;

  Future<SahteDolap> _al() async {
    try {
      if (await _jeton() == null) throw const IzinYok();
    } on KimlikHatasi {
      throw const AnahtarYerineUlasilamadi();
    }
    return _ic;
  }

  @override
  Future<List<DolapDosyasi>> listele() async => await (await _al()).listele();

  @override
  Future<List<int>?> oku(DolapDosyasi dosya) async =>
      await (await _al()).oku(dosya);

  @override
  Future<void> koy(String ad, List<int> icerik) async =>
      await (await _al()).koy(ad, icerik);

  @override
  Future<void> sil(DolapDosyasi dosya) async => await (await _al()).sil(dosya);
}
