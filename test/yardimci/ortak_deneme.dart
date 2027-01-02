import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/features/yedek/data/yedek_verisi.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:uuid/uuid.dart';

import 'davet_denemesi.dart';
import 'deneme_telefonu.dart';
import 'rastgele_deneme.dart';

/// Kişilerin ortak alandaki kimlikleri.
const _uyeler = {
  's': 'a0000000-0000-4000-8000-000000000001',
  'y': 'a0000000-0000-4000-8000-000000000002',
};

/// Açık ortaklık. Telefonlar onu kişisel alandan öğrenecek; burada deneme
/// söyler.
class _Bag {
  new(this.alan, this.anahtar, this.davet, this.acan);

  final String alan;
  final Uint8List anahtar;
  final OrnekDavet davet;
  final String acan;
  bool katildi = false;

  bool uyesi(String kisi) => katildi || kisi == acan;
}

/// Telefonda bir an duran işler. İş, adının ilk sözcüğüyle tanınır: kişisele
/// dönünce kimliği değişir, adı değişmez.
typedef _An = ({
  Set<String> isler,
  Set<String> ortak,
  Set<String> ortakKimlikler,
  Set<String> copte,
  Map<String, (String, String)> altlar,

  /// Kimliğine göre her işin adı, listesi ve listesinin ortak olup olmadığı.
  Map<String, (String, String?, bool)> yerler,
});

/// Bir kişinin bir telefonu.
class _Oyuncu {
  new(this.kisi, this.t, this._zar, this._sayi);

  /// Yazdığı her adın başındaki harf: `s` veya `y`.
  final String kisi;
  final DenemeTelefonu t;
  final Random _zar;
  final _geriAlmalar = <GeriAlma>[];

  /// Denemede bir kez verilen sayı.
  final int Function() _sayi;

  T? _sec<T>(List<T> l) => l.isEmpty ? null : l[_zar.nextInt(l.length)];
  String get _listeAdi => _sec(['Ev', 'ev', 'İş', 'Yol', '${kisi}liste'])!;
  String get _etiket => '$kisi${_sec(['acil', 'market', 'Market'])}';

  /// Kimlikler her koşuda başkadır; ada göre sıralanır ki tohum yinelensin.
  Future<String?> _satir(String sorgu) async => _sec([
    for (final s in await t.vt.customSelect(sorgu).get())
      s.read<String>('kimlik'),
  ]);

  Future<String?> _acik() => _satir(
    'SELECT kimlik FROM gorev WHERE silinme IS NULL AND tamamlanma IS NULL '
    'ORDER BY ad',
  );
  Future<String?> _liste([String kosul = '1']) =>
      _satir('SELECT kimlik FROM liste WHERE $kosul ORDER BY ad, ortak');

  void _geriAlinir(GeriAlma? g) {
    if (g != null) _geriAlmalar.add(g);
  }

