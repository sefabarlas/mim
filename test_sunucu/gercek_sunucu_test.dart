import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:uuid/uuid.dart';

import '../test/yardimci/davet_denemesi.dart';
import '../test/yardimci/deneme_telefonu.dart';
import '../test/yardimci/ortak_deneme.dart';
import '../test/yardimci/rastgele_deneme.dart';

/// Kopabilen, yanıtı yolda kaybolabilen gerçek bağlantı.
class _Baglanti extends HttpSunucu {
  new(super._adres, {super.jeton});

  bool kaybolsun = false;
  int? kalanIstek;
  String? bozukAlan;

  void _gec([String? alan]) {
    if (kalanIstek case final k?) {
      if (k == 0) throw const Ulasilamadi(internetYok: true);
      kalanIstek = k - 1;
    }
    if (alan != null && alan == bozukAlan) throw const Ulasilamadi();
  }

  @override
  Future<Ben> ben() async {
    _gec();
    return await super.ben();
  }

  @override
  Future<void> alanSil(String alan) async {
    _gec(alan);
    await super.alanSil(alan);
  }

  @override
  Future<Okuma> oku(
    String alan, {
    required String nesil,
    required int sonra,
    int tam = 0,
  }) async {
    _gec(alan);
    return await super.oku(alan, nesil: nesil, sonra: sonra, tam: tam);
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
    _gec(alan);
    final y = await super.yaz(
      alan,
      nesil: nesil,
      iz: iz,
      sonra: sonra,
      canlandir: canlandir,
      degerler: degerler,
      bildirimler: bildirimler,
    );
    if (!kaybolsun) return y;
    kaybolsun = false;
    throw const Ulasilamadi();
  }
}

/// `sunucu/test` içindeki `TelefonDenemesi`nin açtığı sunucu.
class _GercekOrtam implements DenemeOrtami {
  new(this._adres, this._kisi);

  final Uri _adres;
  final String _kisi;
  final _baglantilar = <_Baglanti>[];
  final _istemci = HttpClient();

  Future<String> _sor(String yol, Map<String, String> sorgu) async {
    final istek = await _istemci.postUrl(
      _adres.resolve(yol).replace(queryParameters: sorgu),
    );
    final yanit = await istek.close();
    final govde = await utf8.decodeStream(yanit);
    if (yanit.statusCode != 200) throw StateError('$yol: ${yanit.statusCode}');
    return govde;
  }

  _Baglanti _baglan([String? jeton]) {
    final b = _Baglanti(_adres, jeton: jeton);
    _baglantilar.add(b);
    return b;
  }

  Future<Oturum> _gir([String kim = '']) async {
    final kapi = _baglan();
    final sayi = await kapi.girisBasla();
    return await kapi.gir(
      Saglayici.google,
      belge: await _sor('/deneme/belge', {'kim': '$_kisi$kim', 'sayi': sayi}),
      sayi: sayi,
      platform: 'android',
    );
  }

  /// Kişinin hesabına bağlı yeni bir telefon.
  Future<Sunucu> baglan() async => _baglan((await _gir()).jeton);

  @override
  Future<DenemeTelefonu> telefon(
    DateTime Function() saat,
    int tohum, {
    String kisi = '',
    Uint8List? anahtar,
  }) async {
    final oturum = await _gir(kisi);
    return await DenemeTelefonu.kur(
      oturum,
      _baglan(oturum.jeton),
      saat,
      tohum: tohum,
      anahtar: anahtar,
    );
  }

  @override
  Future<void> bakim(Duration sure) =>
      _sor('/deneme/ilerle', {'ms': '${sure.inMilliseconds}'});

  @override
  void yanitiKaybet(DenemeTelefonu t) =>
      (t.sunucu as _Baglanti).kaybolsun = true;

  @override
  void kopar(DenemeTelefonu t, int? istek) => (t.sunucu as _Baglanti)
    ..kalanIstek = istek
    ..kaybolsun = false;

  @override
  void bozuk(DenemeTelefonu t, String? alan) =>
      (t.sunucu as _Baglanti).bozukAlan = alan;

  @override
  Future<void> yedektenDon() => _sor('/deneme/yedek', const {});

  /// Sunucuda [alan]a ait satır sayısı.
  Future<int> satir(String alan) async =>
      int.parse(await _sor('/deneme/satir', {'alan': alan}));

  Future<DateTime> saat() async => DateTime.fromMillisecondsSinceEpoch(
    int.parse(await _sor('/deneme/ilerle', {'ms': '0'})),
  );

  void kapat() {
    _istemci.close(force: true);
    for (final b in _baglantilar) {
      b.kapat();
    }
  }
}

