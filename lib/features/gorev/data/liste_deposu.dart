import 'dart:math';

import 'package:drift/drift.dart';
import 'package:mim/features/gorev/data/depo.dart';
import 'package:mim/features/gorev/data/gorev_deposu.dart';
import 'package:mim/features/gorev/data/tasima.dart';
import 'package:mim/features/gorev/data/veritabani.dart';
import 'package:mim/features/gorev/domain/gorev.dart';
import 'package:mim/features/yazma/domain/turkce.dart';
import 'package:mim/shared/geri_alma.dart';
import 'package:mim/shared/renk.dart';

/// Liste ve içindeki açık görevlerin sayısı.
typedef ListeOzeti = ({Liste liste, int acik});

/// Listeleri ve etiketleri okur ve yazar. İkisini de silmek görev silmez.
class ListeDeposu extends Depo {
  /// `simdi` şu anki yerel zamanı, `kimlikUret` yeni bir UUID v7 verir.
  new(super.vt, {required super.simdi, required super.kimlikUret});

  /// Listeler, kullanıcının sırasıyla.
  Stream<List<ListeOzeti>> listeler() {
    final acik = vt.gorevler.kimlik.count();
    final sorgu =
        vt.select(vt.listeler).join([
            leftOuterJoin(
              vt.gorevler,
              vt.gorevler.liste.equalsExp(vt.listeler.kimlik) &
                  vt.gorevler.tamamlanma.isNull() &
                  vt.gorevler.silinme.isNull(),
              useColumns: false,
            ),
          ])
          ..addColumns([acik])
          ..groupBy([vt.listeler.kimlik])
          ..orderBy(_sirala(vt.listeler));
    return sorgu.watch().map(
      (satirlar) => [
        for (final s in satirlar)
          (
            liste: listeKaydindan(s.readTable(vt.listeler)),
            acik: s.read(acik)!,
          ),
      ],
    );
  }

  /// [kimlik]teki liste; ortaklıktan çıkıp kimlik değiştirdiyse yenisi. Yoksa
  /// `null`.
  Stream<ListeOzeti?> liste(String kimlik) => listeler().asyncMap((hepsi) {
    final bul = {for (final l in hepsi) l.liste.kimlik: l};
    return vt.izleyerek(kimlik, (k) async => bul[k]);
  });

  /// Birlikte kullanılan listelerin şimdiki hâli, kullanıcının sırasıyla.
  Future<List<Liste>> ortaklar() async => [
    for (final k
        in await (vt.select(vt.listeler)
              ..where((l) => l.ortak)
              ..orderBy([for (final o in _sirala(vt.listeler)) (_) => o]))
            .get())
      listeKaydindan(k),
  ];

  /// Bütün etiketler, Türkçe alfabe sırasıyla.
  Stream<List<Etiket>> etiketler() => vt
      .select(vt.etiketler)
      .watch()
      .map(
        (kayitlar) =>
            [for (final e in kayitlar) etiketKaydindan(e)]
              ..sort((a, b) => turkceSirala(a.ad, b.ad)),
      );

  /// Yeni liste açar. Bu adda liste varsa açmaz, `null` döner.
  Future<Liste?> listeAc(String ad, Renk renk) => islem(() async {
    final temiz = _adDenetle(ad);
    if (await _adli(_listeAdlari, temiz) != null) return null;
    final enBuyuk = vt.listeler.sira.max();
    final sorgu = vt.selectOnly(vt.listeler)..addColumns([enBuyuk]);
    final kayit = ListeKaydi(
      kimlik: kimlikUret(),
      ad: temiz,
      renk: renk.name,
      sira: ((await sorgu.getSingle()).read(enBuyuk) ?? 0) + 1,
      ortak: false,
    );
    await vt.into(vt.listeler).insert(kayit);
    await kaydet('liste', kayit.kimlik, ['ad', 'renk', 'sira']);
    return listeKaydindan(kayit);
  });

