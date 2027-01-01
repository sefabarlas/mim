import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/oncelik.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import 'deneme_telefonu.dart';

/// Denemenin sunucu tarafı; sahtesi ve gerçeği aynı adımları görür.
abstract interface class DenemeOrtami {
  /// [kisi]nin hesabına giren boş telefon.
  Future<DenemeTelefonu> telefon(
    DateTime Function() saat,
    int tohum, {
    String kisi = '',
    Uint8List? anahtar,
  });

  /// Saat [sure] ilerledi; silindi bilgilerinin bakımı yapılır.
  Future<void> bakim(Duration sure);

  /// [t]nin bir sonraki yazmasının yanıtını kaybettirir.
  void yanitiKaybet(DenemeTelefonu t);

  /// [t]nin interneti [istek] istekten sonra kesilir; boşsa geri gelir.
  void kopar(DenemeTelefonu t, int? istek);

  /// [t]nin [alan]a giden istekleri hata verir; boşsa düzelir.
  void bozuk(DenemeTelefonu t, String? alan);

  /// Sunucu yedekten döner: bütün alanlar boş ve yeni nesildedir.
  Future<void> yedektenDon();
}

/// Bir telefonun yaptığı rastgele adımlar.
class _Oyuncu {
  new(this.t, this._zar);

  final DenemeTelefonu t;
  final Random _zar;
  final _geriAlmalar = <GeriAlma>[];
  Map<String, List<Map<String, Object?>>>? _yedek;

  static const _adlar = ['Ev', 'ev', 'İş', 'iş', 'Pazar', 'ısı', 'ISI'];

  T? _sec<T>(List<T> l) => l.isEmpty ? null : l[_zar.nextInt(l.length)];
  String get _ad => _sec(_adlar)!;
  Renk get _renk => _sec(Renk.values)!;

  Future<String?> _satir(String sorgu) async => _sec([
    for (final s in await t.vt.customSelect(sorgu).get())
      s.read<String>('kimlik'),
  ]);

  Future<String?> _acik() => _satir(
    'SELECT kimlik FROM gorev WHERE silinme IS NULL AND tamamlanma IS NULL '
    'ORDER BY kimlik',
  );

  void _geriAlinir(GeriAlma? g) {
    if (g != null) _geriAlmalar.add(g);
  }

  Future<void> adim() async {
    final bugun = Gun.an(t.simdi());
    switch (_zar.nextInt(24)) {
      case < 5:
        final tekrar = _sec<Tekrar?>([
          null,
          null,
          const GunlukTekrar(),
          HaftalikTekrar(const [1, 4]),
        ]);
        final tarih = tekrar != null || _zar.nextBool()
            ? bugun.ekle(_zar.nextInt(5))
            : null;
        await t.gorevler.ekle(
          Cozum(
            ad: 'iş ${_zar.nextInt(1000)}',
            tarih: tarih,
            saat: tarih != null && _zar.nextBool()
                ? GunSaati(_zar.nextInt(24), 0)
                : null,
            tekrar: tekrar,
            oncelik: _sec(Oncelik.values)!,
            liste: await _satir('SELECT kimlik FROM liste ORDER BY kimlik'),
            etiketler: [if (_zar.nextBool()) _ad],
          ),
        );
      case < 8:
        final g = await _acik();
        if (g == null) return;
        await t.gorevler.guncelle(
          g,
          ad: _zar.nextBool() ? 'yeni ${_zar.nextInt(1000)}' : null,
          not: _zar.nextBool() ? _sec(['', 'not ${_zar.nextInt(9)}']) : null,
          zaman: _zar.nextInt(3) == 0
              ? (bugun.ekle(_zar.nextInt(9)), null)
              : null,
        );
      case < 11:
        final g = await _acik();
        if (g != null) _geriAlinir(await t.gorevler.tamamla(g));
      case 11:
        final g = await _satir(
          'SELECT kimlik FROM gorev WHERE tamamlanma IS NOT NULL '
          'AND silinme IS NULL ORDER BY kimlik',
        );
        if (g != null) _geriAlinir(await t.gorevler.yenidenAc(g));
      case 12:
        final g = await _acik();
        if (g != null) _geriAlinir(await t.gorevler.sil(g));
      case 13:
        final cop = await t.cop.cop(t.simdi()).first;
        await t.cop.bosalt([
          for (final s in cop)
            if (_zar.nextBool()) s.kimlik,
        ]);
      case 14:
        final cop = await t.cop.cop(t.simdi()).first;
        final s = _sec(cop);
        if (s != null) _geriAlinir(await t.cop.geriGetir(s.kimlik));
      case 15:
        final geri = _sec(_geriAlmalar);
        if (geri != null) await geri();
      case 16:
        await t.listeler.listeAc(_ad, _renk);
      case 17:
        final l = await _satir('SELECT kimlik FROM liste ORDER BY kimlik');
        if (l == null) return;
        if (_zar.nextBool()) {
          await t.listeler.listeDegistir(l, ad: _ad, renk: _renk);
        } else {
          _geriAlinir(await t.listeler.listeSil(l));
        }
      case 18:
        final e = await _satir('SELECT kimlik FROM etiket ORDER BY kimlik');
        if (e == null) return;
        if (_zar.nextBool()) {
          await t.listeler.etiketDegistir(e, ad: _ad, renk: _renk);
        } else {
          _geriAlinir(await t.listeler.etiketSil(e));
        }
      case 19:
        final g = await _acik();
        if (g == null) return;
        await t.gorevler.etiketle(g, [_ad, if (_zar.nextBool()) 'x']);
        await t.gorevler.listeyeTasi(
          g,
          await _satir('SELECT kimlik FROM liste ORDER BY kimlik'),
        );
      case 20:
        final g = await _acik();
        if (g != null) await t.altlar.ekle(g, 'adım ${_zar.nextInt(99)}');
      case 21:
        final a = await _satir('SELECT kimlik FROM alt_gorev ORDER BY kimlik');
        if (a == null) return;
        if (_zar.nextBool()) {
          await t.altlar.isaretle(a, tamam: _zar.nextBool());
        } else {
          _geriAlinir(await t.altlar.sil(a));
        }
      case 22:
        final g = await _acik();
        if (g == null) return;
        await t.gorevler.tekrarla(
          g,
          _zar.nextBool() ? const GunlukTekrar() : null,
        );
      case _:
        if (_yedek case final y? when _zar.nextInt(3) == 0) {
          await yedekVerisiYaz(t.vt, y, an: t.simdi(), butun: _zar.nextBool());
        } else {
          _yedek = await yedekVerisiOku(t.vt);
        }
    }
  }
}

