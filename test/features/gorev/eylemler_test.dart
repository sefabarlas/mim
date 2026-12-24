import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

void main() {
  const dun = Gun(2026, 12, 23);
  const bugun = Gun(2026, 12, 24);
  const yarin = Gun(2026, 12, 25);

  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;

  setUp(() {
    // 24 Aralık 2026 Perşembe, 15:05.
    simdi = DateTime(2026, 12, 24, 15, 5);
    var no = 0;
    vt = Veritabani(NativeDatabase.memory());
    depo = GorevDeposu(vt, simdi: () => simdi, kimlikUret: () => 'k${++no}');
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad, {Gun? tarih, GunSaati? saat}) async =>
      (await depo.ekle(Cozum(ad: ad, tarih: tarih, saat: saat))).kimlik;

  Future<GorevKaydi> kayit(String kimlik) => (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(kimlik))).getSingle();

  Future<(String?, String?)> zaman(String kimlik) async {
    final k = await kayit(kimlik);
    return (k.tarih?.iso, k.saat?.metin);
  }

  /// Bugün ekranındaki adlar, bloktaki iş başta.
  Future<List<String>> bugunku() async {
    final l = await depo.bugun(simdi).first;
    return [
      for (final Gorev g in [?l.siradaki, ...l.kalan]) g.ad,
    ];
  }

  /// Son çağrıdan beri yazılan alanlar.
  var okunan = 0;
  setUp(() => okunan = 0);
  Future<List<String>> yeniAlanlar() async {
    final hepsi = await vt.select(vt.degisiklikler).get();
    final yeni = [for (final d in hepsi.skip(okunan)) d.alan];
    okunan = hepsi.length;
    return yeni;
  }

  group('tamamla', () {
    test('görev listeden çıkar, geri alınca aynı yerine döner', () async {
      await ekle('a', tarih: bugun);
      final b = await ekle('b', tarih: bugun);
      await ekle('c', tarih: bugun);

      final geriAl = await depo.tamamla(b);
      expect(await bugunku(), ['a', 'c']);
      expect((await kayit(b)).tamamlanma, simdi.toUtc());

      await geriAl!();
      expect(await bugunku(), ['a', 'b', 'c']);
      expect((await kayit(b)).tamamlanma, isNull);
    });

    test('ikinci kez uygulanmaz ve tek kayıt yazar', () async {
      final k = await ekle('a', tarih: bugun);
      await yeniAlanlar();

      final sonuclar = await Future.wait([depo.tamamla(k), depo.tamamla(k)]);
      expect(sonuclar.whereType<GeriAlma>(), hasLength(1));
      expect(await depo.tamamla(k), isNull);
      expect(await yeniAlanlar(), ['tamamlanma']);
    });

    test('gelen kutusundaki görev de tamamlanır', () async {
      final k = await ekle('süt');
      final geriAl = await depo.tamamla(k);
      expect(await depo.gelenKutusu().first, isEmpty);
      await geriAl!();
      expect(await depo.gelenKutusu().first, hasLength(1));
    });
  });

  group('1 saat ertele', () {
    test('görevin saatine değil şu ana eklenir', () async {
      final k = await ekle('a', tarih: bugun, saat: const GunSaati(13, 0));
      final geriAl = await depo.birSaatErtele(k);
      expect(await zaman(k), ('2026-12-24', '16:05'));
      await geriAl!();
      expect(await zaman(k), ('2026-12-24', '13:00'));
    });

    test('gece yarısını geçince ertesi güne düşer', () async {
      simdi = DateTime(2026, 12, 24, 23, 30);
      final k = await ekle('a', tarih: bugun, saat: const GunSaati(22, 0));
      await depo.birSaatErtele(k);
      expect(await zaman(k), ('2026-12-25', '00:30'));
    });

    test('saatsiz, gecikmiş ve tarihsiz görev bugün 16:05 olur', () async {
      final saatsiz = await ekle('a', tarih: bugun);
      final geciken = await ekle('b', tarih: dun);
      final tarihsiz = await ekle('c');
      for (final k in [saatsiz, geciken, tarihsiz]) {
        await depo.birSaatErtele(k);
        expect(await zaman(k), ('2026-12-24', '16:05'));
      }
    });

    test('aynı dakikada ikinci kez uygulanmaz', () async {
      final k = await ekle('a', tarih: bugun);
      expect(await depo.birSaatErtele(k), isNotNull);
      expect(await depo.birSaatErtele(k), isNull);
    });
  });

  group('yarına al', () {
    test('gecikeni bugünün ertesine taşır, saati korur', () async {
      final k = await ekle(
        'a',
        tarih: const Gun(2026, 12, 20),
        saat: const GunSaati(9, 0),
      );
      await yeniAlanlar();
      final geriAl = await depo.yarinaAl(k);
      expect(await zaman(k), ('2026-12-25', '09:00'));
      expect(await yeniAlanlar(), ['tarih']);

      await geriAl!();
      expect(await zaman(k), ('2026-12-20', '09:00'));
      expect(await yeniAlanlar(), ['tarih']);
    });

    test('tarihsiz görev yarına saatsiz yazılır, geri alınınca gelen '
        'kutusuna döner', () async {
      final k = await ekle('a');
      final geriAl = await depo.yarinaAl(k);
      expect(await zaman(k), ('2026-12-25', null));
      await geriAl!();
      expect(await zaman(k), (null, null));
      expect(await depo.gelenKutusu().first, hasLength(1));
    });

    test('zaten yarınsa uygulanmaz', () async {
      final k = await ekle('a', tarih: yarin);
      expect(await depo.yarinaAl(k), isNull);
    });
  });

  group('sil', () {
    test('kayıt durur, silinme zamanı yazılır, geri alınca döner', () async {
      final k = await ekle('a', tarih: bugun);
      final geriAl = await depo.sil(k);

      expect(await bugunku(), isEmpty);
      expect(await depo.gorev(k).first, isNull);
      expect((await kayit(k)).silinme, simdi.toUtc());
      expect(await depo.sil(k), isNull);

      await geriAl!();
      expect(await bugunku(), ['a']);
      expect(await depo.gorev(k).first, isNotNull);
    });

    test('tamamlanmış görev de silinir', () async {
      final k = await ekle('a', tarih: bugun);
      await depo.tamamla(k);
      final geriAl = await depo.sil(k);
      await geriAl!();
      expect((await kayit(k)).tamamlanma, isNotNull);
    });
  });

  test('uygun durumda olmayan göreve hiçbir şey yazılmaz', () async {
    final biten = await ekle('a', tarih: bugun);
    final silinen = await ekle('b', tarih: bugun);
    await depo.tamamla(biten);
    await depo.sil(silinen);
    await yeniAlanlar();

    for (final k in [biten, silinen, 'yok']) {
      expect(await depo.tamamla(k), isNull);
      expect(await depo.birSaatErtele(k), isNull);
      expect(await depo.yarinaAl(k), isNull);
    }
    expect(await depo.sil('yok'), isNull);
    expect(await yeniAlanlar(), isEmpty);
  });

  group('geri al', () {
    test('iki kez basılsa da bir kez uygulanır', () async {
      final k = await ekle('a', tarih: bugun);
      final geriAl = (await depo.tamamla(k))!;
      await yeniAlanlar();

      await Future.wait([geriAl(), geriAl()]);
      expect(await yeniAlanlar(), ['tamamlanma']);

      // Yeniden tamamlanan görevi eski geri al açmaz.
      await depo.tamamla(k);
      await geriAl();
      expect(await bugunku(), isEmpty);
    });

    test('arada elle değişen zamanı ezmez', () async {
      final k = await ekle('a', tarih: bugun, saat: const GunSaati(13, 0));
      final geriAl = (await depo.birSaatErtele(k))!;
      await depo.guncelle(k, zaman: (yarin, const GunSaati(9, 0)));
      await geriAl();
      expect(await zaman(k), ('2026-12-25', '09:00'));
    });

    test('arada değişen adı korur', () async {
      final k = await ekle('a', tarih: bugun);
      final geriAl = (await depo.tamamla(k))!;
      await depo.guncelle(k, ad: 'yeni ad');
      await geriAl();
      expect(await bugunku(), ['yeni ad']);
    });
  });
}
