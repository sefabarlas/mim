import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mim/features/birlikte/domain/birlikte_bilgisi.dart';
import 'package:mim/features/esitleme/data/birlestirici.dart';
import 'package:mim/features/esitleme/data/esitleyici.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/davet.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap.dart';
import 'package:uuid/uuid.dart';

/// Listeleri bir kişiyle birlikte kullanma: davet, katılma, bırakma.
///
/// Sunucu isteyen işler olmazsa [SunucuHatasi] atar. Yarıda kalan iş iz
/// bırakmaz veya sonraki eşitlemede tamamlanır.
class BirlikteHizmeti {
  /// [_adres], davet bağlantısının açılacağı sunucu.
  new(
    this._vt,
    this._hesap,
    this._listeler, {
    required this._adres,
    required this._simdi,
  });

  /// Davetin süresi; sunucudakiyle aynıdır.
  static const davetSuresi = Duration(hours: 24);

  /// Liste ortaklıktan çıkarken karşıdakinin son değişikliklerine bu kadar
  /// beklenir.
  static const _cikarken = Duration(seconds: 5);

  final Veritabani _vt;
  final Hesap _hesap;
  final ListeDeposu _listeler;
  final Uri _adres;
  final DateTime Function() _simdi;

  // --- Bilgi ---

  /// Ekranların gördüğü; değiştikçe yenilenir.
  Stream<BirlikteBilgisi> izle() => _vt
      .customSelect(
        'SELECT o.*, k.alanlar FROM (SELECT 1) '
        'LEFT JOIN ortaklik o ON EXISTS (SELECT 1 FROM hesap) '
        "LEFT JOIN ortaklik_kaydi k ON k.tur = 'ortaklik' "
        r"AND json_extract(k.alanlar, '$.alan') = coalesce(o.biten, o.alan)",
        readsFrom: {_vt.ortakliklar, _vt.ortaklikKayitlari, _vt.hesaplar},
      )
      .watchSingle()
      .map(_bilgi);

  static BirlikteBilgisi _bilgi(QueryRow s) {
    String? oku(String sutun) => s.readNullable<String>(sutun);
    final adim = switch (oku('ad')) {
      '' => null,
      final ad => ad,
    };
    final kayit = switch (oku('alanlar')) {
      final metin? => jsonDecode(metin) as Map<String, Object?>,
      null => const <String, Object?>{},
    };
    final karsiAd = oku('karsi_ad');
    if (oku('biten') != null) {
      return Yalniz(
        ayrilan: kayit['haber'] == 'bitti' ? null : karsiAd ?? '',
        adim: adim,
      );
    }
    final durum = oku('durum');
    if (oku('alan') == null || durum == 'aciliyor') return Yalniz(adim: adim);
    if (durum == 'acilamiyor') return Acilamiyor(adim: adim);
    if (oku('karsi_uye') == null) {
      if (kayit['davet'] case {'bitis': final String bitis}) {
        return DavetBekliyor(DateTime.parse(bitis).toLocal(), adim: adim);
      }
    }
    return Birlikte(
      karsiAd,
      yeni: karsiAd != null && kayit['haber'] == null,
      davetEden: kayit['davet'] != null,
      adim: adim,
    );
  }

  // --- Davet ---

  /// [liste]yi ortak yapar ve tek kişilik davet bağlantısını verir. Olmazsa
  /// liste kişisel kalır.
  Future<Uri> davetEt(String liste, {required String ad}) =>
      _hesap.ortaklikta((h) async {
        await _esitle(h);
        final baglanti = await h.esitleyici.arada(() async {
          if (await h.birlestirici.ortaklik() != null) {
            throw const ZatenBirlikte();
          }
          final anahtar = Sifreleme.yeniAnahtar();
          final alan = const Uuid().v4();
          final d = await _yeniDavet(anahtar, liste, ad);
          final iz = (await Sifreleme.kur(anahtar, yer: Yer.ortak)).iz;
          await h.birlestirici.acilisaHazirla(alan, ad: ad);
          final acilan = await _yerAcarak(
            h,
            () => h.sunucu.alanAc(alan, iz: iz, davet: d.istek),
          );
          await h.birlestirici.ortakligiKur(
            acilan,
            anahtar,
            ad: ad,
            davet: d.davet,
            ayrica: () => _listeler.ortakYap(liste),
          );
          return _baglanti(d.davet);
        });
        // Liste, bağlantı daha paylaşılmadan karşıda hazır olsun.
        await h.esitleyici.esitle();
        return baglanti;
      });