  /// Listenin adını ve rengini değiştirir. Ad başka listedeyse değiştirmez,
  /// `false` döner.
  Future<bool> listeDegistir(
    String kimlik, {
    required String ad,
    required Renk renk,
  }) => islem(() async {
    final temiz = _adDenetle(ad);
    if ((await _adli(_listeAdlari, temiz) ?? kimlik) != kimlik) return false;
    final eski = await _liste(kimlik);
    if (eski == null) return true;
    await vt
        .update(vt.listeler)
        .replace(eski.copyWith(ad: temiz, renk: renk.name));
    await kaydet('liste', kimlik, [
      if (temiz != eski.ad) 'ad',
      if (renk.name != eski.renk) 'renk',
    ]);
    return true;
  });

  /// Listeyi [yer]. sıraya taşır; ilk yer sıfırdır.
  Future<void> listeTasi(String kimlik, int yer) => islem(() async {
    final eski = await (vt.select(
      vt.listeler,
    )..orderBy([for (final o in _sirala(vt.listeler)) (_) => o])).get();
    final i = eski.indexWhere((l) => l.kimlik == kimlik);
    if (i < 0) return;
    final yeni = [...eski]
      ..removeAt(i)
      ..insert(yer, eski[i]);
    var onceki = 0;
    for (final (i, l) in yeni.indexed) {
      // Geri alınan liste başkasıyla aynı numarayı taşıyabilir.
      onceki = max(eski[i].sira, onceki + 1);
      if (l.sira == onceki) continue;
      await vt.update(vt.listeler).replace(l.copyWith(sira: onceki));
      await kaydet('liste', l.kimlik, ['sira']);
    }
  });

  /// Listeyi açık işleriyle birlikte kullanıma açar; kimlikleri durur.
  Future<void> ortakYap(String kimlik) => islem(() async {
    final l = await _liste(kimlik);
    if (l != null && !l.ortak) await vt.listeyiOrtagaAl(l, simdi());
  });

  /// Ortak listeyi bütün işleriyle kişisel yapar ve yeni kimliğini verir; liste
  /// ortak değilse `null` döner. [belkiBirlikte], davete katılan olup olmadığı
  /// sorulamadıysa verilir.
  Future<String?> ortakliktanCikar(
    String kimlik, {
    bool belkiBirlikte = false,
  }) => _kisisele(kimlik, listesiz: false, belkiBirlikte: belkiBirlikte);

  /// Ortak listeyi iki kişi için de siler; işleri herkeste listesiz durur.
  Future<void> ortakListeSil(String kimlik, {bool belkiBirlikte = false}) =>
      _kisisele(kimlik, listesiz: true, belkiBirlikte: belkiBirlikte);

  Future<String?> _kisisele(
    String kimlik, {
    required bool listesiz,
    required bool belkiBirlikte,
  }) => islem(() async {
    final l = await _liste(kimlik);
    if (l == null || !l.ortak) return null;
    return await vt.listeyiKisiseleAl(
      l,
      simdi(),
      listesiz: listesiz,
      belkiBirlikte: belkiBirlikte,
    );
  });

  /// Kişisel listeyi siler; görevleri listesiz kalır. Geri alınca liste ve
  /// arada başka listeye konmamış görevleri döner.
  Future<GeriAlma?> listeSil(String kimlik) => islem(() async {
    final eski = await _liste(kimlik);
    if (eski == null) return null;
    if (eski.ortak) throw StateError('Ortak liste');
    final gorevler = await _gorevKimlikleri(vt.gorevler.liste.equals(kimlik));
    await _listele(gorevler, null);
    await (vt.delete(vt.listeler)..where((l) => l.kimlik.equals(kimlik))).go();
    await kaldirildi('liste', kimlik);
    return birKez(() async {
      // Bu arada aynı adla yenisi açıldıysa görevler ona döner.
      var hedef = await _adli(_listeAdlari, eski.ad);
      if (hedef == null) {
        hedef = kimlik;
        // Başka telefon onu adını değiştirerek geri getirmiş olabilir.
        if (await _liste(kimlik) == null) {
          await vt.into(vt.listeler).insert(eski);
          await kaydet('liste', kimlik, ['ad', 'renk', 'sira']);
        }
      }
      final listesiz = await _gorevKimlikleri(vt.gorevler.liste.isNull());
      await _listele([
        for (final g in gorevler)
          if (listesiz.contains(g)) g,
      ], hedef);
    });
  });