  Future<void> adim() async {
    final bugun = Gun.an(t.simdi());
    switch (_zar.nextInt(35)) {
      case < 8:
        final gunluk = _zar.nextInt(4) == 0;
        await t.gorevler.ekle(
          Cozum(
            ad: '${kisi}g${_sayi()}',
            tarih: gunluk ? bugun : null,
            tekrar: gunluk ? const GunlukTekrar() : null,
            liste: _zar.nextInt(4) == 0 ? null : await _liste(),
            etiketler: [if (_zar.nextBool()) _etiket],
          ),
        );
      case < 11:
        final g = await _acik();
        if (g == null) return;
        final ad = (await t.gorevler.gorev(g).first)!.ad.split(' ').first;
        await t.gorevler.guncelle(
          g,
          ad: _zar.nextBool() ? '$ad ${kisi}v${_sayi()}' : null,
          not: _zar.nextBool() ? '${kisi}n${_sayi()}' : null,
        );
      case < 14:
        final g = await _acik();
        if (g != null) _geriAlinir(await t.gorevler.tamamla(g));
      case 14:
        final g = await _satir(
          'SELECT kimlik FROM gorev WHERE tamamlanma IS NOT NULL '
          'AND silinme IS NULL ORDER BY ad',
        );
        if (g != null) _geriAlinir(await t.gorevler.yenidenAc(g));
      case 15:
        final g = await _acik();
        if (g != null) _geriAlinir(await t.gorevler.sil(g));
      case 16:
        final cop = await t.cop.cop(t.simdi()).first;
        await t.cop.bosalt([
          for (final s in cop)
            if (_zar.nextBool()) s.kimlik,
        ]);
      case 17:
        final s = _sec(await t.cop.cop(t.simdi()).first);
        if (s != null) _geriAlinir(await t.cop.geriGetir(s.kimlik));
      case 18:
        await _sec(_geriAlmalar)?.call();
      case < 21:
        final g = await _acik();
        if (g != null) await t.altlar.ekle(g, '${kisi}a${_sayi()}');
      case 21:
        final a = await _satir('SELECT kimlik FROM alt_gorev ORDER BY ad');
        if (a != null) await t.altlar.isaretle(a, tamam: _zar.nextBool());
      case < 24:
        final g = await _acik();
        if (g != null) {
          await t.gorevler.listeyeTasi(
            g,
            _zar.nextInt(3) == 0 ? null : await _liste(),
          );
        }
      case 24:
        final g = await _acik();
        if (g != null) {
          await t.gorevler.etiketle(g, [if (_zar.nextBool()) _etiket]);
        }
      case 25 || 26:
        await t.listeler.listeAc(_listeAdi, _sec(Renk.values)!);
      case 27:
        final l = await _liste();
        if (l != null) {
          await t.listeler.listeDegistir(
            l,
            ad: _listeAdi,
            renk: _sec(Renk.values)!,
          );
        }
      case 28:
        final l = await _liste();
        if (l != null) {
          final kac = await t.vt.listeler.count().getSingle();
          await t.listeler.listeTasi(l, _zar.nextInt(kac));
        }
      case 29:
        final l = await _liste('ortak = 0');
        if (l != null) _geriAlinir(await t.listeler.listeSil(l));
      case < 33:
        final g = await _satir('$_acikOrtak ORDER BY ad');
        if (g != null) {
          await t.gorevler.yapacakSec(g, _sec<Kisi?>([null, ...Kisi.values]));
        }
      case 33:
        final g = await _satir('$_acikOrtak ORDER BY ad');
        if (g != null) await t.gorevler.aldim(g);
      case _:
        final g = await _satir('$_acikOrtak ORDER BY ad');
        final saat = GunSaati(_zar.nextInt(24), 0);
        if (g != null) await t.gorevler.guncelle(g, zaman: (bugun, saat));
    }
  }

  static const _acikOrtak =
      'SELECT kimlik FROM gorev WHERE ortak = 1 AND silinme IS NULL '
      'AND tamamlanma IS NULL';

  Future<void> paylas() async {
    final l = await _liste('ortak = 0');
    if (l != null) await t.listeler.ortakYap(l);
  }

  /// Ortak listeyi çıkarır veya siler.
  Future<void> kapat() async {
    final l = await _liste('ortak = 1');
    if (l == null) return;
    _zar.nextBool()
        ? await t.listeler.ortakliktanCikar(l, belkiBirlikte: true)
        : await t.listeler.ortakListeSil(l, belkiBirlikte: true);
  }

  YedekVerisi? _yedek;

  Future<void> yedekAl() async => _yedek = await yedekVerisiOku(t.vt);

  /// Ortak hiçbir şeye dokunmadan son yedeğe döner.
  Future<void> yedekYukle() async {
    final veri = _yedek;
    if (veri == null) return;
    Future<List<Object?>> ortaklar() async => [
      for (final tablo in ['liste', 'gorev'])
        for (final s
            in await t.vt
                .customSelect(
                  'SELECT * FROM $tablo WHERE ortak = 1 ORDER BY kimlik',
                )
                .get())
          '${s.data}',
    ];
    final once = await ortaklar();
    await yedekVerisiYaz(t.vt, veri, an: t.simdi(), butun: _zar.nextBool());
    expect(await ortaklar(), once, reason: 'yedek ortağa dokundu');
  }