  /// Bekleyen davetin bağlantısı; süresi uzamaz. Davet yoksa `null`.
  Future<Uri?> yenidenGonder() => _hesap.ortaklikta((h) async {
    final d = await h.birlestirici.acikDavet();
    return d == null ? null : _baglanti(d);
  });

  /// Süresi dolan davetin yerine yenisi; eski bağlantı geçmez. O arada biri
  /// katıldıysa `null`.
  Future<Uri?> davetiYenile() => _hesap.ortaklikta((h) async {
    final davet = await h.esitleyici.arada(() async {
      final o = await h.birlestirici.ortaklik();
      final anahtar = await h.birlestirici.ortakAnahtar();
      if (o == null || anahtar == null) return null;
      final liste = await _ilkOrtakListe();
      final d = await _yeniDavet(anahtar, liste, o.ad ?? '');
      try {
        await h.sunucu.davetYenile(o.alan!, d.istek);
      } on Katildi {
        await h.birlestirici.katildiSay();
        return null;
      }
      await h.birlestirici.davetiDegistir(d.davet);
      return d.davet;
    });
    await h.esitleyici.esitle();
    return davet == null ? null : _baglanti(davet);
  });

  /// Daveti geri alır; ortak listeler kişisele döner. O arada biri katıldıysa
  /// hiçbir şey silinmez ve `false` döner.
  Future<bool> davetIptal() => _hesap.ortaklikta((h) async {
    final iptal = await h.esitleyici.arada(() async {
      final o = await h.birlestirici.ortaklik();
      if (o == null) return true;
      try {
        await h.sunucu.davetIptal(o.alan!);
        return true;
      } on Katildi {
        await h.birlestirici.katildiSay();
        return false;
      }
    });
    await h.esitleyici.esitle();
    return iptal;
  });

  // --- Katılma ---

  /// Davetin önizlemesi; katılmaz. Geçmeyen davet için [DavetYok], kişinin
  /// kendi daveti için [KendiDavetin] atar.
  Future<DavetOnizlemesi> davetBak(DavetBaglantisi baglanti) =>
      _hesap.ortaklikta((h) async => (await _bak(h, baglanti)).$2.onizleme);

  Future<(DavetGizlisi, ({Uint8List anahtar, DavetOnizlemesi onizleme}))> _bak(
    AcikHesap h,
    DavetBaglantisi baglanti,
  ) async {
    final gizli = await DavetGizlisi.kur(baglanti.gizli);
    final y = await h.sunucu.davetBak(baglanti.no, kanit: gizli.kanit);
    try {
      final acik = await gizli.coz(
        baglanti.no,
        sarili: y.sarili,
        onizleme: y.onizleme,
      );
      return (gizli, acik);
    } on AcilamadiHatasi {
      throw const DavetYok();
    }
  }

  /// Davete katılır; ortak listeler gelir. Yanıtı kaybolmuş katılma
  /// tamamlandıysa yeniden istemek de olmuş sayılır.
  Future<void> katil(DavetBaglantisi baglanti, {required String ad}) =>
      _hesap.ortaklikta((h) async {
        await _esitle(h);
        if (await h.birlestirici.katildiMi(baglanti.no)) return;
        await h.esitleyici.arada(() async {
          if (await h.birlestirici.ortaklik() != null) {
            throw const ZatenBirlikte();
          }
          final (_, acik) = await _bak(h, baglanti);
          Future<void> dene() async {
            await h.birlestirici.katilmayaHazirla(
              baglanti.no,
              gizli: baglanti.gizli,
              anahtar: acik.anahtar,
              ad: ad,
            );
            await h.esitleyici.yarimiTamamla();
          }

          await _yerAcarak(h, dene);
        });
        await h.esitleyici.esitle();
      });

  /// Yanıtı kaybolan katılmadan vazgeçer; internet gerekmez. Sunucuda
  /// katılınmışsa sonraki eşitlemede çıkılır. Katılma bittiyse dokunmaz.
  Future<void> katilmaktanVazgec() =>
      _hesap.ortaklikta((h) => h.birlestirici.katilmaktanVazgec());

  // --- Ortak listeler ---

  /// [liste]yi de ortak yapar; internet gerekmez. Ortaklık bu arada bittiyse
  /// [Yok] atar.
  Future<void> paylas(String liste) async {
    final o = await _vt.select(_vt.ortakliklar).getSingleOrNull();
    if (o?.nesil == null) throw const Yok();
    await _listeler.ortakYap(liste);
  }

  /// [liste]yi ortaklıktan çıkarır: iki kişide de kendi kopyası kalır. Yeni
  /// kimliğini verir.
  Future<String?> ortakliktanCikar(String liste) async => await _listeler
      .ortakliktanCikar(liste, belkiBirlikte: !await _guncelMi());