  /// Etiketin adını ve rengini değiştirir. Ad başka etiketteyse değiştirmez,
  /// `false` döner.
  Future<bool> etiketDegistir(
    String kimlik, {
    required String ad,
    required Renk renk,
  }) => islem(() async {
    final temiz = _adDenetle(ad);
    if ((await _adli(_etiketAdlari, temiz) ?? kimlik) != kimlik) return false;
    final eski = await _etiket(kimlik);
    if (eski == null) return true;
    await vt
        .update(vt.etiketler)
        .replace(eski.copyWith(ad: temiz, renk: renk.name));
    await kaydet('etiket', kimlik, [
      if (temiz != eski.ad) 'ad',
      if (renk.name != eski.renk) 'renk',
    ]);
    return true;
  });

  /// Etiketi siler ve görevlerden kaldırır. Geri alınca görevlerdeki yerine
  /// döner.
  Future<GeriAlma?> etiketSil(String kimlik) => islem(() async {
    final eski = await _etiket(kimlik);
    if (eski == null) return null;
    final baglar = await (vt.select(
      vt.gorevEtiketleri,
    )..where((b) => b.etiket.equals(kimlik))).get();
    await (vt.delete(
      vt.gorevEtiketleri,
    )..where((b) => b.etiket.equals(kimlik))).go();
    await (vt.delete(vt.etiketler)..where((e) => e.kimlik.equals(kimlik))).go();
    await kaldirildi('etiket', kimlik);
    for (final b in baglar) {
      await kaydet('gorev', b.gorev, ['etiketler']);
    }
    return birKez(() async {
      var hedef = await _adli(_etiketAdlari, eski.ad);
      if (hedef == null) {
        hedef = kimlik;
        if (await _etiket(kimlik) == null) {
          await vt.into(vt.etiketler).insert(eski);
          await kaydet('etiket', kimlik, ['ad', 'renk']);
        }
      }
      final duran = await _gorevKimlikleri(const Constant(true));
      for (final b in baglar) {
        if (!duran.contains(b.gorev)) continue;
        await vt
            .into(vt.gorevEtiketleri)
            .insert(b.copyWith(etiket: hedef), mode: InsertMode.insertOrIgnore);
        await kaydet('gorev', b.gorev, ['etiketler']);
      }
    });
  });

  Future<ListeKaydi?> _liste(String kimlik) => (vt.select(
    vt.listeler,
  )..where((l) => l.kimlik.equals(kimlik))).getSingleOrNull();

  Future<EtiketKaydi?> _etiket(String kimlik) => (vt.select(
    vt.etiketler,
  )..where((e) => e.kimlik.equals(kimlik))).getSingleOrNull();

  Future<Map<String, String>> _listeAdlari() async => {
    for (final l in await vt.select(vt.listeler).get()) l.ad: l.kimlik,
  };

  Future<Map<String, String>> _etiketAdlari() async => {
    for (final e in await vt.select(vt.etiketler).get()) e.ad: e.kimlik,
  };

  /// Adı [ad] olan kaydın kimliği. SQLite "İ" ile "i"yi eşleştiremez;
  /// karşılaştırma Türkçe kurallarla yapılır.
  Future<String?> _adli(
    Future<Map<String, String>> Function() adlar,
    String ad,
  ) async {
    final aranan = kucult(ad);
    for (final MapEntry(key: ad, value: kimlik) in (await adlar()).entries) {
      if (kucult(ad) == aranan) return kimlik;
    }
    return null;
  }

  Future<Set<String>> _gorevKimlikleri(Expression<bool> kosul) async {
    final sorgu = vt.selectOnly(vt.gorevler)
      ..addColumns([vt.gorevler.kimlik])
      ..where(kosul);
    return {for (final s in await sorgu.get()) s.read(vt.gorevler.kimlik)!};
  }

  Future<void> _listele(Iterable<String> gorevler, String? liste) async {
    for (final k in gorevler) {
      final g = await gorevBul(k);
      if (g != null) await gorevDegistir(g, g.copyWith(liste: Value(liste)));
    }
  }
}

/// Aynı numaralı iki liste her yerde aynı sırada durur.
List<OrderingTerm> _sirala($ListelerTable l) => [
  OrderingTerm.asc(l.sira),
  OrderingTerm.asc(l.kimlik),
];

String _adDenetle(String ad) {
  final temiz = ad.trim();
  if (temiz.isEmpty) throw ArgumentError('Ad boş');
  return temiz;
}
