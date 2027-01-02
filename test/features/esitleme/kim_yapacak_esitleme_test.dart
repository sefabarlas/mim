import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mim/features/esitleme/data/sunucu.dart';
import 'package:mim/features/esitleme/domain/alanlar.dart';
import 'package:mim/features/esitleme/domain/haber_icerigi.dart';
import 'package:mim/features/esitleme/domain/sifreleme.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/haber.dart';
import 'package:mim/features/gorev/domain/yapacak.dart';
import 'package:mim/features/yazma/domain/cozum.dart';
import 'package:mim/shared/renk.dart';
import 'package:mim/shared/tekrar/tekrar.dart';
import 'package:mim/shared/zaman/gun.dart';
import 'package:mim/shared/zaman/gun_saati.dart';
import 'package:uuid/uuid.dart';

import '../../yardimci/davet_denemesi.dart';
import '../../yardimci/deneme_telefonu.dart';
import '../../yardimci/sahte_sunucu.dart';

final Uint8List _ortakAnahtar = Uint8List.fromList(
  List.generate(32, (i) => 200 - i),
);

const _sefa = 'a0000000-0000-4000-8000-000000000001';
const _ayse = 'a0000000-0000-4000-8000-000000000002';

/// Kimin yapacağının iki kişi arasında gidip gelmesi, haberler ve "henüz
/// ulaşmadı"; `dilim-10-aldim.md`.
void main() {
  const gun = Gun(2026, 12, 28);
  const alti = GunSaati(18, 0);
  late DateTime simdi;
  late SahteSunucu sunucu;
  late DenemeTelefonu s1;
  late DenemeTelefonu s2;
  late DenemeTelefonu y;
  late String alan;
  late List<DenemeTelefonu> hepsi;
  late String ev;

  void ilerle([Duration sure = const Duration(minutes: 1)]) =>
      simdi = simdi.add(sure);

  Future<void> durul() async {
    for (var i = 0; i < 2; i++) {
      for (final t in hepsi) {
        await t.esitle();
        ilerle();
      }
    }
  }

  setUp(() async {
    simdi = DateTime(2026, 12, 28, 12);
    sunucu = SahteSunucu(() => simdi);
    Future<DenemeTelefonu> gir(String kisi, int tohum) => DenemeTelefonu.gir(
      sunucu,
      () => simdi,
      tohum: tohum,
      kisi: kisi,
      anahtar: kisi == 'sefa' ? denemeAnahtari : baskaAnahtar,
    );
    hepsi = [
      s1 = await gir('sefa', 1),
      s2 = await gir('sefa', 2),
      y = await gir('ayse', 3),
    ];
    final davet = await ornekDavet(_ortakAnahtar);
    alan = const Uuid().v4();
    final acilan = await s1.baglanti.alanAc(
      alan,
      iz: (await Sifreleme.kur(_ortakAnahtar, yer: Yer.ortak)).iz,
      davet: davet.istek,
    );
    await y.baglanti.davetKatil(davet.istek.no, kanit: davet.gizli.kanit);
    for (final t in hepsi) {
      await t.ortakOl(
        acilan,
        _ortakAnahtar,
        uye: t == y ? _ayse : _sefa,
        karsiUye: t == y ? _sefa : _ayse,
        ad: t == y ? 'Ayşe' : 'Sefa',
      );
    }
    ev = (await s1.listeler.listeAc('Ev', Renk.cam))!.kimlik;
    await s1.listeler.ortakYap(ev);
    await durul();
    for (final t in hepsi) {
      t.baglanti.bildirimler.clear();
    }
  });
  tearDown(() async {
    for (final t in hepsi) {
      await t.kapat();
    }
  });

  Future<String> ekle(
    DenemeTelefonu t, {
    Kisi? kim,
    Gun? tarih = gun,
    GunSaati? saat = alti,
    Tekrar? tekrar,
  }) async => (await t.gorevler.ekle(
    Cozum(
      ad: 'ilacı al',
      liste: ev,
      tarih: tarih,
      saat: saat,
      tekrar: tekrar,
      kim: kim,
    ),
  )).kimlik;

  Future<Kimde?> kimde(DenemeTelefonu t, String k) async =>
      (await t.gorevler.gorev(k).first)!.kimde;

  /// [t]nin son bakıştan beri yolladığı haberler, açılmış.
  Future<List<Object?>> haberler(DenemeTelefonu t) async {
    final s = t.ortakSifreleme!;
    final sonuc = <Object?>[];
    for (final b in t.baglanti.bildirimler) {
      if (b.veri == null) {
        sonuc.add(b.tur);
        continue;
      }
      final h = haberCoz(await s.bildirimCoz(alan, b.kayit, b.veri!))!;
      expect(b.tur, h.tur.sessiz ? GidenTur.haber : GidenTur.is_);
      expect(s.kimlik(b.kayit), h.gorev);
      sonuc.add(h.tur);
    }
    t.baglanti.bildirimler.clear();
    return sonuc;
  }

  test('verilen iş karşıda sana verilmiş, alınca bende "aldı" olur', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);
    await s1.esitle();
    final b = s1.baglanti.bildirimler.single;
    expect(
      haberCoz(await y.ortakSifreleme!.bildirimCoz(alan, b.kayit, b.veri!)),
      (
        tur: HaberTuru.verildi,
        kim: 'Sefa',
        gorev: k,
        ad: 'ilacı al',
        tarih: gun,
        saat: alti,
      ),
    );
    await haberler(s1);
    // Gitti ama Ayşe'nin telefonu daha almadı.
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);

    final once = y.kurulma;
    await y.esitle();
    expect(y.kurulma, once + 1);
    expect(await kimde(y, k), Kimde.sendeVerildi);
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.onda);

    ilerle();
    await y.gorevler.aldim(k);
    await y.esitle();
    expect(await haberler(y), [HaberTuru.alindi]);
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.ondaAldi);
    expect(await haberler(s1), isEmpty);

    // Kişinin öbür telefonu da aynısını görür ve haber yinelemez.
    await s2.esitle();
    expect(await kimde(s2, k), Kimde.ondaAldi);
    expect(await haberler(s2), isEmpty);

    ilerle();
    await y.gorevler.tamamla(k);
    await y.esitle();
    expect(await haberler(y), [HaberTuru.bitti]);
  });

  test('yalnız hatırlatma kurulduktan sonra ulaştı denir', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await s1.esitle();
    y.baglanti.alanHatasi = (ne, _) =>
        ne == 'ulasti' ? const Ulasilamadi() : null;
    await y.esitle();
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);
    y.baglanti.alanHatasi = null;
    y.kurulur = false;
    await y.esitle();
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);
    y.kurulur = true;
    // Söylenemediyse değişiklik olmasa da sonra söylenir, bir kez.
    await y.esitle();
    await s1.esitle();
    expect(await kimde(s1, k), Kimde.onda);
    y.baglanti.istekler.clear();
    await y.esitle();
    expect(y.baglanti.istekler, isNot(contains('ulasti')));
  });

  test('gönderilmeden vazgeçilirse haber gitmez', () async {
    final k = await ekle(s1);
    await s1.esitle();
    // Belli olmayan saatli iş, kapalı telefonda da hatırlatsın diye uyandırır.
    expect(await haberler(s1), [GidenTur.sessiz]);
    ilerle();
    await s1.gorevler.yapacakSec(k, Kisi.karsi);
    ilerle();
    await s1.gorevler.yapacakSec(k, null);
    await s1.esitle();
    expect(await haberler(s1), isEmpty);
  });

  test('gittikten sonra vazgeçilirse karşı telefon uyandırılır', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await s1.esitle();
    await haberler(s1);
    ilerle();
    await s1.gorevler.yapacakSec(k, Kisi.ben);
    await s1.esitle();
    expect(await haberler(s1), [GidenTur.sessiz]);
    await y.esitle();
    expect(await kimde(y, k), Kimde.ondaAldi);
  });

  test('ben saati değiştirirken o alırsa ikisi de kalır', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await durul();
    expect(await kimde(s1, k), Kimde.onda);
    await haberler(s1);
    await y.gorevler.aldim(k);
    ilerle();
    await s1.gorevler.guncelle(k, zaman: (gun, const GunSaati(20, 0)));
    await y.esitle();
    await s1.esitle();
    expect(await haberler(s1), [HaberTuru.saat]);
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);
    await y.esitle();
    await s1.esitle();
    final g = (await s1.gorevler.gorev(k).first)!;
    expect((g.kimde, g.saat), (Kimde.ondaAldi, const GunSaati(20, 0)));
    expect((await y.gorevler.gorev(k).first)!.saat, const GunSaati(20, 0));
  });

  test('o üstlenirken değişen başka alan yanlış haber çıkarmaz', () async {
    final k = await ekle(s1);
    await durul();
    await haberler(s1);
    await haberler(y);
    await y.gorevler.yapacakSec(k, Kisi.ben);
    ilerle();
    // Sefa daha görmedi; saati değiştirdi.
    await s1.gorevler.guncelle(k, zaman: (gun, const GunSaati(20, 0)));
    await y.esitle();
    await s1.esitle();
    expect(await haberler(s1), [HaberTuru.saat]);
  });

  test('bırakınca ve yeniden açınca haber gider', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await durul();
    await y.gorevler.aldim(k);
    await durul();
    await haberler(y);
    await haberler(s1);
    await y.gorevler.yapacakSec(k, null);
    await y.esitle();
    expect(await haberler(y), [HaberTuru.birakti]);
    await durul();
    expect(await kimde(s1, k), isNull);
    expect(await s1.gorevler.hatirlatilacaklar(), hasLength(1));
  });

  test('silinen ve ortaktan çıkan iş karşıyı uyandırır', () async {
    final a = await ekle(s1, kim: Kisi.karsi);
    final b = await ekle(s1, kim: Kisi.karsi);
    await durul();
    await haberler(s1);
    await s1.gorevler.sil(a);
    await s1.esitle();
    expect(await haberler(s1), [GidenTur.sessiz]);
    ilerle();
    await s1.gorevler.listeyeTasi(b, null);
    await s1.esitle();
    expect(await haberler(s1), [GidenTur.sessiz]);
    await durul();
    final kalan = await y.gorevler.hepsi().first;
    expect(kalan, isEmpty);
    for (final t in hepsi) {
      expect(await t.vt.select(t.vt.ulasmalar).get(), isEmpty);
      expect(await t.vt.select(t.vt.gonderilenHaller).get(), isEmpty);
    }
  });

  test('yanıtı kaybolan gönderme haberi yinelemez', () async {
    await ekle(s1, kim: Kisi.karsi);
    s1.baglanti.kaybolacakYanit = 1;
    await s1.esitleyici.esitle();
    await s1.esitle();
    expect(await haberler(s1), [HaberTuru.verildi]);
  });

  test('gönderilirken değişen iş ikinci haberini çıkarır', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    s1.baglanti.yazarken = () async {
      s1.baglanti.yazarken = null;
      ilerle();
      await s1.gorevler.yapacakSec(k, null);
    };
    await s1.esitle();
    await s1.esitle();
    expect(await haberler(s1), [HaberTuru.verildi, GidenTur.sessiz]);
    await durul();
    expect(await kimde(y, k), isNull);
  });

  test('tekrarın açtığı sefer onda sürer, haber yinelenmez', () async {
    final k = await ekle(s1, kim: Kisi.karsi, tekrar: const GunlukTekrar());
    await durul();
    await haberler(y);
    await y.gorevler.aldim(k);
    await y.gorevler.tamamla(k);
    await y.esitle();
    expect(await haberler(y), [HaberTuru.bitti]);
    await durul();
    final acik = (await s1.gorevler.listedekiler(ev).first).single;
    expect(acik.kimlik, isNot(k));
    expect(acik.kimde, Kimde.ondaAldi);
  });

  test('paylaşılan eski liste haber yağdırmaz', () async {
    final is_ = (await s1.listeler.listeAc('İş', Renk.gok))!.kimlik;
    for (var i = 0; i < 60; i++) {
      await s1.gorevler.ekle(
        Cozum(ad: 'iş $i', liste: is_, tarih: gun, saat: alti),
      );
    }
    await s1.listeler.ortakYap(is_);
    await s1.esitle();
    expect(await haberler(s1), isEmpty);
  });

  test('bir istekte en çok 50 haber gider', () async {
    for (var i = 0; i < 60; i++) {
      await ekle(s1, kim: Kisi.karsi);
    }
    await s1.esitle();
    expect(await haberler(s1), hasLength(50));
    await durul();
    expect(await s1.vt.select(s1.vt.ulasmalar).get(), isEmpty);
  });

  test('birlikte kullanma bitince bendeki kopya bana hatırlatır', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await durul();
    expect(await s1.gorevler.hatirlatilacaklar(), isEmpty);
    await y.baglanti.alanSil(alan);
    await s1.esitle();
    final g = (await s1.gorevler.gorev(k).first)!;
    expect(g.kimde, isNull);
    expect(await s1.gorevler.hatirlatilacaklar(), hasLength(1));
    expect(await s1.vt.select(s1.vt.ulasmalar).get(), isEmpty);
    final o = await s1.vt.select(s1.vt.ortakliklar).getSingle();
    expect(o.ulastirilan, 0);
  });

  test('sunucu yedekten dönünce yeniden ulaşması beklenir', () async {
    final k = await ekle(s1, kim: Kisi.karsi);
    await durul();
    sunucu.yedektenDon();
    await s1.esitle();
    await haberler(s1);
    expect(await kimde(s1, k), Kimde.ondaUlasmadi);
    await durul();
    await durul();
    expect(await kimde(s1, k), Kimde.onda);
    expect(await haberler(s1), isEmpty);
  });

  test('bildirim içeriği başka kayda veya alana taşınamaz', () async {
    final s = y.ortakSifreleme!;
    final kayit = kimlikBaytlari(const Uuid().v4());
    final veri = await s.bildirimSifrele(alan, kayit, {'a': 1});
    expect(await s.bildirimCoz(alan, kayit, veri), {'a': 1});
    for (final (a, k) in [
      (const Uuid().v4(), kayit),
      (alan, kimlikBaytlari(const Uuid().v4())),
    ]) {
      await expectLater(
        s.bildirimCoz(a, k, veri),
        throwsA(isA<AcilamadiHatasi>()),
      );
    }
  });

  test('katılan yokken haber ve ulaştı gitmez', () async {
    await s1.vt
        .update(s1.vt.ortakliklar)
        .write(const OrtakliklarCompanion(karsiUye: Value('')));
    await ekle(s1);
    s1.baglanti.istekler.clear();
    await s1.esitle();
    expect(await haberler(s1), isEmpty);
    expect(s1.baglanti.istekler, isNot(contains('ulasti')));
  });
}
