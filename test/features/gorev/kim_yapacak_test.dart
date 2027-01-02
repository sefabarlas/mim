import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/liste_deposu.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';

import '../../yardimci/ortak_veri.dart';
import '../../yardimci/uygulama.dart';

void main() {
  const bugun = Gun(2026, 12, 24);
  const verdim = Yapacak(karsiUye, YapacakHali.verildi);
  const aldi = Yapacak(karsiUye, YapacakHali.alindi);
  const banaVerdi = Yapacak(benUye, YapacakHali.verildi);
  const aldim = Yapacak(benUye, YapacakHali.alindi);
  const kendim = Yapacak(benUye, YapacakHali.kendi);

  late DateTime simdi;
  late Veritabani vt;
  late GorevDeposu depo;
  late ListeDeposu listeler;
  late String ev;
  late String is_;

  setUp(() async {
    simdi = DateTime(2026, 12, 24, 9);
    vt = bellekVeritabani();
    depo = testDeposu(vt, () => simdi);
    listeler = testListeDeposu(vt, () => simdi);
    await birlikteKur(vt);
    ev = (await listeler.listeAc('Ev', Renk.cam))!.kimlik;
    await listeler.ortakYap(ev);
    is_ = (await listeler.listeAc('İş', Renk.gok))!.kimlik;
  });
  tearDown(() => vt.close());

  Future<String> ekle({
    String ad = 'süt al',
    String? liste,
    Gun? tarih = bugun,
    GunSaati? saat = const GunSaati(18, 0),
    Tekrar? tekrar,
    Kisi? kim,
  }) async => (await depo.ekle(
    Cozum(
      ad: ad,
      liste: liste ?? ev,
      tarih: tarih,
      saat: saat,
      tekrar: tekrar,
      kim: kim,
    ),
  )).kimlik;

  Future<Yapacak?> yapacak(String k) async => (await (vt.select(
    vt.gorevler,
  )..where((g) => g.kimlik.equals(k))).getSingle()).yapacak;
  Future<void> koy(String k, Yapacak? y) =>
      (vt.update(vt.gorevler)..where((g) => g.kimlik.equals(k))).write(
        GorevlerCompanion(yapacak: Value(y)),
      );

  /// Bütün değişiklikler karşıya gitmiş gibi.
  Future<void> gonderildi() async {
    await vt
        .update(vt.degisiklikler)
        .write(const DegisikliklerCompanion(bekliyor: Value(false)));
    await vt.delete(vt.gonderilenHaller).go();
  }

  Future<Kimde?> kimde(String k) async => (await depo.gorev(k).first)!.kimde;
  Future<Map<String, IsHali?>> haller() async => {
    for (final h in await vt.select(vt.gonderilenHaller).get())
      h.gorev: h.durum == null
          ? null
          : (yapacak: h.yapacak, zaman: h.zaman, durum: h.durum!),
  };
  Future<Set<String>> bekleyen(String k) async => {
    for (final d in await vt.select(vt.degisiklikler).get())
      if (d.kayit == k && d.ortak && d.bekliyor) d.alan,
  };

  group('seçmek', () {
    test('karşıdaki, kendim ve belli değil', () async {
      final k = await ekle();
      expect(await yapacak(k), isNull);
      await gonderildi();
      await depo.yapacakSec(k, Kisi.karsi);
      expect(await yapacak(k), verdim);
      expect(await bekleyen(k), {'yapacak'});
      await depo.yapacakSec(k, Kisi.ben);
      expect(await yapacak(k), kendim);
      await depo.yapacakSec(k, null);
      expect(await yapacak(k), isNull);
    });

    test('aynısını seçmek aldığını geri almaz', () async {
      final k = await ekle();
      await koy(k, aldi);
      await gonderildi();
      await depo.yapacakSec(k, Kisi.karsi);
      expect(await yapacak(k), aldi);
      await koy(k, kendim);
      await depo.yapacakSec(k, Kisi.ben);
      expect(await yapacak(k), kendim);
      expect(await bekleyen(k), isEmpty);
    });

    test('bana verilen işte kendimi seçmek Aldım demektir', () async {
      final k = await ekle();
      await koy(k, banaVerdi);
      await depo.yapacakSec(k, Kisi.ben);
      expect(await yapacak(k), aldim);
    });

    test('yazarken seçilir', () async {
      expect(await yapacak(await ekle(kim: Kisi.karsi)), verdim);
      expect(await yapacak(await ekle(kim: Kisi.ben)), kendim);
      // Liste ortak değilse kimin yapacağı yoktur.
      expect(await yapacak(await ekle(liste: is_, kim: Kisi.karsi)), isNull);
    });

    test('kişisel işte ve karşıdaki katılmadan seçilemez', () async {
      final k = await ekle(liste: is_);
      await depo.yapacakSec(k, Kisi.ben);
      expect(await yapacak(k), isNull);
      final o = await ekle();
      await vt
          .update(vt.ortakliklar)
          .write(const OrtakliklarCompanion(karsiUye: Value('')));
      await depo.yapacakSec(o, Kisi.karsi);
      expect(await yapacak(o), isNull);
      await depo.yapacakSec(o, Kisi.ben);
      expect(await yapacak(o), isNull);
    });
  });

  group('Aldım', () {
    test('yalnız bana verilmiş işte', () async {
      final k = await ekle();
      for (final (once, sonra) in [
        (banaVerdi, aldim),
        (aldim, aldim),
        (kendim, kendim),
        (verdim, verdim),
        (null, null),
      ]) {
        await koy(k, once);
        await depo.aldim(k);
        expect(await yapacak(k), sonra, reason: '$once');
      }
    });

    test('bitmiş veya kalkmış işte bir şey yapmaz', () async {
      final k = await ekle();
      await koy(k, banaVerdi);
      await depo.tamamla(k);
      await depo.aldim(k);
      expect(await yapacak(k), banaVerdi);
      await depo.aldim('yok');
    });
  });

  group('kimde', () {
    test('satırda ne yazacağı', () async {
      final k = await ekle();
      await gonderildi();
      for (final (y, beklenen) in [
        (null, null),
        (banaVerdi, Kimde.sendeVerildi),
        (aldim, Kimde.sende),
        (kendim, Kimde.sende),
        (verdim, Kimde.onda),
        (aldi, Kimde.ondaAldi),
        (const Yapacak(karsiUye, YapacakHali.kendi), Kimde.ondaAldi),
        // Kim olduğu bilinmiyorsa belli değildir.
        (
          const Yapacak(
            'b0000000-0000-4000-8000-000000000009',
            YapacakHali.verildi,
          ),
          null,
        ),
      ]) {
        await koy(k, y);
        expect(await kimde(k), beklenen, reason: '${y?.kod}');
      }
    });

    test('gönderilmediyse ve onayı gelmediyse henüz ulaşmamıştır', () async {
      final k = await ekle(kim: Kisi.karsi);
      expect(await kimde(k), Kimde.ondaUlasmadi);
      await gonderildi();
      expect(await kimde(k), Kimde.onda);
      await vt.into(vt.ulasmalar).insert(UlasmaKaydi(gorev: k, sira: 5));
      expect(await kimde(k), Kimde.ondaUlasmadi);
      await koy(k, aldi);
      expect(await kimde(k), Kimde.ondaUlasmadi);
      await vt.delete(vt.ulasmalar).go();
      await depo.guncelle(k, ad: 'ekmek al');
      expect(await kimde(k), Kimde.ondaAldi);
      await depo.guncelle(k, zaman: (bugun, const GunSaati(19, 0)));
      expect(await kimde(k), Kimde.ondaUlasmadi);
    });

    test('ulaşınca açık ekran yenilenir', () async {
      final k = await ekle(kim: Kisi.karsi);
      await gonderildi();
      await vt.into(vt.ulasmalar).insert(UlasmaKaydi(gorev: k, sira: 5));
      final gorulen = <Kimde?>[];
      final abone = depo.gorev(k).listen((g) => gorulen.add(g!.kimde));
      addTearDown(abone.cancel);
      await pumpEventQueue();
      await vt.delete(vt.ulasmalar).go();
      await pumpEventQueue();
      expect(gorulen, [Kimde.ondaUlasmadi, Kimde.onda]);
    });
  });

  test('karşıdakindeki iş bana görünmez ve hatırlatmaz', () async {
    final onda = await ekle(ad: 'onda', kim: Kisi.karsi);
    final bende = await ekle(ad: 'bende', kim: Kisi.ben);
    final belirsiz = await ekle(ad: 'belirsiz');
    for (final k in [onda, bende, belirsiz]) {
      await gonderildi();
      final gorunur = k != onda;
      final bugunku = await depo.bugun(simdi).first;
      final adlar = {
        ?bugunku.siradaki?.kimlik,
        for (final g in bugunku.kalan) g.kimlik,
      };
      expect(adlar.contains(k), gorunur, reason: k);
      expect(
        (await depo.hatirlatilacaklar()).any((h) => h.kimlik == k),
        gorunur,
      );
      expect(
        (await depo.tarihliler(once: bugun.ekle(1))).any((g) => g.kimlik == k),
        gorunur,
      );
      expect(
        (await depo.listedekiler(ev).first).map((g) => g.kimlik),
        contains(k),
      );
      expect((await depo.hepsi().first).map((g) => g.kimlik), contains(k));
    }
    expect(await depo.acikIsler(), hasLength(2));
    for (final k in [onda, bende, belirsiz]) {
      await depo.guncelle(k, zaman: (bugun.ekle(1), null));
    }
    expect(await depo.yaklasan(bugun).first, hasLength(2));
    expect((await depo.gunOzeti(simdi).first).yarin, 2);
    for (final k in [onda, bende, belirsiz]) {
      await depo.guncelle(k, zaman: (null, null));
    }
    expect(await depo.tarihsizler().first, hasLength(2));
    for (final k in [onda, bende, belirsiz]) {
      await depo.tamamla(k);
    }
    expect((await depo.gunOzeti(simdi).first).biten, 2);
    expect(await depo.tamamlananlar().first, hasLength(3));
  });

  group('taşınırken', () {
    test('kişisele dönen işte kimin yapacağı kalkar', () async {
      final k = await ekle(kim: Kisi.karsi);
      await depo.listeyeTasi(k, is_);
      final yeni = (await depo.guncelKimlik(k))!;
      expect(yeni, isNot(k));
      expect(await yapacak(yeni), isNull);
      expect(
        (await depo.hatirlatilacaklar()).map((h) => h.kimlik),
        contains(yeni),
      );
    });

    test('ortaklıktan çıkan listede de', () async {
      final k = await ekle(kim: Kisi.karsi);
      await listeler.ortakliktanCikar(ev);
      expect(await yapacak((await depo.guncelKimlik(k))!), isNull);
    });

    test('ortağa geçen işte belli değildir', () async {
      final k = await ekle(liste: is_);
      await depo.listeyeTasi(k, ev);
      expect(await yapacak(k), isNull);
      expect(await bekleyen(k), contains('yapacak'));
    });
  });

  test('sonraki sefer aynı kişide açılır', () async {
    final k = await ekle(tekrar: const GunlukTekrar());
    await koy(k, aldim);
    final geri = await depo.tamamla(k);
    final acik = (await depo.listedekiler(ev).first).single;
    expect(acik.kimlik, isNot(k));
    expect(await yapacak(acik.kimlik), aldim);
    expect(await bekleyen(acik.kimlik), contains('yapacak'));
    await geri!();
    expect((await depo.listedekiler(ev).first).single.kimlik, k);
  });

  group('karşının bildiği hâl', () {
    const aksam = '2026-12-24 18:00';

    test('ilk değişiklikte bir kez saklanır', () async {
      final k = await ekle();
      await gonderildi();
      await depo.yapacakSec(k, Kisi.karsi);
      await depo.guncelle(k, zaman: (bugun, null));
      await depo.tamamla(k);
      expect(await haller(), {
        k: (yapacak: null, zaman: aksam, durum: IsDurumu.acik),
      });
    });

    test('haber çıkarmayan değişiklik saklanmaz', () async {
      final k = await ekle();
      await gonderildi();
      await depo.guncelle(k, ad: 'ekmek', not: 'iki tane');
      await depo.yapacakSec(k, null);
      expect(await haller(), isEmpty);
    });

    test('yeni iş hiç gitmemiştir', () async {
      final k = await ekle(kim: Kisi.karsi);
      await depo.yapacakSec(k, Kisi.ben);
      expect(await haller(), {k: null});
    });

    test('kişisel işte saklanmaz, ortağa geçince hiç gitmemiştir', () async {
      final k = await ekle(liste: is_);
      await depo.guncelle(k, zaman: (bugun, null));
      expect(await haller(), isEmpty);
      await depo.listeyeTasi(k, ev);
      expect(await haller(), {k: null});
    });

    test('ortaktan çıkan iş eski hâliyle saklanır', () async {
      final k = await ekle(kim: Kisi.karsi);
      await gonderildi();
      await depo.listeyeTasi(k, is_);
      expect(await haller(), {
        k: (yapacak: verdim, zaman: aksam, durum: IsDurumu.acik),
      });
    });

    test('tekrarın açtığı sefer ve paylaşılan liste haber çıkarmaz', () async {
      final k = await ekle(tekrar: const GunlukTekrar(), kim: Kisi.ben);
      await gonderildi();
      await depo.tamamla(k);
      expect((await haller()).keys, {k});
      await ekle(liste: is_);
      await listeler.ortakYap(is_);
      expect((await haller()).keys, {k});
    });
  });

  test('yalnız ortak alanda eşitlenir', () {
    expect(Yer.ortak.alanlar('gorev')['yapacak'], 'yapacak');
    expect(Yer.kisisel.alanlar('gorev'), isNot(contains('yapacak')));
  });
}