/// Uygulamanın kodu gerçek sunucuya karşı. Tek başına çalışmaz:
/// `tool/esitleme-denemesi.sh` sunucuyu açıp bunu çalıştırır.
void main() {
  final cevre = Platform.environment;
  final adres = Uri.parse(cevre['MIM_DENEME_ADRES'] ?? 'http://localhost:1');

  // Test ortamı ağı taklit eder; burada gerçek bağlantı gerekir.
  setUpAll(() => HttpOverrides.global = null);

  _GercekOrtam ortam(String kisi) {
    final o = _GercekOrtam(adres, kisi);
    addTearDown(o.kapat);
    return o;
  }

  test('görev adı şifreli gider, öbür telefonda okunur', () async {
    final o = ortam('gizli');
    var simdi = await o.saat();
    final a = await o.telefon(() => simdi, 1);
    final b = await o.telefon(() => simdi, 2);
    addTearDown(a.kapat);
    addTearDown(b.kapat);
    final ad = cevre['MIM_DENEME_ADI']!;
    final g = await a.gorevler.ekle(Cozum(ad: ad, etiketler: [ad]));
    await a.gorevler.guncelle(g.kimlik, not: ad);
    await a.altlar.ekle(g.kimlik, ad);
    await a.esitle();
    simdi = simdi.add(const Duration(seconds: 1));
    await b.esitle();
    final gelen = (await b.gorevler.hepsi().first).single;
    expect((gelen.ad, gelen.not, gelen.etiketler.single.ad), (ad, ad, ad));
  });

  test('davetin kuralları sahte sunucudakiyle aynıdır', () async {
    await davetDenemesi((kisi) => ortam('davet-$kisi').baglan());
  });

  for (final bitsin in [false, true]) {
    test(
      'ortak adlar şifrelidir, ${bitsin ? 'bırakınca silinir' : 'okunur'}',
      () async {
        final o = ortam('ortak$bitsin');
        var simdi = await o.saat();
        final ad = cevre['MIM_DENEME_ADI']!;
        final a = await o.telefon(() => simdi, 1, kisi: 'a');
        final b = await o.telefon(
          () => simdi,
          2,
          kisi: 'b',
          anahtar: baskaAnahtar,
        );
        addTearDown(a.kapat);
        addTearDown(b.kapat);
        final anahtar = Sifreleme.yeniAnahtar();
        final davet = await ornekDavet(anahtar, ad: ad, liste: ad);
        final alan = await a.sunucu.alanAc(
          const Uuid().v4(),
          iz: (await Sifreleme.kur(anahtar, yer: Yer.ortak)).iz,
          davet: davet.istek,
        );
        await b.sunucu.davetKatil(davet.istek.no, kanit: davet.gizli.kanit);
        for (final t in [a, b]) {
          await t.ortakOl(alan, anahtar);
        }
        final l = (await a.listeler.listeAc(ad, Renk.cam))!.kimlik;
        await a.listeler.ortakYap(l);
        final g = await a.gorevler.ekle(Cozum(ad: ad, liste: l));
        await a.gorevler.guncelle(g.kimlik, not: ad);
        await a.altlar.ekle(g.kimlik, ad);
        await a.esitle();
        simdi = simdi.add(const Duration(seconds: 1));
        await b.esitle();
        final gelen = (await b.gorevler.hepsi().first).single;
        expect((gelen.ad, gelen.not), (ad, ad));
        expect(await o.satir(alan.id), greaterThan(10));
        if (!bitsin) return;
        await b.sunucu.alanSil(alan.id);
        expect(await o.satir(alan.id), 0);
        for (final t in [a, b]) {
          await t.esitle();
          expect(await t.ortakVeri(), isEmpty);
          expect(await t.gorevler.hepsi().first, hasLength(1));
        }
      },
    );
  }

  final ilk = int.parse(cevre['MIM_TOHUM'] ?? '1');
  final kac = int.parse(cevre['MIM_TUR'] ?? '12');
  for (var tohum = ilk; tohum < ilk + kac; tohum++) {
    final sifirlama = tohum % 4 == 0;
    test('tohum $tohum${sifirlama ? ', sıfırlamalı' : ''}', () async {
      final o = ortam('kisi$tohum');
      await rastgeleDeneme(
        o,
        tohum: tohum,
        basla: await o.saat(),
        sifirlama: sifirlama,
      );
    });
    test('ortak tohum $tohum${sifirlama ? ', yedekli' : ''}', () async {
      final o = ortam('ortak$tohum');
      await ortakDeneme(
        o,
        tohum: tohum,
        basla: await o.saat(),
        yedek: sifirlama,
      );
    });
  }
}