  /// Ortak [liste]yi iki kişi için de siler; işleri iki kişide de listesiz
  /// kalır.
  Future<void> listeSil(String liste) async =>
      await _listeler.ortakListeSil(liste, belkiBirlikte: !await _guncelMi());

  /// Karşıdakinin son değişiklikleri alındı mı; alınamazsa da iş yapılır ama
  /// davete katılan olmuş gibi davranılır.
  Future<bool> _guncelMi() async {
    try {
      final son = await _hesap.esitle().timeout(_cikarken);
      return son is Bitti;
    } on TimeoutException {
      return false;
    }
  }

  // --- Bırakma ---

  /// Birlikte kullanmayı bırakır. Ortak listeler iki kişide de kişisel olarak
  /// kalır, sunucudaki kopya silinir. Ortak alanın yazılanı almaması bırakmaya
  /// engel değildir.
  Future<void> birak() => _hesap.ortaklikta((h) async {
    try {
      await _esitle(h);
    } on SunucuHatasi catch (hata) {
      if (!Esitleyici.yazilamadi(hata)) rethrow;
    }
    if (await h.birlestirici.ortaklik() == null) return;
    await h.birlestirici.birakmayaHazirla();
    try {
      await _esitle(h);
    } finally {
      await h.birlestirici.birakmaktanVazgec();
    }
  });

  /// Karşı tarafta görünen adı değiştirir.
  Future<void> adDegistir(String ad) =>
      _hesap.ortaklikta((h) => h.birlestirici.adYaz(ad));

  /// "Katıldı" veya "bıraktı" haberi görüldü.
  Future<void> haberiKapat() =>
      _hesap.ortaklikta((h) => h.birlestirici.haberiKapat());

  // --- Ortak parçalar ---

  /// Eşitler; olmadıysa nedenini atar.
  static Future<void> _esitle(AcikHesap h) async {
    final son = await h.esitleyici.esitle();
    if (son is! Bitti) throw h.esitleyici.hata ?? const Ulasilamadi();
  }

  /// [is_], kişinin bitmiş veya yarım kalmış ortak alanı yüzünden olmazsa onu
  /// silip yeniden dener. Kesin olmayan işin taslağı, yanıt kaybolmuş
  /// olabilirse durur; sonraki eşitleme ona bakar.
  static Future<T> _yerAcarak<T>(AcikHesap h, Future<T> Function() is_) async {
    try {
      try {
        return await is_();
      } on ZatenBirlikte {
        if (!await _artiklariSil(h)) rethrow;
        return await is_();
      }
    } on Ulasilamadi {
      rethrow;
    } on SunucuHatasi {
      await h.birlestirici.yarimiBirak();
      rethrow;
    }
  }

  /// Kimsenin kullanmadığı ortak alanlar. İçinde biri varsa ve bitmemişse
  /// dokunmaz, `false` döner: başka telefon az önce katılmış olabilir.
  static Future<bool> _artiklariSil(AcikHesap h) async {
    for (final (:alan, :uye) in (await h.sunucu.ben()).ortaklar) {
      if (await h.birlestirici.ortaklikBittiMi(alan.id)) {
        await h.sunucu.alanSil(alan.id);
        continue;
      }
      if (uye > 1) return false;
      try {
        await h.sunucu.davetIptal(alan.id);
      } on Katildi {
        return false;
      }
    }
    return true;
  }

  Future<({DavetIstegi istek, AcikDavet davet})> _yeniDavet(
    Uint8List anahtar,
    String? liste,
    String ad,
  ) async {
    final no = const Uuid().v4();
    final gizli = await DavetGizlisi.yeni();
    final l = (await _listeler.listeler().first)
        .where((l) => l.liste.kimlik == liste)
        .firstOrNull;
    final s = await gizli.sar(no, anahtar, (
      ad: ad,
      liste: l?.liste.ad ?? '',
      renk: l?.liste.renk.name ?? '',
      sayi: l?.acik ?? 0,
    ));
    return (
      istek: (
        no: no,
        kanitOzeti: gizli.kanitOzeti,
        sarili: s.sarili,
        onizleme: s.onizleme,
      ),
      davet: (no: no, gizli: gizli.baytlar, bitis: _simdi().add(davetSuresi)),
    );
  }

  Future<String?> _ilkOrtakListe() async => (await _listeler.listeler().first)
      .where((l) => l.liste.ortak)
      .firstOrNull
      ?.liste
      .kimlik;

  Uri _baglanti(AcikDavet d) =>
      DavetBaglantisi(no: d.no, gizli: d.gizli).yaz(_adres);
}
