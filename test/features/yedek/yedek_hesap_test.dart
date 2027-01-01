import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/app/saglayicilar.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/esitleme_hali.dart';
import 'package:mim/features/gorev/data/gorev_saglayicilari.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/hesap/data/hesap_bilgisi.dart';
import 'package:mim/features/hesap/data/hesap_saglayicilari.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/features/yedek/data/yedek_saglayicilari.dart';
import 'package:mim/features/yedek/data/yedekci.dart';
import 'package:mim/features/yedek/domain/yedek_dosyasi.dart';
import 'package:mim/shared/renk.dart';

import '../../yardimci/hesap_telefonu.dart';
import '../../yardimci/sahte_bekci_hesabi.dart';
import '../../yardimci/sahte_hesap.dart';
import '../../yardimci/sahte_sunucu.dart';
import '../../yardimci/sahte_telefon.dart';
import '../../yardimci/sahte_yedek.dart';
import '../../yardimci/uygulama.dart';

void main() {
  late DateTime simdi;
  late HesapTelefonu a;
  late HesapTelefonu b;
  late Yedekci yedekci;

  void ilerle() => simdi = simdi.add(const Duration(minutes: 1));

  Future<void> esitle(List<HesapTelefonu> telefonlar) async {
    for (final t in telefonlar) {
      await t.hesap.esitle();
      ilerle();
    }
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    simdi = DateTime(2026, 12, 28, 12);
    final sunucu = SahteSunucu(() => simdi);
    final drive = SahteDolap();
    a = HesapTelefonu(sunucu, (_) => drive, () => simdi, tohum: 1);
    b = HesapTelefonu(sunucu, (_) => drive, () => simdi, tohum: 2);
    addTearDown(a.kapat);
    addTearDown(b.kapat);
    yedekci = Yedekci(
      a.vt,
      SahteYedekKlasoru(secilir: false),
      simdi: () => simdi,
      surum: '0.9.0',
      onceEsitle: () async => await a.hesap.esitle() is Bitti,
      yuklendi: () async {},
    );
  });

  Future<YedekKaydi> yedek(YedekTuru tur) async =>
      (await yedekci.yedekler()).firstWhere((y) => y.ozet.tur == tur);

  /// Yedekte "duran" ve "silinen" var. Sonra "silinen" iki telefondan da
  /// silinmiş, b "yeni"yi yazmış ve göndermiştir.
  Future<void> hazirla() async {
    await a.ekle('duran');
    final silinen = await a.ekle('silinen');
    for (final t in [a, b]) {
      expect(await t.hesap.gir(Saglayici.google), isA<Girdi>());
    }
    await esitle([a, b]);
    await yedekci.elleAl();
    await a.kaliciSil(silinen);
    await esitle([a, b]);
    await b.ekle('yeni');
    await esitle([b]);
    expect(await b.adlar(), ['duran', 'yeni']);
    expect(await a.adlar(), ['duran']);
  }

  test('yükleme öbür telefonu da dosyadaki hâle getirir', () async {
    await hazirla();
    await yedekci.yukle(await yedekci.ac((await yedek(YedekTuru.elle)).kimlik));
    expect(await a.adlar(), ['duran', 'silinen']);
    await esitle([a, b, a]);
    expect(await b.adlar(), ['duran', 'silinen']);
    expect(await a.adlar(), ['duran', 'silinen']);
    // Öbür telefonun yazdığı, yüklemeden önce alınan yedekte durur.
    final once = await yedek(YedekTuru.yuklemeOncesi);
    expect(once.ozet.gorev, 2);
  });

  test('internet yokken de yüklenir', () async {
    await hazirla();
    a.internet(var_: false);
    await yedekci.yukle(await yedekci.ac((await yedek(YedekTuru.elle)).kimlik));
    expect(await a.adlar(), ['duran', 'silinen']);
    a.internet(var_: true);
    ilerle();
    await esitle([a, b]);
    // Bilmediği iş silinmez.
    expect(await b.adlar(), ['duran', 'silinen', 'yeni']);
  });

  test(
    'internetsiz yüklenen, sonra öğrenilen silme ve düzenlemeyi yener',
    () async {
      final silinen = await a.ekle('silinen');
      final degisen = (await a.gorevler.ekle(
        const Cozum(ad: 'değişen', etiketler: ['acil']),
      )).kimlik;
      final liste = await a.listeler.listeAc('Ev', Renk.values.first);
      await a.vt
          .into(a.vt.altGorevler)
          .insert(
            AltGorevlerCompanion.insert(
              kimlik: '0197a000-0000-7000-8000-000000000001',
              gorev: silinen,
              ad: 'alt',
              sira: 0,
            ),
          );
      for (final t in [a, b]) {
        expect(await t.hesap.gir(Saglayici.google), isA<Girdi>());
      }
      await esitle([a, b]);
      await yedekci.elleAl();
      final etiket = (await a.vt.select(a.vt.etiketler).getSingle()).kimlik;
      // Dosya ile a aynı; yalnız b başka.
      await b.kaliciSil(silinen);
      await b.gorevler.guncelle(degisen, ad: 'başka', not: 'not');
      await b.listeler.listeSil(liste!.kimlik);
      await b.listeler.etiketSil(etiket);
      await esitle([b]);
      a.internet(var_: false);
      await yedekci.yukle(
        await yedekci.ac((await yedek(YedekTuru.elle)).kimlik),
      );
      a.internet(var_: true);
      ilerle();
      await esitle([a, b, a, b]);
      for (final t in [a, b]) {
        expect(await t.adlar(), ['değişen', 'silinen']);
        expect((await t.gorevler.gorev(degisen).first)!.not, isNull);
        expect(await t.vt.select(t.vt.altGorevler).get(), hasLength(1));
        expect((await t.vt.select(t.vt.listeler).getSingle()).ad, 'Ev');
        expect((await t.vt.select(t.vt.etiketler).getSingle()).ad, 'acil');
        expect(await t.vt.select(t.vt.gorevEtiketleri).get(), hasLength(1));
      }
    },
  );

  test('eşitlendiyse yalnız değişen gider', () async {
    await hazirla();
    final baglanti = a.baglantilar.last..yazilanlar.clear();
    await yedekci.yukle(await yedekci.ac((await yedek(YedekTuru.elle)).kimlik));
    await esitle([a]);
    // "silinen" döner, "yeni" kalkar; "duran" yeniden gitmez.
    expect({
      for (final y in baglanti.yazilanlar)
        for (final v in [...y.canlandir, ...y.degerler]) '${v.kayit}',
    }, hasLength(2));
  });

  testWidgets('uygulamada eşitleme uzarsa veya bozulursa yükleme sürer', (
    tester,
  ) async {
    final vt = bellekVeritabani();
    final hesap = SahteBekciHesabi();
    final kap = ProviderContainer(
      overrides: [
        saatSaglayici.overrideWithValue(() => simdi),
        veritabaniSaglayici.overrideWithValue(vt),
        hesapSaglayici.overrideWithValue(hesap),
        ...telefonla(SahteTelefon(yedek: SahteYedekKlasoru(secilir: false))),
      ],
    );
    final yedekci = kap.read(yedekciSaglayici);
    await yedekci.elleAl();
    final dosya = await yedekci.ac((await yedekci.yedekler()).single.kimlik);

    var bitti = false;
    hesap.esitlerken = () => Completer<void>().future;
    unawaited(yedekci.yukle(dosya).then((_) => bitti = true));
    await tester.pump(const Duration(seconds: 14));
    expect((hesap.esitlemeler, bitti), (1, false));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(bitti, isTrue);
    expect(tester.takeException(), isNull);

    hesap.esitlerken = () => throw StateError('x');
    await yedekci.yukle(dosya);
    expect(hesap.esitlemeler, 2);
    expect(tester.takeException(), isNotNull);
    kap.dispose();
    await vt.close();
  });
}
