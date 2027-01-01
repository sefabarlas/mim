import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/yazma/domain/cozum.dart';

import '../test/yardimci/davet_denemesi.dart';
import '../test/yardimci/deneme_telefonu.dart';
import '../test/yardimci/rastgele_deneme.dart';

/// Yanıtı yolda kaybolabilen gerçek bağlantı.
class _Baglanti extends HttpSunucu {
  new(super._adres, {super.jeton});

  bool kaybolsun = false;

  @override
  Future<Yazma> yaz(
    String alan, {
    required String nesil,
    required Uint8List iz,
    required int sonra,
    required List<SunucuDegeri> canlandir,
    required List<SunucuDegeri> degerler,
  }) async {
    final y = await super.yaz(
      alan,
      nesil: nesil,
      iz: iz,
      sonra: sonra,
      canlandir: canlandir,
      degerler: degerler,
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

  Future<Oturum> _gir() async {
    final kapi = _baglan();
    final sayi = await kapi.girisBasla();
    return await kapi.gir(
      Saglayici.google,
      belge: await _sor('/deneme/belge', {'kim': _kisi, 'sayi': sayi}),
      sayi: sayi,
      platform: 'android',
    );
  }

  /// Kişinin hesabına bağlı yeni bir telefon.
  Future<Sunucu> baglan() async => _baglan((await _gir()).jeton);

  @override
  Future<DenemeTelefonu> telefon(DateTime Function() saat, int tohum) async {
    final oturum = await _gir();
    return await DenemeTelefonu.kur(
      oturum,
      _baglan(oturum.jeton),
      saat,
      tohum: tohum,
    );
  }

  @override
  Future<void> bakim(Duration sure) =>
      _sor('/deneme/ilerle', {'ms': '${sure.inMilliseconds}'});

  @override
  void yanitiKaybet(DenemeTelefonu t) =>
      (t.sunucu as _Baglanti).kaybolsun = true;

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
  }
}