  Future<_An> an() async {
    final isler = await t.vt.select(t.vt.gorevler).get();
    String ilk(GorevKaydi g) => g.ad.split(' ').first;
    final adlar = {for (final g in isler) g.kimlik: ilk(g)};
    final ortakListeler = {
      for (final l in await t.vt.select(t.vt.listeler).get())
        if (l.ortak) l.kimlik,
    };
    return (
      isler: {...adlar.values},
      ortak: {
        for (final g in isler)
          if (g.ortak) ilk(g),
      },
      ortakKimlikler: {
        for (final g in isler)
          if (g.ortak) g.kimlik,
      },
      copte: {
        for (final g in isler)
          if (g.silinme != null) ilk(g),
      },
      altlar: {
        for (final a in await t.vt.select(t.vt.altGorevler).get())
          a.ad: (adlar[a.gorev]!, a.gorev),
      },
      yerler: {
        for (final g in isler)
          g.kimlik: (ilk(g), g.liste, ortakListeler.contains(g.liste)),
      },
    );
  }

  /// Telefondaki bütün adlar ve notlar; [ortak] ise yalnız ortak kayıtların.
  Future<Set<String>> sozler({bool ortak = false}) async {
    final k = ortak ? 'WHERE g.ortak = 1' : '';
    final satirlar = await t.vt.customSelect('''
SELECT ad AS m FROM gorev g $k
UNION SELECT not_metni FROM gorev g $k
UNION SELECT a.ad FROM alt_gorev a JOIN gorev g ON g.kimlik = a.gorev $k
UNION SELECT ad FROM liste g $k
${ortak ? '' : 'UNION SELECT ad FROM etiket'}''').get();
    return {
      for (final s in satirlar) ...?s.readNullable<String>('m')?.split(' '),
    };
  }
}

