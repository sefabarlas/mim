import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/cop/data/cop_deposu.dart';
import 'package:mim/features/gorev/data/alt_gorev_deposu.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:uuid/uuid.dart';

import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late CopDeposu cop;

  setUp(() {
    simdi = DateTime(2026, 12, 24, 15, 5);
    vt = Veritabani(NativeDatabase.memory());
    depo = testDeposu(vt, () => simdi);
    cop = CopDeposu(vt, simdi: () => simdi, kimlikUret: () => 'yok');
  });
  tearDown(() => vt.close());

  Future<String> ekle(String ad, {Tekrar? tekrar}) async => (await depo.ekle(
    Cozum(
      ad: ad,
      tarih: tekrar == null ? null : bugun,
      saat: tekrar == null ? null : const GunSaati(9, 0),
      tekrar: tekrar,
    ),
  )).kimlik;

  /// [an]'da çöpe atılmış görev.
  Future<String> silinmis(String ad, DateTime an, {Tekrar? tekrar}) async {
    final kimlik = await ekle(ad, tekrar: tekrar);
    final asil = simdi;
    simdi = an;
    await depo.sil(kimlik);
    simdi = asil;
    return kimlik;
  }

  Future<List<(String, int)>> liste() async => [
    for (final s in await cop.cop(simdi).first) (s.ad, s.kalan),
  ];
  Future<GorevKaydi> kayit(String kimlik) => (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(kimlik))).getSingle();
  Future<List<String>> adlar() async => [
    for (final g in await vt.select(vt.gorevler).get()) g.ad,
  ];

  group('çöptekiler', () {
    test('yeni silinen üstte, kalan günüyle', () async {
      await silinmis('spor', DateTime(2026, 12, 6, 15, 5));
      await silinmis('modem', DateTime(2026, 12, 22, 15, 5));
      await ekle('duran');
      expect(await liste(), [('modem', 28), ('spor', 12)]);
    });

    test('kalan gün 30’dan 1’e iner, süresi dolan görünmez', () async {
      await silinmis('iş', simdi);
      final silinme = simdi;
      for (final (gecen, kalan) in [
        (Duration.zero, 30),
        (const Duration(minutes: 1), 30),
        (const Duration(days: 1), 29),
        (const Duration(days: 29), 1),
        (const Duration(days: 29, hours: 23, minutes: 59), 1),
      ]) {
        simdi = silinme.add(gecen);
        expect(await liste(), [('iş', kalan)], reason: '$gecen');
      }
      simdi = silinme.add(const Duration(days: 30));
      expect(await liste(), isEmpty);
    });

    test('telefonun saati geri alındıysa kalan gün 30’u geçmez', () async {
      await silinmis('iş', DateTime(2027));
      expect(await liste(), [('iş', 30)]);
    });

    test('bitmiş görev de silinince buradadır', () async {
      final k = await ekle('biten');
      await depo.tamamla(k);
      await depo.sil(k);
      expect(await liste(), [('biten', 30)]);
    });
  });

  group('geri getirme', () {
    test('görev her şeyiyle ve serisiyle döner', () async {
      final altlar = testAltDeposu(vt, () => simdi);
      final listeler = testListeDeposu(vt, () => simdi);
      final k = await ekle('ilaç', tekrar: const GunlukTekrar());
      await depo.etiketle(k, ['sağlık']);
      await altlar.ekle(k, 'su al');
      final once = await kayit(k);
      await depo.sil(k);
      expect(await listeler.etiketler().first, hasLength(1));

      expect(await cop.geriGetir(k), isNotNull);
      expect(await kayit(k), once);
      final g = (await depo.gorev(k).first)!;
      expect(g.altGorevler.single.ad, 'su al');
      expect(g.etiketler.single.ad, 'sağlık');
      expect(g.tekrar, const GunlukTekrar());
      expect(await liste(), isEmpty);
    });

    test('geri alınca aynı silinme anıyla çöpe döner', () async {
      final k = await silinmis('modem', DateTime(2026, 12, 10, 8));
      final once = await kayit(k);
      final geriAl = (await cop.geriGetir(k))!;
      await geriAl();
      expect(await kayit(k), once);
    });

    test('bu arada değiştiyse geri alma ona dokunmaz', () async {
      final k = await silinmis('modem', DateTime(2026, 12, 10, 8));
      final geriAl = (await cop.geriGetir(k))!;
      await depo.guncelle(k, ad: 'yeni modem');
      await geriAl();
      expect((await kayit(k)).silinme, isNull);
    });

    test('çöpte olmayan veya kalıcı silinmiş görevde bir şey yapmaz', () async {
      final duran = await ekle('duran');
      expect(await cop.geriGetir(duran), isNull);
      expect(await cop.geriGetir('yok'), isNull);
    });

    test('silinen tekrarlayan işin yerine başkası açılmadıysa seri sürer; '
        'tamamlanınca tek yeni sefer gelir', () async {
      final k = await ekle('ilaç', tekrar: const GunlukTekrar());
      await depo.sil(k);
      await cop.geriGetir(k);
      await depo.tamamla(k);
      final acik = [
        for (final g in await vt.select(vt.gorevler).get())
          if (g.tamamlanma == null) g,
      ];
      expect(acik, hasLength(1));
    });

    test('seride başka açık iş varsa dönen tek seferlik olur', () async {
      final eski = await ekle('ilaç', tekrar: const GunlukTekrar());
      await depo.tamamla(eski);
      final yeni = (await vt.select(vt.gorevler).get()).singleWhere(
        (g) => g.tamamlanma == null,
      );
      // Aynı serinin açık bir seferi çöpte, bir başkası ortada.
      await (vt.update(vt.gorevler)..where((g) => g.kimlik.equals(eski))).write(
        GorevlerCompanion(
          tamamlanma: const Value(null),
          silinme: Value(simdi.toUtc()),
        ),
      );

      final once = await kayit(eski);
      final geriAl = (await cop.geriGetir(eski))!;
      final donen = await kayit(eski);
      expect(
        (donen.silinme, donen.seri, donen.tekrar, donen.seriTarih),
        (null, null, null, null),
      );
      expect((donen.tarih, donen.saat), (bugun, const GunSaati(9, 0)));
      expect(await kayit(yeni.kimlik), yeni);
      // Seride tek açık iş kaldığı için bitirmek de yeniden açmak da çalışır.
      await depo.tamamla(yeni.kimlik);
      await depo.yenidenAc(yeni.kimlik);

      await geriAl();
      expect(await kayit(eski), once);
    });

    test('bitmiş görev bitmiş döner, seriye karışmaz', () async {
      final k = await ekle('ilaç', tekrar: const GunlukTekrar());
      await depo.tamamla(k);
      final once = await kayit(k);
      await depo.sil(k);
      await cop.geriGetir(k);
      expect(await kayit(k), once);
    });

    test('değişiklik kaydına yazılır', () async {
      final k = await silinmis('modem', DateTime(2026, 12, 10, 8));
      await vt.delete(vt.degisiklikler).go();
      await cop.geriGetir(k);
      final d = await vt.select(vt.degisiklikler).getSingle();
      expect(
        (d.tur, d.kayit, d.alan, d.zaman, d.silindi),
        ('gorev', k, 'silinme', simdi.millisecondsSinceEpoch, null),
      );
    });
  });

  group('kalıcı silme', () {
    /// Listesi, etiketi, alt görevleri ve hatırlatması olan görev.
    Future<String> dolu(String ad) async {
      final k = await ekle(ad, tekrar: const GunlukTekrar());
      final listeler = ListeDeposu(
        vt,
        simdi: () => simdi,
        kimlikUret: const Uuid().v7,
      );
      final liste = (await listeler.listeAc(ad, Renk.cam))!;
      await depo.listeyeTasi(k, liste.kimlik);
      await depo.etiketle(k, [ad]);
      final altlar = AltGorevDeposu(
        vt,
        simdi: () => simdi,
        kimlikUret: const Uuid().v7,
      );
      for (final alt in ['bir', 'iki']) {
        await altlar.isaretle((await altlar.ekle(k, alt))!, tamam: true);
      }
      await vt
          .into(vt.hatirlatmalar)
          .insert(
            HatirlatmalarCompanion.insert(
              bildirim: Value(k.hashCode),
              gorev: k,
              gorevAni: simdi.toUtc(),
              sira: 0,
            ),
          );
      return k;
    }

    test('görevin bütün satırları gider, yalnız silindi bilgisi kalır; '
        'başkasına dokunmaz', () async {
      final duran = await dolu('duran');
      final giden = await dolu('giden');
      final altlar = [
        for (final a in await vt.select(vt.altGorevler).get())
          if (a.gorev == giden) a.kimlik,
      ];
      await depo.sil(giden);

      Future<List<List<Object>>> kalanlar() async => [
        [
          for (final g in await vt.select(vt.gorevler).get())
            if (g.kimlik != giden) g,
        ],
        [
          for (final a in await vt.select(vt.altGorevler).get())
            if (a.gorev != giden) a,
        ],
        [
          for (final e in await vt.select(vt.gorevEtiketleri).get())
            if (e.gorev != giden) e,
        ],
        [
          for (final h in await vt.select(vt.hatirlatmalar).get())
            if (h.gorev != giden) h,
        ],
        await vt.select(vt.listeler).get(),
        await vt.select(vt.etiketler).get(),
        [
          for (final d in await vt.select(vt.degisiklikler).get())
            if (d.kayit != giden && !altlar.contains(d.kayit)) d,
        ],
      ];
      final once = await kalanlar();
      for (final parca in once) {
        expect(parca, isNotEmpty);
      }

      simdi = simdi.add(const Duration(hours: 1));
      await cop.bosalt([giden]);

      expect(await kalanlar(), once);
      expect(await adlar(), ['duran']);
      expect([
        for (final a in await vt.select(vt.altGorevler).get()) a.gorev,
      ], everyElement(duran));
      expect([
        for (final e in await vt.select(vt.gorevEtiketleri).get()) e.gorev,
      ], everyElement(duran));
      expect([
        for (final h in await vt.select(vt.hatirlatmalar).get()) h.gorev,
      ], everyElement(duran));
      expect(
        {
          for (final d in await vt.select(vt.degisiklikler).get())
            if (d.kayit == giden || altlar.contains(d.kayit))
              (d.tur, d.kayit, d.alan, d.zaman, d.silindi),
        },
        {
          for (final a in altlar)
            ('alt_gorev', a, '', simdi.millisecondsSinceEpoch, true),
          ('gorev', giden, '', simdi.millisecondsSinceEpoch, true),
        },
      );
    });

    test(
      'boşaltma yalnız verilen ve hâlâ çöpte olan görevleri siler',
      () async {
        final a = await silinmis('a', simdi);
        final b = await silinmis('b', simdi);
        // Sayfa açıkken biri geri getirildi, biri de yeni silindi.
        await silinmis('sonradan', simdi);
        await cop.geriGetir(b);
        await cop.bosalt([a, b, 'yok']);
        expect(await adlar(), ['b', 'sonradan']);
      },
    );

    test('silmenin eski “Geri al”ı kalıcı silineni getirmez', () async {
      final k = await ekle('a');
      final geriAl = (await depo.sil(k))!;
      await cop.bosalt([k]);
      await geriAl();
      expect(await adlar(), isEmpty);
    });

    test('30 günü dolan silinir, dolmayan durur', () async {
      await silinmis('dolmuş', DateTime(2026, 11, 24, 15, 5));
      await silinmis('az kalmış', DateTime(2026, 11, 24, 15, 6));
      await silinmis('yeni', DateTime(2026, 12, 23));
      await ekle('duran');
      await cop.suresiDolanlariSil();
      expect(await adlar(), ['az kalmış', 'yeni', 'duran']);
    });

    test('süresi dolan yokken hiçbir şey yazmaz', () async {
      await silinmis('yeni', DateTime(2026, 12, 23));
      final once = await vt.select(vt.degisiklikler).get();
      await cop.suresiDolanlariSil();
      expect(await vt.select(vt.degisiklikler).get(), once);
    });
  });
}