/// Üç telefonla [adim] rastgele adım atar, sonra hepsini eşitler ve denetler.
/// Aynı [tohum] aynı adımları atar. [sifirlama] açıkken sunucudaki kopya
/// arada bir baştan başlar.
Future<void> rastgeleDeneme(
  DenemeOrtami ortam, {
  required int tohum,
  required DateTime basla,
  int adim = 150,
  bool sifirlama = false,
}) async {
  final zar = Random(tohum);
  var simdi = basla;
  final telefonlar = <DenemeTelefonu>[];
  addTearDown(() async {
    for (final t in telefonlar) {
      await t.kapat();
    }
  });
  for (var i = 0; i < 3; i++) {
    telefonlar.add(await ortam.telefon(() => simdi, tohum * 10 + i));
  }
  final oyuncular = [
    for (final (i, t) in telefonlar.indexed) _Oyuncu(t, Random(tohum * 7 + i)),
  ];

  /// Kişinin kaldırdığı işler ve alt görevler, kaldırdığı telefonla; ötekiler
  /// kaybolamaz.
  final kaldirilan = <(String, DenemeTelefonu)>{};
  final gorulen = <String>{};

  /// Bir ara kalkmış her şey; geri gelen işin alt görevleri eksik olabilir,
  /// çünkü yedekte veya geri almada yoktur.
  final birAraYok = <String>{};

  /// Görülen alt görevler ve bağlı oldukları iş.
  final altGorevler = <String, String>{};

  /// Kişinin çöpe atıp geri getirmediği işler; süresi dolunca gidebilir.
  final copte = <String>{};
  Future<Set<String>> satirlar(DenemeTelefonu t, String sorgu) async => {
    for (final s in await t.vt.customSelect(sorgu).get())
      s.read<String>('kimlik'),
  };
  Future<Set<String>> isler(DenemeTelefonu t) => satirlar(
    t,
    'SELECT kimlik FROM gorev UNION SELECT kimlik FROM alt_gorev',
  );
  Future<Set<String>> atilanlar(DenemeTelefonu t) =>
      satirlar(t, 'SELECT kimlik FROM gorev WHERE silinme IS NOT NULL');

  // Saatler yanlışken "sonra geri getirdi" bilinemez; tek tohumlarda saatler
  // doğrudur ve geri getirilen işin kalması beklenir.
  final saatlerDogru = tohum.isOdd;

  Future<void> ilerle(Duration sure) async {
    simdi = simdi.add(sure);
    await ortam.bakim(sure);
  }

  for (var i = 0; i < adim; i++) {
    final o = oyuncular[zar.nextInt(3)];
    final t = o.t;
    switch (zar.nextInt(20)) {
      case < 13:
        final once = await isler(t);
        final atilanOnce = await atilanlar(t);
        await o.adim();
        final sonra = await isler(t);
        final atilanSonra = await atilanlar(t);
        copte.addAll(atilanSonra.difference(atilanOnce));
        if (saatlerDogru) {
          copte.removeAll(
            atilanOnce.difference(atilanSonra).intersection(sonra),
          );
        }
        gorulen.addAll(sonra);
        for (final a in await t.vt.select(t.vt.altGorevler).get()) {
          altGorevler[a.kimlik] = a.gorev;
        }
        birAraYok.addAll(once.difference(sonra));
        kaldirilan.addAll([for (final k in once.difference(sonra)) (k, t)]);
        final gelenler = sonra.difference(once);
        if (gelenler.isNotEmpty) {
          // Başka telefonun daha göndermediği silme, geri getirmeyi de siler.
          final bekleyen = {
            for (final d in telefonlar)
              if (d != t)
                for (final k in await satirlar(
                  d,
                  'SELECT kayit AS kimlik FROM degisiklik '
                  'WHERE silindi = 1 AND bekliyor = 1',
                ))
                  (k, d),
          };
          kaldirilan.removeWhere(
            (k) => gelenler.contains(k.$1) && !bekleyen.contains(k),
          );
        }
      case < 18:
        // Uygulama her açılışta süresi dolanları siler.
        if (zar.nextBool()) {
          final once = await isler(t);
          await t.cop.suresiDolanlariSil();
          birAraYok.addAll(once.difference(await isler(t)));
        }
        if (zar.nextInt(4) == 0) ortam.yanitiKaybet(t);
        await t.esitleyici.esitle();
      case 18:
        final fark = zar.nextInt(4);
        t.saatFarki = switch (saatlerDogru ? 3 : fark) {
          0 => Duration(minutes: zar.nextInt(300)),
          1 => -Duration(minutes: zar.nextInt(300)),
          _ => Duration.zero,
        };
      case _:
        if (zar.nextInt(4) == 0) {
          await ilerle(const Duration(days: 100));
        } else if (sifirlama) {
          final h = await t.hesap();
          try {
            await t.sunucu.sifirla(h.alan, nesil: h.nesil);
          } on Bastan {
            // Başka telefon ondan önce sıfırlamış.
          }
        }
    }
    await ilerle(Duration(seconds: zar.nextInt(7200)));
  }

  for (final t in telefonlar) {
    t.saatFarki = Duration.zero;
  }
  await ilerle(const Duration(days: 1));
  for (var i = 0; i < 4; i++) {
    for (final t in telefonlar) {
      await t.esitleyici.esitle();
    }
    await ilerle(const Duration(minutes: 1));
  }

  final son = await telefonlar.first.veri();
  for (final t in telefonlar) {
    expect(t.esitleyici.etkinlik.value, isA<Duruyor>());
    expect((await t.hesap()).durum, isNull);
    expect(await t.veri(), son, reason: 'telefonlar ayrıştı');
    expect(await t.bekleyen(), 0, reason: 'bekleyen kaldı');
    expect(await t.vt.select(t.vt.yabancilar).get(), isEmpty);
    final once = await t.hesap();
    await t.esitleyici.esitle();
    expect((await t.hesap()).sira, once.sira, reason: 'durulmadı');
  }

  final vt = telefonlar.first.vt;
  Future<int> kac(String sorgu) async =>
      (await vt.customSelect('SELECT count(*) AS n FROM ($sorgu)').getSingle())
          .read<int>('n');
  expect(await kac('SELECT * FROM pragma_foreign_key_check'), 0);
  expect(
    await kac(
      'SELECT seri FROM gorev WHERE seri IS NOT NULL AND tamamlanma IS NULL '
      'AND silinme IS NULL GROUP BY seri HAVING count(*) > 1',
    ),
    0,
    reason: 'seride iki açık iş',
  );
  for (final tur in ['liste', 'etiket']) {
    final adlar = [
      for (final s in await vt.customSelect('SELECT ad FROM $tur').get())
        kucult(s.read('ad')),
    ];
    expect(adlar.toSet(), hasLength(adlar.length), reason: 'aynı adlı $tur');
  }
  final duran = await isler(telefonlar.first);
  final kayip = gorulen
      .difference({for (final (k, _) in kaldirilan) k})
      .difference(duran);
  expect(
    kayip.difference(copte).difference(altGorevler.keys.toSet()),
    isEmpty,
    reason: 'kimsenin silmediği iş kayboldu',
  );
  expect(
    [
      for (final k in kayip)
        if (duran.difference(birAraYok).contains(altGorevler[k])) k,
    ],
    isEmpty,
    reason: 'duran işin alt görevi kayboldu',
  );
}