/// Sefa'nın iki, Ayşe'nin bir telefonu rastgele adımlar atar; internet, yanıt
/// ve ortak alan ara ara kesilir. Hiçbir eşitleme kimsenin bırakmadığı bir işi
/// götürmemeli, paylaşılmamış hiçbir ad öbür kişiye geçmemeli, sonunda herkes
/// aynı ortak listeleri görmelidir.
Future<void> ortakDeneme(
  DenemeOrtami ortam, {
  required int tohum,
  required DateTime basla,
  required bool yedek,
  int adim = 150,
}) async {
  final zar = Random(tohum);
  var simdi = basla;
  var sayac = 0;
  final oyuncular = <_Oyuncu>[];
  for (final (i, kisi) in const ['s', 's', 'y'].indexed) {
    final t = await ortam.telefon(
      () => simdi,
      tohum * 10 + i,
      kisi: kisi,
      anahtar: kisi == 's' ? denemeAnahtari : baskaAnahtar,
    );
    addTearDown(t.kapat);
    oyuncular.add(_Oyuncu(kisi, t, Random(tohum * 100 + i), () => sayac++));
  }
  _Bag? bag;
  final gunluk = <String>[];

  /// Kişinin telefonlarında görülmüş ve kaybolmasına izin olmayan işler.
  final gorulen = {'s': <String>{}, 'y': <String>{}};
  final altGorulen = {'s': <String>{}, 'y': <String>{}};
  final birakilan = {'s': <String>{}, 'y': <String>{}};
  final altGorevi = <String, (String, String)>{};

  /// Alt görevin durduğu bütün işler; iş kişisele dönünce kimliği değişir.
  final altinIsleri = <String, Set<String>>{};

  /// Kişinin kaldırdığı seferler. Adları aynı olduğu için kimliğiyle tanınır.
  final kalkanSefer = <String>{};
  final paylasilan = <String>{};

  // Saatler yanlışken de iş kaybolmaz; tek tohumlarda saatler doğrudur.
  final saatlerDogru = tohum.isOdd;

  Future<void> ilerle(Duration sure) async {
    simdi = simdi.add(sure);
    await ortam.bakim(sure);
  }

  bool alttanMi(String kisi, String alt) =>
      birakilan[kisi]!.contains(alt) ||
      birakilan[kisi]!.contains(altGorevi[alt]!.$1) ||
      altinIsleri[alt]!.any(kalkanSefer.contains);

  Future<_An> bak(_Oyuncu o) async {
    final an = await o.an();
    gorulen[o.kisi]!.addAll(an.isler);
    altGorulen[o.kisi]!.addAll(an.altlar.keys);
    altGorevi.addAll(an.altlar);
    for (final MapEntry(key: alt, value: (_, k)) in an.altlar.entries) {
      (altinIsleri[alt] ??= {}).add(k);
    }
    paylasilan.addAll(await o.sozler(ortak: true));
    return an;
  }

  /// Kişinin kendi adımı neyi götürürse artık aranmaz.
  Future<void> adimda(
    _Oyuncu o,
    Future<void> Function() yap, {
    bool kapatma = false,
    bool yukleme = false,
  }) async {
    final once = await bak(o);
    final gitmeyen = [
      for (final s
          in await o.t.vt
              .customSelect(
                'SELECT ad FROM gorev g WHERE ortak = 1 AND EXISTS (SELECT 1 '
                'FROM degisiklik d WHERE d.ortak = 1 AND d.bekliyor = 1 '
                'AND d.kayit = g.kimlik)',
              )
              .get())
        s.read<String>('ad'),
    ];
    // Paylaşıldığı öğrenilmiş ama ortak alanı daha okunamamış işler.
    Future<Set<String>> yarida() async => {
      for (final s
          in await o.t.vt
              .customSelect(
                'SELECT g.ad FROM gorev g JOIN degisiklik d '
                'ON d.kayit = g.kimlik AND d.ortak = 0 AND d.silindi = 1 '
                'WHERE g.ortak = 0',
              )
              .get())
        s.read<String>('ad').split(' ').first,
    };
    final onceYarida = await yarida();
    await yap();
    final sonra = await bak(o);
    // Öyle bir işi değiştiren onu kendine almış olur.
    birakilan[o.kisi == 's' ? 'y' : 's']!.addAll(
      onceYarida.difference(await yarida()),
    );
    // Ortaktan çıkarılan işe öbür telefonda o sırada eklenen alt görev gelmez.
    kalkanSefer.addAll([
      for (final g in once.ortakKimlikler)
        if (!sonra.ortakKimlikler.contains(g)) g,
    ]);
    // Kişisele alınan işin kimliği değişir, sayısı değişmez.
    Map<String, int> sayilar(_An an) => {
      for (final ad in an.isler)
        ad: an.yerler.values.where((y) => y.$1 == ad).length,
    };
    final (eski, yeni) = (sayilar(once), sayilar(sonra));
    kalkanSefer.addAll([
      for (final MapEntry(key: k, value: (ad, _, _)) in once.yerler.entries)
        if (!sonra.yerler.containsKey(k) && (yeni[ad] ?? 0) < eski[ad]!) k,
    ]);
    for (final b in birakilan.values) {
      b
        ..addAll(once.isler.difference(sonra.isler))
        ..addAll(sonra.copte)
        ..addAll({...once.altlar.keys}.difference({...sonra.altlar.keys}));
    }
    if (kapatma) {
      // Listenin bu telefonda daha paylaşılmamış işi, liste silinince elle
      // listesinden çıkarılmış gibi olur; öbür telefon onu paylaştıysa karşı
      // taraftan kalkar. Sahibinde durur.
      birakilan[o.kisi == 's' ? 'y' : 's']!.addAll([
        for (final (ad, _, ortakListe) in once.yerler.values)
          if (ortakListe && !once.ortak.contains(ad)) ad,
        // Uygulama önce eşitler; internet yokken kapatılan listenin karşıya
        // hiç ulaşmamış işi sahibinde kalır.
        ...gitmeyen,
      ]);
    }
    if (!kapatma) {
      // Ortak listeden başka yere taşımak, işi öbür kişiden almaktır. Öbür
      // telefonda paylaşıldığı daha bilinmiyor olabilir.
      birakilan[o.kisi == 's' ? 'y' : 's']!.addAll([
        ...once.ortak.difference(sonra.ortak),
        for (final MapEntry(key: k, value: (ad, liste, ortak))
            in sonra.yerler.entries)
          if (!ortak && (yukleme || once.yerler.containsKey(k)))
            // Paylaşıldığı daha bilinmeyen iş yedekteki yerine döner.
            if (once.yerler[k]?.$2 != liste || !once.yerler.containsKey(k)) ad,
      ]);
    }
  }

  /// Telefon ortaklığı kişisel alandan öğrenmiş gibi.
  Future<void> bagla(_Oyuncu o) async {
    final b = bag;
    if (b == null || !b.uyesi(o.kisi)) return;
    final karsi = _uyeler[o.kisi == 's' ? 'y' : 's']!;
    final satir = await o.t.vt.select(o.t.vt.ortakliklar).getSingleOrNull();
    if (satir?.alan == null) {
      final alan = (await o.t.sunucu.ben()).ortaklar.single.alan;
      await o.t.ortakOl(
        alan,
        b.anahtar,
        uye: _uyeler[o.kisi]!,
        karsiUye: b.katildi ? karsi : null,
      );
    } else if (b.katildi) {
      await o.t.vt
          .update(o.t.vt.ortakliklar)
          .write(OrtakliklarCompanion(karsiUye: Value(karsi)));
    }
  }

  Future<bool> bagli(_Oyuncu o) async =>
      (await o.t.vt.select(o.t.vt.ortakliklar).getSingleOrNull())?.alan != null;

  Future<void> esitle(_Oyuncu o) async {
    await bagla(o);
    final once = await bak(o);
    await o.t.esitleyici.esitle();
    // Öbür telefonunda duran iş, o da eşitlenince geri gelir.
    final sonra = {
      for (final p in oyuncular)
        if (p.kisi == o.kisi) await bak(p),
    };
    final b = birakilan[o.kisi]!;
    expect(
      once.isler
          .difference({for (final an in sonra) ...an.isler})
          .difference(b),
      isEmpty,
      reason: 'eşitleme iş götürdü: ${o.kisi}\n${gunluk.join('\n')}',
    );
    expect(
      {...once.altlar.keys}
          .difference({for (final an in sonra) ...an.altlar.keys})
          .where((a) => !alttanMi(o.kisi, a)),
      isEmpty,
      reason: 'eşitleme alt görev götürdü: ${o.kisi}\n${gunluk.join('\n')}',
    );
    expect(
      {
        for (final s in await o.sozler())
          if (s.startsWith(o.kisi == 's' ? 'y' : 's')) s,
      }.difference(paylasilan),
      isEmpty,
      reason: 'paylaşılmamış ad öbür kişide\n${gunluk.join('\n')}',
    );
  }

  for (var i = 0; i < adim; i++) {
    final no = zar.nextInt(3);
    final o = oyuncular[no];
    final t = o.t;
    final ne = zar.nextInt(40);
    gunluk.add('$i: ${o.kisi}$no $ne');
    switch (ne) {
      case < 22:
        await adimda(o, o.adim);
      case < 24:
        if (await bagli(o)) await adimda(o, o.paylas);
      case 24:
        if (await bagli(o)) {
          await bagla(o);
          await adimda(o, o.kapat, kapatma: true);
        }
      case 25 || 26 || 27:
        final b = bag;
        if (b != null) {
          if (b.katildi || o.kisi == b.acan) break;
          if (await bagli(o)) break;
          try {
            await t.sunucu.davetKatil(
              b.davet.istek.no,
              kanit: b.davet.gizli.kanit,
            );
          } on DavetYok {
            break;
          }
          b.katildi = true;
          await bagla(o);
          break;
        }
        // Yeni ortaklık, eskisinin bittiği her telefonda öğrenilince kurulur.
        if ((await [for (final o in oyuncular) bagli(o)].wait).contains(true)) {
          break;
        }
        final anahtar = Uint8List.fromList([
          for (var i = 0; i < 32; i++) zar.nextInt(256),
        ]);
        final yeni = _Bag(
          const Uuid().v4(),
          anahtar,
          await ornekDavet(anahtar),
          o.kisi,
        );
        await t.sunucu.alanAc(
          yeni.alan,
          iz: (await Sifreleme.kur(anahtar, yer: Yer.ortak)).iz,
          davet: yeni.davet.istek,
        );
        bag = yeni;
        await bagla(o);
      case 28:
        // Davet süresi dolmadan katılınmadıysa da bırakılabilir.
        if (bag case final b?
            when b.uyesi(o.kisi) && (!b.katildi || zar.nextInt(3) == 0)) {
          await t.sunucu.alanSil(b.alan);
          bag = null;
        }
      case < 37:
        if (zar.nextBool()) await adimda(o, t.cop.suresiDolanlariSil);
        switch (zar.nextInt(8)) {
          case 0:
            ortam.yanitiKaybet(t);
          case 1 || 2:
            await bagla(o);
            ortam.kopar(t, zar.nextInt(14));
          case 3:
            await bagla(o);
            ortam.bozuk(t, bag?.alan);
        }
        gunluk.add('   eşitle');
        await esitle(o);
        ortam
          ..kopar(t, null)
          ..bozuk(t, null);
      case 37:
        t.saatFarki = switch (saatlerDogru ? 3 : zar.nextInt(4)) {
          0 => Duration(minutes: zar.nextInt(300)),
          1 => -Duration(minutes: zar.nextInt(300)),
          _ => Duration.zero,
        };
        if (zar.nextBool()) await o.yedekAl();
      case 38 when zar.nextBool():
        await adimda(o, o.yedekYukle, yukleme: true);
      case 38:
        if (zar.nextInt(3) == 0) {
          // 7. kuralın bilinen sınırı: silindi bilgisi kalkana kadar açılmayan
          // telefon, öbürünün görmeden kapattığı listedeki işi ayırt edemez.
          for (final p in [...oyuncular, oyuncular.first]) {
            await esitle(p);
          }
          await ilerle(const Duration(days: 100));
        }
      case _:
        if (yedek && zar.nextInt(2) == 0) {
          await ortam.yedektenDon();
        }
    }
    await ilerle(Duration(seconds: zar.nextInt(7200)));
  }

  for (final o in oyuncular) {
    o.t.saatFarki = Duration.zero;
  }
  await ilerle(const Duration(days: 1));
  gunluk.add('son');
  for (var i = 0; i < 4; i++) {
    for (final o in oyuncular) {
      await esitle(o);
    }
    await ilerle(const Duration(minutes: 1));
  }

  final [s1, s2, y] = oyuncular;
  final neden = gunluk.join('\n');
  expect(await s2.t.veri(), await s1.t.veri(), reason: 'Sefa ayrıştı\n$neden');
  if (bag?.katildi ?? false) {
    expect(
      await y.t.ortakVeri(),
      await s1.t.ortakVeri(),
      reason: 'ortak ayrıştı\n$neden',
    );
  }
  for (final o in oyuncular) {
    final t = o.t;
    expect(t.esitleyici.etkinlik.value, isA<Duruyor>());
    expect((await t.hesap()).durum, isNull);
    expect(
      [
        for (final d in await (t.vt.select(
          t.vt.degisiklikler,
        )..where((d) => d.bekliyor.equals(true))).get())
          (d.ortak, d.tur, d.alan, d.silindi, d.zaman, d.kayit),
      ],
      isEmpty,
      reason: 'bekleyen kaldı: ${o.kisi}\n$neden',
    );
    expect(await t.birlestirici.gonderilecekVar(), isFalse, reason: neden);
    // İşi çoktan kalkmış bir ek kalabilir; görünmez.
    final sifreleme = await Sifreleme.kur(
      o.kisi == 's' ? denemeAnahtari : baskaAnahtar,
    );
    final ekler = {
      for (final alan in Yer.kisisel.alanlar('ek').values)
        '${sifreleme.etiket('ek', alan)}',
    };
    expect(
      [
        for (final y in await t.vt.select(t.vt.yabancilar).get())
          if (y.ortak || !ekler.contains('${y.etiket}')) y,
      ],
      isEmpty,
      reason: neden,
    );
    if (bag == null) expect(await t.ortakVeri(), isEmpty, reason: neden);
    expect(
      (await t.sunucu.ben()).ortaklar.length,
      (bag?.uyesi(o.kisi) ?? false) ? 1 : 0,
    );

    Future<(int, int)> siralar() async {
      final ortaklar = await t.vt.select(t.vt.ortakliklar).get();
      return ((await t.hesap()).sira, ortaklar.firstOrNull?.sira ?? 0);
    }

    final once = await siralar();
    await esitle(o);
    expect(await siralar(), once, reason: 'durulmadı\n$neden');

    final an = await bak(o);
    expect(
      gorulen[o.kisi]!.difference(birakilan[o.kisi]!).difference(an.isler),
      isEmpty,
      reason: 'kimsenin silmediği iş kayboldu: ${o.kisi}\n$neden',
    );
    expect(
      altGorulen[o.kisi]!
          .difference({...an.altlar.keys})
          .where((a) => !alttanMi(o.kisi, a)),
      isEmpty,
      reason: 'duran işin alt görevi kayboldu: ${o.kisi}\n$neden',
    );

    Future<List<String>> sor(String sorgu) async => [
      for (final s in await t.vt.customSelect(sorgu).get())
        s.data.values.join(' '),
    ];
    expect(await sor('PRAGMA foreign_key_check'), isEmpty);
    expect(
      await sor(
        'SELECT seri FROM gorev WHERE seri IS NOT NULL AND tamamlanma IS NULL '
        'AND silinme IS NULL GROUP BY seri HAVING count(*) > 1',
      ),
      isEmpty,
      reason: 'seride iki açık iş\n$neden',
    );
    expect(
      await sor(
        'SELECT g.ad FROM gorev g LEFT JOIN liste l ON l.kimlik = g.liste '
        'WHERE g.ortak <> coalesce(l.ortak, 0) AND g.silinme IS NULL '
        'AND g.tamamlanma IS NULL',
      ),
      isEmpty,
      reason: 'açık iş listesine uymuyor\n$neden',
    );
    expect(
      await sor('SELECT ad FROM gorev WHERE ortak = 0 AND yapacak IS NOT NULL'),
      isEmpty,
      reason: 'kişisel işte kim yapacak\n$neden',
    );
    expect(
      await sor('SELECT gorev FROM gonderilen_hal'),
      isEmpty,
      reason: 'giden hâl saklı kaldı: ${o.kisi}\n$neden',
    );
    if (bag?.katildi ?? true) {
      expect(
        await sor('SELECT gorev FROM ulasma'),
        isEmpty,
        reason: 'ulaşan iş ulaşmadı görünüyor: ${o.kisi}\n$neden',
      );
    }
    final adlar = [
      for (final a in await sor('SELECT ortak, ad FROM liste')) kucult(a),
    ];
    expect(adlar.toSet(), hasLength(adlar.length), reason: 'aynı adlı liste');
  }
}
